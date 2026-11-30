begin;
create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;

select plan(59);

insert into public.teachers (id, name, email, status) values
  ('10000000-0000-4000-8000-000000000001', 'Profe A', 'a.teacher@gmail.com', 'pending'),
  ('10000000-0000-4000-8000-000000000002', 'Profe B', 'b.teacher@gmail.com', 'pending'),
  ('10000000-0000-4000-8000-000000000003', 'Profe pendiente', 'pending.teacher@gmail.com', 'pending'),
  ('10000000-0000-4000-8000-000000000004', 'Profe suspendido', 'suspended.teacher@gmail.com', 'pending');

insert into auth.users (id, aud, role, email, email_confirmed_at, is_anonymous, created_at, updated_at) values
  ('20000000-0000-4000-8000-000000000001', 'authenticated', 'authenticated', 'a.teacher@gmail.com', now(), false, now(), now()),
  ('20000000-0000-4000-8000-000000000002', 'authenticated', 'authenticated', 'b.teacher@gmail.com', now(), false, now(), now()),
  ('20000000-0000-4000-8000-000000000003', 'authenticated', 'authenticated', 'pending.teacher@gmail.com', null, false, now(), now()),
  ('20000000-0000-4000-8000-000000000004', 'authenticated', 'authenticated', 'suspended.teacher@gmail.com', now(), false, now(), now()),
  ('30000000-0000-4000-8000-000000000001', 'authenticated', 'authenticated', null, null, true, now(), now()),
  ('30000000-0000-4000-8000-000000000002', 'authenticated', 'authenticated', null, null, true, now(), now()),
  ('30000000-0000-4000-8000-000000000003', 'authenticated', 'authenticated', null, null, true, now(), now());

update public.teachers
set status = 'suspended'
where id in (
  '10000000-0000-4000-8000-000000000002',
  '10000000-0000-4000-8000-000000000004'
);

insert into public.students (id, auth_user_id, teacher_id, name, school_stage) values
  ('40000000-0000-4000-8000-000000000001', '30000000-0000-4000-8000-000000000001', '10000000-0000-4000-8000-000000000001', 'Alumno A', 'lower'),
  ('40000000-0000-4000-8000-000000000002', '30000000-0000-4000-8000-000000000002', '10000000-0000-4000-8000-000000000002', 'Alumno B', 'upper');

insert into public.emotion_events (id, student_id, emotion_name, recorded_at, explanation) values
  ('50000000-0000-4000-8000-000000000001', '40000000-0000-4000-8000-000000000001', 'Tristeza', now(), 'Fixture de prueba');
insert into public.game_events (id, student_id, game_name, completed_at, score) values
  ('60000000-0000-4000-8000-000000000001', '40000000-0000-4000-8000-000000000001', 'Juego A', now(), 4);
insert into public.monthly_reports (
  teacher_id, report_year, report_month, recipient_email, status, email_status
) values
  ('10000000-0000-4000-8000-000000000001', 2026, 1, 'a.teacher@gmail.com', 'sent', 'sent'),
  ('10000000-0000-4000-8000-000000000002', 2026, 1, 'b.teacher@gmail.com', 'sent', 'sent');

select ok((select status = 'active' and verified_at is not null from public.teachers where id = '10000000-0000-4000-8000-000000000001'), 'confirmed pre-authorized teacher becomes active');
select ok((select status = 'pending' and verified_at is null from public.teachers where id = '10000000-0000-4000-8000-000000000003'), 'unconfirmed pre-authorized teacher remains pending');
select ok((select status = 'suspended' from public.teachers where id = '10000000-0000-4000-8000-000000000004'), 'administrator suspension is preserved');

