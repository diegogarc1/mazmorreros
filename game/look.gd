class_name Look
## El aspecto de cada héroe: rasgos que elige el jugador, y cara, cuerpo y ropa propios de cada raza.

const HUMAN := 0
const ORC := 1
const ELF := 2
const UNDEAD := 3

const SKINS := [
	[Color("f6cda9"), Color("e6ac80"), Color("c98a5c"), Color("a0663e"), Color("744526"), Color("4f2e1c")],
	[Color("7fae4c"), Color("5b8a3e"), Color("9db55a"), Color("4f7d6b"), Color("8a8f7a"), Color("b0693f")],
	[Color("fbe3cd"), Color("ecc4a0"), Color("c99468"), Color("8d6a9c"), Color("9fb4d6"), Color("6b4a34")],
	[Color("e9dcc3"), Color("c9d6c4"), Color("b7c4dc"), Color("8f8479"), Color("d6b4a6"), Color("5a5560")],
]
const HAIRS := [Color("2a1d1a"), Color("5f3a22"), Color("a14a22"), Color("e3b04b"), Color("f1ead8"), Color("8d97a8"), Color("c23b52"), Color("4fb3a5"), Color("7d5cc9")]
const STYLES := ["Al ras", "Corto", "Melena", "Coleta", "Cresta", "Moño", "Trenzas", "Rizos", "Largo"]
const DETAILS := [
	["Nada", "Barba", "Perilla", "Bigote", "Cicatriz"],
	["Nada", "Barba", "Pintura", "Aro", "Cicatriz"],
	["Nada", "Marcas", "Perilla", "Pecas", "Gema"],
	["Nada", "Grieta", "Runas", "Parche", "Vendas"],
]
## Ropa: el primer conjunto es el de su pueblo; los demás cambian los colores principales.
const OUTFITS := ["De mi pueblo", "Carmesí", "Océano", "Bosque", "Arena", "Noche", "Ciruela"]
const DYES := [{},
	{"main": Color("a8323a"), "second": Color("e06a4e"), "cape": Color("5c1a28"), "trim": Color("f0d9a8")},
	{"main": Color("2f6fa8"), "second": Color("62b5dd"), "cape": Color("1c3f6e"), "trim": Color("e6eef5")},
	{"main": Color("3f7a42"), "second": Color("8fc25a"), "cape": Color("24502f"), "trim": Color("e8dcae")},
	{"main": Color("c99a4e"), "second": Color("efd08a"), "cape": Color("8a5a2c"), "trim": Color("6b3f24")},
	{"main": Color("34323f"), "second": Color("5b5870"), "cape": Color("1d1b26"), "trim": Color("b9bccb")},
	{"main": Color("6d3f8f"), "second": Color("b07bd0"), "cape": Color("3e2160"), "trim": Color("f2c14e")},
]
## Colores de cada pueblo por clase.
const HOME := [
	[{"main": Color("9fb0bd"), "second": Color("c22f35"), "cape": Color("b8292f"), "trim": Color("f2c14e"), "leather": Color("8a5233")},
		{"main": Color("2e4a66"), "second": Color("4f86b8"), "cape": Color("233a52"), "trim": Color("c9d3da"), "leather": Color("8a5233")},
		{"main": Color("5d589c"), "second": Color("de7a34"), "cape": Color("a8245f"), "trim": Color("b6c5cf"), "leather": Color("8a5233")}],
	[{"main": Color("565b63"), "second": Color("b1452a"), "cape": Color("7a2718"), "trim": Color("efe3c4"), "leather": Color("5b3521")},
		{"main": Color("8a5a38"), "second": Color("b1452a"), "cape": Color("4b3226"), "trim": Color("efe3c4"), "leather": Color("6b3f28")},
		{"main": Color("8c5a2c"), "second": Color("c9502c"), "cape": Color("4b3a2f"), "trim": Color("efe3c4"), "leather": Color("4a2f20")}],
	[{"main": Color("eef1ee"), "second": Color("3f9a6c"), "cape": Color("2f8f63"), "trim": Color("e8bd55"), "leather": Color("b98d4a")},
		{"main": Color("47733a"), "second": Color("8fc25a"), "cape": Color("355c31"), "trim": Color("e8bd55"), "leather": Color("a5794a")},
		{"main": Color("6fb0cf"), "second": Color("e8bd55"), "cape": Color("e3ecf4"), "trim": Color("f6f4ea"), "leather": Color("b98d4a")}],
	[{"main": Color("7d8a88"), "second": Color("4d8f86"), "cape": Color("3b2a5c"), "trim": Color("b9c7c0"), "leather": Color("6b4a3a")},
		{"main": Color("7c2b44"), "second": Color("a83b55"), "cape": Color("5a1f36"), "trim": Color("9aa0a4"), "leather": Color("6b5a4c")},
		{"main": Color("4a2f6e"), "second": Color("6fd3a8"), "cape": Color("2c1c46"), "trim": Color("9aa0a4"), "leather": Color("6b5a4c")}],
]
const HAT_NAMES := ["Yelmo", "Capucha", "Sombrero"]
const MAX_NAME := 14

