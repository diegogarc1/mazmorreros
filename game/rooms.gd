class_name Rooms
## Los escenarios: cada mazmorra tiene su fondo pintado, su suelo, su luz y sus objetos.

const ART := "res://assets/arte/"
## flames: [posición, color, energía]. sky: color de fondo, para lo que no tapa la lámina.
const LIST := {
	"cripta": {"art": "fondo_0", "sky": Color("0d0b14"), "ambient": Color("7d86a8"), "sun": Color("9fb4d8"), "power": 0.55, "floor": "floor_dirt_large", "stone": Color(0.8, 0.8, 0.88),
		"flames": [[Vector3(-2.6, 1.2, -2.6), Color("ffb347"), 2.2], [Vector3(2.7, 0.9, -2.9), Color("ffa040"), 1.8]], "air": Color("a8ffb0")},
	"armeria": {"art": "fondo_1", "sky": Color("0c0f18"), "ambient": Color("8a9cc4"), "sun": Color("bcd0ff"), "power": 0.6, "floor": "floor_tile_large", "stone": Color(0.82, 0.88, 1.0),
		"flames": [[Vector3(-2.9, 2.6, -2.8), Color("ff9a3c"), 2.4], [Vector3(2.9, 2.6, -2.8), Color("ff9a3c"), 2.4]], "air": Color("ffb35c")},
	"torre": {"art": "fondo_2", "sky": Color("120b1e"), "ambient": Color("8f78c8"), "sun": Color("d9ccff"), "power": 0.6, "floor": "floor_wood_large_dark", "stone": Color(0.9, 0.8, 1.05),
		"flames": [[Vector3(-2.4, 1.4, -2.2), Color("57e08a"), 2.0], [Vector3(2.5, 1.8, -2.2), Color("a45cff"), 2.6]], "air": Color("c08bff")},
	"muelle": {"art": "fondo_3", "sky": Color("06101f"), "ambient": Color("86aede"), "sun": Color("a8f0d0"), "power": 0.6, "floor": "hielo", "stone": Color("8fc4e0"),
		"flames": [[Vector3(2.7, 2.2, -1.9), Color("ffb868"), 2.2], [Vector3(-2.0, 2.5, -3.0), Color("4fe0a0"), 1.4]], "air": Color("eaf7ff")},
	"salon": {"art": "fondo_4", "sky": Color("150a05"), "ambient": Color("c08a5c"), "sun": Color("ffd09a"), "power": 0.5, "floor": "floor_wood_large_dark", "stone": Color(1.7, 1.35, 1.05),
		"flames": [[Vector3(0, 0.9, -3.0), Color("ff8a2c"), 3.4], [Vector3(-3.0, 2.2, -1.6), Color("ffb050"), 1.4]], "air": Color("ffb04a")},
	"trono": {"art": "fondo_5", "sky": Color("041018"), "ambient": Color("6fb6dc"), "sun": Color("c9f4ff"), "power": 0.75, "floor": "hielo", "stone": Color("5a9cc8"),
		"flames": [[Vector3(-2.7, 1.5, -2.6), Color("4fe0ff"), 2.2], [Vector3(2.7, 1.5, -2.6), Color("4fe0ff"), 2.2]], "air": Color("d8f6ff")},
	"aldea": {"art": "fondo_6", "sky": Color("1c2038"), "ambient": Color("a890c4"), "sun": Color("ffc4c8"), "power": 0.6, "floor": "sendero", "stone": Color("55637a"),
		"flames": [[Vector3(-2.2, 1.6, -1.6), Color("ff9db8"), 1.0]], "air": Color("ffb3cb")},
	"templo": {"art": "fondo_7", "sky": Color("120406"), "ambient": Color("b0605c"), "sun": Color("ff9a78"), "power": 0.65, "floor": "floor_tile_large_rocks", "stone": Color(0.85, 0.68, 0.68),
		"flames": [[Vector3(-2.7, 1.4, -2.3), Color("ff4a24"), 2.8], [Vector3(2.7, 1.4, -2.3), Color("ff4a24"), 2.8]], "air": Color("ff7a3c")},
	"castillo": {"art": "fondo_8", "sky": Color("0d0806"), "ambient": Color("b8925c"), "sun": Color("ffb0a0"), "power": 0.55, "floor": "tatami", "stone": Color("a8a468"),
		"flames": [[Vector3(-2.6, 1.0, -2.0), Color("ffce70"), 2.2], [Vector3(2.6, 1.0, -2.0), Color("ffce70"), 2.2]], "air": Color("ffd98a")},
	"bodega": {"art": "lugar_0", "sky": Color("100a05"), "ambient": Color("b08a5c"), "sun": Color("ffd9a0"), "power": 0.5, "floor": "floor_wood_large_dark", "stone": Color(1.0, 0.9, 0.78),
		"flames": [[Vector3(1.8, 2.4, -2.4), Color("ffb450"), 2.6]], "air": Color("ffcf7a")},
	"mina": {"art": "lugar_1", "sky": Color("0c1014"), "ambient": Color("a8b4cc"), "sun": Color("e8f0ff"), "power": 0.6, "floor": "floor_dirt_large", "stone": Color(0.95, 0.9, 0.95),
		"flames": [[Vector3(-1.8, 2.0, -2.4), Color("bfe4ff"), 2.4]], "air": Color("ffe0e8")},
	"puerto": {"art": "lugar_2", "sky": Color("070b18"), "ambient": Color("7f8fc0"), "sun": Color("a8c4ff"), "power": 0.55, "floor": "floor_wood_large_dark", "stone": Color(1.25, 1.2, 1.35),
		"flames": [[Vector3(-2.2, 2.0, -2.2), Color("ffb450"), 2.2], [Vector3(2.2, 2.0, -2.2), Color("ffb450"), 2.2]], "air": Color("cfe0ff")},
	"tesoro": {"art": "lugar_3", "sky": Color("140d04"), "ambient": Color("c8a058"), "sun": Color("ffe6a0"), "power": 0.65, "floor": "floor_tile_large", "stone": Color(1.05, 0.95, 0.75),
		"flames": [[Vector3(0, 1.4, -2.6), Color("ffc940"), 3.2]], "air": Color("ffe07a")},
}


