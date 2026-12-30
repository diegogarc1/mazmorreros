-- Cuadrilla: cuadrillas, código de invitación y mazmorra compartida (beta).
-- Se ejecuta una vez en Supabase: SQL Editor -> pegar todo -> Run.
-- La app no puede leer ni escribir las tablas directamente: solo usa las funciones del final.

create table public.crews (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  name text not null,
  utc_offset_minutes int not null,
  created_at timestamptz not null default now()
);

create table public.members (
  user_id uuid primary key references auth.users (id) on delete cascade,
  crew_id uuid not null references public.crews (id) on delete cascade,
  nickname text not null,
  sex int not null,
  race int not null,
  class int not null,
  level int not null,
  str int not null,
  agi int not null,
  intel int not null,
  active_days int not null,
  week_seen date not null,
  joined_at timestamptz not null default now()
);

create table public.runs (
  crew_id uuid not null references public.crews (id) on delete cascade,
  week date not null,
  hp_total int not null,
  damage int not null default 0,
  primary key (crew_id, week)
);

create table public.attacks (
  crew_id uuid not null references public.crews (id) on delete cascade,
  week date not null,
  user_id uuid not null references auth.users (id) on delete cascade,
  used int not null default 0,
  damage int not null default 0,
  primary key (crew_id, week, user_id)
);

alter table public.crews enable row level security;
alter table public.members enable row level security;
alter table public.runs enable row level security;
alter table public.attacks enable row level security;
revoke all on table public.crews, public.members, public.runs, public.attacks from anon, authenticated;

-- ---------- Funciones internas ----------

-- Lunes de la semana actual en la hora de la cuadrilla.
create function public.crew_week(p_offset int) returns date
language sql stable set search_path = '' as $$
  select date_trunc('week', (now() at time zone 'utc') + make_interval(mins => p_offset))::date
$$;

-- Guarda el personaje que manda la app, recortando los valores a sus límites.
create function public.save_player(p_user uuid, p jsonb, p_week date) returns void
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
    week_seen = p_week
  where user_id = p_user
$$;

create function public.crew_state(p_user uuid) returns jsonb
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
    (select sum(100 + 10 * level) from public.members where crew_id = v_crew.id));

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

create function public.clean_nickname(p text) returns text
language plpgsql set search_path = '' as $$
begin
  p := btrim(coalesce(p, ''));
  if char_length(p) < 2 or char_length(p) > 16 then
    raise exception 'El nombre debe tener de 2 a 16 letras.';
  end if;
  return p;
end
$$;

-- ---------- Funciones que usa la app ----------

create function public.create_crew(p_name text, p_nickname text, p_player jsonb, p_utc_offset int)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_user uuid := auth.uid();
  v_id uuid;
  v_code text;
  v_alphabet constant text := 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  v_offset int := least(greatest(p_utc_offset, -840), 840);
begin
  if v_user is null then raise exception 'Sin sesión.'; end if;
  if exists (select 1 from public.members where user_id = v_user) then
    raise exception 'Ya estás en una cuadrilla.';
  end if;
  loop
    select string_agg(substr(v_alphabet, 1 + floor(random() * length(v_alphabet))::int, 1), '')
      into v_code from generate_series(1, 6);
    exit when not exists (select 1 from public.crews where code = v_code);
  end loop;
  insert into public.crews (code, name, utc_offset_minutes)
    values (v_code, public.clean_nickname(p_name), v_offset) returning id into v_id;
  insert into public.members values
    (v_user, v_id, public.clean_nickname(p_nickname), 0, 0, 0, 1, 0, 0, 0, 0, public.crew_week(v_offset));
  perform public.save_player(v_user, p_player, public.crew_week(v_offset));
  return public.crew_state(v_user);
end
$$;

create function public.join_crew(p_code text, p_nickname text, p_player jsonb)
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
      (select 100 + 10 * level from public.members where user_id = v_user)
    where crew_id = v_crew.id and week = v_week and damage < hp_total;
  return public.crew_state(v_user);
end
$$;

create function public.sync_crew(p_player jsonb)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_user uuid := auth.uid();
  v_offset int;
begin
  if v_user is null then raise exception 'Sin sesión.'; end if;
  select c.utc_offset_minutes into v_offset from public.crews c
    join public.members m on m.crew_id = c.id where m.user_id = v_user;
  if found then
    perform public.save_player(v_user, p_player, public.crew_week(v_offset));
  end if;
  return public.crew_state(v_user);
end
$$;

create function public.crew_attack(p_player jsonb)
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
  -- Bloquea la mazmorra mientras se resuelve el ataque.
  select * into v_run from public.runs where crew_id = v_me.crew_id and week = v_week for update;
  if v_run.damage >= v_run.hp_total then raise exception 'La mazmorra ya está superada.'; end if;

  select coalesce(max(used), 0) into v_used from public.attacks
    where crew_id = v_me.crew_id and week = v_week and user_id = v_user;
  -- Nunca más ataques que días activos, ni que días transcurridos de la semana.
  if v_used >= least(v_me.active_days, v_day, 5) then
    raise exception 'No te quedan ataques.';
  end if;

  v_damage := 10
    + case v_me.class when 0 then v_me.str when 1 then v_me.agi else v_me.intel end
    + v_me.str + v_me.agi + v_me.intel + 2 * v_me.level;

  insert into public.attacks values (v_me.crew_id, v_week, v_user, 1, v_damage)
    on conflict (crew_id, week, user_id)
    do update set used = public.attacks.used + 1, damage = public.attacks.damage + v_damage;
  update public.runs set damage = damage + v_damage where crew_id = v_me.crew_id and week = v_week;
  return public.crew_state(v_user);
end
$$;

create function public.leave_crew()
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_user uuid := auth.uid();
  v_crew uuid;
begin
  if v_user is null then raise exception 'Sin sesión.'; end if;
  delete from public.members where user_id = v_user returning crew_id into v_crew;
  delete from public.crews c where c.id = v_crew
    and not exists (select 1 from public.members where crew_id = v_crew);
  return jsonb_build_object('in_crew', false);
end
$$;

-- ---------- Permisos ----------
revoke execute on function
  public.crew_week(int), public.save_player(uuid, jsonb, date), public.crew_state(uuid),
  public.clean_nickname(text), public.create_crew(text, text, jsonb, int),
  public.join_crew(text, text, jsonb), public.sync_crew(jsonb), public.crew_attack(jsonb),
  public.leave_crew()
  from public, anon, authenticated;

grant execute on function
  public.create_crew(text, text, jsonb, int), public.join_crew(text, text, jsonb),
  public.sync_crew(jsonb), public.crew_attack(jsonb), public.leave_crew()
  to authenticated;
