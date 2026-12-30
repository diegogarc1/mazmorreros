class_name HeroView
extends SubViewportContainer
## Un escenario pequeño en 3D para enseñar al héroe o un cofre dentro de una pantalla.

var _stage: Node3D
var _model: Node3D
var _viewport: SubViewport
var _camera: Camera3D
var _light: OmniLight3D
var _key := []  # Lo que hay en la peana: evita rehacer al mismo héroe.
var _turn := 0.0
var _close := 0.0  # 0 cuerpo entero, 1 cara.
var _zoom: Tween


## draggable: el héroe gira arrastrando el dedo.
func _init(height := 420.0, draggable := false) -> void:
	custom_minimum_size.y = height
	stretch = true
	stretch_shrink = 2
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_STOP if draggable else Control.MOUSE_FILTER_IGNORE
	_viewport = SubViewport.new()
	_viewport.own_world_3d = true
	_viewport.transparent_bg = true
	add_child(_viewport)
	_stage = Node3D.new()
	_viewport.add_child(_stage)
	_light = set_stage(_stage)

	# Peana de esquinas talladas, como los botones.
	var stand := MeshInstance3D.new()
	stand.mesh = Body.cone(1.25, 0.3, 8, 1.05)
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color(0.36, 0.27, 0.5)
	stand.material_override = stone
	stand.position.y = -0.15
	_stage.add_child(stand)

	_camera = Camera3D.new()
	_camera.fov = 34
	_stage.add_child(_camera)


## Luz de retrato. La comparten el visor y los bustos de la cuadrilla.
static func set_stage(stage: Node3D) -> OmniLight3D:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0, 0, 0, 0)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.68, 0.62, 0.86)
	environment.ambient_light_energy = 0.7
	var world := WorldEnvironment.new()
	world.environment = environment
	stage.add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 30, 0)
	sun.light_color = Color(1.0, 0.9, 0.75)
	sun.light_energy = 0.95
	stage.add_child(sun)
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(-1.4, 1.6, 1.2)
	lamp.light_color = UI.AMBER
	lamp.light_energy = 0.7
	lamp.omni_range = 5.0
	stage.add_child(lamp)
	return lamp


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT and _model:
		_turn += event.relative.x * 0.012
		_model.rotation.y = _turn


func show_hero(character: Dictionary, gear: Array) -> void:
	var key := [character, gear]
	if key != _key:
		_put(Look.build(character, gear))
		_key = key.duplicate(true)
		_model.rotation.y = _turn
		Actor.play(_model, "Idle", true)
	_aim(_close)


## Acerca la cámara a la cara, para elegir peinado y rasgos.
func look_close(close: bool) -> void:
	if _zoom:
		_zoom.kill()
	_zoom = create_tween()
	_zoom.tween_method(_aim, _close, 1.0 if close else 0.0, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _aim(close: float) -> void:
	_close = close
	_camera.look_at_from_position(Vector3(0, lerpf(1.9, 1.95, close), lerpf(4.75, 3.3, close)), Vector3(0, lerpf(1.08, 1.62, close), 0))


func cheer() -> void:
	Actor.play(_model, "Cheer")
	Actor.player_of(_model).queue("Idle")


func show_chest(type: String) -> void:
	_key = []
	_put(Actor.make("dungeon/chest_gold.glb" if type == "gold" else "dungeon/chest.glb", Vector3.ZERO, 0))
	_camera.look_at_from_position(Vector3(0, 2.3, 4.6), Vector3(0, 0.75, 0))


## El cofre tiembla y se abre soltando chispas del color de lo que había dentro.
func open_chest(color: Color) -> void:
	var lid := _model.find_child("*_lid", true, false) as Node3D
	var tween := _model.create_tween()
	for i in 5:
		tween.tween_property(_model, "rotation:z", 0.09 * (1 if i % 2 == 0 else -1), 0.05)
	tween.tween_property(_model, "rotation:z", 0.0, 0.04)
	tween.tween_callback(func():
		_light.light_color = color
		Fx.burst(_stage, Vector3(0, 0.9, 0), color, 36, 6.5, 0.12))
	tween.tween_property(lid, "rotation:x", -1.7, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _put(model: Node3D) -> void:
	if _model:
		_model.queue_free()
	_model = model
	_light.light_color = UI.AMBER
	_stage.add_child(_model)
