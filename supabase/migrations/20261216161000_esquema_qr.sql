-- Aplicación pase. Las tablas de trabajo no están expuestas por la API REST.
begin;
create schema pase;
revoke all on schema pase from public, anon, authenticated;
grant usage on schema pase to anon;
create function pase.space_id() returns text
language sql stable security invoker set search_path = '' as $$
  select case when k ~ '^[0-9a-f]{64}$' then
    encode(sha256(convert_to(k, 'UTF8')), 'hex') end
  from (select nullif(current_setting('request.headers',true),'')::jsonb ->> 'x-workspace' as k) as req;
$$;
revoke all on function pase.space_id() from public, authenticated;
grant execute on function pase.space_id() to anon;
create table pase.spaces (
  space text primary key,
  revision integer not null default 0,
  updated_at timestamptz not null default now()
);
create table pase.events (
  space text not null references pase.spaces(space) on delete cascade,
  position integer not null,
  "id" text not null check(length(id) between 1 and 128),
  "name" text not null check(length(trim(name)) between 1 and 128),
  "date" date not null,
  "capacity" integer not null check(capacity between 1 and 1000000),
  primary key(space,id)
);
create table pase.tickets (
  space text not null references pase.spaces(space) on delete cascade,
  position integer not null,
  "id" text not null check(length(id) between 1 and 128),
  "eventId" text not null,
  "name" text not null check(length(trim(name)) between 1 and 128),
  "code" text not null check(length(code)>0),
  "checkedIn" boolean not null,
  primary key(space,id),
  foreign key(space,"eventId") references pase.events(space,id) on delete cascade,
  unique(space,code)
);
create index tickets_ref_idx on pase.tickets(space,"eventId");
alter table pase.spaces enable row level security;
revoke all on pase.spaces from public, authenticated, anon;
grant select,insert,update,delete on pase.spaces to anon;
create policy isolated on pase.spaces for all to anon
  using (space=(select pase.space_id())) with check (space=(select pase.space_id()));
alter table pase.events enable row level security;
revoke all on pase.events from public, authenticated, anon;
grant select,insert,update,delete on pase.events to anon;
create policy isolated on pase.events for all to anon
  using (space=(select pase.space_id())) with check (space=(select pase.space_id()));
alter table pase.tickets enable row level security;
revoke all on pase.tickets from public, authenticated, anon;
grant select,insert,update,delete on pase.tickets to anon;
create policy isolated on pase.tickets for all to anon
  using (space=(select pase.space_id())) with check (space=(select pase.space_id()));

-- Cada llamada es una transacción. El número de revisión evita sobrescribir otra sesión.
create function public.is505_pase(expected integer default null, payload jsonb default null)
returns jsonb language plpgsql security invoker set search_path = '' as $body$
declare
  wid text := pase.space_id();
  ver integer;
  result jsonb;
begin
  if wid is null then raise exception 'Falta la sesión' using errcode='42501'; end if;
  if payload is not null then
    if octet_length(payload::text)>360000 or jsonb_typeof(payload->'events') is distinct from 'array'
      or jsonb_typeof(payload->'tickets') is distinct from 'array' then
      raise exception 'Datos incorrectos' using errcode='22023';
    end if;
    if jsonb_array_length(payload->'events')>1000 or jsonb_array_length(payload->'tickets')>1000 then
      raise exception 'Demasiados registros' using errcode='22023';
    end if;
    insert into pase.spaces(space) values(wid) on conflict do nothing;
    select revision into ver from pase.spaces where space=wid for update;
    if ver is distinct from expected then return jsonb_build_object('conflict',true); end if;
    delete from pase.tickets where space=wid;
    delete from pase.events where space=wid;
    insert into pase.events
    select wid,i::int,(r->>'id')::text,(r->>'name')::text,(r->>'date')::date,(r->>'capacity')::integer
    from jsonb_array_elements(payload->'events') with ordinality as records(r,i);
    insert into pase.tickets
    select wid,i::int,(r->>'id')::text,(r->>'eventId')::text,(r->>'name')::text,(r->>'code')::text,(r->>'checkedIn')::boolean
    from jsonb_array_elements(payload->'tickets') with ordinality as records(r,i);

    if exists(select 1 from pase.events e where e.space=wid and
       e.capacity < (select count(*) from pase.tickets t where t.space=wid and t."eventId"=e.id))
       then raise exception 'Aforo superado' using errcode='23514'; end if;

    update pase.spaces set revision=revision+1,updated_at=now() where space=wid;
  end if;
  select jsonb_build_object('revision',revision,'data',case when revision=0 then null else
    jsonb_build_object('events', (select coalesce(jsonb_agg((to_jsonb(q)-'space'-'position') order by q.position),'[]'::jsonb) from pase.events q where space=wid),'tickets', (select coalesce(jsonb_agg((to_jsonb(q)-'space'-'position') order by q.position),'[]'::jsonb) from pase.tickets q where space=wid)) end)
    into result from pase.spaces where space=wid;
  return coalesce(result,jsonb_build_object('revision',0,'data',null));
end
$body$;
revoke all on function public.is505_pase(integer,jsonb) from public, anon, authenticated;
grant execute on function public.is505_pase(integer,jsonb) to anon;
notify pgrst, 'reload schema';
commit;