set local role service_role;
select set_config('request.jwt.claim.role', 'service_role', true);
select set_config('request.jwt.claims', '{"role":"service_role"}', true);
select is(public.redeem_student_teacher_link('30000000-0000-4000-8000-000000000003', 'a.teacher@gmail.com', 'Alumno nuevo', 'lower'), true, 'server links to an active verified teacher');
select is(public.redeem_student_teacher_link('30000000-0000-4000-8000-000000000003', 'a.teacher@gmail.com', 'Alumno nuevo', 'lower'), true, 'retry is idempotent for same student and teacher');
select is(public.redeem_student_teacher_link('30000000-0000-4000-8000-000000000003', 'b.teacher@gmail.com', 'Alumno nuevo', 'lower'), false, 'existing student cannot switch teacher by retry');
select is(public.redeem_student_teacher_link('30000000-0000-4000-8000-000000000003', 'pending.teacher@gmail.com', 'Alumno nuevo', 'lower'), false, 'pending teacher cannot be linked');
select is(public.redeem_student_teacher_link('30000000-0000-4000-8000-000000000003', 'suspended.teacher@gmail.com', 'Alumno nuevo', 'lower'), false, 'suspended teacher cannot be linked');
select is(public.redeem_student_teacher_link('30000000-0000-4000-8000-000000000003', 'missing@gmail.com', 'Alumno nuevo', 'lower'), false, 'unknown teacher cannot be linked');
select is(public.redeem_student_teacher_link('30000000-0000-4000-8000-000000000003', 'a.teacher@gmail.com', 'Alumno nuevo', null), false, 'invalid stage is rejected');
select is(public.consume_teacher_link_attempt('30000000-0000-4000-8000-000000000003'), true, 'server rate limiter accepts an initial attempt');
select is((select bool_and(public.consume_teacher_link_attempt('30000000-0000-4000-8000-000000000003')) from generate_series(1, 9)), true, 'server rate limiter accepts up to ten attempts');
select is(public.consume_teacher_link_attempt('30000000-0000-4000-8000-000000000003'), false, 'server rate limiter blocks the eleventh attempt');
select throws_ok($$insert into public.monthly_reports (teacher_id, report_year, report_month, recipient_email) values ('10000000-0000-4000-8000-000000000001', 2026, 1, 'a.teacher@gmail.com')$$, '23505', null, 'only one monthly report per teacher and period is allowed');
reset role;

