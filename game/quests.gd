class_name Quests
## Misiones diarias y semanales, racha de días activos y monedas. Los premios se entregan solos.

const DAILY_REWARD := {"coins": 10, "xp": 10}
const WEEKLY_REWARD := {"coins": 30, "xp": 40}
const REST_LIMIT := 3  # La racha se rompe al tercer día seguido de descanso.
const STREAK_CHEST := 5  # Cada 5 días activos, un cofre de madera...
const STREAK_GOLD := 20  # ...y cada 20, uno dorado.


## Apunta algo que pasó hoy ("attack", "expedition") o la mejor marca del día ("best_loot").
static func note(data: Dictionary, date: String, what: String, amount := 1, best := false) -> void:
	var actions: Dictionary = data.get("actions", {})
	var day: Dictionary = actions.get(date, {})
	day[what] = maxi(int(day.get(what, 0)), amount) if best else int(day.get(what, 0)) + amount
	actions[date] = day
	for old in actions.keys():
		if Rules.days_between(old, date) > 14:
			actions.erase(old)
	data.actions = actions


static func done_today(data: Dictionary, date: String, what: String) -> int:
	return int(data.get("actions", {}).get(date, {}).get(what, 0))


## Las 3 misiones de un día. Cambian cada día, pero son las mismas para todos.
static func daily(data: Dictionary, date: String, steps: int, goal: int) -> Array:
	var turn := posmod(Rules.days_between("2026-01-01", date), 3)
	var share: float = [0.4, 0.5, 0.6][turn]
	var first := roundi(goal * share)
	var gym: bool = data.get("gym_days", {}).has(date)
	var third: Array = [
		["Haz una expedición", done_today(data, date, "expedition") > 0],
		["Vuelve de una expedición con 9 monedas o más", done_today(data, date, "best_loot") >= 9],
		["Ataca en la mazmorra, ve al gimnasio o haz una expedición",
			gym or done_today(data, date, "attack") > 0 or done_today(data, date, "expedition") > 0],
	][turn]
	return [
		{"id": "d0", "text": "Camina %d pasos" % first, "done": steps >= first, "now": steps, "goal": first},
		{"id": "d1", "text": "Cumple tu meta: %d pasos" % goal, "done": steps >= goal, "now": steps, "goal": goal},
		{"id": "d2", "text": third[0], "done": third[1]},
	]


static func weekly(data: Dictionary, monday: String) -> Array:
	var active := _days_in_week(data.get("active_log", {}), monday)
	var gym := _days_in_week(data.get("gym_days", {}), monday)
	return [
		{"id": "w0", "text": "4 días activos", "done": active >= 4, "now": active, "goal": 4},
		{"id": "w1", "text": "2 visitas al gimnasio", "done": gym >= 2, "now": gym, "goal": 2},
		{"id": "w2", "text": "Vence la mazmorra de la semana", "done": data.get("week_wins", {}).has(monday)},
	]


static func _days_in_week(days: Dictionary, monday: String) -> int:
	var total := 0
	for d in days:
		var gap := Rules.days_between(monday, d)
		total += 1 if gap >= 0 and gap < 7 else 0
	return total


## Días activos seguidos, contando que se puede descansar hasta 2 días sin perderla.
static func streak(log: Dictionary, today: String) -> Dictionary:
	var result := {"count": 0, "start": today}
	var rest := 0
	var date := today
	while rest < REST_LIMIT:
		if log.has(date):
			result.count += 1
			result.start = date
			rest = 0
		elif date != today:  # Hoy todavía estás a tiempo.
			rest += 1
		date = Rules.add_days(date, -1)
	return result


## Entrega lo que esté cumplido y sin cobrar. Devuelve lo que hay que contarle al jugador.
static func collect(data: Dictionary, steps_by_day: Dictionary, goal: int, today: String) -> Array:
	if not data.has("quests_since"):
		data.quests_since = today
	var since: String = data.quests_since
	var paid: Dictionary = data.get("quests_paid", {})
	var done := []
	var coins := 0
	var xp := 0
	for d in steps_by_day:
		if d < since:
			continue
		for quest in daily(data, d, int(steps_by_day[d]), goal):
			if quest.done and not paid.has("%s:%s" % [d, quest.id]):
				paid["%s:%s" % [d, quest.id]] = true
				done.append(quest.text)
				coins += DAILY_REWARD.coins
				xp += DAILY_REWARD.xp
	# También la semana pasada: el domingo puede leerse el lunes.
	var monday := Rules.monday_of(today)
	for week in [monday, Rules.add_days(monday, -7)]:
		if week < Rules.monday_of(since):
			continue
		for quest in weekly(data, week):
			if quest.done and not paid.has("%s:%s" % [week, quest.id]):
				paid["%s:%s" % [week, quest.id]] = true
				done.append(quest.text)
				coins += WEEKLY_REWARD.coins
				xp += WEEKLY_REWARD.xp
	for key in paid.keys():
		if Rules.days_between(key.left(10), today) > 21:
			paid.erase(key)
	data.quests_paid = paid
	data.coins = int(data.get("coins", 0)) + coins
	data.bonus_xp = int(data.get("bonus_xp", 0)) + xp

	var news := []
	if done.size() == 1:
		news.append("Misión cumplida: %s.\n+%d monedas, +%d XP" % [done[0], coins, xp])
	elif done.size() > 1:
		news.append("¡%d misiones cumplidas!\n+%d monedas, +%d XP" % [done.size(), coins, xp])
	news.append_array(_streak_chests(data, today))
	return news


static func _streak_chests(data: Dictionary, today: String) -> Array:
	var now := streak(data.get("active_log", {}), today)
	# "until" recuerda el último premio de esta racha; al empezar otra, vuelve a cero.
	var memory: Dictionary = data.get("streak_paid", {"start": "", "until": 0})
	if memory.start == "" or Rules.days_between(memory.start, now.start) > 0:
		memory = {"start": now.start, "until": 0}
	var news := []
	var next := int(memory.until) + STREAK_CHEST
	while now.count >= next:
		var type := "gold" if next % STREAK_GOLD == 0 else "wood"
		Chests.add(data, type)
		news.append("¡Racha de %d días! Ganas un %s." % [next, Chests.TYPES[type].name])
		memory.until = next
		next += STREAK_CHEST
	data.streak_paid = memory
	return news
