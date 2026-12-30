extends SceneTree
## Sonido, ajustes, premios, niveles, equipo a la vista y entrada del jefe.

var _failures := 0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	# Todo sonido, icono y animación que nombra el código existe de verdad.
	var missing := []
	var sounds := RegEx.create_from_string('Sound\\.play\\("(\\w+)"')
	var icons := RegEx.create_from_string('(?:UI\\.icon|icon_button)\\("(\\w+)"|build\\("[^"]+", "(\\w+)"\\)')
	for file in DirAccess.get_files_at("res://"):
		if not file.ends_with(".gd"):
			continue
		var code := FileAccess.get_file_as_string("res://" + file)
		for found in sounds.search_all(code):
			if not ResourceLoader.exists(Sound.FOLDER + found.get_string(1) + ".wav"):
				missing.append(found.get_string(1))
		for found in icons.search_all(code):
			var name := found.get_string(1) + found.get_string(2)
			if not ResourceLoader.exists("res://assets/ui/%s.svg" % name):
				missing.append(name)
	for name in ["calma", "jefe"] + Themes.LIST.map(func(t): return t.music):
		var stream := load(Sound.FOLDER + "musica_%s.wav" % name) as AudioStreamWAV
		if not stream or stream.get_length() < 15.0:
			missing.append(name)
	for race in Rules.RACES.size():
		for job in Rules.CLASSES.size():
			var style := Actor.style(job, race)
			var hero := Look.build({"race": race, "class": job}, [0, 0, 0])
			missing.append_array([style.sound] if not ResourceLoader.exists(Sound.FOLDER + style.sound + ".wav") else [])
			missing.append_array(style.swings.filter(func(s): return not Actor.player_of(hero).has_animation(s[0])))
			hero.free()
	for art in RegEx.create_from_string('(?:Picture\\.new|Banner\\.new|_scene)\\("(\\w+)"').search_all("".join(Array(DirAccess.get_files_at("res://")).filter(func(f): return f.ends_with(".gd")).map(func(f): return FileAccess.get_file_as_string("res://" + f)))):
		if not ResourceLoader.exists(Picture.FOLDER + art.get_string(1) + ".webp"):
			missing.append(art.get_string(1))
	for name in Rooms.LIST.values().map(func(r): return r.art) + StoryPanel.PORTRAITS.values() + range(9).map(func(i): return "escena_%d" % i) + range(4).map(func(i): return "lugar_%d" % i):
		if not ResourceLoader.exists(Picture.FOLDER + name + ".webp"):
			missing.append(name)
	_check("no falta ningún recurso", missing, [])

	var main: Control = load("res://main.tscn").instantiate()
	main.progress.path = "user://test_polish.json"
	DirAccess.remove_absolute("user://test_polish.json")
	main.progress.data = {"guided": true, "settings": {"duel": false}}  # Sin guía y sin toques: eso tiene su propia prueba.
	root.add_child(main)
	main._choices[0].select(0)
	main._create_character()
	_check("música de la historia", Sound._me._song, "calma")
	main._story_panel.hide()
	_check("música de la región", Sound._me._song, "valdeluz")
	_check("la mazmorra vuelve a dibujarse", main._dungeon_view.render_target_update_mode, SubViewport.UPDATE_WHEN_VISIBLE)

	# Los ajustes se guardan y se respetan.
	main._settings_panel.refresh({})
	main._settings_panel._switches.music.button_pressed = false
	_check("ajustes guardados", JSON.parse_string(FileAccess.get_file_as_string("user://test_polish.json")).settings,
		{"duel": true, "music": false, "sounds": true, "vibration": true})
	main.progress.data.settings.duel = false
	_check("música apagada", Sound._me._settings.music, false)

	# Los premios se acumulan en una sola tarjeta, en orden.
	main._rewards.close()
	main._rewards.add("Uno", [["hecho", "a", Color.WHITE]])
	main._rewards.add("Dos", [["hecho", "b", Color.WHITE]])
	_check("premios juntos", [main._rewards._title.text, main._rewards._list.get_children().map(func(r): return r.get_child(1).text)], ["Uno", ["a", "b"]])
	main._rewards.close()

	# Subir de nivel se celebra una vez.
	main.progress.data.xp_days["2020-01-01"] = 700
	main._apply()
	_check("celebra el nivel", [main._rewards.visible, main._rewards._title.text], [true, "¡Nivel 2!"])
	main._rewards.close()
	main._apply()
	_check("solo una vez", main._rewards.visible, false)

	# El equipo cambia el aspecto del héroe.
	main.progress.data.items = [{"slot": 1, "bonus": 3, "name": "Coraza"}, {"slot": 2, "bonus": 1, "name": "Anillo"}]
	main.progress.data.equipped = {}
	Loot.equip(main.progress.data, 0)
	Loot.equip(main.progress.data, 1)
	main._apply()
	_check("calidades", Loot.qualities(main.progress.data), [0, 3, 1])
	# find_child necesita owned = false: las piezas se cuelgan desde el código.
	var shield := main.dungeon._hero.find_child("Badge_Shield", true, false) as MeshInstance3D
	_check("lleva el escudo, y brilla por ser épico", shield != null and (shield.material_override as ShaderMaterial).get_shader_parameter("glow") != null, true)

	# Un combate entero: el daño sale en la barra, el jefe se presenta una vez y todo queda en su sitio.
	main._on_practice(true)
	var presented := [0]
	var hits := [0]
	main._hud.child_entered_tree.connect(func(node): if node is PanelContainer: presented[0] += 1)
	main.dungeon.struck.connect(func(on_hero): if not on_hero: hits[0] += 1)
	var attacks := 0
	while not main._attack_button.disabled and attacks < 12:
		main._on_attack()
		while main._busy:
			await process_frame
		attacks += 1
	_check("un golpe por ataque", hits[0], attacks)
	_check("el jefe entra una vez", presented[0], 1)
	_check("al vencer", [main._enemy_name.text, main._enemy_bar.value], ["¡Mazmorra superada!", 0.0])
	await create_timer(0.6).timeout
	_check("el héroe vuelve a su sitio", is_equal_approx(main.dungeon._hero.position.x, Dungeon.HERO_AT.x), true)
	_check("no quedan números sueltos", main.get_children().filter(func(n): return n is Label).size(), 0)

	DirAccess.remove_absolute("user://test_polish.json")
	print("FALLOS: %d" % _failures)
	quit(1 if _failures else 0)


func _check(name: String, got, expected) -> void:
	var ok: bool = str(got) == str(expected)
	_failures += 0 if ok else 1
	print("%s %s: %s (esperado %s)" % ["ok " if ok else "MAL", name, got, expected])