set local role authenticated;
select set_config('request.jwt.claim.sub', '30000000-0000-4000-8000-000000000001', true);
select set_config('request.jwt.claim.role', 'authenticated', true);
select set_config('request.jwt.claims', '{"sub":"30000000-0000-4000-8000-000000000001","role":"authenticated","is_anonymous":true}', true);
select is((select count(*)::integer from public.students), 1, 'student sees only own profile');
select is((select count(*)::integer from public.monthly_reports), 0, 'student cannot read teacher reports');
select lives_ok($$insert into public.emotion_events (id, student_id, emotion_name, recorded_at) values ('50000000-0000-4000-8000-000000000002', '40000000-0000-4000-8000-000000000001', 'Alegría', now())$$, 'student can insert own emotion event');
select lives_ok($$insert into public.game_events (id, student_id, game_name, completed_at, score) values ('60000000-0000-4000-8000-000000000002', '40000000-0000-4000-8000-000000000001', 'Juego B', now(), null)$$, 'student can insert own game event with optional score');
select throws_ok($$insert into public.emotion_events (id, student_id, emotion_name, recorded_at) values ('50000000-0000-4000-8000-000000000003', '40000000-0000-4000-8000-000000000002', 'Alegría', now())$$, '42501', null, 'student cannot insert another student emotion event');
select throws_ok($$insert into public.game_events (id, student_id, game_name, completed_at) values ('60000000-0000-4000-8000-000000000003', '40000000-0000-4000-8000-000000000002', 'Juego C', now())$$, '42501', null, 'student cannot insert another student game event');
select throws_ok($$insert into public.emotion_events (id, student_id, emotion_name, recorded_at) values ('50000000-0000-4000-8000-000000000004', '40000000-0000-4000-8000-000000000001', '   ', now())$$, '23514', null, 'blank emotion name is rejected');
select throws_ok($$insert into public.emotion_events (id, student_id, emotion_name, recorded_at, explanation) values ('50000000-0000-4000-8000-000000000008', '40000000-0000-4000-8000-000000000001', 'Alegría', now(), '   ')$$, '23514', null, 'blank optional explanation must be represented as null');
select throws_ok($$insert into public.game_events (id, student_id, game_name, completed_at) values ('60000000-0000-4000-8000-000000000004', '40000000-0000-4000-8000-000000000001', ' ', now())$$, '23514', null, 'blank game name is rejected');
select throws_ok($$insert into public.game_events (id, student_id, game_name, completed_at, score) values ('60000000-0000-4000-8000-000000000005', '40000000-0000-4000-8000-000000000001', 'Juego inválido', now(), 'not-an-integer')$$, '22P02', null, 'non-integer score is rejected by the database type');
select lives_ok($$insert into public.emotion_events (id, student_id, emotion_name, recorded_at, explanation) values ('50000000-0000-4000-8000-000000000005', '40000000-0000-4000-8000-000000000001', 'Alegría', now(), repeat('a', 180))$$, 'emotion explanation accepts the UI maximum');
select lives_ok($$insert into public.emotion_events (id, student_id, emotion_name, recorded_at, explanation) values ('50000000-0000-4000-8000-000000000006', '40000000-0000-4000-8000-000000000001', 'Alegría', now(), repeat('a', 181))$$, 'database does not impose a mismatched character-count limit on local text');
select throws_ok($$insert into public.emotion_events (id, student_id, emotion_name, recorded_at, created_at) values ('50000000-0000-4000-8000-000000000007', '40000000-0000-4000-8000-000000000001', 'Alegría', now(), now())$$, '42501', null, 'client cannot override server receipt timestamp');
with inserted as (
  insert into public.emotion_events (id, student_id, emotion_name, recorded_at)
  values ('50000000-0000-4000-8000-000000000002', '40000000-0000-4000-8000-000000000001', 'Otra emoción', now())
  on conflict (id) do nothing returning 1
)
select is((select count(*)::integer from inserted), 0, 'duplicate emotion event ID is ignored for idempotent retry');
with inserted as (
  insert into public.game_events (id, student_id, game_name, completed_at)
  values ('60000000-0000-4000-8000-000000000002', '40000000-0000-4000-8000-000000000001', 'Otro juego', now())
  on conflict (id) do nothing returning 1
)
select is((select count(*)::integer from inserted), 0, 'duplicate game event ID is ignored for idempotent retry');
select throws_ok($$update public.emotion_events set explanation = 'edit' where id = '50000000-0000-4000-8000-000000000002'$$, '42501', null, 'student cannot modify a recorded event');
select throws_ok($$delete from public.game_events where id = '60000000-0000-4000-8000-000000000002'$$, '42501', null, 'student cannot delete a recorded event');
select throws_ok($$insert into public.students (auth_user_id, teacher_id, name, school_stage) values ('30000000-0000-4000-8000-000000000003', '10000000-0000-4000-8000-000000000002', 'Alumno nuevo', 'lower')$$, '42501', null, 'client cannot assign an arbitrary teacher during profile insert');
select throws_ok($$update public.students set teacher_id = '10000000-0000-4000-8000-000000000002' where id = '40000000-0000-4000-8000-000000000001'$$, '42501', null, 'student cannot change teacher assignment');
select throws_ok($$insert into public.teachers (name, email) values ('Unauthorized', 'unauthorized@gmail.com')$$, '42501', null, 'client cannot create teacher');
select throws_ok($$insert into public.monthly_reports (teacher_id, report_year, report_month, recipient_email) values ('10000000-0000-4000-8000-000000000001', 2026, 2, 'a.teacher@gmail.com')$$, '42501', null, 'client cannot create or schedule a report');
select throws_ok($$update public.teachers set status = 'suspended' where id = '10000000-0000-4000-8000-000000000001'$$, '42501', null, 'teacher cannot suspend or edit own account');
select throws_ok($$select public.redeem_student_teacher_link('30000000-0000-4000-8000-000000000001', 'b.teacher@gmail.com', 'Alumno A', 'lower')$$, '42501', null, 'client cannot call privileged link RPC');
select throws_ok($$select public.consume_teacher_link_attempt('30000000-0000-4000-8000-000000000001')$$, '42501', null, 'client cannot consume or tamper with privileged rate limiter');
select throws_ok($$select count(*) from private.teacher_link_attempts$$, '42501', null, 'client cannot read private rate-limit records');
select hasnt_table('public', 'star_events', 'report model has no star event table');
select hasnt_column('public', 'game_events', 'stars_earned', 'game events do not include star rewards');
select hasnt_column('public', 'game_events', 'experience_earned', 'game events do not include experience');
select hasnt_table('public', 'emotion_answers', 'questionnaire answers are excluded from the report model');
reset role;