const _KNIGHT := "heroes/Knight"
const _ROGUE := "heroes/Rogue"
const _HOOD := "heroes/Rogue_Hooded"
const _MAGE := "heroes/Mage"
const _BARB := "heroes/Barbarian"


## Rasgos guardados del personaje, completados con los de siempre de su raza, clase y sexo.
static func of(character: Dictionary) -> Dictionary:
	var race := int(character.get("race", 0))
	var sex := int(character.get("sex", 0))
	var look := {
		"skin": [[1, 2], [1, 0], [0, 1], [0, 0]][race][sex],
		"hair": [[1, 2], [5, 4], [2, 8], [0, 6]][race][sex],
		"color": [[1, 2], [0, 6], [3, 4], [7, 8]][race][sex],
		"detail": 0, "outfit": 0,
		"hat": 1 if race == UNDEAD or int(character.get("class", 0)) == 2 else 0,
	}
	if race == HUMAN and sex == 0 and int(character.get("class", 0)) == 2:
		look.detail = 1
	var saved: Dictionary = character.get("look", {})
	for key in look:
		if saved.has(key):
			look[key] = int(saved[key])
	return look


static func name_of(character: Dictionary) -> String:
	var given := String(character.get("name", "")).strip_edges()
	return given if given != "" else "%s %s" % [Rules.RACES[int(character.race)], Rules.CLASSES[int(character["class"])]]


## Construye al héroe. gear: calidad (0 a 3) de su arma, armadura y amuleto.
static func build(character: Dictionary, gear: Array) -> Node3D:
	var race := int(character.get("race", 0))
	var job := int(character.get("class", 0))
	var female := int(character.get("sex", 0)) == 1
	var look := of(character)
	var dye: Dictionary = HOME[race][job].duplicate()
	dye.merge(DYES[look.outfit], true)
	if job == 0 and look.outfit > 0:  # La armadura sigue siendo de metal: el tinte va en telas y capa.
		dye.second = dye.main
		dye.main = HOME[race][0].main
	var body := Body.new([_KNIGHT, _ROGUE, _MAGE][job])
	var skin: Color = SKINS[race][look.skin]
	var hair: Color = HAIRS[look.color]
	if race == UNDEAD:
		_dress_undead(body, job, dye, skin, female, look.hair)
	else:
		_dress(body, race, job, dye, skin, female)
		_face(body, race, female, skin, hair, look.hair, look.hat == 1, job)
	_hair(body, race, look.hair, hair, look.hat == 1 and not (race == ELF and job != 1))
	_detail(body, race, look.detail, hair, skin)
	if look.hat == 1:
		_hat(body, race, job, dye)
	_arm(body, race, job, gear, dye)
	body.node.scale = [Vector3.ONE, Vector3(1.13, 1.08, 1.13), Vector3(0.97, 1.1, 0.97), Vector3(0.98, 1.0, 0.98)][race] * (0.95 if female else 1.0)
	return body.node


## --- Cuerpo ---

static func _torso(race: int, female: bool) -> Callable:
	return func(point: Vector3) -> Vector3:
		if race == ORC and point.y < 1.4:
			var bulk := 0.08 + 0.2 * smoothstep(0.55, 1.15, point.y)
			if female:
				bulk *= 0.5
			point.x *= 1.0 + bulk
			point.z *= 1.0 + bulk * 0.7
		elif race == ELF:
			point.x *= 0.9
			point.z *= 0.86
		if female:
			var waist := exp(-pow((point.y - 0.82) / 0.13, 2))
			var hips := exp(-pow((point.y - 0.52) / 0.14, 2))
			point.x *= 1.0 - 0.17 * waist + 0.1 * hips - 0.09 * smoothstep(0.98, 1.2, point.y)
			point.z *= 1.0 - 0.12 * waist + 0.06 * hips
			if point.z > 0.0:
				point.z += 0.05 * exp(-pow((point.y - 1.03) / 0.1, 2))
		return point


