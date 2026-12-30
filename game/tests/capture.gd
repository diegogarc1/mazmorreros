extends SceneTree
## Abre el juego en la PC con una partida aparte y guarda capturas.
## Uso: --script tests/capture.gd -- <carpeta> <crear|combate|pantallas|aventura>

var _out := ""
var _part := ""
var main: Control


func _init() -> void:
	_out = OS.get_cmdline_user_args()[0]
	_part = OS.get_cmdline_user_args()[1]
	_run.call_deferred()


func _run() -> void:
	main = load("res://main.tscn").instantiate()
	# Archivo aparte: las pruebas no tocan tu partida.
	main.progress.path = "user://capture_%s.json" % _part
	DirAccess.remove_absolute(main.progress.path)
	main.progress.data.guided = _part != "crear"
	root.add_child(main)
	if _part == "crear":
		await _shot("1_portada")
	main.find_children("*", "Cover", true, false).map(func(c): c.leave())
	await call("_" + _part)
	DirAccess.remove_absolute(main.progress.path)
	quit()


func _crear() -> void:
	await _shot("1_origen")
	var creator: Creator = main._creator
	creator._name.text = "Zarza"
	main._choices[0].select(1)
	main._choices[1].select(2)
	main._choices[2].select(2)
	creator._tabs.select(1)
	creator._style.select(6)
	await _shot("1_cara")
	creator._tabs.select(2)
	creator._outfit.select(6)
	await _shot("1_ropa")
	main._create_character()
	await _shot("1_historia")
	main._story_panel._scroll.scroll_vertical = 620
	await _shot("1_historia_2", 0.3)
	main._story_panel.hide()
	await _shot("1_premios")
	main._rewards.close()
	for i in 5:
		await _shot("1_guia_%d" % i, 0.4)
		main._guide.next()
	main._guide.finish()
	await _shot("1_inicio")


func _start(sex: int, race: int, job: int) -> void:
	main._creator._name.text = "Zarza"
	for entry in [[0, sex], [1, race], [2, job]]:
		main._choices[entry[0]].select(entry[1])
	main._create_character()
	main._story_panel.hide()
	main._rewards.close()


## Tres combates de práctica, uno con cada clase, tocando siempre a tiempo.
func _combate() -> void:
	_start(0, 1, 0)
	main._on_practice(true)
	var duel: Duel = main._duel
	for job in 3:
		main.progress.data.character = {"sex": job % 2, "race": [1, 3, 2][job], "class": job, "name": "Zarza", "look": {}}
		main._on_practice(true)
		main._practice_damage = main._hp()[0] + main._hp()[1] if job > 0 else 0
		main._apply()
		await create_timer(3.0 if job > 0 else 1.0).timeout
		main._on_attack()
		var step := 0
		while main._busy:
			await process_frame
			if duel._mode == Duel.STRIKE:
				if step == 0 or step == 2:
					await _shot("2_%d_golpe_%d" % [job, step], 0.3)
				if step == 2:
					duel._decide(3)
					await _shot("2_%d_habilidad_a" % job, 0.75)
					await _shot("2_%d_habilidad_b" % job, 0.3)
				else:
					duel._decide(2)
					if step == 0:
						await main.dungeon.struck
						await _shot("2_%d_impacto" % job, 0.05)
				step += 1
			elif duel._mode == Duel.GUARD:
				if step == 1:
					await create_timer(duel._impact - 0.25).timeout
					await _shot("2_%d_guardia" % job, 0.0)
				duel._tapped = duel._impact
				while duel._mode == Duel.GUARD:
					await process_frame
				if step == 1:
					await _shot("2_%d_esquiva" % job, 0.15)
				step += 1
		await _shot("2_%d_despues" % job, 0.4)


