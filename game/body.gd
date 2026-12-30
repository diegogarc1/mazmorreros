class_name Body
extends RefCounted
## Taller de muñecos: arma un cuerpo con piezas de varios modelos y con otras talladas aquí.
## Todos los modelos comparten esqueleto, así que cualquier brazo, cabeza o capa vale para cualquiera.

const KIT := "res://assets/kaykit/"
## Cada modelo pinta sus piezas con una cuadrícula de 8x4 colores: se puede repintar cada casilla.
const SHADER := "shader_type spatial;
render_mode cull_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap;
uniform vec4 paint[32];
uniform vec4 glow = vec4(0.0);
void fragment() {
	vec2 cell = clamp(floor(UV * vec2(8.0, 4.0)), vec2(0.0), vec2(7.0, 3.0));
	vec4 p = paint[int(cell.x + cell.y * 8.0)];
	vec3 color = texture(tex, UV).rgb;
	if (p.a > 0.5) {
		vec3 base = p.rgb;
		color = mix(base * 1.22 + 0.015, base * 0.82, fract(UV.y * 4.0));
	}
	ALBEDO = color;
	ROUGHNESS = 0.9;
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = color * edge * 0.35 + glow.rgb * glow.a + (p.a > 1.5 ? p.rgb * 1.6 : vec3(0.0));
}"

static var _shader: Shader
static var _scenes := {}  # archivo -> escena ya leída: volver a leerla cuesta diez veces más que copiarla.
static var _parts := {}  # modelo -> {pieza: MeshInstance3D suelto}
static var _paints := {}  # color -> material de las piezas talladas

var node: Node3D
var _skeleton: Skeleton3D
var _bones := {}


## base: el modelo del que salen el esqueleto y las animaciones. Sus piezas se ocultan todas.
func _init(base: String) -> void:
	node = scene(base + ".glb").instantiate()
	_skeleton = node.find_child("Skeleton3D", true, false)
	for mesh: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		mesh.get_parent().remove_child(mesh)
		mesh.free()


## Lee un modelo una sola vez.
static func scene(file: String) -> PackedScene:
	if not _scenes.has(file):
		_scenes[file] = load(KIT + file)
	return _scenes[file]


## Viste una pieza de otro modelo. colors: {casilla: color}. how: hide (casillas que se quitan),
## shape (deforma cada punto), cut (devuelve true para quitar un triángulo por su centro), glow.
func wear(model: String, part: String, colors := {}, how := {}) -> MeshInstance3D:
	var made := _copy(model, part, colors, how)
	if made:
		_skeleton.add_child(made)
		made.skeleton = NodePath("..")
	return made


## Cuelga una pieza rígida (casco, capa, arma) de un hueso.
func hang(model: String, part: String, bone: String, colors := {}, how := {}) -> MeshInstance3D:
	var made := _copy(model, part, colors, how)
	if made:
		made.scale *= how.get("scale", 1.0)
		made.position += how.get("move", Vector3.ZERO)
		made.rotation_degrees += how.get("turn", Vector3.ZERO)
		at(bone).add_child(made)
	return made


## Talla una forma sencilla y la pega a un hueso.
func carve(bone: String, mesh: Mesh, color: Color, position: Vector3, turn := Vector3.ZERO, size := Vector3.ONE, glow := false) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	piece.mesh = mesh
	piece.material_override = paint(color, glow)
	piece.position = position
	piece.rotation_degrees = turn
	piece.scale = size
	at(bone).add_child(piece)
	return piece


func at(bone: String) -> BoneAttachment3D:
	if not _bones.has(bone):
		var hook := BoneAttachment3D.new()
		hook.bone_name = bone
		_skeleton.add_child(hook)
		_bones[bone] = hook
	return _bones[bone]


static func paint(color: Color, glow := false) -> StandardMaterial3D:
	var key := color.to_html() + str(glow)
	if not _paints.has(key):
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.roughness = 0.9
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		if glow:
			material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_paints[key] = material
	return _paints[key]


static func cone(radius: float, height: float, sides := 6, top := 0.0) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = sides
	mesh.rings = 1
	return mesh


static func ball(radius: float, sides := 8, rings := 4) -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = sides
	mesh.rings = rings
	return mesh