static func build(room: Node3D, key: String, fall: float) -> void:
	var info: Dictionary = LIST[key]
	_backdrop(room, info.art)
	match info.floor:
		"hielo": _ice_floor(room, info.stone)
		"sendero": _path_floor(room, info.stone)
		"tatami": _mats(room, info.stone)
		_:
			for x in [-4, 0, 4]:
				for z in [-2, 2, 6]:
					Actor.tint(prop(room, info.floor, Vector3(x, 0, z)), info.stone)
	for flame in info.flames:
		var light := OmniLight3D.new()
		light.position = flame[0]
		light.light_color = flame[1]
		light.light_energy = flame[2]
		light.omni_range = 6.5
		light.light_specular = 0.15
		room.add_child(light)
		var flicker := light.create_tween().set_loops()
		flicker.tween_property(light, "light_energy", flame[2] * 0.82, 0.31).set_trans(Tween.TRANS_SINE)
		flicker.tween_property(light, "light_energy", flame[2], 0.23).set_trans(Tween.TRANS_SINE)
	# Un poco de luz de frente, para que se lean las caras.
	var front := OmniLight3D.new()
	front.position = Vector3(0, 2.4, 4.2)
	front.light_color = Color("fff0dc")
	front.light_energy = 1.0
	front.light_specular = 0.0
	front.omni_range = 6.5
	room.add_child(front)
	room.add_child(Fx.weather({"color": info.air, "size": 0.035 if fall < 0 else 0.065, "fall": fall}))
	match key:
		"cripta":
			for grave in [[-3.4, -2.4, 12, 1.0], [-2.3, -3.4, -8, 0.8], [3.4, -2.2, -14, 1.05], [2.2, -3.5, 7, 0.8]]:
				_grave(room, Vector3(grave[0], 0, grave[1]), grave[2], grave[3])
			for i in 5:  # Tierra removida y la pala del Sepulturero.
				shape(room, Body.ball(0.45 - 0.04 * i, 6, 3), Color("4a3b30"), Vector3(-0.5 + 0.3 * i, 0, -3.3 + 0.1 * (i % 2)), Vector3.ZERO, Vector3(1, 0.55, 0.8))
			shape(room, Body.cone(0.04, 1.3, 5, 0.04), Foes.WOOD, Vector3(0.5, 0.85, -3.2), Vector3(0, 0, -14))
			prop(room, "candle_triple", Vector3(-2.6, 0, -2.6))
			prop(room, "candle_triple", Vector3(2.75, 0, -2.9))
		"armeria":
			for z in 4:
				shape(room, Body.block(2.2, 0.03, 2.4), Color("7f2230"), Vector3(0, 0.02, -3.0 + 2.4 * z))
				for x in [-1.05, 1.05]:
					shape(room, Body.block(0.1, 0.035, 2.4), Foes.GOLD, Vector3(x, 0.02, -3.0 + 2.4 * z))
			prop(room, "sword_shield", Vector3(-3.3, 0, -2.6))
			prop(room, "sword_shield_broken", Vector3(3.3, 0, -2.6))
			_rack(room, Vector3(-1.9, 0, -3.6))
			_rack(room, Vector3(1.9, 0, -3.6))
			prop(room, "barrel_small_stack", Vector3(3.7, 0, -0.9))
		"torre":
			for ring in [[1.7, 1.78, 6.0], [1.25, 1.31, -9.0]]:  # Círculo mágico en el suelo.
				var circle := shape(room, Body.ring(ring[0], ring[1], 24), Color("a45cff"), Vector3(0, 0.05, -1.7), Vector3.ZERO, Vector3(1, 0.3, 1), true)
				for i in 5:
					var angle := TAU * i / 5.0
					var rune := MeshInstance3D.new()
					rune.mesh = Body.block(0.16, 0.05, 0.16)
					rune.material_override = Body.paint(Color("d9b8ff"), true)
					rune.position = Vector3(sin(angle) * ring[0] * 1.02, 0, cos(angle) * ring[0] * 1.02)
					rune.rotation_degrees.y = 45 + rad_to_deg(angle)
					circle.add_child(rune)
				circle.create_tween().set_loops().tween_property(circle, "rotation:y", TAU * signf(ring[2]), absf(ring[2]) * 3.0).from(0.0)
			_books(room, Vector3(-3.0, 0, -2.4), 7)
			_books(room, Vector3(3.1, 0, -2.0), 5)
			_books(room, Vector3(2.4, 0, -3.3), 9)
			prop(room, "candle_triple", Vector3(-2.2, 0, -3.2))
		"muelle":
			for i in 7:  # Un trozo de muelle con nieve encima.
				shape(room, Body.block(0.5, 0.14, 3.0), Color("6a5240").darkened(0.06 * (i % 3)), Vector3(1.75 + 0.54 * i, 0.03, -2.7), Vector3(0, 0, 1.5 * (i % 2)))
			shape(room, Body.cone(0.11, 2.3, 6, 0.1), Foes.WOOD, Vector3(2.7, 1.1, -1.5))
			lamp(room, Vector3(2.7, 2.35, -1.5), Color("ffb868"))
			for shard in [[-3.3, -2.6, 1.5], [-2.7, -3.3, 1.0], [-3.9, -1.8, 0.9], [0.4, -3.8, 0.8]]:
				_crystal(room, Vector3(shard[0], 0, shard[1]), shard[2], Foes.ICE)
			prop(room, "barrel_large", Vector3(3.5, 0.1, -2.9))
		"salon":
			for x in [-3.1, 3.1]:  # Mesas largas a los lados.
				shape(room, Body.block(1.2, 0.12, 3.0), Color("7a4f2e"), Vector3(x, 0.85, -2.3))
				for z in [-3.4, -1.2]:
					shape(room, Body.block(0.9, 0.8, 0.14), Color("5b3a22"), Vector3(x, 0.4, z))
				for i in 3:
					shape(room, Body.cone(0.12, 0.26, 7, 0.13), Color("a9783f"), Vector3(x + 0.25 * (i % 2) - 0.1, 1.04, -3.2 + 0.85 * i))
				shape(room, Body.ball(0.24, 7, 4), Color("a8552a"), Vector3(x - 0.15, 1.02, -1.5), Vector3.ZERO, Vector3(1.3, 0.7, 1))
			for i in 5:  # El fuego que ocupa el centro.
				var tongue := shape(room, Body.cone(0.24, 0.9, 5), Color("ff8a2c") if i % 2 == 0 else Color("ffd257"), Vector3(-0.8 + 0.4 * i, 0.5, -3.3), Vector3.ZERO, Vector3.ONE, true)
				var dance := tongue.create_tween().set_loops()
				dance.tween_property(tongue, "scale:y", 1.35, 0.2 + 0.04 * i)
				dance.tween_property(tongue, "scale:y", 0.7, 0.24 + 0.03 * i)
			shape(room, Body.block(2.6, 0.26, 0.9), Color("5a5048"), Vector3(0, 0.1, -3.3))
			prop(room, "keg_decorated", Vector3(3.6, 0, -0.4))
		"trono":
			for shard in [[-3.2, -2.9, 2.0], [-3.9, -1.7, 1.3], [3.2, -2.9, 2.0], [3.9, -1.6, 1.4], [-2.3, -3.6, 1.1], [2.3, -3.6, 1.1]]:
				_crystal(room, Vector3(shard[0], 0, shard[1]), shard[2], Color("8fe0ff"))
			for i in 9:  # Grietas que brillan bajo el hielo.
				shape(room, Body.block(0.05, 0.02, 0.9 + 0.3 * (i % 3)), Color("7feaff"), Vector3(-2.8 + 0.7 * i, 0.03, -1.6 + 1.1 * sin(i * 1.9)), Vector3(0, 37 * i, 0), Vector3.ONE, true)
			var ray := shape(room, Body.cone(1.5, 7.0, 10, 0.5), Color(0.7, 0.95, 1.0, 0.09), Vector3(0, 3.5, -2.4), Vector3(0, 0, 3), Vector3.ONE, true)
			(ray.material_override as StandardMaterial3D).transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		"aldea":
			_cherry(room, Vector3(-3.3, 0, -2.7), 1.15)
			_cherry(room, Vector3(3.7, 0, -3.3), 0.85)
			for x in [-2.0, 2.5]:  # Faroles apagados.
				shape(room, Body.cone(0.06, 1.8, 5, 0.06), Color("2f2a38"), Vector3(x, 0.9, -2.3))
				shape(room, Body.cone(0.2, 0.42, 6, 0.2), Color("8f8aa0"), Vector3(x, 1.75, -2.3))
				shape(room, Body.cone(0.34, 0.16, 6), Color("2f2a38"), Vector3(x, 2.04, -2.3))
			for i in 9:
				shape(room, Body.block(0.09, 0.75, 0.09), Color("4a3d44"), Vector3(-1.2 + 0.36 * i, 0.38, -3.7))
			for y in [0.3, 0.6]:
				shape(room, Body.block(3.1, 0.07, 0.07), Color("4a3d44"), Vector3(0.25, y, -3.68))
		"templo":
			for x in [-3.2, 3.2]:  # Leones guardianes y braseros.
				_lion(room, Vector3(x, 0, -2.8), 24 * -signf(x))
				shape(room, Body.cone(0.14, 0.9, 6, 0.4), Foes.IRON.darkened(0.45), Vector3(x * 0.82, 0.45, -1.9))
				for i in 3:
					var tongue := shape(room, Body.cone(0.2, 0.7, 5), Color("ff5a24") if i != 1 else Color("ffc04a"), Vector3(x * 0.82 - 0.14 + 0.14 * i, 1.15, -1.9), Vector3.ZERO, Vector3.ONE, true)
					var dance := tongue.create_tween().set_loops()
					dance.tween_property(tongue, "scale:y", 1.4, 0.19 + 0.05 * i)
					dance.tween_property(tongue, "scale:y", 0.7, 0.22 + 0.03 * i)
			for i in 8:  # Lava entre las losas.
				shape(room, Body.block(0.08, 0.02, 1.0 + 0.4 * (i % 3)), Color("ff6a2a"), Vector3(-2.9 + 0.85 * i, 0.07, -1.2 + 1.3 * sin(i * 2.3)), Vector3(0, 29 * i, 0), Vector3.ONE, true)
		"castillo":
			for side in [-1, 1]:  # Biombos dorados.
				for i in 3:
					shape(room, Body.block(0.95, 1.9, 0.07), Color("d9a83c").darkened(0.08 * (i % 2)), Vector3((2.5 + 0.75 * i) * side, 0.95, -3.2 + 0.28 * (i % 2)), Vector3(0, (24 if i % 2 == 0 else -24) * side, 0))
					shape(room, Body.block(0.97, 0.09, 0.09), Foes.INK, Vector3((2.5 + 0.75 * i) * side, 1.92, -3.2 + 0.28 * (i % 2)), Vector3(0, (24 if i % 2 == 0 else -24) * side, 0))
				shape(room, Body.block(0.42, 0.85, 0.42), Color("ffdf9a"), Vector3(2.55 * side, 0.5, -1.9), Vector3.ZERO, Vector3.ONE, true)
				for y in [0.06, 0.94]:
					shape(room, Body.block(0.5, 0.08, 0.5), Foes.INK, Vector3(2.55 * side, y, -1.9))
		"bodega":
			prop(room, "keg_decorated", Vector3(-3.0, 0, -2.2))
			prop(room, "barrel_small_stack", Vector3(3.1, 0, -2.4))
			prop(room, "box_stacked", Vector3(0.9, 0, -3.3))
		"mina":
			for shard in [[-3.0, -2.6, 1.3], [3.3, -2.4, 1.5], [1.2, -3.6, 0.8]]:
				_crystal(room, Vector3(shard[0], 0, shard[1]), shard[2], Color("ffd0dc") if shard[0] > 0 else Color("f4f0ff"))
			for i in 12:  # Vías.
				shape(room, Body.block(0.24, 0.07, 1.3), Foes.WOOD, Vector3(-4.4 + 0.8 * i, 0.06, -2.2))
			for z in [-2.6, -1.8]:
				shape(room, Body.block(9.6, 0.08, 0.08), Foes.IRON, Vector3(0, 0.14, z))
		"puerto":
			prop(room, "crates_stacked", Vector3(-3.1, 0, -2.3))
			prop(room, "trunk_large_A", Vector3(3.0, 0, -2.2))
			prop(room, "barrel_large", Vector3(3.6, 0, -0.9))
		"tesoro":
			prop(room, "coin_stack_large", Vector3(-3.0, 0, -2.0))
			prop(room, "coin_stack_large", Vector3(2.4, 0, -3.2))
			prop(room, "chest_gold", Vector3(3.2, 0, -2.0))
			prop(room, "sword_shield_gold", Vector3(-1.4, 0, -3.4))


