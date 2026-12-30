extends SceneTree
## Crea una cuadrilla desde la pantalla del juego, ataca, captura y sale.


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	var main: Control = load("res://main.tscn").instantiate()
	main.progress.path = "user://test_ui.json"
	DirAccess.remove_absolute("user://test_ui.json")
	DirAccess.remove_absolute("user://test_ui_session.json")
	root.add_child(main)
	main.crew.session_path = "user://test_ui_session.json"
	main.crew._session = {}
	for i in 3:
		main._choices[i].select([0, 0, 2][i])
	main._create_character()

	main._crew_panel.create_requested.emit("Prueba", "Ana")
	await _wait(func(): return main._crew_state.get("in_crew", false))
	print("en cuadrilla: ", main._in_crew(), " | ataques: ", main._attacks_left())
	print("rótulo: ", main._enemy_name.text.replace("\n", " / "))

	var before: float = main._enemy_bar.value
	main._on_attack()
	await create_timer(0.2).timeout
	await _wait(func(): return not main._busy)
	print("vida del enemigo: ", before, " -> ", main._enemy_bar.value, " | ataques: ", main._attacks_left())
	print("mensaje: ", main._message.text)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out + "/8_cuadrilla_combate.png")

	main._crew_panel.leave_requested.emit()
	await _wait(func(): return not main._in_crew())
	print("fuera: ", not main._in_crew())
	DirAccess.remove_absolute("user://test_ui.json")
	DirAccess.remove_absolute("user://test_ui_session.json")
	quit()


func _wait(done: Callable) -> void:
	var limit := Time.get_ticks_msec() + 20000
	while not done.call():
		if Time.get_ticks_msec() > limit:
			print("MAL: tiempo agotado")
			quit(1)
			return
		await process_frame
