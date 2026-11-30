begin;
create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;
select plan(7);

select is((select count(*) from public.game_question_bank), 274::bigint, 'all distinct catalog entries are seeded');
select is((select count(*) from public.game_question_bank where game_id in ('mirror', 'detective')), 60::bigint, 'emotion games have sixty questions');
select ok(not exists(select 1 from public.game_question_bank where game_id = 'roulette' and cardinality(incorrect_answers) <> 3), 'roulette has four answers');
select ok(not has_table_privilege('anon', 'public.game_question_bank', 'INSERT'), 'anon cannot add questions');
select ok(not has_table_privilege('authenticated', 'public.game_question_bank', 'UPDATE'), 'students cannot edit questions');
select ok(not has_table_privilege('authenticated', 'public.game_question_bank', 'DELETE'), 'students cannot remove questions');

update public.game_question_bank set enabled = false where id = (select min(id) from public.game_question_bank);
set local role anon;
select is((select count(*) from public.game_question_bank), 273::bigint, 'public read hides disabled questions');
reset role;
select * from finish();
rollback;
