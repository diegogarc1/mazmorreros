class_name Bust
## Retratos en 3D de los compañeros. Se dibujan una vez y se guardan: después son una simple imagen.

static var _done := {}


## Pone el retrato en la imagen en cuanto esté listo.
static func into(picture: Picture, character: Dictionary) -> void:
	var key := str(character)
	if not _done.has(key):
		_done[key] = null
		_done[key] = await _paint(picture, character)
	while _done[key] == null:  # Ya lo está dibujando otro.
		await Engine.get_main_loop().process_frame
	if is_instance_valid(picture):
		picture.texture = _done[key]


static func _paint(near: Node, character: Dictionary) -> Texture2D:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(192, 192)
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	near.get_tree().root.add_child(viewport)
	var stage := Node3D.new()
	viewport.add_child(stage)
	HeroView.set_stage(stage)
	var hero := Look.build(character, [0, 0, 0])
	hero.rotation_degrees.y = 24
	stage.add_child(hero)
	Actor.play(hero, "Idle", true)
	var camera := Camera3D.new()
	camera.fov = 30
	stage.add_child(camera)
	camera.look_at_from_position(Vector3(0, 1.8, 3.15), Vector3(0, 1.5, 0))
	for i in 3:
		await RenderingServer.frame_post_draw
	var image := viewport.get_texture().get_image()
	viewport.queue_free()
	return ImageTexture.create_from_image(image) if image else null
