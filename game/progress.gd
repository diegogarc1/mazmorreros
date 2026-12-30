class_name Progress
## Lo que se guarda en el teléfono: personaje, experiencia y la mazmorra de la semana.

var path := "user://save.json"
var data := {}
var goal := 3000
var daily := {}  # fecha -> pasos (últimos 7 días)
var today := ""


func load_save() -> void:
	if FileAccess.file_exists(path):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
		if parsed is Dictionary:
			data = parsed
			goal = int(data.get("goal", 3000))


func save() -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))


func has_character() -> bool:
	return data.has("character")


## look: solo los rasgos que ha elegido el jugador; Look completa los demás.
func set_character(sex: int, race: int, class_index: int, name := "", look := {}) -> void:
	data.character = {"sex": sex, "race": race, "class": class_index, "name": name, "look": look}
	save()


## steps: fecha -> pasos, incluyendo hoy.
func update_steps(steps: Dictionary, date: String) -> void:
	today = date
	daily = steps
	var previous := []
	for d in daily:
		if d != today:
			previous.append(int(daily[d]))
	if not data.has("created"):
		data.created = today
		data.goal_date = today
		goal = Rules.goal_from_days(previous)
	elif Rules.days_between(data.goal_date, today) >= 14:
		data.goal_date = today
		goal = Rules.goal_from_days(previous)
	data.goal = goal

	var xp_days: Dictionary = data.get("xp_days", {})
	for d in daily:
		if d >= data.created:
			# El máximo evita que un cambio de meta quite experiencia ya ganada.
			xp_days[d] = maxi(int(xp_days.get(d, 0)), Rules.day_xp(int(daily[d]), goal, went_to_gym(d)))
	data.xp_days = xp_days

	# Los días activos se apuntan para siempre: de aquí sale la racha.
	var active_log: Dictionary = data.get("active_log", {})
	for d in daily:
		if Rules.is_active(int(daily[d]), goal, went_to_gym(d)):
			active_log[d] = true
	data.active_log = active_log
	var week := Rules.monday_of(today)
	if data.get("week", "") != week:
		data.week = week
		data.used_attacks = 0
		data.damage = 0
	save()


func went_to_gym(date: String) -> bool:
	return data.get("gym_days", {}).has(date)


func level_info() -> Array:
	var total := int(data.get("bonus_xp", 0))  # Misiones y expediciones.
	for xp in data.get("xp_days", {}).values():
		total += int(xp)
	return Rules.level_from_xp(total)


func stats() -> Dictionary:
	var days := []
	for d in daily:
		days.append({"steps": int(daily[d]), "gym": went_to_gym(d)})
	return Rules.stats(days, goal)


func today_steps() -> int:
	return int(daily.get(today, 0))


func attacks_left() -> int:
	return maxi(0, active_days() - int(data.get("used_attacks", 0)))


## Días activos de esta semana (máximo 5): dan los ataques.
func active_days() -> int:
	var active := 0
	for d in daily:
		if d >= data.get("week", "") and Rules.is_active(int(daily[d]), goal, went_to_gym(d)):
			active += 1
	return mini(active, Rules.MAX_PER_WEEK)