static func _limb(race: int, female: bool) -> Callable:
	var thick := 1.0
	if race == ORC:
		thick = 1.14 if female else 1.32
	elif race == ELF:
		thick = 0.82
	elif female:
		thick = 0.88
	return func(point: Vector3) -> Vector3:
		return Vector3(point.x, 1.1 + (point.y - 1.1) * thick, point.z * thick)


static func _dress(body: Body, race: int, job: int, dye: Dictionary, skin: Color, female: bool) -> void:
	var torso := {"shape": _torso(race, female)}
	var limb := {"shape": _limb(race, female)}
	var dark: Color = dye.main.darkened(0.45)
	var knight := {3: dye.main, 7: dye.main.lightened(0.15), 10: dye.main, 4: dark, 15: dark, 8: dye.second, 18: dye.cape, 9: dye.trim, 12: dye.trim, 5: dye.leather.lightened(0.15), 6: dye.leather, 13: dye.leather}
	var rogue := {8: dye.main, 9: dye.second, 17: dye.cape, 5: dye.leather.lightened(0.15), 6: dye.leather, 15: dye.leather.darkened(0.45), 21: dye.leather.darkened(0.1), 19: dye.leather.darkened(0.2), 0: dye.leather}
	var mage := {8: dye.main, 9: dye.main, 15: dark, 3: dye.trim, 4: dye.trim, 5: dye.second, 10: dye.cape, 23: skin, 19: dye.leather.darkened(0.1)}
	var fur := dye.cape as Color
	var barbarian := {8: dye.main, 9: skin, 10: dye.trim, 6: dye.leather, 7: fur, 23: fur, 15: fur.lightened(0.1), 19: dye.leather.darkened(0.25)}
	if job == 0:
		_pieces(body, _KNIGHT, "Knight_", ["Body"], knight, torso)
		_pieces(body, _KNIGHT, "Knight_", ["LegLeft", "LegRight"], knight)
		if race == ORC:  # Brazos al aire: bastante tiene con cargarlos.
			_pieces(body, _BARB, "Barbarian_", ["ArmLeft", "ArmRight"], barbarian, limb)
		else:
			_pieces(body, _KNIGHT, "Knight_", ["ArmLeft", "ArmRight"], knight, limb)
		body.hang(_KNIGHT, "Knight_Cape", "chest", knight)
	elif job == 1 and race == ORC:
		_pieces(body, _BARB, "Barbarian_", ["Body"], barbarian, torso)
		_pieces(body, _BARB, "Barbarian_", ["LegLeft", "LegRight"], barbarian)
		_pieces(body, _BARB, "Barbarian_", ["ArmLeft", "ArmRight"], barbarian, limb)
	elif job == 1:
		_pieces(body, _ROGUE, "Rogue_", ["Body"], rogue, torso)
		_pieces(body, _ROGUE, "Rogue_", ["LegLeft", "LegRight"], rogue)
		_pieces(body, _ROGUE, "Rogue_", ["ArmLeft", "ArmRight"], rogue, limb)
		body.hang(_ROGUE, "Rogue_Cape", "chest", rogue)
	else:
		_pieces(body, _MAGE, "Mage_", ["Body"], mage, torso)
		_pieces(body, _MAGE, "Mage_", ["LegLeft", "LegRight"], mage)
		_pieces(body, _MAGE, "Mage_", ["ArmLeft", "ArmRight"], mage, limb)
		body.hang(_MAGE, "Mage_Cape", "chest", mage)

	if race == ORC:
		if job == 0:  # Púas en los hombros.
			for side in [-1, 1]:
				body.carve("chest", Body.ball(0.2, 7, 3), dye.main, Vector3(0.36 * side, 0.2, 0), Vector3.ZERO, Vector3(1, 0.75, 1))
				body.carve("chest", Body.cone(0.08, 0.34, 5), dye.trim, Vector3(0.42 * side, 0.4, 0), Vector3(0, 0, -28 * side))
		elif job == 2:  # Collar de colmillos.
			for i in 7:
				var angle := lerpf(-0.95, 0.95, i / 6.0)
				body.carve("chest", Body.cone(0.045, 0.16, 4), dye.trim, Vector3(sin(angle) * 0.36, 0.1 - 0.12 * cos(angle), cos(angle) * 0.36), Vector3(180, 0, 0))
	elif race == ELF:  # Hombreras de hoja.
		for side in [-1, 1]:
			for i in 2:
				body.carve("chest", Body.cone(0.13, 0.42 - 0.1 * i, 4), dye.trim if i == 0 else dye.second, Vector3((0.36 + 0.02 * i) * side, 0.24 - 0.07 * i, 0), Vector3(0, 0, -68 * side - 18 * i * side), Vector3(1, 1, 0.55))