## --- Piezas ---

static func prop(room: Node3D, file: String, at: Vector3) -> Node3D:
	var node := Actor.make("dungeon/" + file + (".glb" if file.begins_with("chest") else ".gltf.glb"), at, 0)
	room.add_child(node)
	return node


static func shape(room: Node3D, mesh: Mesh, color: Color, at: Vector3, turn := Vector3.ZERO, size := Vector3.ONE, glow := false) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	piece.mesh = mesh
	piece.material_override = Body.paint(color, glow)
	piece.position = at
	piece.rotation_degrees = turn
	piece.scale = size
	room.add_child(piece)
	return piece


static func lamp(room: Node3D, at: Vector3, color: Color) -> void:
	shape(room, Body.cone(0.14, 0.3, 6, 0.14), color, at, Vector3.ZERO, Vector3.ONE, true)
	shape(room, Body.cone(0.24, 0.16, 6), Foes.INK, at + Vector3(0, 0.23, 0))


## La lámina pintada del fondo.
static func _backdrop(room: Node3D, art: String) -> void:
	var picture := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(11.6, 15.5)
	picture.mesh = quad
	var material := StandardMaterial3D.new()
	material.albedo_texture = load(ART + art + ".webp")
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(0.92, 0.92, 0.96)
	picture.material_override = material
	picture.position = Vector3(0, 7.45, -4.4)
	room.add_child(picture)


