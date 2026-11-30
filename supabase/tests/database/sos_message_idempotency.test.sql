begin;
create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;

select plan(39);

insert into auth.users (
  id, aud, role, email, email_confirmed_at, is_anonymous, created_at, updated_at
) values
  ('a1100000-0000-4000-8000-000000000001', 'authenticated', 'authenticated', null, null, true, now(), now()),
  ('a1100000-0000-4000-8000-000000000002', 'authenticated', 'authenticated', null, null, true, now(), now());

select ok(to_regclass('private.sos_message_requests') is not null, 'private request table exists');
select ok(exists (
  select 1 from pg_constraint
   where conname = 'sos_message_requests_pkey'
     and conrelid = 'private.sos_message_requests'::regclass
), 'request id is globally unique');
select ok(not has_table_privilege('anon', 'private.sos_message_requests', 'SELECT'), 'anon cannot read request records');
select ok(not has_table_privilege('authenticated', 'private.sos_message_requests', 'SELECT'), 'authenticated cannot read request records');
select ok(not has_table_privilege('anon', 'private.sos_message_requests', 'INSERT'), 'anon cannot insert request records');
select ok(not has_table_privilege('anon', 'private.sos_message_requests', 'UPDATE'), 'anon cannot update request records');
select ok(not has_table_privilege('authenticated', 'private.sos_message_requests', 'INSERT'), 'authenticated cannot insert request records');
select ok(not has_table_privilege('authenticated', 'private.sos_message_requests', 'UPDATE'), 'authenticated cannot update request records');
select ok(not has_function_privilege('anon', 'public.claim_sos_message_request(uuid,uuid,text)', 'EXECUTE'), 'anon cannot claim requests');
select ok(not has_function_privilege('authenticated', 'public.claim_sos_message_request(uuid,uuid,text)', 'EXECUTE'), 'authenticated cannot claim requests');
select ok(not has_function_privilege('anon', 'public.complete_sos_message_request(uuid,uuid,text)', 'EXECUTE'), 'anon cannot complete requests');
select ok(not has_function_privilege('authenticated', 'public.complete_sos_message_request(uuid,uuid,text)', 'EXECUTE'), 'authenticated cannot complete requests');
select ok(has_function_privilege('service_role', 'public.claim_sos_message_request(uuid,uuid,text)', 'EXECUTE'), 'service_role can claim requests');
select ok(has_function_privilege('service_role', 'public.complete_sos_message_request(uuid,uuid,text)', 'EXECUTE'), 'service_role can complete requests');
select ok((select prosecdef from pg_proc where oid = 'public.claim_sos_message_request(uuid,uuid,text)'::regprocedure), 'claim RPC is security definer');
select ok((select 'search_path=""' = any(proconfig) from pg_proc where oid = 'public.claim_sos_message_request(uuid,uuid,text)'::regprocedure), 'claim RPC pins an empty search path');
select ok((select prosecdef from pg_proc where oid = 'public.complete_sos_message_request(uuid,uuid,text)'::regprocedure), 'completion RPC is security definer');
select ok((select 'search_path=""' = any(proconfig) from pg_proc where oid = 'public.complete_sos_message_request(uuid,uuid,text)'::regprocedure), 'completion RPC pins an empty search path');

set local role service_role;
select set_config('request.jwt.claim.role', 'service_role', true);
select set_config('request.jwt.claims', '{"role":"service_role"}', true);

