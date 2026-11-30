begin;
create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;

select plan(22);

insert into auth.users (id, aud, role, email, email_confirmed_at, is_anonymous, created_at, updated_at) values
  ('a1000000-0000-4000-8000-000000000001', 'authenticated', 'authenticated', 'claim-a@example.test', now(), false, now(), now()),
  ('a1000000-0000-4000-8000-000000000002', 'authenticated', 'authenticated', 'claim-b@example.test', now(), false, now(), now());

insert into public.teachers (id, auth_user_id, name, email, status, verified_at) values
  ('a2000000-0000-4000-8000-000000000001', 'a1000000-0000-4000-8000-000000000001', 'Claim Teacher A', 'claim-a@example.test', 'active', now()),
  ('a2000000-0000-4000-8000-000000000002', 'a1000000-0000-4000-8000-000000000002', 'Claim Teacher B', 'claim-b@example.test', 'active', now());

insert into public.monthly_reports (
  id, teacher_id, report_year, report_month, recipient_email, status, storage_path,
  email_status, email_idempotency_key
) values
  ('a3000000-0000-4000-8000-000000000001', 'a2000000-0000-4000-8000-000000000001', 2026, 8, 'claim-a@example.test', 'generated', 'a/2026/08/report.pdf', 'not_requested', 'a4000000-0000-4000-8000-000000000001'),
  ('a3000000-0000-4000-8000-000000000002', 'a2000000-0000-4000-8000-000000000001', 2026, 9, 'claim-a@example.test', 'generated', 'a/2026/09/report.pdf', 'not_requested', 'a4000000-0000-4000-8000-000000000002'),
  ('a3000000-0000-4000-8000-000000000003', 'a2000000-0000-4000-8000-000000000002', 2026, 10, 'claim-b@example.test', 'generated', 'b/2026/10/report.pdf', 'not_requested', 'a4000000-0000-4000-8000-000000000003'),
  ('a3000000-0000-4000-8000-000000000004', 'a2000000-0000-4000-8000-000000000001', 2026, 11, 'old-a@example.test', 'generated', 'a/2026/11/report.pdf', 'not_requested', 'a4000000-0000-4000-8000-000000000004');

select ok(to_regprocedure('private.claim_monthly_report_email(uuid,uuid,uuid)') is not null, 'private atomic claim function exists');
select ok(to_regprocedure('public.claim_monthly_report_email(uuid,uuid,uuid)') is not null, 'PostgREST public wrapper exists');
select ok(not has_function_privilege('anon', 'public.claim_monthly_report_email(uuid,uuid,uuid)', 'EXECUTE'), 'anon cannot execute the exposed wrapper');
select ok(not has_function_privilege('authenticated', 'public.claim_monthly_report_email(uuid,uuid,uuid)', 'EXECUTE'), 'authenticated cannot execute the exposed wrapper');
select ok(not has_function_privilege('anon', 'private.claim_monthly_report_email(uuid,uuid,uuid)', 'EXECUTE'), 'anon cannot execute the private function');
select ok(not has_function_privilege('authenticated', 'private.claim_monthly_report_email(uuid,uuid,uuid)', 'EXECUTE'), 'authenticated cannot execute the private function');
select ok(has_function_privilege('service_role', 'public.claim_monthly_report_email(uuid,uuid,uuid)', 'EXECUTE'), 'service_role can call the PostgREST wrapper');
select ok(has_function_privilege('service_role', 'private.claim_monthly_report_email(uuid,uuid,uuid)', 'EXECUTE'), 'service_role can call the private implementation');

set local role service_role;
select set_config('request.jwt.claim.role', 'service_role', true);
select set_config('request.jwt.claims', '{"role":"service_role"}', true);

update public.teachers set status = 'suspended' where id = 'a2000000-0000-4000-8000-000000000001';
select is((select outcome from public.claim_monthly_report_email('a1000000-0000-4000-8000-000000000001', 'a3000000-0000-4000-8000-000000000001', 'a5000000-0000-4000-8000-000000000001')), 'teacher_unavailable', 'suspended teacher cannot claim');
update public.teachers set status = 'active' where id = 'a2000000-0000-4000-8000-000000000001';

