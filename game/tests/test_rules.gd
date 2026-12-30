extends SceneTree
## Compara las reglas con la semana simulada de docs/reglas.md.

var _failures := 0


func _init() -> void:
	# [meta, pasos, gimnasio, clase, xp, nivel, daño]
	var players := {
		"Ana": [4000, [4200, 3000, 4000, 2000, 4400, 1500, 4000], [0, 1, 0, 0, 0, 0, 0], 2, 678, 2, 29],
		"Beto": [9000, [11000, 9500, 13500, 8000, 9000, 15000, 4500], [1, 1, 0, 1, 1, 0, 0], 0, 1167, 3, 34],
		"Caro": [6000, [6000, 6600, 3000, 6000, 7200, 0, 5400], [0, 0, 0, 0, 0, 0, 0], 1, 570, 2, 27],
	}
	for name in players:
		var p: Array = players[name]
		var days := []
		var xp := 0
		for i in 7:
			days.append({"steps": p[1][i], "gym": p[2][i] == 1})
			xp += Rules.day_xp(p[1][i], p[0], p[2][i] == 1)
		var level: int = Rules.level_from_xp(xp)[0]
		_check(name + " xp", xp, p[4])
		_check(name + " nivel", level, p[5])
		_check(name + " daño", Rules.damage(p[3], Rules.stats(days, p[0]), level), p[6])

	_check("vida", Rules.enemy_hp(3, 7.0 / 3.0), [80, 121, 201])
	_check("enemigo actual", Rules.dungeon_state(80, [74, 111, 185]), [1, 105])
	_check("todos vencidos", Rules.dungeon_state(370, [74, 111, 185]), [3, 0])
	_check("lunes", Rules.monday_of("2026-12-24"), "2026-12-21")
	_check("domingo", Rules.monday_of("2026-12-27"), "2026-12-21")
	_check("meta mínima", Rules.goal_from_days([0, 1000]), 3000)

	# Semana nueva: se reinician ataques y daño; el nivel se conserva.
	var progress := Progress.new()
	progress.path = "user://test.json"
	progress.update_steps({"2026-12-23": 5000, "2026-12-24": 5000}, "2026-12-24")
	progress.data.damage = 50
	progress.data.used_attacks = 1
	progress.update_steps({"2026-12-28": 5000}, "2026-12-28")
	_check("daño reiniciado", int(progress.data.damage), 0)
	_check("ataques nuevos", progress.attacks_left(), 1)
	_check("xp conservada", progress.level_info(), [1, 200, 500])
	DirAccess.remove_absolute("user://test.json")

	print("FALLOS: %d" % _failures)
	quit(1 if _failures else 0)


func _check(what: String, got, expected) -> void:
	if str(got) != str(expected):
		_failures += 1
	print("%s %s: %s (esperado %s)" % ["ok " if str(got) == str(expected) else "MAL", what, got, expected])
