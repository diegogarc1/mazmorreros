class_name QuestsPanel
extends Screen
## Tu día: pasos y semana, salir de expedición, el gimnasio, las misiones y la racha.
## No hay nada que cobrar: los premios se entregan solos.

signal expedition_wanted
signal gym_wanted

const DAYS := ["L", "M", "X", "J", "V", "S", "D"]

var _list: VBoxContainer


func _ready() -> void:
	build("Hoy", "misiones")
	_list = UI.column(14)
	body.add_child(_list)


## left: expediciones que quedan hoy; missing: pasos que faltan para la siguiente (0 si ya no hay más).
func open(progress: Progress, left := 0, missing := 0) -> void:
	UI.clear(_list)
	var data := progress.data
	_week(progress)

	var trip := Banner.new("lugar_%d" % (absi(Rules.days_between("2026-01-01", progress.today)) % 4), "Expedición", expedition_wanted.emit, 200)
	trip.note.text = "Tres salas y un botín: tú decides cuándo volver." if left > 0 \
		else ("Camina %d pasos más para salir." % missing if missing > 0 else "Por hoy ya está. Descansa: mañana hay más.")
	trip.badge.text = "%d %s" % [left, "salida" if left == 1 else "salidas"]
	trip.badge.visible = left > 0
	trip.set_available(left > 0)
	_list.add_child(trip)
	var gym := Banner.new("entreno", "Gimnasio", gym_wanted.emit, 170)
	var trained := progress.went_to_gym(progress.today)
	gym.note.text = "¡Hecho por hoy! +100 XP y Fuerza." if trained else ("Estás dentro: marca la salida al terminar." if data.has("checkin") else "Marca tu entrada al llegar: +100 XP y Fuerza.")
	gym.badge.text = "Hecho" if trained else "Dentro"
	gym.badge.visible = trained or data.has("checkin")
	_list.add_child(gym)

	_group("Misiones de hoy", Quests.DAILY_REWARD, Quests.daily(data, progress.today, progress.today_steps(), progress.goal))
	_group("Esta semana", Quests.WEEKLY_REWARD, Quests.weekly(data, Rules.monday_of(progress.today)))
	_streak(data, progress.today)
	show()


## Pasos de hoy y los siete días de la semana: los encendidos dieron un ataque.
func _week(progress: Progress) -> void:
	var card := UI.card(_list, UI.EDGE, UI.CARD, 18)
	var bar := StatBar.new(Color("3fa88f"), 48)
	bar.max_value = progress.goal
	bar.value = progress.today_steps()
	bar.text = "%d de %d pasos" % [progress.today_steps(), progress.goal]
	card.add_child(UI.row([UI.icon("pasos", 48, Color("7fe0c6")), bar], 14))
	var line := UI.row([], 8)
	var log: Dictionary = progress.data.get("active_log", {})
	var monday := Rules.monday_of(progress.today)
	for i in 7:
		var date := Rules.add_days(monday, i)
		var active := log.has(date)
		var day := UI.title(DAYS[i], 26, UI.INK if active else UI.MUTED)
		var edge: Color = UI.CREAM if date == progress.today else (Color("b8671f") if active else UI.EDGE)
		day.add_theme_stylebox_override("normal", UI.box(UI.AMBER if active else UI.NIGHT, edge, 0, 8, 8))
		line.add_child(day)
	card.add_child(line)
	card.add_child(UI.label("Cada día activo te da un ataque, hasta 5 por semana.", 23, UI.MUTED))


func _streak(data: Dictionary, today: String) -> void:
	var now: int = Quests.streak(data.get("active_log", {}), today).count
	var next: int = (floori(float(now) / Quests.STREAK_CHEST) + 1) * Quests.STREAK_CHEST
	var card := UI.card(_list, Color("ff8a4a"))
	var words := UI.column(4)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_child(UI.title("Racha de %d %s" % [now, "día" if now == 1 else "días"], 34, UI.AMBER, HORIZONTAL_ALIGNMENT_LEFT))
	var bar := StatBar.new(Color("ff8a4a"), 30)
	bar.max_value = Quests.STREAK_CHEST
	bar.value = now - (next - Quests.STREAK_CHEST)
	bar.text = "cofre %s el día %d" % ["dorado" if next % Quests.STREAK_GOLD == 0 else "de madera", next]
	words.add_child(bar)
	words.add_child(UI.label("Descansar 1 o 2 días no la rompe.", 22, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT))
	card.add_child(UI.row([UI.icon("racha", 76, Color("ff8a4a")), words], 18))


func _group(name: String, reward: Dictionary, quests: Array) -> void:
	_list.add_child(UI.section("%s · %d monedas y %d XP cada una" % [name, reward.coins, reward.xp]))
	for quest in quests:
		var words := UI.column(8)
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.add_child(UI.label(quest.text, 27, UI.MUTED if quest.done else UI.CREAM, HORIZONTAL_ALIGNMENT_LEFT))
		if quest.has("goal") and not quest.done:
			var bar := StatBar.new(Color("3fa88f"), 28)
			bar.max_value = quest.goal
			bar.value = quest.now
			bar.text = "%d de %d" % [quest.now, quest.goal]
			words.add_child(bar)
		UI.card(_list, UI.GREEN if quest.done else UI.EDGE, UI.CARD, 16).add_child(
			UI.row([UI.icon("hecho" if quest.done else "misiones", 40, UI.GREEN if quest.done else UI.MUTED), words], 16))