select is((select claimed from public.claim_sos_message_request('a2200000-0000-4000-8000-000000000001', 'a1100000-0000-4000-8000-000000000001', repeat('a', 64))), true, 'first request atomically claims its id');
select is((select owner_matches from public.claim_sos_message_request('a2200000-0000-4000-8000-000000000001', 'a1100000-0000-4000-8000-000000000001', repeat('a', 64))), true, 'same student owns the request id');
select is((select payload_matches from public.claim_sos_message_request('a2200000-0000-4000-8000-000000000001', 'a1100000-0000-4000-8000-000000000001', repeat('a', 64))), true, 'same id and message hash can be retried');
select is((select status from public.claim_sos_message_request('a2200000-0000-4000-8000-000000000001', 'a1100000-0000-4000-8000-000000000001', repeat('a', 64))), 'processing', 'unresolved request stays processing');
select is((select claimed from public.claim_sos_message_request('a2200000-0000-4000-8000-000000000001', 'a1100000-0000-4000-8000-000000000001', repeat('a', 64))), false, 'repeated claim cannot send twice');
select is((select owner_matches from public.claim_sos_message_request('a2200000-0000-4000-8000-000000000001', 'a1100000-0000-4000-8000-000000000001', repeat('a', 64))), true, 'repeated request remains bound to its student');
select is((select payload_matches from public.claim_sos_message_request('a2200000-0000-4000-8000-000000000001', 'a1100000-0000-4000-8000-000000000001', repeat('b', 64))), false, 'same student cannot reuse an id with different message');
select is((select request_hash from private.sos_message_requests where request_id = 'a2200000-0000-4000-8000-000000000001'), repeat('a', 64), 'a changed message does not modify the stored hash');
select is((select owner_matches from public.claim_sos_message_request('a2200000-0000-4000-8000-000000000001', 'a1100000-0000-4000-8000-000000000002', repeat('a', 64))), false, 'another student cannot reuse the request id');
select is(public.complete_sos_message_request('a2200000-0000-4000-8000-000000000001', 'a1100000-0000-4000-8000-000000000001', 'sent'), true, 'accepted delivery can be marked sent');
select is((select status from public.claim_sos_message_request('a2200000-0000-4000-8000-000000000001', 'a1100000-0000-4000-8000-000000000001', repeat('a', 64))), 'sent', 'replay observes the sent result');
select is(public.complete_sos_message_request('a2200000-0000-4000-8000-000000000001', 'a1100000-0000-4000-8000-000000000002', 'sent'), false, 'a different student cannot complete the request');
select is((select claimed from public.claim_sos_message_request('a2200000-0000-4000-8000-000000000002', 'a1100000-0000-4000-8000-000000000001', repeat('c', 64))), true, 'a different request id is independently claimable');
select is(public.complete_sos_message_request('a2200000-0000-4000-8000-000000000002', 'a1100000-0000-4000-8000-000000000001', 'rejected'), true, 'provider rejection can be recorded');
select is((select status from public.claim_sos_message_request('a2200000-0000-4000-8000-000000000002', 'a1100000-0000-4000-8000-000000000001', repeat('c', 64))), 'rejected', 'rejected delivery is not reported as sent');
select is(public.complete_sos_message_request('a2200000-0000-4000-8000-000000000002', 'a1100000-0000-4000-8000-000000000001', 'sent'), false, 'terminal rejection cannot be changed to sent');
select is((select claimed from public.claim_sos_message_request('a2200000-0000-4000-8000-000000000003', 'a1100000-0000-4000-8000-000000000001', repeat('d', 64))), true, 'ambiguous scenario starts with a fresh claim');
select is(public.complete_sos_message_request('a2200000-0000-4000-8000-000000000003', 'a1100000-0000-4000-8000-000000000001', 'ambiguous'), true, 'ambiguous delivery is recorded');
select is((select status from public.claim_sos_message_request('a2200000-0000-4000-8000-000000000003', 'a1100000-0000-4000-8000-000000000001', repeat('d', 64))), 'ambiguous', 'retry observes ambiguous state without reclaiming');
select is(public.complete_sos_message_request('a2200000-0000-4000-8000-000000000003', 'a1100000-0000-4000-8000-000000000001', 'sent'), false, 'ambiguous terminal state cannot be changed to sent by retry');
select throws_ok($$select public.complete_sos_message_request('a2200000-0000-4000-8000-000000000003', 'a1100000-0000-4000-8000-000000000001', 'processing')$$, '22023', null, 'clients cannot use completion to restore processing');

reset role;
select * from finish();
rollback;
