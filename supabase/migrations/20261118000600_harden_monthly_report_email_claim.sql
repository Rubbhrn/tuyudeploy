-- Enforce one provider idempotency key per monthly report row.
-- Fail before adding the constraint so existing data is never rewritten or lost.
do $$
begin
  if exists (
    select 1
    from public.monthly_reports
    group by email_idempotency_key
    having count(*) > 1
  ) then
    raise exception using
      errcode = '23505',
      message = 'duplicate monthly report email idempotency keys exist';
  end if;
end;
$$;

alter table public.monthly_reports
  add constraint monthly_reports_email_idempotency_key_key
    unique (email_idempotency_key),
  add constraint monthly_reports_email_state_consistency_check check (
    case email_status
      when 'not_requested' then
        status <> 'sent'
        and email_attempt_token is null
        and email_attempted_at is null
        and email_error_code is null
      when 'sending' then
        status = 'generated'
        and email_attempt_token is not null
        and email_attempted_at is not null
        and email_error_code is null
        and sent_at is null
        and brevo_message_id is null
      when 'failed' then
        status = 'generated'
        and email_attempt_token is null
        and email_attempted_at is not null
        and email_error_code is not null
        and sent_at is null
        and brevo_message_id is null
      when 'send_unknown' then
        status = 'generated'
        and email_attempt_token is null
        and email_attempted_at is not null
        and email_error_code is not null
        and sent_at is null
        and brevo_message_id is null
      when 'sent' then
        status = 'sent'
        and email_attempt_token is null
        and email_error_code is null
        and (email_attempted_at is null or sent_at is not null)
      else false
    end
  );

-- The function runs as the caller. The only intended caller is the privileged
-- Edge Function client; service_role already has private-schema usage and table
-- privileges from the base migration. Row locks serialize teacher revocation
-- and competing claims for the same report.
create or replace function private.claim_monthly_report_email(
  p_auth_user_id uuid,
  p_report_id uuid,
  p_attempt_token uuid
)
returns table (
  outcome text,
  report_id uuid,
  report_year smallint,
  report_month smallint,
  recipient_email text,
  storage_path text,
  email_idempotency_key uuid,
  email_attempt_token uuid,
  email_attempted_at timestamptz
)
language plpgsql
volatile
set search_path = ''
as $$
declare
  v_teacher_id uuid;
  v_teacher_email text;
  v_teacher_status text;
  v_verified_at timestamptz;
  v_report public.monthly_reports%rowtype;
  v_attempted_at timestamptz := pg_catalog.clock_timestamp();
begin
  if p_auth_user_id is null or p_report_id is null or p_attempt_token is null then
    return query select 'invalid_request', null::uuid, null::smallint,
      null::smallint, null::text, null::text, null::uuid, null::uuid, null::timestamptz;
    return;
  end if;

  select t.id, t.email, t.status, t.verified_at
    into v_teacher_id, v_teacher_email, v_teacher_status, v_verified_at
    from public.teachers as t
   where t.auth_user_id = p_auth_user_id
   for share;

  if not found or v_teacher_status <> 'active' or v_verified_at is null then
    return query select 'teacher_unavailable', null::uuid,
      null::smallint, null::smallint, null::text, null::text, null::uuid,
      null::uuid, null::timestamptz;
    return;
  end if;

  select r.* into v_report
    from public.monthly_reports as r
   where r.id = p_report_id
     and r.teacher_id = v_teacher_id
   for update;

  if not found then
    return query select 'report_unavailable', null::uuid,
      null::smallint, null::smallint, null::text, null::text, null::uuid,
      null::uuid, null::timestamptz;
    return;
  end if;

  if v_report.status <> 'generated'
     or v_report.storage_path is null
     or v_report.email_status not in ('not_requested', 'failed') then
    return query select 'not_claimable', null::uuid,
      null::smallint, null::smallint, null::text, null::text, null::uuid,
      null::uuid, null::timestamptz;
    return;
  end if;

  update public.monthly_reports as r
     set recipient_email = v_teacher_email,
         email_status = 'sending',
         email_attempt_token = p_attempt_token,
         email_attempted_at = v_attempted_at,
         email_error_code = null,
         updated_at = v_attempted_at
   where r.id = v_report.id
     and r.teacher_id = v_teacher_id
     and r.status = 'generated'
     and r.email_status in ('not_requested', 'failed')
  returning r.* into v_report;

  if not found then
    return query select 'not_claimable', null::uuid,
      null::smallint, null::smallint, null::text, null::text, null::uuid,
      null::uuid, null::timestamptz;
    return;
  end if;

  return query select 'claimed', v_report.id,
    v_report.report_year, v_report.report_month, v_teacher_email,
    v_report.storage_path, v_report.email_idempotency_key,
    v_report.email_attempt_token, v_report.email_attempted_at;
end;
$$;

revoke all on function private.claim_monthly_report_email(uuid, uuid, uuid)
  from public, anon, authenticated;
grant execute on function private.claim_monthly_report_email(uuid, uuid, uuid)
  to service_role;

-- PostgREST exposes public, not private, in the current project config. This
-- narrow server-only wrapper makes the private operation callable by the
-- Edge Function without exposing the private schema or granting client access.
create or replace function public.claim_monthly_report_email(
  p_auth_user_id uuid,
  p_report_id uuid,
  p_attempt_token uuid
)
returns table (
  outcome text,
  report_id uuid,
  report_year smallint,
  report_month smallint,
  recipient_email text,
  storage_path text,
  email_idempotency_key uuid,
  email_attempt_token uuid,
  email_attempted_at timestamptz
)
language sql
volatile
set search_path = ''
as $$
  select * from private.claim_monthly_report_email(
    p_auth_user_id, p_report_id, p_attempt_token
  );
$$;

revoke all on function public.claim_monthly_report_email(uuid, uuid, uuid)
  from public, anon, authenticated;
grant execute on function public.claim_monthly_report_email(uuid, uuid, uuid)
  to service_role;