static func _dress_undead(body: Body, job: int, dye: Dictionary, bone: Color, female: bool, style: int) -> void:
	var kind: String = ["Warrior", "Rogue", "Mage"][job]
	var model := "skeletons/Skeleton_" + kind
	var part := "Skeleton_%s_" % kind
	var colors := {8 + 1: bone, 8 + 2: bone, 16: bone, 18: dye.main, 15: dye.main, 17: dye.second.darkened(0.2)}
	if job == 0:
		colors = {9: bone, 10: bone, 16: bone, 3: dye.main, 4: dye.main.darkened(0.3), 18: dye.second, 15: dye.second}
	var how := {"shape": func(point: Vector3) -> Vector3:
		if female:
			point.x *= 1.0 - 0.14 * exp(-pow((point.y - 0.84) / 0.14, 2))
		return point}
	_pieces(body, model, part, ["ArmLeft", "ArmRight", "LegLeft", "LegRight", "Jaw"], colors)
	body.wear(model, part + ("Skull" if job == 2 else "Head"), colors, {"shape": _scalp(style)})
	var soul: Color = [Color("7dffd8"), Color("ffb347"), Color("c9a0ff")][job]
	body.wear(model, part + "Eyes", {31: Color(soul, 1.0)}, {"glow": soul, "shine": 1.2})
	_pieces(body, model, part, ["Body"], colors, how)
	if job == 0:
		body.hang(_KNIGHT, "Knight_Cape", "chest", {8: dye.cape, 18: dye.cape})
	else:
		body.hang("skeletons/Skeleton_Rogue", "Skeleton_Rogue_Cape", "chest", {18: dye.cape, 15: dye.cape, 17: dye.cape})


static func _pieces(body: Body, model: String, prefix: String, parts: Array, colors: Dictionary, how := {}) -> void:
	for part in parts:
		body.wear(model, prefix + part, colors, how)


## --- Cara y pelo ---

static func _face(body: Body, race: int, female: bool, skin: Color, hair: Color, style: int, hat: bool, job: int) -> void:
	# Los modelos traen dos caras: cejas gruesas (Barbarian) o finas (Rogue). El pelo se añade aparte.
	var brows := race == ORC or not female
	var scalp := _scalp(style)
	if brows:
		body.wear(_KNIGHT, "Knight_Head", {0: skin, 1: hair.darkened(0.2)}, {"cut": func(c): return _is_hair(c), "shape": scalp})
		body.wear(_BARB, "Barbarian_Head", {0: skin}, {"hide": [1, 2], "shape": func(p): return scalp.call(Vector3(p.x * 0.985, p.y, p.z * 0.985 if p.z > 0.0 else p.z))})
	else:
		body.wear(_ROGUE, "Rogue_Head", {0: skin, 1: hair.darkened(0.2)}, {"hide": [3], "cut": func(c): return _is_hair(c), "shape": scalp})
		body.wear(_BARB, "Barbarian_Head", {0: skin}, {"hide": [1, 2], "shape": func(p): return scalp.call(Vector3(p.x * 0.985, p.y, p.z * 0.97 if p.z > 0.0 else p.z))})
	if female:
		for side in [-1, 1]:
			for i in 2:
				body.carve("head", Body.cone(0.02, 0.11, 4), Color("151c1e"), Vector3((0.27 + 0.03 * i) * side, 0.45 - 0.05 * i, 0.46), Vector3(20, 0, (-50 - 22 * i) * side))
		body.carve("head", Body.ball(0.055, 6, 3), Color("c4564e") if race != ORC else Color("7a3b46"), Vector3(0, 0.175, 0.5), Vector3.ZERO, Vector3(1.35, 0.5, 0.4))
	if race == ORC:
		var jaw := 0.82 if female else 1.0
		body.carve("head", Body.ball(0.25, 8, 4), skin, Vector3(0, 0.12, 0.3), Vector3.ZERO, Vector3(1.5 * jaw, 0.72 * jaw, 0.98))
		if not female:
			body.carve("head", Body.ball(0.2, 8, 4), skin.darkened(0.12), Vector3(0, 0.53, 0.37), Vector3.ZERO, Vector3(1.85, 0.4, 0.75))
		for side in [-1, 1]:
			body.carve("head", Body.cone(0.05, 0.14 if female else 0.23, 5), Color("f4ead0"), Vector3(0.16 * side * jaw, 0.2 if female else 0.23, 0.5), Vector3(-8, 0, -8 * side))
			body.carve("head", Body.cone(0.12, 0.38, 5), skin, Vector3(0.61 * side, 0.4, 0), Vector3(0, 0, -80 * side), Vector3(1, 1, 0.45))
			if female:
				body.carve("head", Body.ring(0.04, 0.06, 8), Color("f2c14e"), Vector3(0.66 * side, 0.29, 0.02), Vector3(90, 0, 0))
	elif race == ELF:
		for side in [-1, 1]:
			body.carve("head", Body.cone(0.11, 0.56, 5), skin, Vector3(0.66 * side, 0.5, -0.06), Vector3(-18, 0, -60 * side), Vector3(1, 1, 0.42))


