extends SceneTree
## Visitas al gimnasio y objetos, con ubicaciones y horas inventadas.

var _failures := 0


func _init() -> void:
	var here := {"lat": 10.0, "lng": -70.0, "accuracy": 20.0, "mock": false}
	var near := {"lat": 10.0009, "lng": -70.0, "accuracy": 20.0, "mock": false}  # unos 100 m
	var far := {"lat": 10.003, "lng": -70.0, "accuracy": 20.0, "mock": false}  # unos 334 m
	var data := {}
	_check("distancia", roundi(Gym.distance(10.0, -70.0, 10.003, -70.0)), 334)
	_has("sin gimnasio", Gym.check_in(data, here, 0, "2026-12-21"), "Primero guarda")
	_has("simulada", Gym.register(data, {"lat": 10.0, "lng": -70.0, "accuracy": 20.0, "mock": true}, "2026-12-21"), "simulada")
	_has("imprecisa", Gym.register(data, {"lat": 10.0, "lng": -70.0, "accuracy": 800.0, "mock": false}, "2026-12-21"), "precisa")
	_has("guardar", Gym.register(data, here, "2026-12-21"), "guardado")
	_has("mover pronto", Gym.register(data, far, "2026-12-23"), "una vez por semana")
	_has("lejos", Gym.check_in(data, far, 0, "2026-12-21"), "334 m")
	_has("entrada", Gym.check_in(data, near, 1000, "2026-12-21"), "Entrada registrada")
	_has("muy pronto", Gym.check_out(data, near, 1000 + 29 * 60), "Faltan 1 minutos")
	_has("salida lejos", Gym.check_out(data, far, 1000 + 31 * 60), "334 m")
	_has("salida", Gym.check_out(data, near, 1000 + 31 * 60), "completada")
	_has("dos al día", Gym.check_in(data, here, 9000, "2026-12-21"), "ya cuenta")
	Gym.check_in(data, here, 0, "2026-12-22")
	_has("más de 4 horas", Gym.check_out(data, here, 5 * 3600), "no cuenta")
	for day in [22, 23, 24, 25, 26]:
		Gym.check_in(data, here, 0, "2026-12-%d" % day)
		Gym.check_out(data, here, 3600)
	_check("máximo 5 por semana", data.gym_days.size(), 5)

	# La visita suma experiencia, Fuerza y día activo.
	var progress := Progress.new()
	progress.path = "user://test_gym.json"
	progress.update_steps({"2026-12-24": 0}, "2026-12-24")
	_check("sin visita", [progress.level_info()[1], progress.stats().str, progress.active_days()], [0, 0, 0])
	progress.data.gym_days = {"2026-12-24": true}
	progress.update_steps({"2026-12-24": 0}, "2026-12-24")
	_check("con visita", [progress.level_info()[1], progress.stats().str, progress.active_days()], [100, 1, 1])
	DirAccess.remove_absolute("user://test_gym.json")

	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var bag := {}
	var first := Loot.claim(bag, "2026-12-21", 0, rng)
	_check("primer objeto equipado", Loot.bonus(bag), first.bonus)
	_check("no se repite", Loot.claim(bag, "2026-12-21", 0, rng), {})
	_check("otra semana sí", Loot.claim(bag, "2026-12-28", 0, rng).is_empty(), false)
	var seen := {}
	for i in 300:
		var boss := Loot.roll(2, rng)
		var monster := Loot.roll(0, rng)
		seen["jefe %d" % boss.bonus] = true
		seen["monstruo %d" % monster.bonus] = true
	var kinds := seen.keys()
	kinds.sort()
	_check("rarezas", kinds, ["jefe 2", "jefe 3", "monstruo 1", "monstruo 2"])

	print("FALLOS: %d" % _failures)
	quit(1 if _failures else 0)


func _has(what: String, got: String, part: String) -> void:
	_check(what, part if part in got else got, part)


func _check(what: String, got, expected) -> void:
	if str(got) != str(expected):
		_failures += 1
	print("%s %s: %s (esperado %s)" % ["ok " if str(got) == str(expected) else "MAL", what, got, expected])
