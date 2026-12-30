extends SceneTree
## Dos jugadores de prueba contra el proyecto real de Supabase. Al final borran su cuadrilla.

var _failures := 0


func _init() -> void:
	_run.call_deferred()


func _player_node(file: String) -> Crew:
	DirAccess.remove_absolute(file)
	var crew := Crew.new()
	crew.session_path = file
	root.add_child(crew)
	return crew


func _run() -> void:
	var ana := _player_node("user://test_ana.json")
	var beto := _player_node("user://test_beto.json")
	_check("configurado", ana.configured(), true)
	var bias: int = Time.get_time_zone_from_system().bias
	# Maga y paladín con 1 día activo: 1 ataque cada uno.
	var mage := {"sex": 1, "race": 2, "class": 2, "level": 2, "str": 1, "agi": 4, "int": 5, "active_days": 1, "gear": 3, "power": 1}
	var paladin := {"sex": 0, "race": 1, "class": 0, "level": 3, "str": 4, "agi": 5, "int": 5, "active_days": 1, "power": 1, "hunter": 1}

	var a: Dictionary = await ana.rpc_call("create_crew",
		{"p_name": "Prueba", "p_nickname": "Ana", "p_player": mage, "p_utc_offset": bias})
	if a.has("error"):
		print("MAL crear: ", a.error)
		quit(1)
		return
	_check("código de 6", str(a.data.code).length(), 6)
	_check("vida de 1 jugador", int(a.data.hp_total), 128)

	var bad: Dictionary = await beto.rpc_call("join_crew", {"p_code": "000000", "p_nickname": "Beto", "p_player": paladin})
	_check("código falso", bad.get("error", ""), "No existe una cuadrilla con ese código.")
	var b: Dictionary = await beto.rpc_call("join_crew",
		{"p_code": str(a.data.code).to_lower(), "p_nickname": "Beto", "p_player": paladin})
	_check("unirse", b.get("error", ""), "")
	_check("miembros", b.data.members.size(), 2)
	_check("vida de 2 jugadores", int(b.data.hp_total), 274)

	var hit: Dictionary = await ana.rpc_call("crew_attack", {"p_player": mage})
	_check("ataque de Ana", hit.get("error", ""), "")
	_check("daño igual a las reglas", int(hit.data.damage), Rules.damage(2, mage, 2) + 3 + 1)
	var again: Dictionary = await ana.rpc_call("crew_attack", {"p_player": mage})
	_check("sin más ataques", again.get("error", ""), "No te quedan ataques.")

	var second: Dictionary = await beto.rpc_call("crew_attack", {"p_player": paladin})
	_check("daño sumado", int(second.data.damage), Rules.damage(2, mage, 2) + 3 + 1 + Rules.damage(0, paladin, 3) + Skills.bonus(0, 3, paladin, 1, false, paladin))
	var seen: Dictionary = await ana.rpc_call("sync_crew", {"p_player": mage})
	_check("Ana ve el ataque de Beto", int(seen.data.damage), int(second.data.damage))

	var internal: Dictionary = await ana.rpc_call("crew_state", {"p_user": "00000000-0000-0000-0000-000000000000"})
	_check("función interna cerrada", internal.has("error"), true)

	for player in [ana, beto]:
		var left: Dictionary = await player.rpc_call("leave_crew", {})
		_check("salir", left.get("data", {}).get("in_crew", true), false)
	var gone: Dictionary = await beto.rpc_call("join_crew",
		{"p_code": a.data.code, "p_nickname": "Beto", "p_player": paladin})
	_check("cuadrilla vacía borrada", gone.get("error", ""), "No existe una cuadrilla con ese código.")

	await _compare_skills(ana, beto, bias)

	DirAccess.remove_absolute("user://test_ana.json")
	DirAccess.remove_absolute("user://test_beto.json")
	print("FALLOS: %d" % _failures)
	quit(1 if _failures else 0)


## Nivel 8: el servidor debe dar el mismo daño que la app con las tres clases, también contra el jefe.
func _compare_skills(ana: Crew, beto: Crew, bias: int) -> void:
	var hero := {"sex": 0, "race": 0, "class": 0, "level": 8, "str": 3, "agi": 4, "int": 5, "active_days": 5,
		"gear": 6, "power": 4, "hunter": 3}
	var created: Dictionary = await ana.rpc_call("create_crew",
		{"p_name": "Prueba", "p_nickname": "Ana", "p_player": hero, "p_utc_offset": bias})
	var state: Dictionary = (await beto.rpc_call("join_crew",
		{"p_code": created.data.code, "p_nickname": "Beto", "p_player": hero})).data
	var hp := Rules.split_hp(int(state.hp_total))
	_check("vida nivel 8", int(state.hp_total), 472)
	var used := {ana: 0, beto: 0}
	var boss_classes := {}
	for turn in 10:
		var player: Crew = [ana, beto][turn % 2]
		hero["class"] = turn % 3
		var before := int(state.damage)
		var boss: bool = Rules.dungeon_state(before, hp)[0] == 2
		var result: Dictionary = await player.rpc_call("crew_attack", {"p_player": hero})
		if result.has("error"):
			print("fin de los ataques: ", result.error)
			break
		state = result.data
		used[player] += 1
		if boss:
			boss_classes[turn % 3] = true
		_check("clase %d, ataque %d, jefe %s" % [turn % 3, used[player], boss], int(state.damage) - before,
			Rules.damage(turn % 3, hero, 8) + 6 + Skills.bonus(turn % 3, 8, hero, used[player], boss, hero))
	print("clases probadas contra el jefe: ", boss_classes.keys())
	for player in [ana, beto]:
		await player.rpc_call("leave_crew", {})


func _check(what: String, got, expected) -> void:
	if str(got) != str(expected):
		_failures += 1
	print("%s %s: %s (esperado %s)" % ["ok " if str(got) == str(expected) else "MAL", what, got, expected])