## Encoge el cráneo bajo las melenas para que no asome la calva entre mechones.
static func _scalp(style: int) -> Callable:
	if style not in [2, 3, 6, 8]:
		return func(point): return point
	return func(point: Vector3) -> Vector3:
		var under := smoothstep(1.66, 1.86, point.y - maxf(point.z, 0.0) * 0.12)
		return point.lerp(Vector3(point.x * 0.86, 1.6 + (point.y - 1.6) * 0.86, point.z * 0.86), under)


## Separa el pelo de las cejas, que en los modelos comparten color.
static func _is_hair(center: Vector3) -> bool:
	return not (center.z > 0.33 and center.y < 1.86 and center.y > 1.3 and absf(center.x) < 0.42)


static func _hair(body: Body, race: int, style: int, color: Color, covered: bool) -> void:
	var under := func(center: Vector3) -> bool: return covered and center.y > 1.74
	var bald_skull := race == UNDEAD
	match style:
		1:
			body.wear(_KNIGHT, "Knight_Head", {1: color}, {"hide": [0, 2], "cut": func(c): return not _is_hair(c) or under.call(c)})
		2:
			body.wear(_ROGUE, "Rogue_Head", {1: color}, {"hide": [0, 2, 3], "cut": func(c): return not _hair_line(c) or under.call(c)})
		3:
			body.wear(_MAGE, "Mage_Head", {1: color, 9: UI.AMBER}, {"hide": [0, 2], "cut": func(c): return not _hair_line(c) or under.call(c)})
		4:
			if not covered:
				for i in 7:
					var angle := -0.7 + i * 0.4
					body.carve("head", Body.cone(0.12, 0.44 - 0.03 * absi(i - 2), 5), color, Vector3(0, 0.44 + 0.62 * cos(angle), -0.56 * sin(angle)), Vector3(-rad_to_deg(angle), 0, 0), Vector3(0.55, 1, 1.5))
		5:
			if not covered:
				body.carve("head", Body.ball(0.5, 10, 5), color, Vector3(0, 0.62, -0.06), Vector3(-14, 0, 0), Vector3(0.98, 0.72, 0.94))
				body.carve("head", Body.cone(0.12, 0.14, 6, 0.09), Color("a5432b"), Vector3(0, 1.0, -0.16), Vector3(-25, 0, 0))
				body.carve("head", Body.ball(0.2, 7, 4), color, Vector3(0, 1.17, -0.24), Vector3(-25, 0, 0), Vector3(1, 1.15, 1))
		6:
			body.wear(_MAGE, "Mage_Head", {1: color}, {"hide": [0, 2, 8, 9, 16, 17], "cut": func(c): return not _hair_line(c) or under.call(c) or c.z < -0.52})
			for side in [-1, 1]:
				for i in 4:
					body.carve("head", Body.ball(0.115 - 0.012 * i, 6, 3), color, Vector3((0.45 + 0.015 * i) * side, 0.16 - 0.17 * i, 0.14), Vector3(0, 0, 0), Vector3(1, 1.05, 0.95))
				body.carve("head", Body.cone(0.09, 0.05, 6, 0.07), UI.AMBER, Vector3(0.5 * side, -0.46, 0.14))
				body.carve("head", Body.cone(0.02, 0.15, 5, 0.075), color, Vector3(0.5 * side, -0.54, 0.14))
		7:
			var rows := [[0.98, 0.0, 1], [0.86, 0.34, 6], [0.62, 0.5, 9], [0.36, 0.5, 8]]
			for r in rows.size():
				if covered and r < 2:
					continue
				for i in rows[r][2]:
					var angle: float = TAU * i / rows[r][2] + r * 0.4
					var spot := Vector3(sin(angle) * rows[r][1], rows[r][0], cos(angle) * rows[r][1] - 0.08)
					if spot.z > 0.24 and spot.y < 0.8:
						continue
					body.carve("head", Body.ball(0.2, 6, 3), color.lightened(0.05 * (i % 2)), spot)
		8:
			body.wear(_MAGE, "Mage_Head", {1: color}, {"hide": [0, 2, 8, 9, 16, 17], "cut": func(c): return not _hair_line(c) or under.call(c) or c.z < -0.52})
			body.carve("head", Body.ball(0.45, 10, 6), color, Vector3(0, 0.02, -0.27), Vector3(6, 0, 0), Vector3(1.05, 1.6, 0.42))
			for side in [-1, 1]:
				body.carve("head", Body.cone(0.12, 0.72, 6, 0.05), color, Vector3(0.44 * side, 0.02, 0.1), Vector3(180, 0, 0), Vector3(0.8, 1, 1.2))
	if bald_skull and style in [1, 2, 3, 6, 8] and not covered:
		# El cráneo es más estrecho que una cabeza: un casquete evita huecos.
		body.carve("head", Body.ball(0.44, 10, 5), color.darkened(0.1), Vector3(0, 0.6, -0.1), Vector3(-16, 0, 0), Vector3(1, 0.82, 0.95))