static func block(x: float, y: float, z: float) -> BoxMesh:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(x, y, z)
	return mesh


static func ring(inner: float, outer: float, sides := 12) -> TorusMesh:
	var mesh := TorusMesh.new()
	mesh.inner_radius = inner
	mesh.outer_radius = outer
	mesh.rings = sides
	mesh.ring_segments = 4
	return mesh


## Media luna plana, para coronas, cuernos y bastones.
static func moon(radius: float, thick: float, depth := 0.06) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps := 10
	var outer := []
	var inner := []
	for i in steps + 1:
		var angle := lerpf(-0.15, PI + 0.15, float(i) / steps)
		var width := thick * sin(PI * float(i) / steps)
		outer.append(Vector3(cos(angle) * radius, -sin(angle) * radius, 0))
		inner.append(Vector3(cos(angle) * (radius - width), -sin(angle) * (radius - width), 0))
	var front := Vector3(0, 0, depth / 2.0)
	for i in steps:
		for quad in [[outer[i] + front, outer[i + 1] + front, inner[i + 1] + front, inner[i] + front],
				[inner[i] - front, inner[i + 1] - front, outer[i + 1] - front, outer[i] - front],
				[outer[i] - front, outer[i + 1] - front, outer[i + 1] + front, outer[i] + front],
				[inner[i] + front, inner[i + 1] + front, inner[i + 1] - front, inner[i] - front]]:
			for corner in [0, 1, 2, 0, 2, 3]:
				tool.add_vertex(quad[corner])
	tool.generate_normals()
	return tool.commit()


static func _source(model: String, part: String) -> MeshInstance3D:
	if not _parts.has(model):
		var whole: Node3D = scene(model + ".glb").instantiate()
		var found := {}
		for mesh: MeshInstance3D in whole.find_children("*", "MeshInstance3D", true, false):
			mesh.get_parent().remove_child(mesh)
			mesh.owner = null
			found[String(mesh.name)] = mesh
		whole.free()
		_parts[model] = found
	return _parts[model].get(part)


static func _copy(model: String, part: String, colors: Dictionary, how: Dictionary) -> MeshInstance3D:
	var source := _source(model, part)
	if not source:
		push_warning("Falta la pieza %s de %s" % [part, model])
		return null
	var made := MeshInstance3D.new()
	made.name = part
	made.transform = source.transform
	made.skin = source.skin
	made.mesh = _reshape(source.mesh, how) if how.has("hide") or how.has("shape") or how.has("cut") else source.mesh
	if not _shader:
		_shader = Shader.new()
		_shader.code = SHADER
	var material := ShaderMaterial.new()
	material.shader = _shader
	material.set_shader_parameter("tex", (source.mesh.surface_get_material(0) as BaseMaterial3D).albedo_texture)
	var cells := PackedVector4Array()
	cells.resize(32)
	for cell in colors:
		var color: Color = colors[cell]
		cells[cell] = Vector4(color.r, color.g, color.b, color.a)
	material.set_shader_parameter("paint", cells)
	if how.has("glow"):
		var glow: Color = how.glow
		material.set_shader_parameter("glow", Vector4(glow.r, glow.g, glow.b, how.get("shine", 0.45)))
	made.material_override = material
	return made


static func _reshape(mesh: Mesh, how: Dictionary) -> ArrayMesh:
	var arrays := mesh.surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var hidden: Array = how.get("hide", [])
	if hidden.size() > 0 or how.has("cut"):
		var cut: Callable = how.get("cut", func(_point): return false)
		var kept := PackedInt32Array()
		var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		for i in range(0, index.size(), 3):
			var uv := uvs[index[i]]
			var center := (points[index[i]] + points[index[i + 1]] + points[index[i + 2]]) / 3.0
			if not (int(uv.x * 8.0) + int(uv.y * 4.0) * 8) in hidden and not cut.call(center):
				kept.append_array([index[i], index[i + 1], index[i + 2]])
		arrays[Mesh.ARRAY_INDEX] = kept
		if kept.is_empty():
			return ArrayMesh.new()
	if how.has("shape"):
		for i in points.size():
			points[i] = how.shape.call(points[i])
		arrays[Mesh.ARRAY_VERTEX] = points
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return result