static func _ice_floor(room: Node3D, color: Color) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var height := func(x: int, z: int) -> float: return 0.05 * sin(x * 2.7 + z * 1.3) + 0.04 * sin(z * 3.1 - x)
	for x in range(-6, 6):
		for z in range(-5, 8):
			for corner in [[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]]:
				tool.set_color(color.lightened(0.1 + 0.1 * sin((x + corner[0]) * 5.1 + (z + corner[1]) * 3.7)))
				tool.add_vertex(Vector3(x + corner[0], height.call(x + corner[0], z + corner[1]) - 0.06, z + corner[1]))
	tool.generate_normals()
	var ground := MeshInstance3D.new()
	ground.mesh = tool.commit()
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = 0.25
	material.metallic_specular = 0.7
	ground.material_override = material
	room.add_child(ground)


static func _path_floor(room: Node3D, color: Color) -> void:
	shape(room, Body.block(12, 0.1, 13), Color("3d4a44"), Vector3(0, -0.06, 1.8))
	for i in 56:
		var x := -3.6 + 1.05 * (i % 8) + 0.5 * (floori(i / 8.0) % 2)
		var z := -2.6 + 1.0 * floori(i / 8.0)
		shape(room, Body.cone(0.5, 0.1, 6, 0.46), color.lightened(0.06 * ((i * 7) % 4)), Vector3(x, 0.0, z), Vector3(0, i * 37, 0), Vector3(1.05, 1, 0.85))