static func _hair_line(center: Vector3) -> bool:
	return not (center.z > 0.36 and center.y > 1.55 and center.y < 1.78 and absf(center.x) < 0.36)


static func _detail(body: Body, race: int, detail: int, hair: Color, skin: Color) -> void:
	var name: String = DETAILS[race][detail]
	match name:
		"Barba":
			body.wear(_BARB, "Barbarian_Head", {1: hair}, {"hide": [0, 2], "cut": func(c): return c.y > 1.56, "shape": func(p): return Vector3(p.x, p.y, p.z + (0.06 if race == ORC else 0.0))})
		"Perilla":
			body.carve("head", Body.cone(0.11, 0.3, 6), hair, Vector3(0, -0.02, 0.44), Vector3(172, 0, 0), Vector3(1, 1, 0.7))
		"Bigote":
			for side in [-1, 1]:
				body.carve("head", Body.cone(0.06, 0.26, 5), hair, Vector3(0.12 * side, 0.21, 0.51), Vector3(0, 0, -104 * side), Vector3(1, 1, 0.6))
		"Cicatriz":
			body.carve("head", Body.block(0.035, 0.3, 0.03), skin.lerp(Color("8f2f2a"), 0.6), Vector3(0.2, 0.36, 0.475), Vector3(-6, 14, 12))
		"Pintura":
			for side in [-1, 1]:
				for i in 2:
					body.carve("head", Body.block(0.2, 0.05, 0.03), Color("b8322a"), Vector3(0.33 * side, 0.27 - 0.09 * i, 0.42), Vector3(0, 32 * side, 10 * side))
		"Aro":
			body.carve("head", Body.ring(0.055, 0.08, 10), Color("f2c14e"), Vector3(0, 0.27, 0.57), Vector3(80, 0, 0))
		"Marcas":
			for side in [-1, 1]:
				body.carve("head", Body.moon(0.09, 0.05, 0.02), Color("8fe3ff"), Vector3(0.3 * side, 0.27, 0.45), Vector3(0, 30 * side, 90 * side), Vector3.ONE, true)
		"Pecas":
			for side in [-1, 1]:
				for i in 3:
					body.carve("head", Body.ball(0.016, 4, 2), skin.darkened(0.35), Vector3((0.2 + 0.05 * i) * side, 0.28 - 0.035 * (i % 2), 0.485 - 0.02 * i))
		"Gema":
			body.carve("head", Body.ball(0.055, 4, 2), Color("58e0c0"), Vector3(0, 0.6, 0.47), Vector3.ZERO, Vector3(0.8, 1.4, 0.6), true)
		"Grieta":
			for i in 4:
				body.carve("head", Body.block(0.03, 0.14, 0.05), Color("2a1f2b"), Vector3(0.16 + 0.04 * (i % 2), 0.86 - 0.09 * i, 0.24 + 0.05 * i), Vector3(-35, 10, 28 if i % 2 == 0 else -28))
		"Runas":
			for i in 3:
				body.carve("head", Body.ring(0.03, 0.05, 4), Color("7dffd8"), Vector3(-0.16 + 0.16 * i, 0.68, 0.36 - 0.03 * absi(i - 1)), Vector3(65, 0, 45), Vector3.ONE, true)
		"Parche":
			body.carve("head", Body.cone(0.13, 0.04, 8, 0.13), Color("1d1a20"), Vector3(0.18, 0.4, 0.4), Vector3(80, 0, 0))
			body.carve("head", Body.ring(0.44, 0.465, 14), Color("1d1a20"), Vector3(0, 0.52, -0.02), Vector3(12, 0, 14))
		"Vendas":
			for i in 3:
				body.carve("head", Body.ring(0.41 - 0.02 * i, 0.47 - 0.02 * i, 12), Color("d9cfb8").darkened(0.06 * i), Vector3(0, 0.62 + 0.12 * i, -0.02), Vector3(8 - 9 * i, 0, 6 * (i - 1)), Vector3(1, 1.4, 1))


