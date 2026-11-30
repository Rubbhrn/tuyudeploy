-- One PostgreSQL statement returns the complete bounded report input under
-- the statement snapshot. It deliberately does not use Edge's clock or
-- created_at as a visibility boundary.
create or replace function private.capture_monthly_report_snapshot(
  p_teacher_id uuid,
  p_auth_user_id uuid,
  p_report_year integer,
  p_report_month integer
)
returns jsonb
language sql
stable
security invoker
set search_path = ''
as $$
with
request_context as materialized (
  select coalesce(auth.role() = 'service_role', false) as is_server
),
input_period as materialized (
  select
    p_teacher_id as teacher_id,
    p_auth_user_id as auth_user_id,
    p_report_year as report_year,
    p_report_month as report_month,
    -- The next month boundary must be representable by PostgreSQL timestamps.
    p_report_year between 2000 and 9998
      and p_report_month between 1 and 12 as is_valid
),
period_bounds as materialized (
  select
    (make_date(i.report_year, i.report_month, 1)::timestamp
      - interval '1 month') at time zone 'Europe/Madrid' as previous_from,
    make_date(i.report_year, i.report_month, 1)::timestamp
      at time zone 'Europe/Madrid' as current_from,
    (make_date(i.report_year, i.report_month, 1)::timestamp
      + interval '1 month') at time zone 'Europe/Madrid' as current_to
  from input_period as i
  where i.is_valid
),
active_teacher as materialized (
  select t.id, t.name
  from public.teachers as t
  join input_period as i on i.teacher_id = t.id
  cross join request_context as r
  where r.is_server
    and i.is_valid
    and t.status = 'active'
    and t.auth_user_id = i.auth_user_id
    and i.auth_user_id is not null
    and t.verified_at is not null
),
linked_students as materialized (
  select s.id, s.name, s.school_stage
  from public.students as s
  join active_teacher as t on t.id = s.teacher_id
  order by s.id
  limit 201
),
student_stats as materialized (
  select count(*)::integer as student_count
  from linked_students
),
student_payload as materialized (
  select
    coalesce(
      jsonb_agg(
        case when char_length(s.name) <= 120 then
          jsonb_build_object(
            'id', s.id,
            'name', s.name,
            'school_stage', s.school_stage
          )
        else '{}'::jsonb end order by s.id
      ),
      '[]'::jsonb
    ) as students,
    coalesce(bool_or(char_length(s.name) > 120), false) as has_invalid_text
  from linked_students as s
),
event_counts as materialized (
  select
    (select count(*)
     from public.emotion_events as e
     join linked_students as s on s.id = e.student_id
     cross join period_bounds as p
     where e.recorded_at >= p.current_from and e.recorded_at < p.current_to
    ) as current_emotions,
    (select count(*)
     from public.emotion_events as e
     join linked_students as s on s.id = e.student_id
     cross join period_bounds as p
     where e.recorded_at >= p.previous_from and e.recorded_at < p.current_from
    ) as previous_emotions,
    (select count(*)
     from public.game_events as g
     join linked_students as s on s.id = g.student_id
     cross join period_bounds as p
     where g.completed_at >= p.current_from and g.completed_at < p.current_to
    ) as current_games,
    (select count(*)
     from public.game_events as g
     join linked_students as s on s.id = g.student_id
     cross join period_bounds as p
     where g.completed_at >= p.previous_from and g.completed_at < p.current_from
    ) as previous_games
),
event_rows as materialized (
  (select 'current'::text as report_period, 'emotion'::text as event_kind,
      e.recorded_at as event_at, e.id,
      (char_length(e.emotion_name) > 120
        or (e.explanation is not null and char_length(e.explanation) > 1000))
        as invalid_text,
      case when char_length(e.emotion_name) <= 120
          and (e.explanation is null or char_length(e.explanation) <= 1000) then
        jsonb_build_object(
          'id', e.id,
          'student_id', e.student_id,
          'emotion_name', e.emotion_name,
          'recorded_at', e.recorded_at,
          'explanation', e.explanation
        )
      else '{}'::jsonb end as payload
   from public.emotion_events as e
   join linked_students as s on s.id = e.student_id
   cross join period_bounds as p
   where e.recorded_at >= p.current_from and e.recorded_at < p.current_to
   order by e.recorded_at, e.id
   limit 1000)
  union all
  (select 'previous', 'emotion', e.recorded_at, e.id,
      (char_length(e.emotion_name) > 120
        or (e.explanation is not null and char_length(e.explanation) > 1000)),
      case when char_length(e.emotion_name) <= 120
          and (e.explanation is null or char_length(e.explanation) <= 1000) then
        jsonb_build_object(
          'id', e.id,
          'student_id', e.student_id,
          'emotion_name', e.emotion_name,
          'recorded_at', e.recorded_at,
          'explanation', e.explanation
        )
      else '{}'::jsonb end
   from public.emotion_events as e
   join linked_students as s on s.id = e.student_id
   cross join period_bounds as p
   where e.recorded_at >= p.previous_from and e.recorded_at < p.current_from
   order by e.recorded_at, e.id
   limit 1000)
  union all
  (select 'current', 'game', g.completed_at, g.id,
      char_length(g.game_name) > 120,
      case when char_length(g.game_name) <= 120 then
        jsonb_build_object(
          'id', g.id,
          'student_id', g.student_id,
          'game_name', g.game_name,
          'completed_at', g.completed_at,
          'score', g.score,
          'result_data', g.result_data
        )
      else '{}'::jsonb end
   from public.game_events as g
   join linked_students as s on s.id = g.student_id
   cross join period_bounds as p
   where g.completed_at >= p.current_from and g.completed_at < p.current_to
   order by g.completed_at, g.id
   limit 1000)
  union all
  (select 'previous', 'game', g.completed_at, g.id,
      char_length(g.game_name) > 120,
      case when char_length(g.game_name) <= 120 then
        jsonb_build_object(
          'id', g.id,
          'student_id', g.student_id,
          'game_name', g.game_name,
          'completed_at', g.completed_at,
          'score', g.score,
          'result_data', g.result_data
        )
      else '{}'::jsonb end
   from public.game_events as g
   join linked_students as s on s.id = g.student_id
   cross join period_bounds as p
   where g.completed_at >= p.previous_from and g.completed_at < p.current_from
   order by g.completed_at, g.id
   limit 1000)
),
event_sizes as materialized (
  select
    coalesce(sum(octet_length(payload::text))
      filter (where report_period = 'current' and event_kind = 'emotion'), 0)
      as current_emotion_bytes,
    coalesce(sum(octet_length(payload::text))
      filter (where report_period = 'previous' and event_kind = 'emotion'), 0)
      as previous_emotion_bytes,
    coalesce(sum(octet_length(payload::text))
      filter (where report_period = 'current' and event_kind = 'game'), 0)
      as current_game_bytes,
    coalesce(sum(octet_length(payload::text))
      filter (where report_period = 'previous' and event_kind = 'game'), 0)
      as previous_game_bytes
  from event_rows
),
event_arrays as materialized (
  select
    coalesce(jsonb_agg(payload order by event_at, id)
      filter (where report_period = 'current' and event_kind = 'emotion'),
      '[]'::jsonb) as current_emotions,
    coalesce(jsonb_agg(payload order by event_at, id)
      filter (where report_period = 'previous' and event_kind = 'emotion'),
      '[]'::jsonb) as previous_emotions,
    coalesce(jsonb_agg(payload order by event_at, id)
      filter (where report_period = 'current' and event_kind = 'game'),
      '[]'::jsonb) as current_games,
    coalesce(jsonb_agg(payload order by event_at, id)
      filter (where report_period = 'previous' and event_kind = 'game'),
      '[]'::jsonb) as previous_games,
    coalesce(bool_or(invalid_text), false) as has_invalid_text
  from event_rows as e
  cross join event_sizes as z
  where z.current_emotion_bytes <= 262144
    and z.previous_emotion_bytes <= 262144
    and z.current_game_bytes <= 262144
    and z.previous_game_bytes <= 262144
),
report_payload as materialized (
  select jsonb_build_object(
    'teacher', jsonb_build_object('id', t.id, 'name', t.name),
    'students', sp.students,
    'current_emotions', ea.current_emotions,
    'current_games', ea.current_games,
    'previous_emotions', ea.previous_emotions,
    'previous_games', ea.previous_games
  ) as payload,
  (sp.has_invalid_text or ea.has_invalid_text) as has_invalid_text
  from student_payload as sp
  cross join event_arrays as ea
  cross join active_teacher as t
),
payload_sizes as materialized (
  select
    octet_length(convert_to((p.payload -> 'current_emotions')::text, 'UTF8'))
      as current_emotion_bytes,
    octet_length(convert_to((p.payload -> 'previous_emotions')::text, 'UTF8'))
      as previous_emotion_bytes,
    octet_length(convert_to((p.payload -> 'current_games')::text, 'UTF8'))
      as current_game_bytes,
    octet_length(convert_to((p.payload -> 'previous_games')::text, 'UTF8'))
      as previous_game_bytes,
    octet_length(convert_to(p.payload::text, 'UTF8')) as combined_bytes,
    p.has_invalid_text
  from report_payload as p
)
select case
  when not (select is_server from request_context)
    then jsonb_build_object('error', 'forbidden')
  when not coalesce((select is_valid from input_period), false)
    then jsonb_build_object('error', 'invalid_period')
  when not exists (select 1 from active_teacher)
    then jsonb_build_object('error', 'teacher_unavailable')
  when (select student_count from student_stats) > 200
    then jsonb_build_object('error', 'report_too_large')
  when (select has_invalid_text from payload_sizes)
    then jsonb_build_object('error', 'report_too_large')
  when (select current_emotions from event_counts) > 1000
    or (select previous_emotions from event_counts) > 1000
    or (select current_games from event_counts) > 1000
    or (select previous_games from event_counts) > 1000
    then jsonb_build_object('error', 'report_too_large')
  when (select current_emotion_bytes from event_sizes) > 262144
    or (select previous_emotion_bytes from event_sizes) > 262144
    or (select current_game_bytes from event_sizes) > 262144
    or (select previous_game_bytes from event_sizes) > 262144
    or (select combined_bytes from payload_sizes) > 524288
    then jsonb_build_object('error', 'report_too_large')
  else (select payload from report_payload)
end;
$$;

revoke all on function private.capture_monthly_report_snapshot(uuid, uuid, integer, integer)
  from public, anon, authenticated;
grant execute on function private.capture_monthly_report_snapshot(uuid, uuid, integer, integer)
  to service_role;

-- PostgREST exposes public RPCs. This invoker wrapper is executable only by
-- service_role and delegates to the private implementation above.
create or replace function public.capture_monthly_report_snapshot(
  p_teacher_id uuid,
  p_auth_user_id uuid,
  p_report_year integer,
  p_report_month integer
)
returns jsonb
language sql
stable
security invoker
set search_path = ''
as $$
  select private.capture_monthly_report_snapshot(
    p_teacher_id,
    p_auth_user_id,
    p_report_year,
    p_report_month
  );
$$;

revoke all on function public.capture_monthly_report_snapshot(uuid, uuid, integer, integer)
  from public, anon, authenticated;
grant execute on function public.capture_monthly_report_snapshot(uuid, uuid, integer, integer)
  to service_role;
