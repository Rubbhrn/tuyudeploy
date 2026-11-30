-- Structured, report-safe game outcomes. Existing events remain valid with NULL.
alter table public.game_events
  add column result_data jsonb;

alter table public.game_events
  add constraint game_events_result_data_check
  check (
    result_data is null
    or case
      when jsonb_typeof(result_data) <> 'object' then false
      when result_data ->> 'kind' = 'correct_answers' then
        case
          when result_data ?& array['kind', 'correct', 'total']
            and (result_data - 'kind' - 'correct' - 'total') = '{}'::jsonb
            and jsonb_typeof(result_data -> 'correct') = 'number'
            and jsonb_typeof(result_data -> 'total') = 'number'
            and (result_data ->> 'correct') ~ '^(0|[1-9][0-9]*)$'
            and (result_data ->> 'total') ~ '^[1-9][0-9]*$'
            and (result_data ->> 'correct')::numeric <= 9007199254740991
            and (result_data ->> 'total')::numeric <= 9007199254740991
          then (result_data ->> 'correct')::numeric
            <= (result_data ->> 'total')::numeric
          else false
        end
      when result_data ->> 'kind' = 'outcome' then
        case
          when result_data ?& array['kind', 'value']
            and (result_data - 'kind' - 'value') = '{}'::jsonb
            and jsonb_typeof(result_data -> 'value') = 'string'
          then result_data ->> 'value' in ('win', 'loss', 'draw')
          else false
        end
      else false
    end
  );

comment on column public.game_events.result_data is
  'Optional, typed educational game outcome; excludes rewards and questionnaire answers.';

-- The client only inserts events. This does not grant UPDATE or DELETE.
grant insert (result_data) on public.game_events to authenticated;
