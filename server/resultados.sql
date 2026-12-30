-- Resumen de la prueba. Solo lee; no cambia nada.
select
  r.week                                   as semana,
  c.name                                   as cuadrilla,
  m.nickname                               as jugador,
  m.level                                  as nivel_actual,
  m.gear                                   as equipo_actual,
  coalesce(a.used, 0)                      as ataques,
  coalesce(a.damage, 0)                    as dano,
  r.damage                                 as dano_cuadrilla,
  r.hp_total                               as vida_enemigos,
  round(100.0 * r.damage / r.hp_total)     as porcentaje
from public.runs r
join public.crews c on c.id = r.crew_id
join public.members m on m.crew_id = r.crew_id
left join public.attacks a
  on a.crew_id = r.crew_id and a.week = r.week and a.user_id = m.user_id
order by r.week, c.name, dano desc;
