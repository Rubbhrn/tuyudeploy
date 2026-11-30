-- Bound text downloaded by the monthly-report Edge Function. These checks
-- mirror its Unicode code-point limits; no existing row is rewritten.
do $$
begin
  if exists (
    select 1 from public.students
    where char_length(name) > 120
  ) then
    raise exception 'students.name contains values over the report limit';
  end if;
  if exists (
    select 1 from public.emotion_events
    where char_length(emotion_name) > 120
       or (explanation is not null and char_length(explanation) > 1000)
  ) then
    raise exception 'emotion_events contains text over the report limit';
  end if;
  if exists (
    select 1 from public.game_events
    where char_length(game_name) > 120
  ) then
    raise exception 'game_events.game_name contains values over the report limit';
  end if;
end;
$$;

alter table public.students
  add constraint students_name_report_length_check
  check (char_length(name) <= 120);

alter table public.emotion_events
  add constraint emotion_events_emotion_name_report_length_check
  check (char_length(emotion_name) <= 120),
  add constraint emotion_events_explanation_report_length_check
  check (explanation is null or char_length(explanation) <= 1000);

alter table public.game_events
  add constraint game_events_game_name_report_length_check
  check (char_length(game_name) <= 120);
