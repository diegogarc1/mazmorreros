class_name Dungeon
extends Node3D
## La sala 3D: héroe a la izquierda, enemigo a la derecha.

## Avisa del momento exacto de cada golpe, para enseñar el daño y vibrar.
signal struck(on_hero: bool)

const HERO_AT := Vector3(-1.4, 0, 0)
const ENEMY_AT := Vector3(1.4, 0, 0)
const TURN := 52.0  # Giro hacia el rival: menos de 90 para que se les vea la cara.
const CAMERA_AT := Vector3(0, 3.6, 8)
const LOOK_AT := Vector3(0, 0.8, 0)

## Si está activo, los enemigos se levantan del suelo al aparecer y los jefes tienen entrada.
var lively := false

## Cuánto se sube la imagen, en partes de su altura, para no quedar detrás de los botones.
var lift := 0.0

var _camera: Camera3D
var _shake := 0.0
var _zoom := 0.0  # 0 = plano general, 1 = de cerca.
var _zoom_tween: Tween
var _focus := Vector3.ZERO
var _joy := 0.0  # Tizón salta cuando algo sale bien.
var _hero_key := []
var _hero: Node3D
var _enemy: Node3D
var _hero_class := 0
var _hero_race := 0
var _enemy_index := -1
var _chapter := -1
var _room: Node3D
var _environment: Environment
var _sun: DirectionalLight3D
var _tizon: Node3D
var _enemy_data := {}
var _fire: StandardMaterial3D
var _glow: OmniLight3D


func _ready() -> void:
	_environment = Environment.new()
	_environment.background_mode = Environment.BG_COLOR
	_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_environment.ambient_light_energy = 0.45
	var world := WorldEnvironment.new()
	world.environment = _environment
	add_child(world)

	_sun = DirectionalLight3D.new()
	_sun.rotation_degrees = Vector3(-50, -25, 0)
	_sun.light_energy = 0.45
	add_child(_sun)

	_camera = Camera3D.new()
	_camera.keep_aspect = Camera3D.KEEP_WIDTH
	_camera.fov = 42
	add_child(_camera)
	_camera.look_at_from_position(CAMERA_AT, LOOK_AT)

	_build_tizon()
	set_chapter(0)


## Cambia la sala y los enemigos. No hace nada si ya es ese capítulo.
func set_chapter(index: int) -> void:
	if index == _chapter:
		return
	_chapter = index
	_build_room(Story.CHAPTERS[index].room, Story.region_of(index))


## Sala de una expedición. Al volver, set_chapter reconstruye la mazmorra.
func enter_place(place: Dictionary) -> void:
	_chapter = -1
	_build_room(place.room, place.region)
	_play(_hero, "Idle", true)


## Pone delante al enemigo de la sala, o a nadie si llega vacío.
func face(enemy: Dictionary) -> void:
	_remove_enemy()
	_play(_hero, "Idle", true)
	if not enemy.is_empty():
		_spawn(enemy)


## Cómo reacciona el héroe al resultado de una sala.
func react(won: bool) -> void:
	if won and _enemy:
		attack(true)
	elif won:
		_play(_hero, "Cheer")
		cheer_up()
		Sound.play("moneda")
	elif _enemy:
		wind_up(0.4)
		await get_tree().create_timer(0.4).timeout
		counter(0)
	else:
		_hurt_hero()


## Tizón da saltos de alegría un momento.
func cheer_up() -> void:
	_joy = 1.0


func _remove_enemy() -> void:
	if _enemy:
		_enemy.queue_free()
		_enemy = null


## Los grandes se apartan un poco, para no echarse encima del héroe.
func _enemy_at() -> Vector3:
	return ENEMY_AT + Vector3(0.35 * maxf(0.0, _enemy_data.scale - 1.0), 0, 0)


## Postura de espera: las armas grandes se sujetan con las dos manos.
func _rest_pose() -> String:
	return "2H_Melee_Idle" if String(_enemy_data.attack).begins_with("2H_") else "Idle"


