extends SceneTree
## Botón Atrás, teclado y botones sin permiso de pasos.

var _failures := 0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var main: Control = load("res://main.tscn").instantiate()
	main.progress.path = "user://test_nav.json"
	DirAccess.remove_absolute("user://test_nav.json")
	main.progress.data = {"guided": true, "settings": {"duel": false}}  # Sin guía y sin toques: eso tiene su propia prueba.
	root.add_child(main)

	# Sin pasos leídos, los botones explican qué falta.
	main._create_character()
	main._story_panel.hide()
	main._has_steps = false
	for permission in [true, false]:
		main._permission_button.visible = permission
		for action in [main._open_quests, main._start_expedition]:
			main._message.text = ""
			action.call()
			_check("avisa sin pasos", main._message.text != "" and not main._quests_panel.visible and not main._busy, true)
	main._on_practice(true)
	_check("se puede practicar sin pasos", main._attack_button.disabled, false)
	main._on_practice(false)
	_check("pero no atacar de verdad", main._attack_button.disabled, true)
	main._refresh_steps()
	main._story_panel.show()
	main._rewards.show()
	main._go_back()
	_check("primero la historia y luego los premios", [main._story_panel.visible, main._rewards.visible], [false, true])
	main._go_back()
	_check("cierra los premios", main._rewards.visible, false)

	# Atrás cierra cada panel y no sale del juego.
	for panel in [main._crew_panel, main._gym_panel, main._gear_panel, main._hero_panel, main._story_panel, main._quests_panel, main._chest_panel, main._settings_panel, main._rewards]:
		panel.show()
		# Como en Android: el mismo toque llega dos veces.
		for i in 4:
			await process_frame
		main.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		await process_frame
		main.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		_check("cierra %s" % panel.get_script().get_global_name(), panel.visible, false)
	_check("aún no pide salir", main._back_at, -10000)
	main._edit_character()
	main._go_back()
	_check("deja de editar", main._creator.visible, false)

	# A mitad de una expedición no hace nada.
	main._start_expedition()
	main._go_back()
	_check("la expedición sigue", [main._expedition_panel.visible, main._hud.visible, main._back_at], [true, false, -10000])
	main._expedition_panel._finish()
	main._rewards.close()
	# Atrás cierra la guía, y a mitad de un asalto no hace nada.
	main._start_guide()
	main._go_back()
	_check("cierra la guía", [main._guide.visible, main._back_at], [false, -10000])
	main._duel.show()
	main._go_back()
	_check("el asalto sigue", [main._duel.visible, main._back_at], [true, -10000])
	main._duel.hide()
	# Las pestañas cambian de pantalla sin amontonarlas.
	for tab in [["hero", main._hero_panel], ["gear", main._gear_panel], ["chests", main._chest_panel]]:
		main._open_tab(tab[0])
		_check("pestaña " + tab[0], [main._hero_panel, main._gear_panel, main._chest_panel].filter(func(p): return p.visible), [tab[1]])
	main._chest_panel.hide()
	main._go_back()
	_check("pide confirmar la salida", main._message.text, "Toca Atrás otra vez para salir.")

	# Los luchadores pisan en el hueco libre, con pantallas y botones distintos.
	main._message.text = "Un aviso"
	for screen in [Vector2i(720, 1280), Vector2i(720, 1600), Vector2i(1000, 1280), Vector2i(2560, 1600)]:
		for crowded in [false, true]:
			root.size = screen
			main._permission_button.visible = crowded
			main._hud.set_practice(crowded, crowded)
			await create_timer(1.0).timeout
			var camera: Camera3D = main.dungeon._camera
			var ground: float = camera.unproject_position(Dungeon.HERO_AT).y / main._dungeon_view.size.y * main.size.y
			var free: Rect2 = main._hud._space.get_global_rect()
			_check("pisan en el hueco %s %s: suelo %d, hueco %d-%d" % [screen, crowded, ground, free.position.y, free.end.y],
				ground < free.end.y + 6 and ground > free.position.y + 100, true)
	main._permission_button.hide()
	main._hud.set_practice(false, false)
	_check("en tableta, una columna", main.size, Vector2(896, 1280))

	# El teclado no tapa el campo ni su botón, con pantallas y teclados distintos.
	var crew: CrewPanel = main._crew_panel
	crew.set_process(false)
	crew.show()
	for height in [1050, 1280, 1600]:
		root.size = Vector2i(720, height)
		for i in 3:
			await process_frame
		for field in [crew._nickname, crew._crew_name, crew._code]:
			field.grab_focus()
			for part in [0.35, 0.47]:
				var keyboard: float = crew.size.y * part
				crew._avoid_keyboard(keyboard)
				crew._avoid_keyboard(keyboard)  # Repetirlo no debe seguir subiendo.
				var rect: Rect2 = field.get_global_rect()
				if rect.position.y < 0 or rect.end.y + 98 > crew.size.y - keyboard:
					_check("campo visible en %d con teclado %.2f" % [height, part], rect, "dentro")
		crew._avoid_keyboard(0)
		_check("sin teclado vuelve a su sitio (%d)" % height, crew.position.y, 0.0)

	DirAccess.remove_absolute("user://test_nav.json")
	print("FALLOS: %d" % _failures)
	quit(1 if _failures else 0)


func _check(name: String, got, expected) -> void:
	var ok: bool = str(got) == str(expected)
	_failures += 0 if ok else 1
	print("%s %s: %s (esperado %s)" % ["ok " if ok else "MAL", name, got, expected])