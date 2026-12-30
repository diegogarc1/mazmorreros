extends SceneTree
## El combate con toques: puntuación, monedas, energía, y que el daño no cambia juegues como juegues.

var _failures := 0
var main: Control


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	_check("notas del golpe", [0.0, 0.05, 0.06, 0.15, 0.16, -0.05, -0.2].map(Duel.strike_grade), [2, 2, 1, 1, 0, 2, 0])
	_check("notas de la esquiva", [0.0, -0.12, -0.2, 0.05, -0.4].map(Duel.guard_grade), [2, 2, 1, 2, 0])
	_check("monedas", Duel.coins({"perfect": 2, "good": 1, "skill": 1, "dodge": 2, "block": 1}), 10)
	_check("resumen", Duel.summary({"perfect": 2, "good": 0, "skill": 1, "dodge": 1, "block": 0}), "1 habilidad, 2 golpes perfectos, 1 esquiva")

	main = load("res://main.tscn").instantiate()
	main.progress.path = "user://test_duel.json"
	DirAccess.remove_absolute(main.progress.path)
	main.progress.data = {"guided": true}
	root.add_child(main)
	main._create_character()
	main._story_panel.hide()
	main._rewards.close()
	main.progress.daily = {Time.get_date_string_from_system(): 9000}
	main.progress.data.xp_days = {}
	main._apply()
	main._rewards.close()

	# Tres maneras de jugar el mismo ataque: el daño es idéntico.
	var totals := []
	for way in ["perfecto", "mal", "sin tocar"]:
		main.progress.data.damage = 0
		main.progress.data.used_attacks = 0
		main.progress.data.coins = 0
		main.progress.data.energy = 0
		main.progress.data.claimed = ["%s:0" % main.progress.data.week]  # El botín no viene al caso.
		main._apply()
		var expected: int = main._damage()
		var shown := []
		var watch := func(on_hero): if not on_hero: shown.append(main._shown_damage)
		main.dungeon.struck.connect(watch, CONNECT_DEFERRED)
		main._on_attack()
		_check("se esconden los botones (%s)" % way, [main._duel.visible, main._hud._bottom.visible], [true, false])
		await _play(way)
		main.dungeon.struck.disconnect(watch)
		totals.append(int(main.progress.data.damage))
		_check("daño (%s)" % way, [int(main.progress.data.damage), shown[-1], shown.size()], [expected, expected, 3])
		_check("vuelve la pantalla (%s)" % way, [main._duel.visible, main._hud._bottom.visible, main._busy], [false, true, false])
		main._rewards.close()
		if way == "perfecto":
			_check("premio por jugar bien", [int(main.progress.data.coins), int(main.progress.data.energy)], [8, 94])
			_check("se cuenta", main._message.text, "3 golpes perfectos, 2 esquivas. +8 monedas.")
		else:
			_check("sin premio (%s)" % way, [int(main.progress.data.coins), int(main.progress.data.energy)], [0, 15])
	_check("mismo daño siempre", totals[0] == totals[1] and totals[1] == totals[2], true)
	_check("no hace falta tocar nada", main.progress.attacks_left(), 0)

	# La habilidad gasta la energía. En práctica no hay monedas ni cambia la energía guardada.
	main.progress.data.energy = 40
	main.progress.data.coins = 7
	main._on_practice(true)
	main._on_attack()
	_check("en práctica la habilidad está lista", main._duel._skill.visible, true)
	await _play("habilidad")
	_check("la práctica no da nada", [int(main.progress.data.energy), int(main.progress.data.coins), main._practice_energy < Duel.ENERGY], [40, 7, true])
	# Con el dedo de verdad: el botón lanza la habilidad y el resto de la pantalla, un golpe normal.
	for place in ["botón", "pantalla"]:
		main._practice_energy = Duel.ENERGY
		main._on_attack()
		await create_timer(0.3).timeout
		_touch(main._duel._skill.get_global_rect().get_center() if place == "botón" else Vector2(360, 600))
		_check("toque en %s" % place, main._duel._energy < 30, place == "botón")
		await _play("sin tocar")
	await create_timer(1.2).timeout
	_check("no quedan rótulos sueltos", main._duel.get_children().filter(func(n): return n.has_meta("word")).size(), 0)
	_check("cada uno en su sitio", [is_equal_approx(main.dungeon._hero.position.x, Dungeon.HERO_AT.x), main.dungeon._hero.visible], [true, true])

	DirAccess.remove_absolute(main.progress.path)
	print("FALLOS: %d" % _failures)
	quit(1 if _failures else 0)


func _touch(at: Vector2) -> void:
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = at
		event.global_position = at
		root.push_input(event, true)


func _play(way: String) -> void:
	var duel: Duel = main._duel
	var first := true
	while main._busy:
		await process_frame
		if way == "sin tocar" or duel._mode == Duel.IDLE:
			continue
		if duel._mode == Duel.STRIKE:
			if way == "habilidad" and first:
				first = false
				duel._skill.pressed.emit()
			elif way == "mal":
				duel._time = 0.2 * duel._period  # Lejos de la zona buena.
				duel._target = 0.8
				duel.tap()
			else:
				duel._time = duel._target * duel._period
				duel.tap()
		elif duel._mode == Duel.GUARD and duel._tapped < 0.0:
			if way == "mal":
				duel.tap()  # Demasiado pronto.
			elif duel._time >= duel._impact - 0.05:
				duel.tap()


func _check(name: String, got, expected) -> void:
	var ok: bool = str(got) == str(expected)
	_failures += 0 if ok else 1
	print("%s %s: %s (esperado %s)" % ["ok " if ok else "MAL", name, got, expected])