func _spawn(enemy: Dictionary) -> void:
	_enemy_data = enemy
	_enemy = Foes.build(enemy.look)
	_enemy.position = _enemy_at()
	_enemy.rotation_degrees.y = -TURN
	_enemy.scale = Vector3.ONE * enemy.scale
	add_child(_enemy)
	if not lively:
		_play(_enemy, _rest_pose(), true)
		return
	# El Letargo los tiene dormidos: se levantan al verte.
	var player := Actor.player_of(_enemy)
	var skeleton := player.has_animation("Skeletons_Awaken_Floor")
	Actor.play(_enemy, "Skeletons_Awaken_Floor" if skeleton else "Lie_StandUp", false, 1.5)
	player.get_animation(_rest_pose()).loop_mode = Animation.LOOP_LINEAR
	player.queue(_rest_pose())


## Entrada del jefe: la cámara se acerca, ruge y tiembla la sala.
func present_boss() -> void:
	if not _enemy:
		return
	_zoom_to(ENEMY_AT + Vector3(0, 1.5, 0), 0.75, 0.5)
	await get_tree().create_timer(0.9).timeout
	Sound.play("jefe")
	Sound.buzz(350, 0.7)
	_shake = 0.35
	await get_tree().create_timer(1.3).timeout
	_zoom_to(_focus, 0.0, 0.6)


func _build_room(key: String, region: int) -> void:
	var info: Dictionary = Rooms.LIST[key]
	_environment.background_color = info.sky
	_environment.ambient_light_color = info.ambient
	_sun.light_color = info.sun
	_sun.light_energy = info.power
	if _room:
		_room.queue_free()
	_room = Node3D.new()
	add_child(_room)
	# Obliga a volver a crear el enemigo del capítulo nuevo.
	_enemy_index = -1
	_remove_enemy()
	Rooms.build(_room, key, Themes.LIST[region].air.fall)


## gear: calidad de lo que lleva puesto (arma, armadura y amuleto).
func show_hero(character: Dictionary, gear: Array = [0, 0, 0]) -> void:
	var key := [character, gear]
	if key == _hero_key:
		return
	_hero_key = key.duplicate(true)
	_hero_class = int(character["class"])
	_hero_race = int(character.race)
	if _hero:
		_hero.queue_free()
	_hero = Look.build(character, gear)
	_hero.position = HERO_AT
	_hero.rotation_degrees.y = TURN
	add_child(_hero)
	_play(_hero, "Idle", true)


## Tizón, el farolito que acompaña al héroe. Hecho con formas simples: es un personaje propio.
func _build_tizon() -> void:
	_tizon = Node3D.new()
	add_child(_tizon)
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color(0.2, 0.16, 0.2)
	var fire := StandardMaterial3D.new()
	fire.albedo_color = Color(1.0, 0.7, 0.25)
	fire.emission_enabled = true
	fire.emission = Color(1.0, 0.55, 0.15)
	_fire = fire
	var ink := StandardMaterial3D.new()
	ink.albedo_color = Color(0.1, 0.05, 0.05)
	ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	_piece(_cylinder(0.24, 0.28, 0.08), iron, Vector3(0, -0.29, 0))
	_piece(_cylinder(0.04, 0.3, 0.18), iron, Vector3(0, 0.33, 0))
	var ring := TorusMesh.new()
	ring.inner_radius = 0.07
	ring.outer_radius = 0.11
	_piece(ring, iron, Vector3(0, 0.5, 0)).rotation_degrees.x = 90
	for i in 4:
		var angle := PI / 4 + i * PI / 2
		_piece(_cylinder(0.02, 0.02, 0.5), iron, Vector3(cos(angle) * 0.24, 0, sin(angle) * 0.24))
	var body := SphereMesh.new()
	body.radius = 0.21
	body.height = 0.46
	body.radial_segments = 10
	body.rings = 5
	_piece(body, fire, Vector3.ZERO)
	for x in [-0.075, 0.075]:
		var eye := SphereMesh.new()
		eye.radius = 0.035
		eye.height = 0.1
		_piece(eye, ink, Vector3(x, 0.03, 0.2))
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.7, 0.35)
	light.light_energy = 0.8
	light.omni_range = 2.5
	_tizon.add_child(light)
	_glow = light


