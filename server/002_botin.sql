-- Paso 4: el equipo suma daño también en la cuadrilla.
-- Se ejecuta una vez, después de cuadrilla.sql. No borra ni cambia datos existentes.

alter table public.members add column gear int not null default 0;

create or replace function public.save_player(p_user uuid, p jsonb, p_week date) returns void
language sql set search_path = '' as $$
  update public.members set
    sex = least(greatest((p->>'sex')::int, 0), 1),
    race = least(greatest((p->>'race')::int, 0), 3),
    class = least(greatest((p->>'class')::int, 0), 2),
    level = least(greatest((p->>'level')::int, 1), 50),
    str = least(greatest((p->>'str')::int, 0), 5),
    agi = least(greatest((p->>'agi')::int, 0), 5),
    intel = least(greatest((p->>'int')::int, 0), 5),
    active_days = least(greatest((p->>'active_days')::int, 0), 5),
    -- Tres huecos de hasta +3 cada uno. Las apps anteriores no lo envían.
    gear = least(greatest(coalesce((p->>'gear')::int, 0), 0), 9),
    week_seen = p_week
  where user_id = p_user
$$;

create or replace function public.crew_attack(p_player jsonb)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_user uuid := auth.uid();
  v_me public.members;
  v_offset int;
  v_week date;
  v_day int;
  v_run public.runs;
  v_used int;
  v_damage int;
begin
  if v_user is null then raise exception 'Sin sesión.'; end if;
  select c.utc_offset_minutes into v_offset from public.crews c
    join public.members m on m.crew_id = c.id where m.user_id = v_user;
  if not found then raise exception 'No estás en una cuadrilla.'; end if;
  v_week := public.crew_week(v_offset);
  v_day := extract(isodow from (now() at time zone 'utc') + make_interval(mins => v_offset))::int;
  perform public.save_player(v_user, p_player, v_week);
  select * into v_me from public.members where user_id = v_user;

  insert into public.runs (crew_id, week, hp_total)
    select v_me.crew_id, v_week, sum(100 + 10 * level) from public.members where crew_id = v_me.crew_id
    on conflict (crew_id, week) do nothing;
  select * into v_run from public.runs where crew_id = v_me.crew_id and week = v_week for update;
  if v_run.damage >= v_run.hp_total then raise exception 'La mazmorra ya está superada.'; end if;

  select coalesce(max(used), 0) into v_used from public.attacks
    where crew_id = v_me.crew_id and week = v_week and user_id = v_user;
  if v_used >= least(v_me.active_days, v_day, 5) then
    raise exception 'No te quedan ataques.';
  end if;

  v_damage := 10
    + case v_me.class when 0 then v_me.str when 1 then v_me.agi else v_me.intel end
    + v_me.str + v_me.agi + v_me.intel + 2 * v_me.level + v_me.gear;

  insert into public.attacks values (v_me.crew_id, v_week, v_user, 1, v_damage)
    on conflict (crew_id, week, user_id)
    do update set used = public.attacks.used + 1, damage = public.attacks.damage + v_damage;
  update public.runs set damage = damage + v_damage where crew_id = v_me.crew_id and week = v_week;
  return public.crew_state(v_user);
end
$$;
