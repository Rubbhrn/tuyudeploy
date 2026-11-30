-- TuYu report backend. No local Drift tables or catalog data are copied here.
create schema if not exists private;
revoke all on schema private from public, anon, authenticated;
grant usage on schema private to authenticated, service_role;

create table public.teachers (
  id uuid primary key default gen_random_uuid(),
  auth_user_id uuid unique references auth.users (id) on delete set null,
  name text not null check (length(btrim(name)) between 1 and 120),
  email text not null unique check (email = lower(btrim(email))),
  status text not null default 'pending'
    check (status in ('pending', 'active', 'suspended')),
  created_at timestamptz not null default now(),
  verified_at timestamptz,
  updated_at timestamptz not null default now(),
  check (status <> 'active' or (auth_user_id is not null and verified_at is not null))
);

-- Administrative email changes invalidate the previous Auth verification.
create or replace function private.reset_teacher_verification_on_email_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.email is distinct from old.email then
    new.auth_user_id := null;
    new.verified_at := null;
    if new.status <> 'suspended' then
      new.status := 'pending';
    end if;
    new.updated_at := now();
  end if;
  return new;
end;
$$;
revoke all on function private.reset_teacher_verification_on_email_change()
  from public, anon, authenticated;
create trigger reset_teacher_verification_on_email_change
  before update of email on public.teachers
  for each row execute function private.reset_teacher_verification_on_email_change();