## --- Cabeza cubierta, armas y equipo ---

static func _hat(body: Body, race: int, job: int, dye: Dictionary) -> void:
	var dark: Color = dye.main.darkened(0.35)
	if race == UNDEAD:
		var kind: String = ["Warrior", "Rogue", "Mage"][job]
		body.hang("skeletons/Skeleton_" + kind, "Skeleton_%s_%s" % [kind, ["Helmet", "Hood", "Hat"][job]], "head",
			[{3: dye.main, 4: dark, 18: dye.second, 15: dye.second}, {18: dye.main, 15: dye.main, 17: dark}, {18: dye.main, 6: dye.second, 21: dye.second}][job])
	elif race == ELF and job != 1:
		var gold: Color = dye.trim if job == 0 else dye.second
		body.carve("head", Body.ring(0.5, 0.55, 14), gold, Vector3(0, 0.63, -0.02), Vector3(8, 0, 0))
		if job == 0:
			for side in [-1, 1]:  # Alas en las sienes.
				for i in 3:
					body.carve("head", Body.cone(0.07, 0.42 - 0.09 * i, 4), gold.lightened(0.1 * i), Vector3(0.55 * side, 0.82 - 0.1 * i, -0.1 - 0.06 * i), Vector3(-26 - 14 * i, 0, -14 * side), Vector3(0.5, 1, 1.4))
			body.carve("head", Body.cone(0.1, 0.34, 4), gold, Vector3(0, 0.76, 0.48), Vector3(-10, 0, 0), Vector3(1, 1, 0.4))
		else:
			body.carve("head", Body.moon(0.24, 0.11), gold, Vector3(0, 0.92, 0.45), Vector3(-8, 0, 0))
		body.carve("head", Body.ball(0.06, 4, 2), Color("58e0c0"), Vector3(0, 0.63, 0.54), Vector3.ZERO, Vector3(1, 1.4, 0.8), true)
	elif job == 0 and race == HUMAN:
		body.hang(_KNIGHT, "Knight_Helmet", "head", {3: dye.main, 7: dye.main.lightened(0.15), 10: dye.main, 4: dark})
	elif job == 0:
		body.hang("skeletons/Skeleton_Warrior", "Skeleton_Warrior_Helmet", "head", {3: dye.main, 4: dark, 18: dye.second, 15: dye.second}, {"scale": 1.02})
	elif job == 1 and race == ORC:  # Pañuelo de saqueador.
		body.carve("head", Body.ball(0.54, 10, 5), dye.second, Vector3(0, 0.62, -0.04), Vector3(-10, 0, 0), Vector3(1.0, 0.75, 0.98))
		for side in [-1, 1]:
			body.carve("head", Body.cone(0.09, 0.4, 4), dye.second.darkened(0.15), Vector3(0.1 * side, 0.42, -0.6), Vector3(200, 0, 22 * side), Vector3(1, 1, 0.4))
	elif job == 1:
		body.wear(_HOOD, "Rogue_Head_Hooded", {9: dye.second.lerp(dye.main, 0.5)}, {"hide": [0, 1, 2]})
	elif race == ORC:  # Cabeza de oso del chamán.
		body.hang(_BARB, "Barbarian_Hat", "head", {7: Color("6b5444"), 10: dye.trim})
	else:
		body.hang(_MAGE, "Mage_Hat", "head", {8: dye.main, 9: dye.main, 5: dye.second, 3: dye.trim})


