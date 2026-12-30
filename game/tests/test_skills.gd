extends SceneTree
## Puntos, habilidades, suerte, forja y diálogos.

var _failures := 0


func _init() -> void:
	var s := {"str": 2, "agi": 3, "int": 4}
	var data := {}
	_check("nivel 1 sin puntos", Skills.spend(data, "power", 1), false)
	for i in 3:
		Skills.spend(data, "power", 4)
	_check("gasta 3 puntos", Skills.value(data.skills, "power"), 3)
	_check("no quedan", Skills.spend(data, "hunter", 4), false)
	for i in 9:
		Skills.spend(data, "power", 20)
	_check("máximo 5", Skills.value(data.skills, "power"), 5)
	# Al guardar y cargar, los números vuelven como decimales.
	var loaded: Dictionary = JSON.parse_string(JSON.stringify(data))
	_check("puntos libres tras cargar", Skills.free_points(loaded.skills, 20), 14)

	_check("sin nada", Skills.bonus(0, 1, s, 1, true, {}), 0)
	_check("cazajefes solo con jefe", [Skills.bonus(0, 2, s, 1, true, {"hunter": 1}), Skills.bonus(0, 2, s, 1, false, {"hunter": 1})], [2, 0])
	_check("nivel 3 por clase", [Skills.bonus(0, 3, s, 9, false, {}), Skills.bonus(1, 3, s, 9, false, {}), Skills.bonus(2, 3, s, 9, false, {})], [2, 3, 4])
	_check("paladín 5 y 8 con jefe", [Skills.bonus(0, 5, s, 1, true, {}), Skills.bonus(0, 8, s, 1, true, {})], [10, 16])
	_check("pícaro primer ataque", [Skills.bonus(1, 5, s, 1, false, {}), Skills.bonus(1, 5, s, 2, false, {})], [18, 3])
	_check("mago segundo ataque", [Skills.bonus(2, 5, s, 1, false, {}), Skills.bonus(2, 5, s, 2, false, {})], [4, 12])
	_check("suerte del pícaro", is_equal_approx(Skills.luck(1, 8, {"luck": 5}), 0.5), true)

	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var gear := {"items": [], "equipped": {}}
	for entry in [[0, 1], [1, 1], [1, 1], [0, 3], [1, 1]]:
		gear.items.append({"slot": entry[0], "bonus": entry[1], "name": "x"})
	_check("sin equipar nada hay 3", Loot.forge_candidates(gear), [0, 1, 2])
	Loot.equip(gear, 3)
	Loot.equip(gear, 4)
	_check("usa los sueltos", Loot.forge_candidates(gear), [0, 1, 2])
	var before := Loot.bonus(gear)
	var made := Loot.forge(gear, rng)
	_check("sale uno raro", int(made.bonus), 2)
	_check("quedan 3 objetos", gear.items.size(), 3)
	_check("lo equipado no cambia", Loot.bonus(gear), before)
	_check("ya no alcanza", Loot.forge(gear, rng), {})

	_check("diálogos por capítulo", [Cast.INTRO.size(), Cast.OUTRO.size()], [Story.CHAPTERS.size(), Story.CHAPTERS.size()])
	for scene in Cast.INTRO + Cast.OUTRO:
		for line in scene:
			if not Cast.COLORS.has(line[0]):
				_check("personaje conocido", line[0], "")
	print("FALLOS: %d" % _failures)
	quit(1 if _failures else 0)


func _check(name: String, got, expected) -> void:
	var ok: bool = got == expected
	_failures += 0 if ok else 1
	print("%s %s: %s (esperado %s)" % ["ok " if ok else "MAL", name, got, expected])