static func _mats(room: Node3D, color: Color) -> void:
	shape(room, Body.block(12, 0.06, 13), Color("241c1a"), Vector3(0, -0.05, 1.8))
	for x in 5:
		for z in 4:
			var at := Vector3(-4.6 + 2.3 * x, 0.0, -3.2 + 2.3 * z + (0.55 if x % 2 == 0 else 0.0))
			shape(room, Body.block(2.16, 0.07, 2.16), color.lightened(0.05 * ((x + z) % 2)), at)


static func _grave(room: Node3D, at: Vector3, lean: float, size: float) -> void:
	var stone := Color("6f7480")
	shape(room, Body.block(0.8, 0.95, 0.2), stone, at + Vector3(0, 0.45, 0) * size, Vector3(-6, 0, lean), Vector3.ONE * size)
	shape(room, Body.cone(0.4, 0.2, 10, 0.4), stone, at + Vector3(-0.95 * sin(deg_to_rad(lean)), 0.93, -0.05) * size, Vector3(84, 0, lean), Vector3.ONE * size)
	shape(room, Body.block(0.34, 0.07, 0.04), stone.darkened(0.4), at + Vector3(-0.6 * sin(deg_to_rad(lean)), 0.66, 0.08) * size, Vector3(-6, 0, lean), Vector3.ONE * size)
	shape(room, Body.ball(0.6, 7, 3), Color("4a3b30"), at + Vector3(0, 0, 0.5), Vector3.ZERO, Vector3(0.9, 0.3, 1.1) * size)