create table public.students (
  id uuid primary key default gen_random_uuid(),
  auth_user_id uuid not null unique references auth.users (id) on delete cascade,
  teacher_id uuid not null references public.teachers (id) on delete restrict,
  name text not null check (length(btrim(name)) > 0),
  school_stage text not null check (school_stage in ('lower', 'upper')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Snapshot the display name from the local emotions catalog. Drift stores the
-- accompanying child-written explanation in emotion_records.notes. The separate
-- emotion_answers questionnaire table is deliberately not represented here.
create table public.emotion_events (
  id uuid primary key,
  student_id uuid not null references public.students (id) on delete cascade,
  emotion_name text not null check (length(btrim(emotion_name)) > 0),
  recorded_at timestamptz not null,
  explanation text check (explanation is null or length(btrim(explanation)) > 0),
  created_at timestamptz not null default now()
);

-- Drift game_results provides these reportable values. game_name is a snapshot
-- from the local games catalog; no catalog table is copied.
create table public.game_events (
  id uuid primary key,
  student_id uuid not null references public.students (id) on delete cascade,
  game_name text not null check (length(btrim(game_name)) > 0),
  completed_at timestamptz not null,
  score integer,
  created_at timestamptz not null default now()
);

-- Reports are one PDF per teacher and calendar month, not one row per student.
create table public.monthly_reports (
  id uuid primary key default gen_random_uuid(),
  teacher_id uuid not null references public.teachers (id) on delete restrict,
  report_year smallint not null check (report_year between 2000 and 9999),
  report_month smallint not null check (report_month between 1 and 12),
  recipient_email text not null check (recipient_email = lower(btrim(recipient_email))),
  generated_at timestamptz,
  sent_at timestamptz,
  status text not null default 'pending'
    check (status in ('pending', 'processing', 'generated', 'sent', 'failed')),
  brevo_message_id text,
  storage_path text,
  error_code text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (teacher_id, report_year, report_month)
);

create index students_teacher_id_idx on public.students (teacher_id);
create index emotion_events_student_recorded_idx
  on public.emotion_events (student_id, recorded_at);
create index game_events_student_completed_idx
  on public.game_events (student_id, completed_at);
create index monthly_reports_teacher_period_idx
  on public.monthly_reports (teacher_id, report_year, report_month);

-- Provisioned teacher records are matched to Auth users by normalized email.
-- The authorized teachers.email change must precede the Auth email confirmation;
-- mismatches clear the old mapping and remain pending.
create or replace function private.sync_teacher_auth_identity()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.email is null then
    return new;
  end if;

  update public.teachers as t
  set auth_user_id = case
        when lower(t.email) = lower(new.email) then new.id
        else null
      end,
      verified_at = case
        when lower(t.email) = lower(new.email) then new.email_confirmed_at
        else null
      end,
      status = case
        when t.status = 'suspended' then 'suspended'
        when lower(t.email) = lower(new.email) and new.email_confirmed_at is not null
          then 'active'
        else 'pending'
      end,
      updated_at = now()
  where lower(t.email) = lower(new.email)
     or t.auth_user_id = new.id;

  return new;
end;
$$;

revoke all on function private.sync_teacher_auth_identity() from public, anon, authenticated;
create trigger sync_authorized_teacher_auth_identity
  after insert or update of email, email_confirmed_at on auth.users
  for each row execute function private.sync_teacher_auth_identity();

-- Revoke teacher access before the auth.users FK action sets auth_user_id NULL.
create or replace function private.revoke_teacher_before_auth_delete()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.teachers
  set status = 'suspended', auth_user_id = null, verified_at = null,
      updated_at = now()
  where auth_user_id = old.id;
  return old;
end;
$$;
revoke all on function private.revoke_teacher_before_auth_delete()
  from public, anon, authenticated;
create trigger revoke_teacher_before_auth_delete
  before delete on auth.users
  for each row execute function private.revoke_teacher_before_auth_delete();

create or replace function private.owns_student(p_student_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.students as s
    where s.id = p_student_id
      and s.auth_user_id = (select auth.uid())
      and coalesce((select auth.jwt() ->> 'is_anonymous')::boolean, false)
  );
$$;

create or replace function private.is_linked_active_teacher(p_student_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.students as s
    join public.teachers as t on t.id = s.teacher_id
    where s.id = p_student_id
      and t.auth_user_id = (select auth.uid())
      and t.status = 'active'
      and t.verified_at is not null
  );
$$;

create or replace function private.is_active_teacher(p_teacher_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.teachers as t
    where t.id = p_teacher_id
      and t.auth_user_id = (select auth.uid())
      and t.status = 'active'
      and t.verified_at is not null
  );
$$;

revoke all on function private.owns_student(uuid) from public, anon;
revoke all on function private.is_linked_active_teacher(uuid) from public, anon;
revoke all on function private.is_active_teacher(uuid) from public, anon;
grant execute on function private.owns_student(uuid) to authenticated;
grant execute on function private.is_linked_active_teacher(uuid) to authenticated;
grant execute on function private.is_active_teacher(uuid) to authenticated;

-- A short per-anonymous-identity budget. CAPTCHA and Auth's IP limits are also
-- required because an attacker could otherwise create many anonymous identities.
create table private.teacher_link_attempts (
  id bigint generated always as identity primary key,
  auth_user_id uuid not null references auth.users (id) on delete cascade,
  attempted_at timestamptz not null default now()
);
create index teacher_link_attempts_user_time_idx
  on private.teacher_link_attempts (auth_user_id, attempted_at desc);
revoke all on table private.teacher_link_attempts from public, anon, authenticated;

create or replace function private.consume_teacher_link_attempt(p_user_id uuid)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_attempt_count integer;
begin
  if (select auth.role()) is distinct from 'service_role' then
    raise insufficient_privilege using message = 'not authorized';
  end if;
  if p_user_id is null then
    raise invalid_parameter_value using message = 'not authorized';
  end if;

  perform pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended(p_user_id::text, 0)
  );
  delete from private.teacher_link_attempts
  where auth_user_id = p_user_id
    and attempted_at < now() - interval '15 minutes';

  select count(*)::integer into v_attempt_count
  from private.teacher_link_attempts
  where auth_user_id = p_user_id
    and attempted_at >= now() - interval '15 minutes';

  if v_attempt_count >= 10 then
    return false;
  end if;

  insert into private.teacher_link_attempts (auth_user_id) values (p_user_id);
  return true;
end;
$$;
revoke all on function private.consume_teacher_link_attempt(uuid)
  from public, anon, authenticated;
grant execute on function private.consume_teacher_link_attempt(uuid) to service_role;

-- Public-schema RPC is only an invoker wrapper; privileged logic remains private.
create or replace function public.consume_teacher_link_attempt(p_user_id uuid)
returns boolean
language sql
security invoker
set search_path = ''
as $$
  select private.consume_teacher_link_attempt(p_user_id);
$$;
revoke all on function public.consume_teacher_link_attempt(uuid)
  from public, anon, authenticated;
grant execute on function public.consume_teacher_link_attempt(uuid) to service_role;

-- Privileged link operation stays in the unexposed private schema.
create or replace function private.redeem_student_teacher_link(
  p_user_id uuid,
  p_teacher_email text,
  p_student_name text,
  p_school_stage text
)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_teacher_id uuid;
  v_existing_teacher_id uuid;
begin
  if (select auth.role()) is distinct from 'service_role' then
    raise insufficient_privilege using message = 'not authorized';
  end if;
  if p_user_id is null
     or p_teacher_email is null
     or p_student_name is null
     or length(btrim(p_student_name)) = 0
     or p_school_stage is null
     or p_school_stage not in ('lower', 'upper') then
    return false;
  end if;

  select t.id into v_teacher_id
  from public.teachers as t
  where t.email = lower(btrim(p_teacher_email))
    and t.status = 'active'
    and t.verified_at is not null
    and t.auth_user_id is not null
  for key share;

  if v_teacher_id is null then
    return false;
  end if;

  insert into public.students (auth_user_id, teacher_id, name, school_stage)
  values (p_user_id, v_teacher_id, btrim(p_student_name), p_school_stage)
  on conflict (auth_user_id) do nothing;

  select s.teacher_id into v_existing_teacher_id
  from public.students as s
  where s.auth_user_id = p_user_id;

  return v_existing_teacher_id = v_teacher_id;
end;
$$;
revoke all on function private.redeem_student_teacher_link(uuid, text, text, text)
  from public, anon, authenticated;
grant execute on function private.redeem_student_teacher_link(uuid, text, text, text)
  to service_role;

-- Callable over the Data API only by the server role; it has no elevated owner
-- privileges and delegates to the private SECURITY DEFINER implementation.
create or replace function public.redeem_student_teacher_link(
  p_user_id uuid,
  p_teacher_email text,
  p_student_name text,
  p_school_stage text
)
returns boolean
language sql
security invoker
set search_path = ''
as $$
  select private.redeem_student_teacher_link(
    p_user_id,
    p_teacher_email,
    p_student_name,
    p_school_stage
  );
$$;
revoke all on function public.redeem_student_teacher_link(uuid, text, text, text)
  from public, anon, authenticated;
grant execute on function public.redeem_student_teacher_link(uuid, text, text, text)
  to service_role;

alter table public.teachers enable row level security;
alter table public.students enable row level security;
alter table public.emotion_events enable row level security;
alter table public.game_events enable row level security;
alter table public.monthly_reports enable row level security;

revoke all on table public.teachers, public.students, public.emotion_events,
  public.game_events, public.monthly_reports
  from anon, authenticated;

grant select on public.teachers, public.students, public.emotion_events,
  public.game_events, public.monthly_reports to authenticated;
grant insert (id, student_id, emotion_name, recorded_at, explanation)
  on public.emotion_events to authenticated;
grant insert (id, student_id, game_name, completed_at, score)
  on public.game_events to authenticated;
grant all on public.teachers, public.students, public.emotion_events,
  public.game_events, public.monthly_reports to service_role;

create policy teachers_read_own_record
  on public.teachers for select to authenticated
  using (auth_user_id = (select auth.uid()));

create policy students_read_own_or_linked
  on public.students for select to authenticated
  using (
    (select private.owns_student(id))
    or (select private.is_linked_active_teacher(id))
  );

create policy emotion_events_read_own_or_linked
  on public.emotion_events for select to authenticated
  using (
    (select private.owns_student(student_id))
    or (select private.is_linked_active_teacher(student_id))
  );
create policy emotion_events_insert_own
  on public.emotion_events for insert to authenticated
  with check ((select private.owns_student(student_id)));

create policy game_events_read_own_or_linked
  on public.game_events for select to authenticated
  using (
    (select private.owns_student(student_id))
    or (select private.is_linked_active_teacher(student_id))
  );
create policy game_events_insert_own
  on public.game_events for insert to authenticated
  with check ((select private.owns_student(student_id)));

create policy monthly_reports_read_linked_teacher
  on public.monthly_reports for select to authenticated
  using ((select private.is_active_teacher(teacher_id)));
