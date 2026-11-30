begin;
create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;

select plan(19);

insert into public.teachers (id, name, email, status) values
  ('91000000-0000-4000-8000-000000000001', 'Docente snapshot A', 'snapshot-a@example.test', 'pending'),
  ('91000000-0000-4000-8000-000000000002', 'Docente snapshot B', 'snapshot-b@example.test', 'pending'),
  ('91000000-0000-4000-8000-000000000003', 'Docente snapshot C', 'snapshot-c@example.test', 'pending'),
  ('91000000-0000-4000-8000-000000000004', 'Docente snapshot pendiente', 'snapshot-pending@example.test', 'pending');

insert into auth.users (id, aud, role, email, email_confirmed_at, is_anonymous, created_at, updated_at) values
  ('92000000-0000-4000-8000-000000000001', 'authenticated', 'authenticated', 'snapshot-a@example.test', now(), false, now(), now()),
  ('92000000-0000-4000-8000-000000000002', 'authenticated', 'authenticated', 'snapshot-b@example.test', now(), false, now(), now()),
  ('92000000-0000-4000-8000-000000000003', 'authenticated', 'authenticated', 'snapshot-c@example.test', now(), false, now(), now()),
  ('93000000-0000-4000-8000-000000000001', 'authenticated', 'authenticated', null, null, true, now(), now()),
  ('93000000-0000-4000-8000-000000000002', 'authenticated', 'authenticated', null, null, true, now(), now()),
  ('93000000-0000-4000-8000-000000000003', 'authenticated', 'authenticated', null, null, true, now(), now()),
  ('93000000-0000-4000-8000-000000000004', 'authenticated', 'authenticated', null, null, true, now(), now());

insert into public.students (id, auth_user_id, teacher_id, name, school_stage) values
  ('94000000-0000-4000-8000-000000000001', '93000000-0000-4000-8000-000000000001', '91000000-0000-4000-8000-000000000001', 'Alumno activo', 'lower'),
  ('94000000-0000-4000-8000-000000000002', '93000000-0000-4000-8000-000000000002', '91000000-0000-4000-8000-000000000001', 'Alumno sin actividad', 'upper'),
  ('94000000-0000-4000-8000-000000000003', '93000000-0000-4000-8000-000000000003', '91000000-0000-4000-8000-000000000002', 'Alumno de B', 'lower'),
  ('94000000-0000-4000-8000-000000000004', '93000000-0000-4000-8000-000000000004', '91000000-0000-4000-8000-000000000003', 'Alumno de C sin actividad', 'lower');

-- March 2026 begins at 23:00 UTC and ends at 22:00 UTC because DST starts.
insert into public.emotion_events (id, student_id, emotion_name, recorded_at, explanation) values
  ('95000000-0000-4000-8000-000000000001', '94000000-0000-4000-8000-000000000001', 'Alegría', '2026-01-31 22:59:59.999+00', 'Fuera del intervalo anterior'),
  ('95000000-0000-4000-8000-000000000002', '94000000-0000-4000-8000-000000000001', 'Calma', '2026-02-28 23:00:00+00', 'Inicio de marzo local'),
  ('95000000-0000-4000-8000-000000000003', '94000000-0000-4000-8000-000000000001', 'Tristeza', '2026-02-28 22:59:59.999+00', 'Último instante de febrero local'),
  ('95000000-0000-4000-8000-000000000004', '94000000-0000-4000-8000-000000000001', 'Alegría', '2026-03-31 21:59:59.999+00', 'Último instante de marzo local'),
  ('95000000-0000-4000-8000-000000000005', '94000000-0000-4000-8000-000000000001', 'Calma', '2026-03-31 22:00:00+00', 'Inicio de abril local'),
  ('95000000-0000-4000-8000-000000000006', '94000000-0000-4000-8000-000000000003', 'Miedo', '2026-03-10 12:00:00+00', 'No debe cruzar profesores');

insert into public.game_events (id, student_id, game_name, completed_at, score) values
  ('96000000-0000-4000-8000-000000000001', '94000000-0000-4000-8000-000000000001', 'Tren', '2026-03-15 12:00:00+00', 4),
  ('96000000-0000-4000-8000-000000000002', '94000000-0000-4000-8000-000000000003', 'Tren', '2026-03-15 12:00:00+00', 5);

