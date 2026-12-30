extends SceneTree
## Misiones, rachas, cofres y expediciones.

var _failures := 0


func _init() -> void:
	_quests()
	_streaks()
	_chests()
	_expeditions()
	print("FALLOS: %d" % _failures)
	quit(1 if _failures else 0)


func _quests() -> void:
	var today := "2026-12-30"  # Miércoles.
	var data := {"quests_since": "2026-12-28", "active_log": {}, "gym_days": {}}
	Quests.collect(data, {today: 5000, "2026-12-27": 9000}, 5000, today)
	_check("dos misiones de pasos, sin contar días anteriores", [data.coins, data.bonus_xp], [20, 20])
	Quests.collect(data, {today: 5000}, 5000, today)
	_check("no se cobran dos veces", data.coins, 20)
	# Al guardar y cargar no se repite nada.
	data = JSON.parse_string(JSON.stringify(data))
	Quests.note(data, today, "expedition")
	Quests.note(data, today, "best_loot", 9, true)
	Quests.note(data, today, "best_loot", 3, true)
	_check("guarda la mejor marca", Quests.done_today(data, today, "best_loot"), 9)
	Quests.collect(data, {today: 5000}, 5000, today)
	_check("la tercera misión siempre se puede hacer", data.coins, 30)
	for i in 3:
		var date := Rules.add_days(today, i)
		var free := {}
		Quests.note(free, date, "expedition")
		Quests.note(free, date, "best_loot", 9, true)
		_check("misión 3 del día %d" % i, Quests.daily(free, date, 0, 5000)[2].done, true)

	var week := {"quests_since": "2026-12-28", "week_wins": {"2026-12-28": true},
		"active_log": {"2026-12-28": true, "2026-12-29": true, "2026-12-30": true, "2027-01-03": true, "2027-01-04": true},
		"gym_days": {"2026-12-29": true, "2027-01-03": true}}
	_check("semana completa", Quests.weekly(week, "2026-12-28").map(func(q): return q.done), [true, true, true])
	Quests.collect(week, {}, 5000, "2027-01-04")
	_check("el lunes se cobra la semana anterior", int(week.coins), 90)


func _streaks() -> void:
	var log := {}
	for d in ["2026-12-20", "2026-12-21", "2026-12-24", "2026-12-26"]:
		log[d] = true
	_check("dos descansos no la rompen", Quests.streak(log, "2026-12-26"), {"count": 4, "start": "2026-12-20"})
	_check("hoy sin caminar no cuenta como descanso", Quests.streak(log, "2026-12-29").count, 4)
	_check("al tercer descanso se rompe", Quests.streak(log, "2026-12-30").count, 0)
	_check("sin datos", Quests.streak({}, "2026-12-30").count, 0)

	var data := {"active_log": {}}
	for i in 20:
		var date := Rules.add_days("2027-01-01", i)
		data.active_log[date] = true
		Quests.collect(data, {}, 5000, date)
		data = JSON.parse_string(JSON.stringify(data))
	_check("20 días: 3 de madera y 1 dorado", [Chests.count(data, "wood"), Chests.count(data, "gold")], [3, 1])
	for i in range(24, 29):
		var date := Rules.add_days("2027-01-01", i)
		data.active_log[date] = true
		Quests.collect(data, {}, 5000, date)
	_check("otra racha vuelve a premiar", Chests.count(data, "wood"), 4)


func _chests() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var data := {"coins": 150}
	_check("compra y paga", [Chests.buy(data, "wood"), data.coins, Chests.buy(data, "wood")], [true, 50, false])
	_check("sin cofre dorado", Chests.open(data, "gold", rng), {})
	_check("abre uno", Chests.open(data, "wood", rng).is_empty(), false)
	_check("se gasta", Chests.count(data, "wood"), 0)
	for type in Chests.TYPES:
		_check("odds de %s suman 1" % type, is_equal_approx(Chests.TYPES[type].odds.reduce(func(a, b): return a + b), 1.0), true)

	var many := {}
	Chests.add(many, "gold", 4000)
	for i in 4000:
		Chests.open(many, "gold", rng)
	_check("todas las llamas, sin repetir", Chests.flames(many).size(), Chests.FLAMES.size())
	var epic := 0
	for item in many.items:
		_failures += 0 if item.bonus in [2, 3] else 1
		epic += 1 if item.bonus == 3 else 0
	print("cofre dorado: %.1f%% de sus objetos son épicos (previsto 40%%)" % (100.0 * epic / many.items.size()))
	_check("épicos cerca de lo previsto", absf(float(epic) / many.items.size() - 0.4) < 0.04, true)


func _expeditions() -> void:
	_check("salidas por pasos", [Expedition.left(2400, 5000, 0), Expedition.left(2500, 5000, 0), Expedition.left(5000, 5000, 1),
		Expedition.left(99000, 5000, 0), Expedition.left(99000, 5000, 3)], [0, 1, 1, 3, 0])
	var worst := Expedition.chance("str", {"str": 0, "agi": 0, "int": 0}, 1)
	var best := Expedition.chance("str", {"str": 5, "agi": 0, "int": 0}, 0)
	_check("probabilidades", [is_equal_approx(worst, 0.45), is_equal_approx(best, 0.95)], [true, true])
	for event in Expedition.EVENTS:
		if event.options.size() != 2 or event.options[0][1] == event.options[1][1]:
			_check("dos opciones distintas", event.text, "")
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for profile in [["sin forma", {"str": 0, "agi": 0, "int": 0}], ["en forma", {"str": 1, "agi": 4, "int": 5}]]:
		var coins := 0
		for i in 4000:
			var state := Expedition.start(rng)
			_failures += 0 if state.events[0] != state.events[1] and state.events[1] != state.events[2] else 1
			while state.room < 3 and not state.failed:
				var options: Array = Expedition.EVENTS[state.events[state.room]].options
				var chance := maxf(Expedition.chance(options[0][1], profile[1], 2), Expedition.chance(options[1][1], profile[1], 2))
				Expedition.settle(state, rng.randf() < chance)
			coins += state.loot
		print("mago %s, siempre arriesgando: %.1f monedas por expedición" % [profile[0], coins / 4000.0])
	var fail := {"room": 2, "loot": 9, "failed": false}
	Expedition.settle(fail, false)
	_check("al fallar queda la mitad", [fail.loot, fail.failed], [4, true])


func _check(name: String, got, expected) -> void:
	var ok: bool = str(got) == str(expected)
	_failures += 0 if ok else 1
	print("%s %s: %s (esperado %s)" % ["ok " if ok else "MAL", name, got, expected])