update public.teachers set status = 'pending', verified_at = null where id = 'a2000000-0000-4000-8000-000000000001';
select is((select outcome from public.claim_monthly_report_email('a1000000-0000-4000-8000-000000000001', 'a3000000-0000-4000-8000-000000000002', 'a5000000-0000-4000-8000-000000000002')), 'teacher_unavailable', 'teacher whose verification was revoked cannot claim');
update public.teachers set status = 'active', verified_at = now() where id = 'a2000000-0000-4000-8000-000000000001';

select is((select outcome from public.claim_monthly_report_email('a1000000-0000-4000-8000-000000000001', 'a3000000-0000-4000-8000-000000000003', 'a5000000-0000-4000-8000-000000000003')), 'report_unavailable', 'report owned by another teacher is not claimable');
select is((select outcome from public.claim_monthly_report_email('a1000000-0000-4000-8000-000000000001', 'a3000000-0000-4000-8000-000000000004', 'a5000000-0000-4000-8000-000000000004')), 'claimed', 'claim uses the verified teacher email and returns report data');
select is((select recipient_email from public.monthly_reports where id = 'a3000000-0000-4000-8000-000000000004'), 'claim-a@example.test', 'recipient is replaced with email from validated teacher row');
select is((select outcome from public.claim_monthly_report_email('a1000000-0000-4000-8000-000000000001', 'a3000000-0000-4000-8000-000000000004', 'a5000000-0000-4000-8000-000000000005')), 'not_claimable', 'second claim cannot claim an already sending report');
update public.monthly_reports set email_status = 'failed', email_attempt_token = null, email_error_code = 'test_rejected' where id = 'a3000000-0000-4000-8000-000000000004';
select is((select outcome from public.claim_monthly_report_email('a1000000-0000-4000-8000-000000000001', 'a3000000-0000-4000-8000-000000000004', 'a5000000-0000-4000-8000-000000000006')), 'claimed', 'failed send can be reclaimed with a new attempt token');
with changed as (
  update public.monthly_reports
     set status = 'sent', email_status = 'sent', sent_at = now(), email_attempt_token = null
   where id = 'a3000000-0000-4000-8000-000000000004'
     and email_attempt_token = 'a5000000-0000-4000-8000-000000000004'
  returning 1
) select is((select count(*)::integer from changed), 0, 'stale attempt token cannot finalize a newer claim');
select is((select email_attempt_token from public.monthly_reports where id = 'a3000000-0000-4000-8000-000000000004'), 'a5000000-0000-4000-8000-000000000006', 'new attempt remains the owner after stale finalization');

reset role;
select throws_ok($$insert into public.monthly_reports (teacher_id, report_year, report_month, recipient_email, email_idempotency_key) values ('a2000000-0000-4000-8000-000000000001', 2026, 12, 'claim-a@example.test', 'a4000000-0000-4000-8000-000000000001')$$, '23505', null, 'duplicate email idempotency key is rejected');
select throws_ok($$insert into public.monthly_reports (teacher_id, report_year, report_month, recipient_email, status, storage_path, email_status, email_attempted_at) values ('a2000000-0000-4000-8000-000000000001', 2027, 1, 'claim-a@example.test', 'generated', 'a/2027/01/report.pdf', 'sending', now())$$, '23514', null, 'sending without attempt token is rejected');
select throws_ok($$insert into public.monthly_reports (teacher_id, report_year, report_month, recipient_email, status, storage_path, email_status, email_error_code) values ('a2000000-0000-4000-8000-000000000001', 2027, 2, 'claim-a@example.test', 'generated', 'a/2027/02/report.pdf', 'failed', 'brevo_rejected')$$, '23514', null, 'failed without attempted timestamp is rejected');
select throws_ok($$insert into public.monthly_reports (teacher_id, report_year, report_month, recipient_email, status, email_status, email_attempt_token) values ('a2000000-0000-4000-8000-000000000001', 2027, 3, 'claim-a@example.test', 'generated', 'not_requested', 'a5000000-0000-4000-8000-000000000006')$$, '23514', null, 'not_requested cannot contain attempt fields');
select throws_ok($$insert into public.monthly_reports (teacher_id, report_year, report_month, recipient_email, status, email_status) values ('a2000000-0000-4000-8000-000000000001', 2027, 4, 'claim-a@example.test', 'sent', 'not_requested')$$, '23514', null, 'report sent state must match email sent state');

select * from finish();
rollback;