select ok(to_regprocedure('private.capture_monthly_report_snapshot(uuid,uuid,integer,integer)') is not null, 'private snapshot function exists');
select ok(not has_function_privilege('anon', 'public.capture_monthly_report_snapshot(uuid,uuid,integer,integer)', 'EXECUTE'), 'anon cannot execute snapshot RPC');
select ok(not has_function_privilege('authenticated', 'public.capture_monthly_report_snapshot(uuid,uuid,integer,integer)', 'EXECUTE'), 'authenticated cannot execute snapshot RPC');
select ok(has_function_privilege('service_role', 'public.capture_monthly_report_snapshot(uuid,uuid,integer,integer)', 'EXECUTE'), 'service_role can execute snapshot RPC');

set local role service_role;
select set_config('request.jwt.claim.role', 'service_role', true);
select set_config('request.jwt.claims', '{"role":"service_role"}', true);
select is(jsonb_array_length(public.capture_monthly_report_snapshot('91000000-0000-4000-8000-000000000001', '92000000-0000-4000-8000-000000000001', 2026, 3)->'students'), 2, 'all linked students are returned, including the inactive student');
select is(jsonb_array_length(public.capture_monthly_report_snapshot('91000000-0000-4000-8000-000000000001', '92000000-0000-4000-8000-000000000001', 2026, 3)->'current_emotions'), 2, 'Madrid spring boundary is half-open and excludes the April boundary');
select is(jsonb_array_length(public.capture_monthly_report_snapshot('91000000-0000-4000-8000-000000000001', '92000000-0000-4000-8000-000000000001', 2026, 3)->'previous_emotions'), 1, 'previous Madrid month is included with the correct boundary');
select ok(not (public.capture_monthly_report_snapshot('91000000-0000-4000-8000-000000000001', '92000000-0000-4000-8000-000000000001', 2026, 3)::text like '%94000000-0000-4000-8000-000000000003%'), 'teacher A snapshot does not contain teacher B student');
select is(jsonb_array_length(public.capture_monthly_report_snapshot('91000000-0000-4000-8000-000000000001', '92000000-0000-4000-8000-000000000001', 2026, 3)->'current_games'), 1, 'current games are included for the linked student');
select is(jsonb_array_length(public.capture_monthly_report_snapshot('91000000-0000-4000-8000-000000000003', '92000000-0000-4000-8000-000000000003', 2026, 3)->'current_emotions'), 0, 'teacher with no activity gets an empty activity snapshot');
select is(public.capture_monthly_report_snapshot('91000000-0000-4000-8000-000000000004', null, 2026, 3)->>'error', 'teacher_unavailable', 'pending teacher cannot capture a report');
select is(public.capture_monthly_report_snapshot('91000000-0000-4000-8000-000000000001', '92000000-0000-4000-8000-000000000002', 2026, 3)->>'error', 'teacher_unavailable', 'authenticated identity must match the teacher record');
select is(public.capture_monthly_report_snapshot('91000000-0000-4000-8000-000000000001', '92000000-0000-4000-8000-000000000001', null, 3)->>'error', 'invalid_period', 'null report year is rejected without evaluating date arithmetic');

insert into public.emotion_events (id, student_id, emotion_name, recorded_at, explanation) values
  ('95000000-0000-4000-8000-000000000007', '94000000-0000-4000-8000-000000000001', 'Alegría', '2026-09-30 22:00:00+00', 'Inicio de octubre local'),
  ('95000000-0000-4000-8000-000000000008', '94000000-0000-4000-8000-000000000001', 'Calma', '2026-10-31 22:59:59.999+00', 'Último instante de octubre local'),
  ('95000000-0000-4000-8000-000000000009', '94000000-0000-4000-8000-000000000001', 'Tristeza', '2026-10-31 23:00:00+00', 'Inicio de noviembre local');
select is(jsonb_array_length(public.capture_monthly_report_snapshot('91000000-0000-4000-8000-000000000001', '92000000-0000-4000-8000-000000000001', 2026, 10)->'current_emotions'), 2, 'Madrid autumn boundary is half-open across the DST change');

