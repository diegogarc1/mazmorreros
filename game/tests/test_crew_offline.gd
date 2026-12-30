extends SceneTree
## Atacar en cuadrilla con un servidor de mentira: no se conecta a ningún sitio.


class FakeCrew extends Crew:
	var damage := 0
	var used := 0
	var fail := false

	func configured() -> bool:
		return true

	func rpc_call(function: String, _args: Dictionary) -> Dictionary:
		await Engine.get_main_loop().process_frame
		if fail:
			return {"error": "Sin conexión."}
		if function == "crew_attack":
			damage += 40
			used += 1
		return {"data": {"in_crew": function != "leave_crew", "name": "Los Ejemplo", "code": "ABC234", "week": Rules.monday_of(Time.get_date_string_from_system()),
			"hp_total": 200, "damage": damage, "used_attacks": used, "members": [
				{"nickname": "Ana", "race": 2, "class": 2, "level": 2, "attacks": used, "damage": damage, "me": true}]}}


var _failures := 0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var main: Control = load("res://main.tscn").instantiate()
	main.progress.path = "user://test_crew_offline.json"
	DirAccess.remove_absolute("user://test_crew_offline.json")
	main.progress.data = {"guided": true, "settings": {"duel": false}}  # Sin guía y sin toques: eso tiene su propia prueba.
	root.add_child(main)
	var fake := FakeCrew.new()
	main.add_child(fake)
	main.crew = fake
	main._create_character()
	main._story_panel.hide()
	main._rewards.close()
	await main._crew_action("create_crew", {})
	main.progress.data.active_log = {}
	# Los ataques dependen del día de la semana: se fijan los días activos.
	main.progress.daily = {Time.get_date_string_from_system(): 9000}
	main._apply()
	_check("rótulo", main._hud.chapter.text.ends_with("Los Ejemplo"), true)
	_check("vida del enemigo", [main._enemy_bar.value, main._enemy_bar.max_value], [40.0, 40.0])
	main.dungeon.struck.connect(func(on_hero): if not on_hero: _check("daño que cuenta el servidor", main._last_damage, 40))
	await main._on_attack()
	_check("pasa al segundo enemigo", [main.dungeon.shown_enemy(), main._enemy_bar.value, main._attacks_left()], [1, 60.0, 0])
	_check("botín del primero", main._rewards.visible, true)
	_check("lista de compañeros", main._crew_panel._members.get_child_count(), 1)

	# Si el servidor falla no se pierde el ataque ni se queda bloqueado.
	fake.used = 0
	await main._sync_crew()
	fake.fail = true
	await main._on_attack()
	_check("fallo sin bloqueo", [main._busy, main._message.text, main._attack_button.disabled], [false, "Sin conexión.", false])

	DirAccess.remove_absolute("user://test_crew_offline.json")
	print("FALLOS: %d" % _failures)
	quit(1 if _failures else 0)


func _check(name: String, got, expected) -> void:
	var ok: bool = str(got) == str(expected)
	_failures += 0 if ok else 1
	print("%s %s: %s (esperado %s)" % ["ok " if ok else "MAL", name, got, expected])