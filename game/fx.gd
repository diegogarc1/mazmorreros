class_name Fx
## Chispas, brillos y partículas. Todo son cubitos: van a juego con lo demás y pesan poco.


static func glowing(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return material


## Estallido de una sola vez; se borra solo.
static func burst(parent: Node3D, at: Vector3, color: Color, amount := 16, speed := 4.5, size := 0.09) -> void:
	var sparks := _particles(color, amount, size)
	sparks.position = at
	sparks.one_shot = true
	sparks.explosiveness = 1.0
	sparks.lifetime = 0.55
	sparks.direction = Vector3.UP
	sparks.spread = 100.0
	sparks.gravity = Vector3(0, -9, 0)
	sparks.initial_velocity_min = speed * 0.4
	sparks.initial_velocity_max = speed
	parent.add_child(sparks)
	sparks.emitting = true
	sparks.finished.connect(sparks.queue_free)


## Lo que flota en el aire de cada región: brasas que suben, nieve o pétalos que caen.
static func weather(kind: Dictionary) -> CPUParticles3D:
	var air := _particles(kind.color, 26, kind.size)
	air.lifetime = 6.0
	air.preprocess = 6.0
	air.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	air.emission_box_extents = Vector3(4.0, 0.3, 2.5)
	air.position = Vector3(0, 0.2 if kind.fall < 0 else 5.0, 0.5)
	air.direction = Vector3(0.4, -signf(kind.fall), 0)
	air.spread = 25.0
	air.gravity = Vector3(0.05, 0, 0)
	air.initial_velocity_min = absf(kind.fall) * 0.6
	air.initial_velocity_max = absf(kind.fall)
	return air


static func _particles(color: Color, amount: int, size: float) -> CPUParticles3D:
	var particles := CPUParticles3D.new()
	particles.amount = amount
	var cube := BoxMesh.new()
	cube.size = Vector3.ONE * size
	cube.material = glowing(color)
	particles.mesh = cube
	particles.angle_max = 90.0
	particles.particle_flag_rotate_y = true
	var shrink := Curve.new()
	shrink.add_point(Vector2(0, 1))
	shrink.add_point(Vector2(0.6, 0.9))
	shrink.add_point(Vector2(1, 0))
	particles.scale_amount_curve = shrink
	return particles


## Onda que se abre desde un punto. tilt: 0 de frente a la cámara, 90 tumbada en el suelo.
static func ring(parent: Node3D, at: Vector3, color: Color, tilt := 0.0) -> void:
	var wave := MeshInstance3D.new()
	wave.mesh = Body.ring(0.82, 1.0, 20)
	var material := glowing(Color(color, 0.9))
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wave.material_override = material
	wave.position = at
	wave.rotation_degrees.x = 90.0 - tilt
	parent.add_child(wave)
	var open := wave.create_tween().set_parallel()
	open.tween_property(wave, "scale", Vector3.ONE * 2.1, 0.38).from(Vector3.ONE * 0.15).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	open.tween_property(material, "albedo_color:a", 0.0, 0.38).set_ease(Tween.EASE_IN)
	open.chain().tween_callback(wave.queue_free)


## Columna o tajo de luz. Quien la pide la anima y la borra.
static func beam(parent: Node3D, at: Vector3, radius: float, length: float, color: Color) -> MeshInstance3D:
	var light := MeshInstance3D.new()
	light.mesh = Body.cone(radius, length, 10, radius)
	var material := glowing(color)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	light.material_override = material
	light.position = at
	parent.add_child(light)
	return light