static func _arm(body: Body, race: int, job: int, gear: Array, dye: Dictionary) -> void:
	var weapon := {}
	if gear[0] >= 2:
		weapon = {"glow": UI.RARITY[gear[0]], "shine": 0.4 if gear[0] == 2 else 0.6}
	var armor := {}
	if gear[1] >= 2:
		armor = {"glow": UI.RARITY[gear[1]], "shine": 0.18 if gear[1] == 2 else 0.3}
	var gold := {3: Color("f0d27a"), 7: Color("f0d27a")}
	match job:
		0:
			if race == ORC:
				body.hang(_BARB, "1H_Axe", "handslot.r", {}, weapon)
			else:
				body.hang(_KNIGHT, "1H_Sword", "handslot.r", gold if race == ELF else {}, weapon)
			if gear[1] > 0:
				var shield: Array = [[_KNIGHT, "Badge_Shield"], [_BARB, "Barbarian_Round_Shield"], [_KNIGHT, "Round_Shield"], [_KNIGHT, "Spike_Shield"]][race]
				body.hang(shield[0], shield[1], "handslot.l", {} if race != ELF else {3: dye.main, 7: dye.main, 10: dye.main, 5: dye.second, 6: dye.second}, armor)
		1:
			if race == ORC:
				body.hang(_BARB, "1H_Axe", "handslot.r", {}, weapon)
				body.hang(_BARB, "1H_Axe_Offhand", "handslot.l", {}, weapon)
			else:
				var colors: Dictionary = gold if race == ELF else ({3: Color("b7a6d9")} if race == UNDEAD else {})
				body.hang(_ROGUE, "Knife", "handslot.r", colors, weapon)
				body.hang(_ROGUE, "Knife_Offhand", "handslot.l", colors, weapon)
		2:
			body.hang(_MAGE, "2H_Staff", "handslot.r", {}, weapon)
			var top := Vector3(0, 1.38, 0)
			if race == ORC:
				for side in [-1, 1]:
					body.carve("handslot.r", Body.cone(0.06, 0.42, 5), dye.trim, top + Vector3(0.2 * side, -0.05, 0), Vector3(0, 0, -32 * side))
			elif race == ELF:
				body.carve("handslot.r", Body.moon(0.3, 0.12), dye.second, top + Vector3(0, 0.02, 0))
			elif race == UNDEAD:
				body.hang("skeletons/Skeleton_Mage", "Skeleton_Mage_Skull", "handslot.r", {}, {"scale": 0.42, "move": Vector3(0, 0.72, 0)})
				body.hang(_MAGE, "Spellbook_open", "handslot.l")
	if gear[1] > 0 and job != 0:
		for side in [-1, 1]:  # Hombreras: así también se nota la armadura de pícaros y magos.
			var pad := body.carve("chest", Body.ball(0.17, 6, 3), UI.RARITY[gear[1]].darkened(0.25) if gear[1] >= 2 else dye.leather.lightened(0.1), Vector3(0.33 * side, 0.21, 0), Vector3(0, 0, -20 * side), Vector3(1.05, 0.7, 1.1))
			if gear[1] == 3:
				body.carve("chest", Body.cone(0.07, 0.26, 4), UI.RARITY[3], pad.position + Vector3(0.06 * side, 0.16, 0), Vector3(0, 0, -24 * side), Vector3.ONE, true)
	if gear[2] > 0:
		body.node.add_child(_amulet(UI.RARITY[gear[2]]))


## Una gema pequeña que flota junto al héroe.
static func _amulet(color: Color) -> Node3D:
	var gem := MeshInstance3D.new()
	gem.mesh = Body.ball(0.09, 4, 2)
	gem.scale.y = 1.4
	gem.material_override = Fx.glowing(color)
	gem.position = Vector3(0.75, 1.75, 0.2)
	var turn := gem.create_tween().set_loops()
	turn.tween_property(gem, "rotation:y", TAU, 3.0).from(0.0)
	var bob := gem.create_tween().set_loops()
	bob.tween_property(gem, "position:y", 1.9, 1.1).set_trans(Tween.TRANS_SINE)
	bob.tween_property(gem, "position:y", 1.72, 1.1).set_trans(Tween.TRANS_SINE)
	return gem