static func _rack(room: Node3D, at: Vector3) -> void:
	for x in [-0.6, 0.6]:
		shape(room, Body.block(0.1, 1.5, 0.12), Foes.WOOD, at + Vector3(x, 0.75, 0))
	for y in [0.5, 1.3]:
		shape(room, Body.block(1.4, 0.1, 0.1), Foes.WOOD.lightened(0.08), at + Vector3(0, y, 0.04))
	for i in 4:
		shape(room, Body.cone(0.03, 2.0, 5, 0.03), Color("8a6a48"), at + Vector3(-0.45 + 0.3 * i, 1.0, 0.12), Vector3(-6, 0, 0))
		shape(room, Body.cone(0.08, 0.34, 4), Color("aeb8c6"), at + Vector3(-0.45 + 0.3 * i, 2.1, 0.01), Vector3(-6, 0, 0), Vector3(1, 1, 0.4))


static func _books(room: Node3D, at: Vector3, amount: int) -> void:
	var covers := [Color("8a3550"), Color("3c5a8a"), Color("4f7a4a"), Color("a8823c"), Color("5c3f86")]
	for i in amount:
		shape(room, Body.block(0.72, 0.15, 0.52), covers[(i * 3 + amount) % 5], at + Vector3(0.05 * sin(i * 2.0), 0.08 + 0.16 * i, 0), Vector3(0, 21 * sin(i * 1.7), 0))
		shape(room, Body.block(0.66, 0.1, 0.5), Color("e6dcc0"), at + Vector3(0.05 * sin(i * 2.0) + 0.02, 0.08 + 0.16 * i, 0.03), Vector3(0, 21 * sin(i * 1.7), 0))


