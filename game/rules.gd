class_name Rules
## Las reglas de docs/reglas.md convertidas en cálculos. Sin pantalla ni archivos.

const SEXES := ["Masculino", "Femenino"]
const RACES := ["Humano", "Orco", "Elfo", "No muerto"]
const CLASSES := ["Paladín", "Pícaro", "Mago"]
const ENEMY_SHARES := [0.2, 0.3, 0.5]
const MAX_PER_WEEK := 5


static func clamp_goal(average: float) -> int:
	return clampi(roundi(average), 3000, 10000)


static func goal_from_days(steps_per_day: Array) -> int:
	var with_data := steps_per_day.filter(func(s): return s > 0)
	if with_data.is_empty():
		return 3000
	var total := 0.0
	for s in with_data:
		total += s
	return clamp_goal(total / with_data.size())


static func day_xp(steps: int, goal: int, gym: bool) -> int:
	return roundi(100.0 * minf(float(steps) / goal, 1.5)) + (100 if gym else 0)


## Devuelve [nivel, xp dentro del nivel, xp que pide el nivel].
static func level_from_xp(xp: int) -> Array:
	var level := 1
	var cost := 500
	while xp >= cost:
		xp -= cost
		level += 1
		cost += 100
	return [level, xp, cost]


static func is_active(steps: int, goal: int, gym: bool) -> bool:
	return gym or steps >= goal * 0.7


## days: lista de {steps, gym} de los últimos 7 días.
static func stats(days: Array, goal: int) -> Dictionary:
	var result := {"str": 0, "agi": 0, "int": 0}
	for d in days:
		if d.steps >= goal:
			result.agi += 1
		if d.gym:
			result.str += 1
		if is_active(d.steps, goal, d.gym):
			result.int += 1
	for key in result:
		result[key] = mini(result[key], MAX_PER_WEEK)
	return result


static func damage(class_index: int, s: Dictionary, level: int) -> int:
	var main_stat: int = [s.str, s.agi, s.int][class_index]
	return 10 + main_stat + (s.str + s.agi + s.int) + 2 * level


## Vida que aporta cada jugador: 110 en nivel 1 y 18 más por nivel, para compensar las habilidades.
static func player_hp(level: float) -> float:
	return 92.0 + 18.0 * level


## Vida de [monstruo 1, monstruo 2, jefe].
static func enemy_hp(players: int, average_level: float) -> Array:
	return split_hp(roundi(players * player_hp(average_level)))


static func split_hp(total: int) -> Array:
	var first := roundi(total * ENEMY_SHARES[0])
	var second := roundi(total * ENEMY_SHARES[1])
	return [first, second, total - first - second]


## Con el daño acumulado, devuelve [enemigo actual (3 = todos vencidos), vida que le queda].
static func dungeon_state(total_damage: int, hp: Array) -> Array:
	for i in hp.size():
		if total_damage < hp[i]:
			return [i, hp[i] - total_damage]
		total_damage -= hp[i]
	return [hp.size(), 0]


static func monday_of(date: String) -> String:
	var unix := Time.get_unix_time_from_datetime_string(date)
	var weekday: int = Time.get_datetime_dict_from_unix_time(unix).weekday  # 0 = domingo
	return Time.get_date_string_from_unix_time(unix - ((weekday + 6) % 7) * 86400)


static func add_days(date: String, days: int) -> String:
	return Time.get_date_string_from_unix_time(int(Time.get_unix_time_from_datetime_string(date)) + days * 86400)


static func days_between(from: String, to: String) -> int:
	return int((Time.get_unix_time_from_datetime_string(to) - Time.get_unix_time_from_datetime_string(from)) / 86400)
