create table private.sos_message_requests (
  request_id uuid primary key,
  auth_user_id uuid not null references auth.users (id) on delete cascade,
  request_hash text not null check (request_hash ~ '^[0-9a-f]{64}$'),
  status text not null check (
    status in ('processing', 'sent', 'rejected', 'ambiguous')
  ),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

revoke all on table private.sos_message_requests
  from public, anon, authenticated;
grant select, insert, update on table private.sos_message_requests
  to service_role;

create or replace function public.claim_sos_message_request(
  p_request_id uuid,
  p_auth_user_id uuid,
  p_request_hash text
)
returns table (
  claimed boolean,
  owner_matches boolean,
  payload_matches boolean,
  status text
)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_inserted boolean := false;
  v_owner_id uuid;
  v_request_hash text;
  v_status text;
begin
  if (select auth.role()) is distinct from 'service_role' then
    raise insufficient_privilege using message = 'not authorized';
  end if;
  if p_request_id is null or p_auth_user_id is null or
     p_request_hash is null or p_request_hash !~ '^[0-9a-f]{64}$' then
    raise invalid_parameter_value using message = 'invalid request';
  end if;

  insert into private.sos_message_requests (
    request_id, auth_user_id, request_hash, status
  ) values (p_request_id, p_auth_user_id, p_request_hash, 'processing')
  on conflict (request_id) do nothing
  returning true into v_inserted;

  if v_inserted then
    return query select true, true, true, 'processing'::text;
    return;
  end if;

  select r.auth_user_id, r.request_hash, r.status
    into v_owner_id, v_request_hash, v_status
    from private.sos_message_requests as r
   where r.request_id = p_request_id;

  if not found then
    raise serialization_failure using message = 'request claim disappeared';
  end if;
  return query
    select false, v_owner_id = p_auth_user_id,
      v_request_hash = p_request_hash, v_status;
end;
$$;
revoke all on function public.claim_sos_message_request(uuid, uuid, text)
  from public, anon, authenticated;
grant execute on function public.claim_sos_message_request(uuid, uuid, text)
  to service_role;

create or replace function public.complete_sos_message_request(
  p_request_id uuid,
  p_auth_user_id uuid,
  p_status text
)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
begin
  if (select auth.role()) is distinct from 'service_role' then
    raise insufficient_privilege using message = 'not authorized';
  end if;
  if p_request_id is null or p_auth_user_id is null or
     p_status not in ('sent', 'rejected', 'ambiguous') then
    raise invalid_parameter_value using message = 'invalid request';
  end if;

  update private.sos_message_requests
     set status = p_status, updated_at = now()
   where request_id = p_request_id
     and auth_user_id = p_auth_user_id
     and status = 'processing';
  return found;
end;
$$;
revoke all on function public.complete_sos_message_request(uuid, uuid, text)
  from public, anon, authenticated;
grant execute on function public.complete_sos_message_request(uuid, uuid, text)
  to service_role;