## Color de la llama de Tizón.
func set_flame(color: Color) -> void:
	_fire.albedo_color = color.lightened(0.15)
	_fire.emission = color * 0.9
	_glow.light_color = color.lightened(0.3)

func _cylinder(top: float, bottom: float, height: float) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = 8
	return mesh


func _piece(mesh: Mesh, material: Material, at: Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = material
	node.position = at
	_tizon.add_child(node)
	return node


func _process(delta: float) -> void:
	var time := Time.get_ticks_msec() / 1000.0
	_joy = move_toward(_joy, 0.0, delta * 0.7)
	_tizon.position = Vector3(-2.35, 2.35 + 0.1 * sin(time * 2.0) + _joy * 0.45 * absf(sin(time * 9.0)), 0.4)
	_tizon.rotation.z = (0.12 + 0.25 * _joy) * sin(time * (1.3 + 7.0 * _joy))
	_glow.light_energy = 0.8 + 0.12 * sin(time * 7.0) + _joy

	# Con el ancho fijo, la altura visible depende de la forma de la pantalla.
	var screen := Vector2(get_viewport().size)
	var visible_height := 2.0 * CAMERA_AT.distance_to(LOOK_AT) * tan(deg_to_rad(_camera.fov / 2.0)) * screen.y / maxf(screen.x, 1.0)
	_camera.v_offset = lerpf(_camera.v_offset, -lift * visible_height, minf(1.0, delta * 10.0))

	# La cámara respira un poco, se acerca en los golpes y tiembla.
	_shake = move_toward(_shake, 0.0, delta * 0.9)
	var at := CAMERA_AT.lerp(_focus + Vector3(-_focus.x * 0.6, 0.9, 4.4), _zoom)
	at += Vector3(sin(time * 0.5) * 0.06, sin(time * 0.37) * 0.04, 0)
	at += Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * _shake * 0.45
	_camera.look_at_from_position(at, LOOK_AT.lerp(_focus, _zoom * 0.8) + Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * _shake * 0.12)


func _zoom_to(point: Vector3, amount: float, time: float) -> void:
	_focus = point
	if _zoom_tween:
		_zoom_tween.kill()
	_zoom_tween = create_tween()
	_zoom_tween.tween_property(self, "_zoom", amount, time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## Dónde se ve en la imagen (de 0 a 1) la cabeza del enemigo o del héroe.
func head_position(of_hero: bool) -> Vector2:
	var who := _hero if of_hero else _enemy
	if not who:
		return Vector2(0.5, 0.4)
	return _camera.unproject_position(who.position + Vector3(0, 2.3 * who.scale.y, 0)) / Vector2(get_viewport().size)


func hero_class() -> int:
	return _hero_class


func enemy_name(index: int) -> String:
	return Story.CHAPTERS[_chapter].enemies[index].name


func shown_enemy() -> int:
	return _enemy_index


## index 3 = no quedan enemigos.
func show_enemy(index: int) -> void:
	if index == _enemy_index:
		return
	_enemy_index = index
	_remove_enemy()
	var enemies: Array = Story.CHAPTERS[_chapter].enemies
	if index >= enemies.size():
		if _hero:
			_play(_hero, "Cheer", true)
		return
	if _hero:
		_play(_hero, "Idle", true)
	_spawn(enemies[index])


## Un ataque completo sin decisiones: golpe y respuesta.
func attack(kills: bool) -> void:
	if not _enemy:
		return
	await strike(0, kills)
	if not kills:
		wind_up(0.42)
		await get_tree().create_timer(0.42).timeout
		await counter(0)
	rest()


## Vuelve a la calma después de pelear.
func rest() -> void:
	_zoom_to(_focus, 0.0, 0.5)
	_play(_hero, "Idle", true)
	if _enemy and _enemy_index < 3:
		_play(_enemy, _rest_pose(), true)


## Acerca la cámara mientras el jugador busca el momento.
func aim() -> void:
	_zoom_to(Vector3(0.3, 1.1, 0), 0.22, 0.5)


## El golpe del héroe. grade: 0 normal, 1 bien, 2 perfecto.
func strike(grade: int, kills: bool) -> void:
	if not _enemy:
		return
	var style := Actor.style(_hero_class, _hero_race)
	var swing: Array = style.swings.pick_random()
	var target := ENEMY_AT + Vector3(0, 1.1 * _enemy.scale.y, 0.3)
	_play(_hero, swing[0])
	if style.sound == "golpe_magia":
		Sound.play("carga_magia", 0.05)
		await get_tree().create_timer(swing[1]).timeout
		await _throw_spell(target, 1.0 + 0.35 * grade)
	else:
		# Se lanza hacia el enemigo mientras levanta el arma.
		var dash := create_tween()
		dash.tween_interval(swing[1] * 0.35)
		dash.tween_property(_hero, "position:x", _reach(), swing[1] * 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		Sound.play("aire", 0.1)
		await get_tree().create_timer(swing[1]).timeout
	await _land(target, style.sound, grade, kills)
	var back := create_tween()
	back.tween_interval(0.2)
	back.tween_property(_hero, "position:x", HERO_AT.x, 0.28).set_trans(Tween.TRANS_QUAD)
	if kills:
		await _fall()
	else:
		await get_tree().create_timer(0.5).timeout


func _reach() -> float:
	return _enemy_at().x - 1.05 - 0.35 * _enemy.scale.x


## El instante en que el golpe llega: chispas, temblor y pausa según lo bueno que sea.
func _land(target: Vector3, sound: String, grade: int, kills: bool) -> void:
	var strong := kills or grade == 2
	Sound.play(sound, 0.08)
	Sound.buzz(90 if strong else 45, 0.9 if strong else 0.5)
	struck.emit(false)
	_shake = 0.42 if strong else 0.2 + 0.08 * grade
	_zoom_to(target, 0.36 if strong else 0.2, 0.07)
	var spark := Color(0.6, 0.75, 1.0) if _hero_class == 2 else Color(1.0, 0.85, 0.5)
	Fx.burst(self, target, spark, 14 + 8 * grade + (10 if kills else 0), 4.5 + grade)
	if grade == 2:
		Fx.ring(self, target, Color("ffe07a"))
		Fx.burst(self, target, Color.WHITE, 10, 7.0, 0.06)
	_flash(_enemy)
	_play(_enemy, "Death_A" if kills else ("Hit_B" if grade == 2 else "Hit_A"))
	await _freeze(0.15 if strong else 0.07)
	_enemy.create_tween().tween_property(_enemy, "position:x", _enemy_at().x + 0.3, 0.1).set_ease(Tween.EASE_OUT)
	_zoom_to(target, 0.0, 0.5)


## El enemigo se deshace en chispas de sueño.
func _fall() -> void:
	Sound.play("derrota")
	await get_tree().create_timer(0.75).timeout
	var fallen := _enemy
	Fx.burst(self, ENEMY_AT + Vector3(0.4, 0.4, 0), Color(0.75, 0.6, 1.0), 30, 5.0, 0.12)
	fallen.create_tween().tween_property(fallen, "scale", Vector3.ONE * 0.01, 0.25)
	_play(_hero, "Cheer")
	cheer_up()
	await get_tree().create_timer(0.9).timeout


## El enemigo levanta el arma despacio: el golpe llega al cabo de esos segundos.
func wind_up(time: float) -> void:
	if not _enemy:
		return
	Actor.play(_enemy, _enemy_data.attack, false, 0.42 / time)
	var lunge := _enemy.create_tween()
	if _enemy_data.attack == "Spellcast_Shoot":
		lunge.tween_property(_enemy, "position:x", _enemy_at().x, time * 0.7)
	else:
		lunge.tween_interval(time * 0.45)
		lunge.tween_property(_enemy, "position:x", _enemy_at().x - 0.9, time * 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_zoom_to(HERO_AT + Vector3(0.6, 1.1, 0), 0.2, time)


## La respuesta del enemigo. grade: 0 acierta, 1 bloqueas, 2 esquivas.
## Es solo visual: en esta versión el héroe no pierde vida.
func counter(grade: int) -> void:
	if not _enemy:
		return
	var player := Actor.player_of(_enemy)
	player.speed_scale = 1.0 / maxf(player.get_playing_speed(), 0.1) if player.is_playing() else 1.0
	match grade:
		2:
			_play(_hero, "Dodge_Backward")
			Sound.play("esquiva", 0.1)
			var hop := create_tween()
			hop.tween_property(_hero, "position:x", HERO_AT.x - 0.75, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			hop.tween_interval(0.3)
			hop.tween_property(_hero, "position:x", HERO_AT.x, 0.25)
			Fx.burst(self, HERO_AT + Vector3(0.2, 0.2, 0.3), Color("bfe8ff"), 10, 3.0, 0.06)
			struck.emit(true)
		1:
			_play(_hero, "Block_Hit")
			Sound.play("equipar", 0.1)
			Sound.buzz(25, 0.4)
			Fx.burst(self, HERO_AT + Vector3(0.6, 1.2, 0.3), Color("ffe9b0"), 12, 4.0, 0.07)
			_shake = 0.1
			struck.emit(true)
		_:
			_hurt_hero()
	await get_tree().create_timer(0.55).timeout
	if _enemy:
		player.speed_scale = 1.0
		_enemy.create_tween().tween_property(_enemy, "position:x", _enemy_at().x, 0.25)
		_play(_enemy, _rest_pose(), true)
	_play(_hero, "Idle", true)
	await get_tree().create_timer(0.2).timeout


## La habilidad de la clase: siempre cuenta como un golpe perfecto.
func special(kills: bool) -> void:
	if not _enemy:
		return
	var target := ENEMY_AT + Vector3(0, 1.1 * _enemy.scale.y, 0.3)
	_zoom_to(HERO_AT + Vector3(0, 1.3, 0), 0.5, 0.25)
	var glow: Color = [Color("ffe07a"), Color("b58cff"), Color("8fc8ff")][_hero_class]
	Fx.burst(self, HERO_AT + Vector3(0, 0.4, 0.2), glow, 24, 4.0, 0.08)
	Sound.play("carga_magia")
	match _hero_class:
		0: await _judgement(target, glow)
		1: await _shadow_dance(target, glow)
		2: await _star_rain(target, glow)
	await _land(target, ["golpe_espada", "golpe_daga", "golpe_magia"][_hero_class], 2, kills)
	if kills:
		await _fall()
	else:
		await get_tree().create_timer(0.5).timeout


## Paladín: una columna de luz cae sobre el enemigo.
func _judgement(target: Vector3, glow: Color) -> void:
	_play(_hero, "Cheer")
	await get_tree().create_timer(0.55).timeout
	_zoom_to(ENEMY_AT + Vector3(0, 1.4, 0), 0.25, 0.25)
	for i in 2:
		var beam := Fx.beam(self, Vector3(ENEMY_AT.x, 5.0, 0), 1.1 - 0.5 * i, 10.0, Color(glow if i == 0 else Color.WHITE, 0.35 + 0.35 * i))
		var fall := beam.create_tween()
		fall.tween_property(beam, "scale", Vector3.ONE, 0.16).from(Vector3(0.05, 1, 0.05)).set_ease(Tween.EASE_OUT)
		fall.tween_interval(0.35)
		fall.tween_property(beam, "scale", Vector3(0.01, 1, 0.01), 0.2)
		fall.tween_callback(beam.queue_free)
	Fx.ring(self, Vector3(ENEMY_AT.x, 0.1, 0), glow, 90.0)
	await get_tree().create_timer(0.16).timeout


## Pícaro: desaparece y corta desde todas partes.
func _shadow_dance(target: Vector3, glow: Color) -> void:
	_play(_hero, "Dodge_Forward")
	await get_tree().create_timer(0.3).timeout
	_hero.hide()
	Fx.burst(self, HERO_AT + Vector3(0, 1, 0), Color("4a3a6a"), 22, 3.0, 0.14)
	_zoom_to(target, 0.3, 0.2)
	for i in 6:
		var cut := Fx.beam(self, target + Vector3(0, 0, 0.4), 0.05, 3.2, Color(glow.lerp(Color.WHITE, 0.4), 0.9))
		cut.rotation_degrees.z = [40, -35, 80, -70, 15, -52][i]
		cut.create_tween().tween_property(cut, "scale", Vector3(0.1, 1.2, 0.1), 0.14).from(Vector3(1.6, 0.1, 1.6))
		get_tree().create_timer(0.15).timeout.connect(cut.queue_free)
		Sound.play("golpe_daga", 0.2)
		_shake = 0.16
		_flash(_enemy)
		await get_tree().create_timer(0.085).timeout
	_hero.position.x = HERO_AT.x
	_hero.show()
	_play(_hero, "Dualwield_Melee_Attack_Slice")


## Mago: llueven estrellas.
func _star_rain(target: Vector3, glow: Color) -> void:
	_play(_hero, "Spellcast_Raise")
	await get_tree().create_timer(0.5).timeout
	_zoom_to(target, 0.22, 0.3)
	for i in 7:
		var star := MeshInstance3D.new()
		star.mesh = Body.ball(0.16 + 0.03 * (i % 3), 4, 2)
		star.material_override = Fx.glowing(glow.lerp(Color.WHITE, 0.3 * (i % 3)))
		star.position = target + Vector3(-3.0 + 0.5 * i, 5.0, 0.2)
		add_child(star)
		var spot := target + Vector3(randf_range(-0.5, 0.5), randf_range(-0.7, 0.5), 0.2)
		var fall := star.create_tween()
		fall.tween_property(star, "position", spot, 0.24).set_ease(Tween.EASE_IN)
		fall.tween_callback(func():
			Fx.burst(self, spot, glow, 8, 4.0, 0.07)
			_shake = 0.14
			star.queue_free())
		await get_tree().create_timer(0.09).timeout
	await get_tree().create_timer(0.16).timeout


func _hurt_hero() -> void:
	_play(_hero, "Hit_A")
	_flash(_hero)
	_shake = 0.16
	Fx.burst(self, HERO_AT + Vector3(0.3, 1.2, 0.3), Color(1.0, 0.4, 0.35), 9, 3.0)
	Sound.play("dolor", 0.08)
	Sound.buzz(25, 0.3)
	struck.emit(true)


## La bola de energía del mago.
func _throw_spell(target: Vector3, size := 1.0) -> void:
	var ball := MeshInstance3D.new()
	ball.mesh = Body.ball(0.2 * size, 6, 3)
	ball.material_override = Fx.glowing(Color(0.65, 0.8, 1.0))
	ball.position = HERO_AT + Vector3(0.8, 1.2, 0.3)
	add_child(ball)
	var fly := ball.create_tween()
	fly.tween_property(ball, "position", target, 0.17)
	await fly.finished
	ball.queue_free()


## Un parpadeo blanco sobre quien recibe el golpe.
func _flash(who: Node3D) -> void:
	var white := Fx.glowing(Color(1, 1, 1, 0.75))
	white.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	Actor.overlay(who, white)
	await get_tree().create_timer(0.09).timeout
	if is_instance_valid(who):
		Actor.overlay(who, null)


## Congela a los dos un instante: es lo que hace que un golpe parezca fuerte.
func _freeze(time: float) -> void:
	for who in [_hero, _enemy]:
		Actor.player_of(who).speed_scale = 0.0
	await get_tree().create_timer(time).timeout
	for who in [_hero, _enemy]:
		if is_instance_valid(who) and who:
			Actor.player_of(who).speed_scale = 1.0


func _play(actor: Node3D, animation: String, loop := false) -> void:
	if actor and is_instance_valid(actor):
		Actor.play(actor, animation, loop)
