-- Prueba transaccional con dos sesiones ficticias.
begin;
set local role anon;
set local request.headers = '{"x-workspace":"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"}';
do $$
declare
  fixture jsonb := '{
  "events": [
    {
      "id": "e1",
      "name": "Taller",
      "date": "2026-12-16",
      "capacity": 1
    }
  ],
  "tickets": [
    {
      "id": "t1",
      "eventId": "e1",
      "name": "Invitado",
      "code": "EJEMPLO-01",
      "checkedIn": false
    }
  ]
}';
  saved jsonb;
begin
  saved := public.is505_pase(0,fixture);
  if saved->'data' is distinct from fixture or public.is505_pase(null,null) is distinct from saved then
    raise exception 'Lectura o escritura incorrecta';
  end if;
  if public.is505_pase(0,fixture)->>'conflict' is distinct from 'true' then
    raise exception 'Se esperaba un conflicto';
  end if;
  perform set_config('request.headers','{"x-workspace":"bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"}',true);
  if public.is505_pase(null,null)->>'revision' is distinct from '0' then
    raise exception 'Un espacio pudo leer datos ajenos';
  end if;
end;
$$;
rollback;
