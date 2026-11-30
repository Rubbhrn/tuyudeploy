-- Persist email delivery state separately from PDF generation state.
-- A stable key is reused on retries; ambiguous deliveries are never retried
-- automatically because Brevo's idempotency key expires after 15 minutes.
alter table public.monthly_reports
  add column email_status text not null default 'not_requested'
    check (email_status in (
      'not_requested', 'sending', 'send_unknown', 'failed', 'sent'
    )),
  add column email_idempotency_key uuid not null default gen_random_uuid(),
  add column email_attempt_token uuid,
  add column email_attempted_at timestamptz,
  add column email_error_code text;

-- Rows already marked sent by the existing report state are treated as sent.
update public.monthly_reports
set email_status = 'sent'
where status = 'sent';

create index monthly_reports_email_retry_idx
  on public.monthly_reports (email_status, email_attempted_at)
  where email_status in ('sending', 'failed', 'send_unknown');