set local role authenticated;
select set_config('request.jwt.claim.sub', '20000000-0000-4000-8000-000000000001', true);
select set_config('request.jwt.claim.role', 'authenticated', true);
select set_config('request.jwt.claims', '{"sub":"20000000-0000-4000-8000-000000000001","role":"authenticated","is_anonymous":false}', true);
select is((select count(*)::integer from public.students), 2, 'teacher A sees only its linked students');
select is((select count(*)::integer from public.emotion_events), 4, 'teacher A sees events for linked students');
select is((select count(*)::integer from public.game_events), 2, 'teacher A sees game results for linked students');
select is((select count(*)::integer from public.monthly_reports), 1, 'teacher A sees own report');
reset role;

set local role authenticated;
select set_config('request.jwt.claim.sub', '20000000-0000-4000-8000-000000000002', true);
select set_config('request.jwt.claim.role', 'authenticated', true);
select set_config('request.jwt.claims', '{"sub":"20000000-0000-4000-8000-000000000002","role":"authenticated","is_anonymous":false}', true);
select is((select count(*)::integer from public.students), 0, 'suspended teacher cannot read linked students');
select is((select count(*)::integer from public.emotion_events), 0, 'suspended teacher cannot read emotional data');
select is((select count(*)::integer from public.monthly_reports), 0, 'suspended teacher cannot read reports');
reset role;

update public.teachers
set email = 'new.a.teacher@gmail.com'
where id = '10000000-0000-4000-8000-000000000001';
select is((select status from public.teachers where id = '10000000-0000-4000-8000-000000000001'), 'pending', 'admin email change returns teacher to pending');
select ok((select auth_user_id is null and verified_at is null from public.teachers where id = '10000000-0000-4000-8000-000000000001'), 'admin email change clears old identity and verification');

update auth.users
set email = 'new.a.teacher@gmail.com', email_confirmed_at = null
where id = '20000000-0000-4000-8000-000000000001';
select is((select status from public.teachers where id = '10000000-0000-4000-8000-000000000001'), 'pending', 'new Auth email remains pending before confirmation');
set local role authenticated;
select set_config('request.jwt.claim.sub', '20000000-0000-4000-8000-000000000001', true);
select set_config('request.jwt.claim.role', 'authenticated', true);
select set_config('request.jwt.claims', '{"sub":"20000000-0000-4000-8000-000000000001","role":"authenticated","is_anonymous":false}', true);
select is((select count(*)::integer from public.students), 0, 'pending new email cannot access linked students');
reset role;
update auth.users
set email_confirmed_at = now()
where id = '20000000-0000-4000-8000-000000000001';
select is((select status from public.teachers where id = '10000000-0000-4000-8000-000000000001'), 'active', 'confirmed new Auth email reactivates teacher');
select ok((select verified_at is not null and auth_user_id = '20000000-0000-4000-8000-000000000001' from public.teachers where id = '10000000-0000-4000-8000-000000000001'), 'new verification is tied to matching Auth identity');
set local role authenticated;
select set_config('request.jwt.claim.sub', '20000000-0000-4000-8000-000000000001', true);
select set_config('request.jwt.claim.role', 'authenticated', true);
select set_config('request.jwt.claims', '{"sub":"20000000-0000-4000-8000-000000000001","role":"authenticated","is_anonymous":false}', true);
select is((select count(*)::integer from public.students), 2, 'teacher regains linked student access after new email verification');
reset role;

delete from auth.users where id = '20000000-0000-4000-8000-000000000002';
select ok((select status = 'suspended' and auth_user_id is null and verified_at is null from public.teachers where id = '10000000-0000-4000-8000-000000000002'), 'deleting teacher Auth identity leaves a suspended unverified record');
select is((select count(*)::integer from public.students where teacher_id = '10000000-0000-4000-8000-000000000002'), 1, 'teacher identity deletion preserves linked student data for administrative reassignment or erasure');

select * from finish();
rollback;
