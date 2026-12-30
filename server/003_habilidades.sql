-- Entrega 2: puntos y habilidades de clase en la cuadrilla (mismas cuentas que game/skills.gd).
-- Se ejecuta una vez, después de 002_botin.sql. No borra datos.
-- La mazmorra que ya haya empezado esta semana conserva su vida; las siguientes usan la nueva.

alter table public.members add column power int not null default 0;
alter table public.members add column hunter int not null default 0;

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
    -- Un punto por nivel, 5 como máximo en cada atributo.
    power = least(greatest(coalesce((p->>'power')::int, 0), 0), 5,
      least(greatest((p->>'level')::int, 1), 50) - 1),
    hunter = least(greatest(coalesce((p->>'hunter')::int, 0), 0), 5,
      least(greatest((p->>'level')::int, 1), 50) - 1
      - least(greatest(coalesce((p->>'power')::int, 0), 0), 5,
          least(greatest((p->>'level')::int, 1), 50) - 1)),
    week_seen = p_week
  where user_id = p_user
$$;

create or replace function public.crew_state(p_user uuid) returns jsonb
language plpgsql set search_path = '' as $$
declare
  v_crew public.crews;
  v_week date;
  v_run public.runs;
  v_hp int;
begin
  select c.* into v_crew from public.crews c
    join public.members m on m.crew_id = c.id where m.user_id = p_user;
  if not found then
    return jsonb_build_object('in_crew', false);
  end if;
  v_week := public.crew_week(v_crew.utc_offset_minutes);
  select * into v_run from public.runs where crew_id = v_crew.id and week = v_week;
  v_hp := coalesce(v_run.hp_total,
    (select sum(92 + 18 * level) from public.members where crew_id = v_crew.id));

  return jsonb_build_object(
    'in_crew', true,
    'name', v_crew.name,
    'code', v_crew.code,
    'week', v_week,
    'hp_total', v_hp,
    'damage', coalesce(v_run.damage, 0),
    'used_attacks', coalesce((select used from public.attacks
      where crew_id = v_crew.id and week = v_week and user_id = p_user), 0),
    'members', (select jsonb_agg(jsonb_build_object(
        'nickname', m.nickname, 'race', m.race, 'class', m.class, 'level', m.level,
        'damage', coalesce(a.damage, 0), 'attacks', coalesce(a.used, 0),
        'me', m.user_id = p_user) order by m.joined_at)
      from public.members m
      left join public.attacks a
        on a.crew_id = m.crew_id and a.user_id = m.user_id and a.week = v_week
      where m.crew_id = v_crew.id)
  );
end
$$;

create or replace function public.join_crew(p_code text, p_nickname text, p_player jsonb)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_user uuid := auth.uid();
  v_crew public.crews;
  v_week date;
begin
  if v_user is null then raise exception 'Sin sesión.'; end if;
  if exists (select 1 from public.members where user_id = v_user) then
    raise exception 'Ya estás en una cuadrilla.';
  end if;
  -- "for update" evita que dos personas ocupen a la vez el último lugar.
  select * into v_crew from public.crews where code = upper(btrim(p_code)) for update;
  if not found then raise exception 'No existe una cuadrilla con ese código.'; end if;
  if (select count(*) from public.members where crew_id = v_crew.id) >= 5 then
    raise exception 'La cuadrilla ya está llena (5).';
  end if;
  v_week := public.crew_week(v_crew.utc_offset_minutes);
  insert into public.members values
    (v_user, v_crew.id, public.clean_nickname(p_nickname), 0, 0, 0, 1, 0, 0, 0, 0, v_week);
  perform public.save_player(v_user, p_player, v_week);
  -- Si la mazmorra de la semana ya empezó y sigue en pie, los enemigos ganan la vida del nuevo.
  update public.runs set hp_total = hp_total +
      (select 92 + 18 * level from public.members where user_id = v_user)
    where crew_id = v_crew.id and week = v_week and damage < hp_total;
  return public.crew_state(v_user);
end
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
  v_main int;
  v_boss boolean;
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
    select v_me.crew_id, v_week, sum(92 + 18 * level) from public.members where crew_id = v_me.crew_id
    on conflict (crew_id, week) do nothing;
  select * into v_run from public.runs where crew_id = v_me.crew_id and week = v_week for update;
  if v_run.damage >= v_run.hp_total then raise exception 'La mazmorra ya está superada.'; end if;

  select coalesce(max(used), 0) into v_used from public.attacks
    where crew_id = v_me.crew_id and week = v_week and user_id = v_user;
  if v_used >= least(v_me.active_days, v_day, 5) then
    raise exception 'No te quedan ataques.';
  end if;

  v_main := case v_me.class when 0 then v_me.str when 1 then v_me.agi else v_me.intel end;
  -- El jefe es la segunda mitad de la vida (20% + 30% son los monstruos).
  v_boss := v_run.damage >= round(v_run.hp_total * 0.2)::int + round(v_run.hp_total * 0.3)::int;
  v_damage := 10 + v_main + v_me.str + v_me.agi + v_me.intel + 2 * v_me.level + v_me.gear
    + v_me.power
    + case when v_boss then 2 * v_me.hunter else 0 end
    + case when v_me.level >= 3 then v_main else 0 end
    + case when v_me.level < 5 then 0
        when v_me.class = 0 and v_boss then 8
        when v_me.class = 1 and v_used = 0 then 15
        when v_me.class = 2 and v_used % 2 = 1 then 8
        else 0 end
    + case when v_me.level < 8 then 0
        when v_me.class = 0 then 6
        when v_me.class = 2 and v_boss then 10
        else 0 end;

  insert into public.attacks values (v_me.crew_id, v_week, v_user, 1, v_damage)
    on conflict (crew_id, week, user_id)
    do update set used = public.attacks.used + 1, damage = public.attacks.damage + v_damage;
  update public.runs set damage = damage + v_damage where crew_id = v_me.crew_id and week = v_week;
  return public.crew_state(v_user);
end
$$;
