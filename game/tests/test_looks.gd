extends SceneTree
## Los personajes: las 24 combinaciones son distintas, los rasgos se guardan y las partidas viejas siguen valiendo.

var _failures := 0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	# Cada combinación lleva piezas o colores propios.
	var seen := {}
	for sex in 2:
		for race in 4:
			for job in 3:
				seen[_print_of({"sex": sex, "race": race, "class": job})] = [sex, race, job]
	_check("24 personajes distintos", seen.size(), 24)

	# Cada peinado, rasgo, piel, color y ropa se nota en todas las razas.
	for race in 4:
		for entry in [["hair", Look.STYLES.size()], ["detail", Look.DETAILS[race].size()], ["skin", Look.SKINS[race].size()], ["color", Look.HAIRS.size()], ["outfit", Look.OUTFITS.size()], ["hat", 2]]:
			var looks := {}
			for value in entry[1]:
				var look := {"hair": 2, "hat": 0, "detail": 0}
				look[entry[0]] = value
				looks[_print_of({"sex": 0, "race": race, "class": 1, "look": look})] = true
			_check("%s: %s" % [Rules.RACES[race], entry[0]], looks.size(), entry[1])

	# El equipo se nota en las tres clases.
	for job in 3:
		var gears := {}
		for gear in [[0, 0, 0], [2, 0, 0], [3, 0, 0], [0, 1, 0], [0, 2, 0], [0, 3, 0], [0, 0, 1]]:
			gears[_print_of({"race": 0, "class": job}, gear)] = true
		_check("equipo a la vista, clase %d" % job, gears.size(), 7)

	# Una partida de la 0.9 no tiene nombre ni rasgos.
	var path := "user://test_looks.json"
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string('{"character":{"sex":0,"race":0,"class":0},"goal":4000,"coins":131,"guided":true}')
	file.close()
	var main: Control = load("res://main.tscn").instantiate()
	main.progress.path = path
	root.add_child(main)
	main._story_panel.hide()
	main._rewards.close()
	_check("la partida vieja sigue", [main._creator.visible, int(main.progress.data.coins) >= 131, main._hud.who.text], [false, true, "Humano Paladín"])

	# Se cambia el aspecto, se guarda y vuelve igual del archivo.
	main._edit_character()
	var creator: Creator = main._creator
	creator._name.text = "  Zarza "
	main._choices[1].select(2)
	creator._style.select(6)
	creator._outfit.select(3)
	main._create_character()
	var saved: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path)).character
	_check("se guarda", [saved.name, int(saved.race), int(saved.look.hair), int(saved.look.outfit)], ["Zarza", 2, 6, 3])
	_check("nombre en pantalla", main._hud.who.text, "Zarza")
	_check("lo que no se toca queda por defecto", saved.look.has("skin"), false)
	_check("lo leído del archivo da el mismo aspecto", _print_of(saved), _print_of(creator.character()))
	main._edit_character()
	_check("al volver a editar sale lo elegido", [creator._name.text, creator._style.selected, creator._outfit.selected], ["Zarza", 6, 3])
	# Al cambiar de raza, la piel y los rasgos vuelven a los de esa raza.
	creator._skin.select(5)
	main._choices[1].select(1)
	_check("cada raza con su piel", creator.character().look.has("skin"), false)
	creator._surprise()
	_check("al azar también tiene nombre", creator._name.text != "", true)
	# El servidor no recibe nombre ni rasgos: solo lo de siempre.
	_check("no se envía el aspecto", main._player().has("look") or main._player().has("name"), false)

	DirAccess.remove_absolute(path)
	print("FALLOS: %d" % _failures)
	quit(1 if _failures else 0)


## Huella de un personaje: sus piezas, dónde van y de qué color son.
func _print_of(character: Dictionary, gear := [0, 0, 0]) -> int:
	var hero := Look.build(character, gear)
	var parts := []
	for mesh: MeshInstance3D in hero.find_children("*", "MeshInstance3D", true, false):
		var paint := ""
		if mesh.material_override is ShaderMaterial:
			paint = str(mesh.material_override.get_shader_parameter("paint"), mesh.material_override.get_shader_parameter("glow"))
		elif mesh.material_override is BaseMaterial3D:
			paint = str(mesh.material_override.albedo_color)
		parts.append(str(mesh.transform, mesh.mesh.get_aabb(), paint, mesh.mesh.get_faces().size()))
	parts.append(str(hero.scale))
	hero.free()
	return hash("".join(parts))


func _check(name: String, got, expected) -> void:
	var ok: bool = str(got) == str(expected)
	_failures += 0 if ok else 1
	print("%s %s: %s (esperado %s)" % ["ok " if ok else "MAL", name, got, expected])