-- Four individually bounded groups whose combined JSON payload exceeds 512 KiB.
insert into public.emotion_events (id, student_id, emotion_name, recorded_at, explanation)
select gen_random_uuid(), '94000000-0000-4000-8000-000000000004', 'Alegría', '2026-03-10 12:00:00+00'::timestamptz + g * interval '1 second', repeat('x', 1000)
from generate_series(1, 200) as g;
insert into public.emotion_events (id, student_id, emotion_name, recorded_at, explanation)
select gen_random_uuid(), '94000000-0000-4000-8000-000000000004', 'Alegría', '2026-02-10 12:00:00+00'::timestamptz + g * interval '1 second', repeat('x', 1000)
from generate_series(1, 200) as g;
insert into public.game_events (id, student_id, game_name, completed_at, score)
select gen_random_uuid(), '94000000-0000-4000-8000-000000000004', repeat('J', 120), '2026-03-10 12:00:00+00'::timestamptz + g * interval '1 second', null
from generate_series(1, 150) as g;
insert into public.game_events (id, student_id, game_name, completed_at, score)
select gen_random_uuid(), '94000000-0000-4000-8000-000000000004', repeat('J', 120), '2026-02-10 12:00:00+00'::timestamptz + g * interval '1 second', null
from generate_series(1, 150) as g;
select is(public.capture_monthly_report_snapshot('91000000-0000-4000-8000-000000000003', '92000000-0000-4000-8000-000000000003', 2026, 3)->>'error', 'report_too_large', 'combined input limit returns no partial snapshot');

delete from public.emotion_events where student_id = '94000000-0000-4000-8000-000000000004';
delete from public.game_events where student_id = '94000000-0000-4000-8000-000000000004';
insert into public.emotion_events (id, student_id, emotion_name, recorded_at, explanation)
select gen_random_uuid(), '94000000-0000-4000-8000-000000000004', 'Alegría', '2026-03-10 12:00:00+00'::timestamptz + g * interval '1 second', repeat('x', 1000)
from generate_series(1, 230) as g;
select is(public.capture_monthly_report_snapshot('91000000-0000-4000-8000-000000000003', '92000000-0000-4000-8000-000000000003', 2026, 3)->>'error', 'report_too_large', 'per-kind byte limit returns no partial snapshot');

delete from public.emotion_events where student_id = '94000000-0000-4000-8000-000000000004';
insert into public.game_events (id, student_id, game_name, completed_at, score)
select gen_random_uuid(), '94000000-0000-4000-8000-000000000004', 'Juego', '2026-03-10 12:00:00+00'::timestamptz + g * interval '1 second', 1
from generate_series(1, 1001) as g;
select is(public.capture_monthly_report_snapshot('91000000-0000-4000-8000-000000000003', '92000000-0000-4000-8000-000000000003', 2026, 3)->>'error', 'report_too_large', 'event count limit returns no partial snapshot');

delete from public.game_events where student_id = '94000000-0000-4000-8000-000000000004';
reset role;
with new_users as (
  insert into auth.users (id, aud, role, is_anonymous, created_at, updated_at)
  select gen_random_uuid(), 'authenticated', 'authenticated', true, now(), now()
  from generate_series(1, 201)
  returning id
)
insert into public.students (auth_user_id, teacher_id, name, school_stage)
select id, '91000000-0000-4000-8000-000000000003', 'Alumno adicional', 'lower'
from new_users;
select is(public.capture_monthly_report_snapshot('91000000-0000-4000-8000-000000000003', '92000000-0000-4000-8000-000000000003', 2026, 3)->>'error', 'report_too_large', 'student count limit returns no partial snapshot');
set local role service_role;
select set_config('request.jwt.claim.role', 'service_role', true);
select set_config('request.jwt.claims', '{"role":"service_role"}', true);
reset role;

set local role authenticated;
select set_config('request.jwt.claim.role', 'authenticated', true);
select set_config('request.jwt.claims', '{"role":"authenticated"}', true);
select throws_ok($$select public.capture_monthly_report_snapshot('91000000-0000-4000-8000-000000000001', '92000000-0000-4000-8000-000000000001', 2026, 3)$$, '42501', null, 'authenticated cannot call the server-only snapshot RPC');
reset role;

select * from finish();
rollback;