static func _crystal(room: Node3D, at: Vector3, size: float, color: Color) -> void:
	for i in 5:
		var lean := [0, -24, 22, -12, 34][i] as float
		shape(room, Body.cone(0.3 * size, [2.0, 1.2, 1.3, 1.6, 0.8][i] * size, 5), color.lightened(0.12 * (i % 3)),
			at + Vector3(-lean * 0.012 * size, [0.9, 0.5, 0.55, 0.7, 0.3][i] * size, 0.12 * i * size), Vector3(-8, 31 * i, lean), Vector3(1, 1, 0.9))


static func _cherry(room: Node3D, at: Vector3, size: float) -> void:
	shape(room, Body.cone(0.22 * size, 2.2 * size, 6, 0.12 * size), Color("4a3238"), at + Vector3(0, 1.1 * size, 0), Vector3(0, 0, -6))
	shape(room, Body.cone(0.12 * size, 1.2 * size, 5, 0.06 * size), Color("4a3238"), at + Vector3(0.45, 2.1, 0) * size, Vector3(0, 0, -48))
	for i in 8:
		shape(room, Body.ball((0.72 - 0.05 * (i % 3)) * size, 6, 3), Color("f08fb0").lightened(0.1 * (i % 3)), at + Vector3(0.85 * sin(i * 2.4) + 0.2, 2.6 + 0.42 * cos(i * 1.7), 0.5 * cos(i * 2.4)) * size, Vector3(0, 40 * i, 12 * i))


static func _lion(room: Node3D, at: Vector3, turn: float) -> void:
	var lion := Node3D.new()
	lion.position = at
	lion.rotation_degrees.y = turn
	room.add_child(lion)
	var stone := Color("8d868c")
	shape(lion, Body.block(1.0, 0.6, 1.0), stone.darkened(0.25), Vector3(0, 0.3, 0))
	shape(lion, Body.ball(0.42, 7, 4), stone, Vector3(0, 0.98, -0.1), Vector3(-20, 0, 0), Vector3(0.95, 1.2, 1))
	shape(lion, Body.ball(0.36, 7, 4), stone.lightened(0.08), Vector3(0, 1.62, 0.12))
	shape(lion, Body.block(0.34, 0.2, 0.26), stone.lightened(0.12), Vector3(0, 1.5, 0.42))
	for i in 7:  # Melena de rizos.
		var angle := lerpf(-2.0, 2.0, i / 6.0)
		shape(lion, Body.ball(0.15, 6, 3), stone.darkened(0.12), Vector3(sin(angle) * 0.4, 1.66 + 0.3 * cos(angle), -0.02))
	for x in [-0.22, 0.22]:
		shape(lion, Body.cone(0.13, 0.6, 6, 0.11), stone, Vector3(x, 0.85, 0.32))
		shape(lion, Body.ball(0.05, 5, 3), Color("ff5a3a"), Vector3(x * 0.65, 1.68, 0.42), Vector3.ZERO, Vector3.ONE, true)
