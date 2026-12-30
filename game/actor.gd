class_name Actor
## Lo común a todos los muñecos 3D: animarlos, teñirlos y saber cómo pelea cada clase.
## Look construye a los héroes y Foes a los enemigos.

## swings: [animación, segundo en que llega el golpe].
const _SWORD := {"sound": "golpe_espada",
	"swings": [["1H_Melee_Attack_Chop", 0.42], ["1H_Melee_Attack_Slice_Diagonal", 0.38], ["1H_Melee_Attack_Slice_Horizontal", 0.4]]}
const _DAGGERS := {"sound": "golpe_daga",
	"swings": [["Dualwield_Melee_Attack_Slice", 0.42], ["Dualwield_Melee_Attack_Chop", 0.45], ["1H_Melee_Attack_Slice_Horizontal", 0.4]]}
const _STAFF := {"sound": "golpe_magia", "swings": [["Spellcast_Shoot", 0.42]]}
## Las dos hachas de los pícaros orcos suenan a golpe pesado.
const _AXES := {"sound": "golpe_espada",
	"swings": [["Dualwield_Melee_Attack_Chop", 0.45], ["Dualwield_Melee_Attack_Slice", 0.42]]}


static func style(class_index: int, race: int) -> Dictionary:
	if class_index == 1 and race == Look.ORC:
		return _AXES
	return [_SWORD, _DAGGERS, _STAFF][class_index]


static func make(file: String, at: Vector3, turn: float) -> Node3D:
	var node: Node3D = Body.scene(file).instantiate()
	node.position = at
	node.rotation_degrees.y = turn
	return node


static func play(actor: Node3D, animation: String, loop := false, speed := 1.0) -> void:
	var player := player_of(actor)
	if not player or not player.has_animation(animation):
		push_warning("Falta la animación " + animation)
		return
	player.get_animation(animation).loop_mode = Animation.LOOP_LINEAR if loop else Animation.LOOP_NONE
	player.play(animation, 0.12, speed)


static func player_of(actor: Node3D) -> AnimationPlayer:
	return actor.find_child("AnimationPlayer", true, false) as AnimationPlayer


static func tint(actor: Node3D, color: Color) -> void:
	if color == Color.WHITE:
		return
	for mesh: MeshInstance3D in actor.find_children("*", "MeshInstance3D", true, false):
		for i in mesh.mesh.get_surface_count():
			var material := mesh.get_active_material(i).duplicate() as BaseMaterial3D
			if material:
				material.albedo_color = color
				mesh.set_surface_override_material(i, material)


## Capa de color encima del muñeco entero; null la quita.
static func overlay(actor: Node3D, material: Material) -> void:
	for mesh: MeshInstance3D in actor.find_children("*", "MeshInstance3D", true, false):
		mesh.material_overlay = material