func _pantallas() -> void:
	_start(1, 0, 1)
	var data: Dictionary = main.progress.data
	data.coins = 450
	data.xp_days["2020-01-01"] = 5000
	data.items = []
	for entry in [[0, 2, "Lanza del Timonel Ahogado"], [1, 3, "Yelmo de Doña Brasa"], [2, 1, "Anillo de hueso"], [0, 1, "Maza de hueso"], [1, 1, "Botas de Saqueatumbas"], [2, 1, "Broche de hueso"]]:
		Loot.add(data, {"slot": entry[0], "bonus": entry[1], "name": entry[2]})
	main._apply()
	await _shot("3_nivel")
	main._rewards.close()
	await _shot("3_inicio")
	main._open_quests()
	await _shot("3_hoy")
	main._quests_panel._scroll.scroll_vertical = 700
	await _shot("3_hoy_2", 0.3)
	main._quests_panel.hide()
	main._open_hero()
	await _shot("3_heroe")
	main._open_tab("gear")
	await _shot("3_equipo")
	main._open_tab("chests")
	main._chest_panel.buy_requested.emit("gold")
	main._chest_panel.open_requested.emit("gold")
	await _shot("3_cofres")
	main._chest_panel.hide()
	main._rewards.add("¡Botín!", [[data.items[0], Loot.describe(data.items[0]), UI.BLUE], [data.items[1], Loot.describe(data.items[1]), UI.RARITY[3]]], "cofre")
	await _shot("3_botin")
	main._rewards.close()
	main._open_gym()
	await _shot("3_gimnasio")
	main._gym_panel.hide()
	main._crew_panel.show()
	await _shot("3_cuadrilla_entrar")
	main._crew_panel.update_state({"in_crew": true, "name": "Los Ejemplo", "code": "ABC234", "members": [
		{"nickname": "Ana", "race": 2, "class": 2, "level": 2, "attacks": 3, "damage": 87, "me": false},
		{"nickname": "Zarza", "race": 0, "class": 1, "level": 9, "attacks": 1, "damage": 40, "me": true},
		{"nickname": "Gus", "race": 3, "class": 2, "level": 4, "attacks": 2, "damage": 66, "me": false},
		{"nickname": "Beto", "race": 1, "class": 0, "level": 3, "attacks": 4, "damage": 136, "me": false}]})
	await _shot("3_cuadrilla", 1.5)
	main._crew_panel.hide()
	main._settings_panel.refresh(data.get("settings", {}))
	main._settings_panel.show()
	await _shot("3_ajustes")


func _aventura() -> void:
	_start(0, 3, 2)
	var story: StoryPanel = main._story_panel
	for week in [0, 4, 8]:
		story.open_map(week, [])
		await _shot("4_mapa_%d" % week, 1.0)
	story.open_chapter(4)
	story._scroll.scroll_vertical = 420
	await _shot("4_capitulo", 0.4)
	story.open_victory(8)
	await _shot("4_victoria")
	story.hide()
	# Con ningún texto debe crecer el panel de expedición.
	var panel: ExpeditionPanel = main._expedition_panel
	panel.show()
	panel._offer("Seguir", Callable(), "Volver", Callable())
	var tallest := 0.0
	for event in Expedition.EVENTS:
		for text in [event.text, event.options[0][2], event.options[0][3], event.options[1][2], event.options[1][3]]:
			panel._text.text = text + "\nLlevas 9 monedas. ¿Vas a por 12 más? Si fallas, pierdes la mitad."
			await process_frame
			await process_frame
			tallest = maxf(tallest, panel.size.y)
	panel.hide()
	print("%s altura del panel: %d (máximo 490)" % ["ok " if tallest <= 490 else "MAL", tallest])
	var left: int = main._expeditions_left()
	main._start_expedition()
	await _shot("4_expedicion_1")
	main._refresh_steps()  # Un aviso de pasos a mitad no debe romper la escena.
	var step := 2
	while panel.visible:
		panel._buttons[0].pressed.emit()
		if panel.visible and step <= 4:
			await _shot("4_expedicion_%d" % step)
			step += 1
		await create_timer(1.8).timeout
	print("expediciones: %d -> %d, monedas %d, ocupado %s" % [left, main._expeditions_left(), int(main.progress.data.get("coins", 0)), main._busy])
	await _shot("4_vuelta")


func _shot(name: String, wait := 0.7) -> void:
	if wait > 0:
		await create_timer(wait).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [_out, name])
