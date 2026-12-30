class_name Foes
## Los enemigos de la aventura. Cada uno tiene su propia silueta, y los jefes son únicos.

const _K := "heroes/Knight"
const _R := "heroes/Rogue"
const _H := "heroes/Rogue_Hooded"
const _M := "heroes/Mage"
const _B := "heroes/Barbarian"
const _MIN := "skeletons/Skeleton_Minion"
const _WAR := "skeletons/Skeleton_Warrior"
const _ROG := "skeletons/Skeleton_Rogue"
const _MAG := "skeletons/Skeleton_Mage"

const WOOD := Color("6b4a2f")
const IRON := Color("5c6470")
const GOLD := Color("e8b84a")
const BONE := Color("eadfc6")
const ICE := Color("a9e6ff")
const LACQUER := Color("a3242b")
const INK := Color("1d1a24")


## Construye al enemigo por su nombre corto. Devuelve un muñeco listo para animar.
static func build(look: String) -> Node3D:
	var b: Body
	match look:
		# --- Reino de Valdeluz ---
		"esqueleto":
			b = _bones(_MIN, "Minion", BONE, Color("8dff9a"), {6: Color("6b5a48"), 7: Color("5a4a3a")})
			b.carve("handslot.r", Body.cone(0.05, 0.9, 6, 0.06), BONE, Vector3(0, 0.35, 0))
			for x in [-0.07, 0.07]:
				b.carve("handslot.r", Body.ball(0.09, 6, 3), BONE, Vector3(x, 0.83, 0))
		"saqueatumbas":
			b = _bones(_ROG, "Rogue", Color("cbbf9f"), Color("ffd24a"), {7: Color("4e5a3c"), 18: Color("6d5a35"), 2: Color("39422e")})
			b.hang(_ROG, "Skeleton_Rogue_Hood", "head", {18: Color("5d6b43")})
			b.carve("chest", Body.ball(0.42, 7, 4), Color("8a6b45"), Vector3(0.05, 0.05, -0.55), Vector3(10, 0, 8), Vector3(1.1, 1.25, 0.9))
			b.carve("chest", Body.cone(0.12, 0.16, 6, 0.2), Color("6a4f31"), Vector3(0.05, 0.62, -0.5), Vector3(-12, 0, 0))
			b.carve("chest", Body.ball(0.1, 4, 2), GOLD, Vector3(0.1, 0.72, -0.48))
			b.hang(_R, "Knife", "handslot.r")
		"sepulturero":
			b = Body.new(_M)
			var coat := {8: Color("2b2f33"), 9: Color("2b2f33"), 15: Color("20262a"), 3: Color("7a6a3a"), 4: Color("3c4247"), 5: Color("5a3f28"), 18: Color("3c4247"), 16: BONE, 19: Color("2a2019"), 23: Color("8fae78")}
			_suit(b, _M, "Mage_", coat, _fat(0.22))
			b.hang(_M, "Mage_Cape", "chest", {10: Color("1f2326")})
			b.wear(_B, "Barbarian_Head", {0: Color("8fae78"), 2: Color("23301f")}, {"hide": [1]})
			_eyes(b, Color("d6ff7a"), 0.05)
			b.carve("head", Body.cone(0.95, 0.07, 10, 0.92), Color("1d2023"), Vector3(0, 0.72, 0), Vector3(-6, 0, 3))
			b.carve("head", Body.cone(0.52, 0.5, 8, 0.42), Color("1d2023"), Vector3(0, 0.98, -0.03), Vector3(-6, 0, 3))
			b.carve("head", Body.cone(0.535, 0.1, 8, 0.52), Color("7a6a3a"), Vector3(0, 0.8, -0.01), Vector3(-6, 0, 3))
			b.carve("handslot.r", Body.cone(0.05, 2.0, 6, 0.05), WOOD, Vector3(0, 0.45, 0))
			b.carve("handslot.r", Body.cone(0.3, 0.62, 4, 0.2), IRON.lightened(0.25), Vector3(0, 1.62, 0), Vector3(0, 45, 0), Vector3(1.1, 1, 0.22))
			_lantern(b, "hips", Vector3(0.52, 0.02, 0.12), Color("ffd27a"))
		"guerrero_oseo":
			b = _bones(_WAR, "Warrior", BONE, Color("ff9a5a"), {3: Color("7b8794")})
			b.hang(_WAR, "Skeleton_Warrior_Helmet", "head", {3: Color("7b8794"), 18: LACQUER})
			b.hang(_B, "1H_Axe", "handslot.r")
			b.hang(_K, "Round_Shield", "handslot.l")
		"caballero_dormido":
			b = Body.new(_K)
			_suit(b, _K, "Knight_", _plate(Color("66718c"), Color("3f5a86"), Color("c8cfdb")), _fat(0.12))
			b.wear(_K, "Knight_Head", {0: Color("d9a57a")}, {"hide": [1]})
			b.hang(_K, "Knight_Helmet", "head", {3: Color("66718c"), 7: Color("8c98b3")})
			b.carve("head", Body.cone(0.12, 0.5, 6), Color("3f5a86"), Vector3(0, 1.2, -0.3), Vector3(-50, 0, 0), Vector3(0.6, 1, 1.6))
			b.hang(_K, "1H_Sword", "handslot.r")
			b.hang(_K, "Spike_Shield", "handslot.l")
			_snore(b)
		"capitan_hueco":
			b = Body.new(_K)
			var bronze := Color("8a6238")
			_suit(b, _K, "Knight_", _plate(bronze, Color("9c2530"), Color("c99a55")), _broad(0.18))
			b.hang(_K, "Knight_Cape", "chest", {8: Color("9c2530")}, {"scale": 1.15})
			for side in [-1, 1]:
				b.carve("chest", Body.ball(0.27, 7, 3), bronze.lightened(0.1), Vector3(0.42 * side, 0.18, 0), Vector3(0, 0, -15 * side), Vector3(1.1, 0.8, 1.05))
				b.carve("head", Body.cone(0.11, 0.5, 6), BONE, Vector3(0.6 * side, 0.92, 0), Vector3(0, 0, -42 * side))
				b.carve("head", Body.cone(0.075, 0.34, 6), BONE.darkened(0.15), Vector3(0.79 * side, 1.18, 0), Vector3(0, 0, -5 * side))
			# No hay cabeza: el yelmo flota sobre un fuego azul.
			b.hang(_K, "Knight_Helmet", "head", {3: bronze, 7: bronze.lightened(0.2)}, {"move": Vector3(0, 0.16, 0)})
			_flame(b, "head", Vector3(0, 0.28, 0), Color("4fb4ff"), 0.44)
			_eyes(b, Color("bfeaff"), 0.07, 0.56, 0.42)
			b.hang(_K, "2H_Sword", "handslot.r", {11: Color("b9a68a")}, {"scale": 0.82})
		"aprendiz":
			b = Body.new(_M)
			_suit(b, _M, "Mage_", {8: Color("7a5aa8"), 9: Color("7a5aa8"), 5: Color("e0c04a"), 15: Color("4b356e"), 3: Color("e0c04a"), 4: Color("e6e0f0"), 23: Color("e8b48c")})
			b.wear(_R, "Rogue_Head", {0: Color("e8b48c"), 1: Color("c98a3a")})
			b.hang(_M, "Mage_Hat", "head", {9: Color("7a5aa8"), 5: Color("e0c04a")}, {"scale": 1.18, "move": Vector3(0, -0.1, 0.06), "turn": Vector3(10, 0, 8)})
			b.hang(_M, "1H_Wand", "handslot.r")
			b.hang(_M, "Spellbook_open", "handslot.l")
			_snore(b)
		"golem":
			b = Body.new(_B)
			var stone := Color("6d6880")
			var dark := Color("4a4560")
			_suit(b, _B, "Barbarian_", _all(stone, {6: dark, 15: dark, 10: Color("807b96"), 3: Color("b07bff")}), _broad(0.3), 1.45)
			b.carve("head", Body.block(0.86, 0.78, 0.8), stone, Vector3(0, 0.38, 0.02))
			b.carve("head", Body.block(1.0, 0.2, 0.92), dark, Vector3(0, 0.66, 0.05))
			b.carve("head", Body.block(0.6, 0.18, 0.2), dark, Vector3(0, 0.12, 0.38))
			_eyes(b, Color("c58bff"), 0.09, 0.42, 0.44)
			for side in [-1, 1]:
				b.carve("chest", Body.block(0.5, 0.42, 0.52), stone.lightened(0.08), Vector3(0.52 * side, 0.2, 0), Vector3(0, 12 * side, -10 * side))
				b.carve("hand" + (".l" if side == 1 else ".r"), Body.block(0.46, 0.46, 0.46), dark, Vector3(0, 0.12, 0), Vector3(0, 20, 0))
				b.carve("chest", Body.cone(0.1, 0.4, 5), Color("b07bff"), Vector3(0.5 * side, 0.52, -0.08), Vector3(-10, 0, -14 * side), Vector3.ONE, true)
			b.carve("chest", Body.ring(0.12, 0.17, 6), Color("c58bff"), Vector3(0, -0.02, 0.48), Vector3(80, 0, 0), Vector3.ONE, true)
		"nigromante":
			b = _bones(_MAG, "Mage", BONE, Color("c98bff"), {18: Color("6e1f3c"), 7: Color("4a1730"), 21: Color("3a1228"), 17: Color("7a3fb0"), 3: GOLD})
			b.hang(_MAG, "Skeleton_Mage_Hat", "head", {18: Color("6e1f3c"), 6: GOLD, 19: GOLD}, {"scale": 1.15})
			b.hang(_ROG, "Skeleton_Rogue_Cape", "chest", {18: Color("4a1730")}, {"scale": 1.2})
			b.hang(_M, "2H_Staff", "handslot.r", {}, {"glow": Color("a04cff"), "shine": 0.5})
			var circle := Node3D.new()  # Tres calaveras dan vueltas a su alrededor.
			circle.position.y = 1.55
			b.node.add_child(circle)
			for i in 3:
				var angle := TAU * i / 3.0
				var skull := b.hang(_MAG, "Skeleton_Mage_Skull", "head", {9: Color("d9ccff")}, {"glow": Color("a04cff"), "shine": 0.35})
				skull.get_parent().remove_child(skull)
				skull.scale = Vector3.ONE * 0.42
				skull.position = Vector3(cos(angle) * 1.25, -0.72, sin(angle) * 1.25)
				circle.add_child(skull)
			circle.create_tween().set_loops().tween_property(circle, "rotation:y", TAU, 7.0).from(0.0)
		# --- Fiordos de Hielamar ---
		"draugr":
			b = _bones(_MIN, "Minion", Color("9fc3e0"), Color("7fe9ff"), {6: Color("44566b"), 7: Color("33445a"), 3: Color("6f8296")})
			b.wear(_MIN, "Skeleton_Minion_Cloak", {5: Color("3c5675")})
			_ice(b, "chest", Vector3(0.36, 0.22, -0.05), 3, 0.34)
			_ice(b, "head", Vector3(0.02, 0.86, -0.1), 4, 0.3)
			b.hang(_K, "1H_Sword", "handslot.r", {11: Color("8fb6cf")})
		"saqueador":
			b = Body.new(_B)
			_suit(b, _B, "Barbarian_", _furs(Color("7a4b2c"), Color("dba67c"), Color("8f7a63")), _broad(0.1))
			b.wear(_B, "Barbarian_Head", {0: Color("dba67c"), 1: Color("c2521f"), 2: Color("7a2f12")})
			_horned(b, Color("7d8792"), 0.42)
			_braid(b, Color("c2521f"), Vector3(0, -0.1, 0.42), 3)
			b.hang(_B, "1H_Axe", "handslot.r")
			b.hang(_B, "Barbarian_Round_Shield", "handslot.l")
		"timonel":
			b = Body.new(_K)
			var sea := Color("5fb8a4")
			_suit(b, _M, "Mage_", {8: Color("22405a"), 9: Color("22405a"), 15: Color("16293a"), 3: GOLD, 4: Color("d8c79a"), 5: Color("5a3a22"), 18: Color("16293a"), 16: GOLD, 19: Color("2a1c14"), 23: sea}, _fat(0.14))
			b.hang(_M, "Mage_Cape", "chest", {10: Color("16293a")})
			b.wear(_B, "Barbarian_Head", {0: sea, 2: Color("1d4a44")}, {"hide": [1]})
			_eyes(b, Color("d8fff0"), 0.055)
			for i in 7:  # Barba de tentáculos.
				var side := (i - 3) / 3.0
				b.carve("head", Body.cone(0.1, 0.62 - 0.12 * absf(side), 6, 0.02), sea.darkened(0.08 * (i % 2)), Vector3(0.36 * side, -0.02, 0.4 - 0.12 * absf(side)), Vector3(192, 0, 16 * side))
			for i in 3:  # Sombrero de tres picos.
				var angle := TAU * i / 3.0
				b.carve("head", Body.block(1.3 if i == 0 else 1.1, 0.4, 0.08), Color("2a1f1c"), Vector3(sin(angle) * 0.46, 0.88, cos(angle) * 0.46), Vector3(14, rad_to_deg(angle), 0))
				b.carve("head", Body.block(1.32 if i == 0 else 1.1, 0.06, 0.1), GOLD, Vector3(sin(angle) * 0.51, 1.08, cos(angle) * 0.51), Vector3(14, rad_to_deg(angle), 0))
			b.carve("head", Body.ball(0.52, 8, 4), Color("35271f"), Vector3(0, 0.76, 0), Vector3.ZERO, Vector3(1, 0.8, 1))
			b.carve("head", Body.ball(0.12, 6, 3), BONE, Vector3(0, 0.9, 0.53), Vector3(14, 0, 0), Vector3(1, 1, 0.4))
			_wheel(b)
			b.hang(_K, "1H_Sword", "handslot.r", {11: Color("8fb7ad")})
		"sonambulo":
			b = Body.new(_B)
			_suit(b, _B, "Barbarian_", _furs(Color("4a6a8a"), Color("e0ad86"), Color("b9a68c")), _fat(0.4))
			b.wear(_B, "Barbarian_Head", {0: Color("e0ad86"), 1: Color("e0b04a"), 2: Color("a87a2a")})
			_nightcap(b, Color("4f86b8"), Color("f1ead8"))
			b.hang(_B, "Mug", "handslot.r", {}, {"scale": 1.3})
			_snore(b)
		"berserker":
			b = Body.new(_B)
			var skin := Color("d08a66")
			_suit(b, _B, "Barbarian_", _all(skin, {6: Color("3a2620"), 15: Color("4a3a30"), 10: Color("2f2622"), 7: Color("2f2622"), 23: Color("5a3a28"), 19: Color("2a1c16"), 3: Color("9aa0a8")}), _broad(0.28), 1.35)
			b.wear(_B, "Barbarian_Head", {0: skin, 1: Color("1f1a1a"), 2: Color("1f1a1a")})
			b.hang(_B, "Barbarian_Hat", "head", {7: Color("3a3f4a"), 10: BONE, 2: Color("ff5a3a")}, {"scale": 1.12})
			for side in [-1, 1]:  # Pintura de guerra.
				b.carve("head", Body.block(0.24, 0.07, 0.03), Color("c22f28"), Vector3(0.3 * side, 0.27, 0.45), Vector3(0, 32 * side, 18 * side))
				b.carve("chest", Body.block(0.08, 0.4, 0.03), Color("c22f28"), Vector3(0.18 * side, -0.02, 0.4), Vector3(-8, 0, 24 * side))
			b.hang(_B, "1H_Axe", "handslot.r")
			b.hang(_B, "1H_Axe_Offhand", "handslot.l")
		"volva":
			b = Body.new(_M)
			_suit(b, _M, "Mage_", {8: Color("3b5b86"), 9: Color("3b5b86"), 15: Color("26405f"), 3: Color("e6ddc6"), 4: Color("e6ddc6"), 5: Color("8a5a34"), 18: Color("26405f"), 16: GOLD, 19: Color("4a3222"), 23: Color("e4c2a8")}, _lady())
			b.hang(_M, "Mage_Cape", "chest", {10: Color("e6e9ee")}, {"scale": 1.12})
			b.wear(_R, "Rogue_Head", {0: Color("e4c2a8"), 1: Color("eef0f2")}, {"hide": [2]})
			b.carve("head", Body.ring(0.44, 0.6, 14), Color("2f6fb5"), Vector3(0, 0.43, 0.0), Vector3.ZERO, Vector3(1, 1.5, 1))
			b.carve("head", Body.ball(0.07, 6, 3), Color("b2453f"), Vector3(0, 0.17, 0.49), Vector3.ZERO, Vector3(1.1, 1.0, 0.4))
			for side in [-1, 1]:
				_braid(b, Color("eef0f2"), Vector3(0.46 * side, 0.12, 0.16), 6)
				_antler(b, side)
			for i in 7:  # Collar de plumas.
				var angle := lerpf(-1.5, 1.5, i / 6.0)
				b.carve("chest", Body.cone(0.1, 0.34, 4), Color("dfe6ee") if i % 2 == 0 else Color("7f93ad"), Vector3(sin(angle) * 0.42, 0.18, cos(angle) * 0.3), Vector3(150, rad_to_deg(angle), 0), Vector3(1, 1, 0.4))
			b.carve("handslot.r", Body.cone(0.045, 2.2, 6, 0.05), WOOD, Vector3(0, 0.25, 0))
			for i in 4:
				b.carve("handslot.r", Body.cone(0.035, 0.42, 5), WOOD.lightened(0.1), Vector3(cos(i * PI / 2) * 0.12, 1.45, sin(i * PI / 2) * 0.12), Vector3(-sin(i * PI / 2) * 20, 0, cos(i * PI / 2) * -20))
			b.carve("handslot.r", Body.ball(0.15, 4, 2), ICE, Vector3(0, 1.58, 0), Vector3.ZERO, Vector3(0.9, 1.7, 0.9), true)
		"guardia_hielo":
			b = _bones(_WAR, "Warrior", Color("b9d9ea"), Color("5fe0ff"), {3: Color("5f8fb5"), 7: Color("33506e"), 6: Color("3f5f80")})
			b.hang(_K, "Knight_Helmet", "head", {3: Color("5f8fb5"), 7: Color("93c0de")}, {"scale": 0.98})
			for side in [-1, 1]:
				_ice(b, "chest", Vector3(0.42 * side, 0.2, 0), 3, 0.42)
			_ice(b, "head", Vector3(0, 1.05, -0.1), 3, 0.42)
			_spear(b, ICE, WOOD.darkened(0.2), true)
		"campeon":
			b = Body.new(_K)
			_suit(b, _K, "Knight_", _plate(Color("35538c"), Color("8fc4ec"), Color("d8e6f2")), _broad(0.16))
			b.hang(_K, "Knight_Cape", "chest", {8: Color("8fc4ec")}, {"scale": 1.1})
			b.carve("head", Body.cone(0.56, 0.86, 8, 0.5), Color("35538c"), Vector3(0, 0.46, 0))
			b.carve("head", Body.ball(0.5, 8, 4), Color("4668a6"), Vector3(0, 0.88, 0), Vector3.ZERO, Vector3(1, 0.6, 1))
			b.carve("head", Body.block(0.72, 0.09, 0.1), INK, Vector3(0, 0.48, 0.5))
			_eyes(b, Color("9ff0ff"), 0.045, 0.48, 0.56)
			for side in [-1, 1]:
				for i in 3:  # Alas de hielo.
					b.carve("head", Body.cone(0.1, 0.62 - 0.14 * i, 4), Color("d8f2ff"), Vector3(0.6 * side, 0.82 - 0.14 * i, -0.1 - 0.1 * i), Vector3(-25 - 18 * i, 0, -26 * side), Vector3(0.5, 1, 1.3))
				b.carve("chest", Body.ball(0.2, 6, 3), Color("eef4f8"), Vector3(0.28 * side, 0.26, 0), Vector3.ZERO, Vector3(1.3, 0.7, 1.4))
			b.hang(_K, "2H_Sword", "handslot.r", {11: Color("bfe4f5")}, {"scale": 0.85, "glow": Color("4fb4ff"), "shine": 0.25})
		"rey_draugr":
			b = _bones(_WAR, "Warrior", Color("7fb0dd"), Color("8ff6ff"), {3: Color("3f6fa8"), 7: Color("24405f"), 6: Color("2c4a70")})
			b.wear(_WAR, "Skeleton_Warrior_Cloak", {18: Color("f1f5f8")})
			b.carve("chest", Body.ring(0.26, 0.5, 10), Color("f6fafc"), Vector3(0, 0.13, -0.06), Vector3(10, 0, 0), Vector3(1.1, 1.1, 1))
			b.carve("head", Body.ring(0.4, 0.5, 12), Color("cfefff"), Vector3(0, 0.74, 0), Vector3(-4, 0, 0), Vector3(1, 1.6, 1))
			for i in 9:  # Corona de témpanos.
				var angle := TAU * i / 9.0
				b.carve("head", Body.cone(0.1, 0.52 + 0.22 * (i % 2), 4), ICE if i % 2 == 0 else Color("dff7ff"), Vector3(sin(angle) * 0.44, 1.0, cos(angle) * 0.44), Vector3(rad_to_deg(cos(angle)) * 0.25, 0, -rad_to_deg(sin(angle)) * 0.25), Vector3.ONE, i % 2 == 0)
			for i in 5:  # Barba de hielo.
				b.carve("head", Body.cone(0.07, 0.5 - 0.09 * absi(i - 2), 4), Color("dff7ff"), Vector3(0.12 * (i - 2), -0.12, 0.36), Vector3(180, 0, 0))
			b.hang(_B, "2H_Axe", "handslot.r", {11: Color("a9e6ff"), 13: Color("dff7ff")}, {"scale": 1.15, "glow": Color("4fb4ff"), "shine": 0.3})
		# --- Islas de Akane ---
		"ashigaru":
			b = _bones(_MIN, "Minion", Color("dcc9a4"), Color("ff7a5a"), {6: LACQUER, 7: Color("3a2a2a"), 3: LACQUER.darkened(0.2)})
			b.carve("head", Body.cone(0.92, 0.42, 9), Color("c7a566"), Vector3(0, 0.98, 0), Vector3(-6, 0, 0))
			b.carve("head", Body.cone(0.24, 0.12, 9), LACQUER, Vector3(0, 1.18, -0.02), Vector3(-6, 0, 0))
			_flag(b, LACQUER)
			_katana(b, "handslot.r")
		"lancero":
			b = _bones(_WAR, "Warrior", Color("e3d5bb"), Color("ffd24a"), {3: Color("3d3a4a"), 7: Color("7a2a2a"), 6: Color("2a2632")})
			_kabuto(b, Color("3d3a4a"), Color("d9c27a"), 0)
			_plates(b, Color("7a2a2a"), Color("3d3a4a"))
			_spear(b, Color("dfe4ea"), LACQUER, false)
		"sombra":
			b = _ninja(Color("23202e"), Color("b3222c"), Color("f4f0ff"))
			b.carve("chest", Body.ring(0.2, 0.42, 9), Color("c5212d"), Vector3(0, 0.27, 0), Vector3(6, 0, 0), Vector3(1, 1.7, 1))
			for i in 2:  # La bufanda ondea detrás.
				for j in 4:
					b.carve("chest", Body.block(0.24, 0.05, 0.36), Color("c5212d").darkened(0.08 * j), Vector3(0.14 - 0.3 * i, 0.3 + 0.06 * sin(j * 1.6 + i), -0.42 - 0.32 * j), Vector3(18 * cos(j * 1.6 + i), 8 - 16 * i, 0))
			_katana(b, "handslot.r")
			_katana(b, "handslot.l")
			b.carve("chest", Body.block(0.07, 1.0, 0.07), INK, Vector3(0, 0.1, -0.36), Vector3(0, 0, 42))
		"monje":
			b = Body.new(_M)
			var robe := Color("d9752b")
			_suit(b, _M, "Mage_", {8: robe, 9: robe, 15: robe.darkened(0.3), 3: Color("f0d9a0"), 4: Color("f0d9a0"), 5: Color("7a2a22"), 18: Color("7a2a22"), 16: GOLD, 19: Color("5a3a24"), 23: Color("d9a273")}, _fat(0.45))
			b.wear(_B, "Barbarian_Head", {0: Color("d9a273"), 2: Color("4a3a30")}, {"hide": [1]})
			for i in 9:  # Collar de cuentas enormes.
				var angle := lerpf(-1.9, 1.9, i / 8.0)
				b.carve("chest", Body.ball(0.105, 6, 3), Color("6b2d1f"), Vector3(sin(angle) * 0.42, 0.14 - 0.2 * maxf(0.0, cos(angle)), cos(angle) * 0.5))
			for i in 6:
				b.carve("head", Body.ball(0.025, 4, 2), Color("7a5236"), Vector3(-0.1 + 0.2 * (i % 2), 0.93 - 0.05 * floori(i / 2.0), 0.18 + 0.09 * floori(i / 2.0)))
			b.carve("handslot.r", Body.cone(0.045, 2.1, 6, 0.045), WOOD, Vector3(0, 0.3, 0))
			b.carve("handslot.r", Body.ring(0.17, 0.23, 12), GOLD, Vector3(0, 1.5, 0), Vector3(90, 0, 0))
			for x in [-0.2, 0.2]:
				b.carve("handslot.r", Body.ring(0.06, 0.09, 8), GOLD, Vector3(x, 1.36, 0), Vector3(90, 0, 0))
			_snore(b)
		"tengu":
			b = Body.new(_B)
			var red := Color("c9362c")
			_suit(b, _B, "Barbarian_", _furs(Color("2b2733"), red, Color("f0e6d0")), _broad(0.18), 1.2)
			b.wear(_B, "Barbarian_Head", {0: red, 1: Color("f4f0e6"), 2: Color("f4f0e6")})
			b.carve("head", Body.cone(0.1, 0.75, 7, 0.055), red.lightened(0.1), Vector3(0, 0.36, 0.78), Vector3(80, 0, 0))
			_eyes(b, Color("ffe07a"), 0.06)
			b.carve("head", Body.cone(0.16, 0.2, 6, 0.13), INK, Vector3(0, 1.08, 0.1), Vector3(12, 0, 0))
			for side in [-1, 1]:
				for i in 5:  # Alas negras.
					b.carve("chest", Body.cone(0.16, 1.15 - 0.13 * i, 4), Color("26222f").lightened(0.04 * i), Vector3((0.45 + 0.17 * i) * side, 0.42 - 0.17 * i, -0.42), Vector3(-8, 0, (-32 - 19 * i) * side), Vector3(1, 1, 0.28))
			_spear(b, Color("e8edf2"), INK, false)
		"oni":
			b = Body.new(_B)
			var red := Color("cf3a2c")
			var tiger := Color("e0a13c")
			_suit(b, _B, "Barbarian_", _all(red, {6: tiger, 15: tiger, 10: Color("2a201c"), 7: red.darkened(0.12), 23: red, 19: red.darkened(0.1), 3: GOLD}), _fat(0.62), 1.55)
			b.wear(_B, "Barbarian_Head", {0: red, 2: Color("f4f0e6")}, {"hide": [1]})
			b.carve("head", Body.ball(0.27, 8, 4), red.lightened(0.05), Vector3(0, 0.12, 0.3), Vector3.ZERO, Vector3(1.55, 0.8, 0.95))
			_eyes(b, Color("ffe07a"), 0.065)
			for i in 15:  # Melena blanca, siempre recién levantada.
				var angle := lerpf(-2.5, 2.5, (i % 8) / 7.0) + (0.3 if i > 7 else 0.0)
				b.carve("head", Body.cone(0.2, 0.72, 5), Color("f4f1ea").darkened(0.06 * (i % 3)), Vector3(sin(angle) * 0.5, 0.84 - 0.42 * floori(i / 8.0), -cos(angle) * 0.42 - 0.05), Vector3(-cos(angle) * 58, 0, -sin(angle) * 62), Vector3(1, 1, 0.8))
			for side in [-1, 1]:
				b.carve("head", Body.cone(0.12, 0.5, 6), Color("e9d9a8"), Vector3(0.28 * side, 1.12, 0.22), Vector3(14, 0, -16 * side))
				b.carve("head", Body.cone(0.055, 0.26, 5), BONE, Vector3(0.2 * side, 0.25, 0.53), Vector3(-8, 0, -8 * side))
				b.carve("head", Body.cone(0.12, 0.34, 5), red, Vector3(0.6 * side, 0.4, 0), Vector3(0, 0, -76 * side), Vector3(1, 1, 0.45))
			for i in 6:  # Rayas de tigre.
				b.carve("hips", Body.block(0.07, 0.24, 0.05), Color("2a201c"), Vector3(sin(-1.2 + 0.48 * i) * 0.62, 0.1, cos(-1.2 + 0.48 * i) * 0.6), Vector3(-10, rad_to_deg(-1.2 + 0.48 * i), 12))
			b.carve("handslot.r", Body.cone(0.12, 1.9, 8, 0.25), Color("3b3a45"), Vector3(0, 0.75, 0))
			for i in 16:  # Kanabo: la maza de hierro con púas.
				var angle := TAU * (i % 4) / 4.0 + 0.4 * floori(i / 4.0)
				b.carve("handslot.r", Body.cone(0.06, 0.16, 4), Color("a9adba"), Vector3(cos(angle) * (0.2 + 0.02 * floori(i / 4.0)), 0.75 + 0.27 * floori(i / 4.0), sin(angle) * (0.2 + 0.02 * floori(i / 4.0))), Vector3(sin(angle) * 90, 0, -cos(angle) * 90))
		"samurai":
			b = Body.new(_K)
			_suit(b, _K, "Knight_", _plate(LACQUER, Color("2b2733"), GOLD), _broad(0.08))
			b.wear(_K, "Knight_Head", {0: Color("e0b48c")}, {"hide": [1]})
			_kabuto(b, LACQUER, GOLD, 1)
			_plates(b, LACQUER, GOLD)
			_katana(b, "handslot.r")
			_snore(b)
		"kitsune":
			b = _ninja(Color("5b3a78"), Color("e6d9c0"), Color("ffd24a"))
			b.carve("head", Body.ball(0.47, 9, 5), Color("f7f3ec"), Vector3(0, 0.4, 0.14), Vector3.ZERO, Vector3(1, 0.92, 0.86))
			b.carve("head", Body.cone(0.2, 0.36, 6, 0.07), Color("f7f3ec"), Vector3(0, 0.28, 0.6), Vector3(84, 0, 0))
			b.carve("head", Body.ball(0.06, 5, 3), INK, Vector3(0, 0.3, 0.8))
			for side in [-1, 1]:
				b.carve("head", Body.cone(0.17, 0.46, 4), Color("f7f3ec"), Vector3(0.32 * side, 0.98, 0.14), Vector3(0, 0, -10 * side), Vector3(1, 1, 0.5))
				b.carve("head", Body.cone(0.09, 0.3, 4), Color("c9362c"), Vector3(0.32 * side, 0.95, 0.2), Vector3(0, 0, -10 * side), Vector3(1, 1, 0.5))
				b.carve("head", Body.block(0.2, 0.045, 0.04), Color("c9362c"), Vector3(0.2 * side, 0.46, 0.53), Vector3(0, 18 * side, 22 * side))
				b.carve("head", Body.block(0.18, 0.03, 0.04), Color("c9362c"), Vector3(0.27 * side, 0.27, 0.5), Vector3(0, 28 * side, -10 * side))
			for i in 4:  # Cola.
				b.carve("hips", Body.ball(0.2 - 0.012 * absi(i - 2) * 3, 7, 4), Color("e6843a") if i < 3 else Color("f7f3ec"), Vector3(0.06 * i, 0.12 + 0.17 * i, -0.45 - 0.13 * i), Vector3(-40, 0, 0), Vector3(1, 1.3, 1))
			b.hang(_R, "Knife", "handslot.r", {10: Color("dfe4ea")})
			b.hang(_R, "Knife_Offhand", "handslot.l", {10: Color("dfe4ea")})
		"shogun":
			b = Body.new(_K)
			var black := Color("2b2836")
			_suit(b, _K, "Knight_", _plate(black, Color("4a2a6b"), GOLD), _broad(0.2))
			b.hang(_K, "Knight_Cape", "chest", {8: Color("5a2f86")}, {"scale": 1.15})
			_plates(b, black, GOLD, 1.25)
			# Tampoco tiene cara: dentro solo arde un fuego violeta.
			_flame(b, "head", Vector3(0, 0.3, 0), Color("a04cff"), 0.42)
			_eyes(b, Color("f0d9ff"), 0.075, 0.42, 0.42)
			b.carve("head", Body.block(0.5, 0.2, 0.12), black, Vector3(0, 0.12, 0.42), Vector3(12, 0, 0))
			_kabuto(b, black, GOLD, 2)
			_flag(b, Color("5a2f86"))
			_katana(b, "handslot.r", 1.5)
		# --- Expediciones ---
		"dormilon":
			b = _bones(_MIN, "Minion", BONE, Color("cda8ff"), {6: Color("7a5a9c"), 7: Color("5a4378")})
			_nightcap(b, Color("7a5a9c"), Color("f1ead8"))
			b.carve("handslot.l", Body.ball(0.36, 7, 4), Color("f1ead8"), Vector3(0, 0.1, 0.16), Vector3.ZERO, Vector3(1.1, 1.2, 0.5))
		"ladron":
			b = Body.new(_R)
			_suit(b, _R, "Rogue_", {8: Color("8f9a8c"), 9: Color("4a5a4a"), 15: Color("3a3a3a"), 5: WOOD, 6: WOOD, 19: Color("3a2a20"), 0: WOOD, 21: Color("4a5a4a")}, _fat(0.2))
			b.wear(_K, "Knight_Head", {0: Color("dba67c"), 1: Color("4a3a2a")})
			b.carve("head", Body.ring(0.42, 0.55, 12), INK, Vector3(0, 0.42, 0.0), Vector3.ZERO, Vector3(1, 1.6, 1))
			b.carve("chest", Body.ball(0.44, 7, 4), Color("b8935e"), Vector3(0.05, 0.1, -0.56), Vector3(10, 0, 8), Vector3(1.1, 1.2, 0.9))
			b.hang(_R, "Knife", "handslot.r")
			_snore(b)
		_:
			push_warning("Enemigo sin aspecto: " + look)
			b = _bones(_MIN, "Minion", BONE, Color("8dff9a"), {})
	return b.node


## --- Piezas que comparten varios ---

static func _bones(model: String, kind: String, bone: Color, eyes: Color, colors: Dictionary) -> Body:
	var b := Body.new(model)
	var all := colors.duplicate()
	all[9] = bone
	if kind == "Mage":
		all[15] = bone
	for part in ["Body", "ArmLeft", "ArmRight", "LegLeft", "LegRight", "Jaw", "Skull" if kind == "Mage" else "Head"]:
		b.wear(model, "Skeleton_%s_%s" % [kind, part], all)
	b.wear(model, "Skeleton_%s_Eyes" % kind, {31: eyes}, {"glow": eyes, "shine": 1.2})
	return b


static func _suit(b: Body, model: String, prefix: String, colors: Dictionary, shape := Callable(), arms := 1.0) -> void:
	b.wear(model, prefix + "Body", colors, {"shape": shape} if shape.is_valid() else {})
	for part in ["LegLeft", "LegRight"]:
		b.wear(model, prefix + part, colors)
	for part in ["ArmLeft", "ArmRight"]:
		b.wear(model, prefix + part, colors, {} if arms == 1.0 else {"shape": func(p): return Vector3(p.x, 1.1 + (p.y - 1.1) * arms, p.z * arms)})


static func _fat(amount: float) -> Callable:
	return func(p: Vector3) -> Vector3:
		var belly := 1.0 + amount * exp(-pow((p.y - 0.78) / 0.24, 2))
		return Vector3(p.x * belly, p.y, p.z * belly)


static func _broad(amount: float) -> Callable:
	return func(p: Vector3) -> Vector3:
		var wide := 1.0 + amount * smoothstep(0.55, 1.1, p.y)
		return Vector3(p.x * wide, p.y, p.z * (1.0 + amount * 0.6 * smoothstep(0.55, 1.1, p.y)))


static func _lady() -> Callable:
	return func(p: Vector3) -> Vector3:
		var waist := 1.0 - 0.18 * exp(-pow((p.y - 0.82) / 0.13, 2)) - 0.08 * smoothstep(0.98, 1.2, p.y)
		return Vector3(p.x * waist, p.y, p.z * waist)


static func _all(color: Color, others := {}) -> Dictionary:
	var colors := {}
	for cell in 32:
		colors[cell] = color
	colors.merge(others, true)
	return colors


static func _plate(metal: Color, cloth: Color, trim: Color) -> Dictionary:
	return {3: metal, 7: metal.lightened(0.15), 10: metal, 4: metal.darkened(0.35), 15: metal.darkened(0.45), 8: cloth, 9: trim, 6: WOOD.darkened(0.2)}


static func _furs(shirt: Color, skin: Color, fur: Color) -> Dictionary:
	return {8: shirt, 9: skin, 10: fur, 6: WOOD, 7: fur.darkened(0.3), 23: WOOD.darkened(0.15), 15: shirt.darkened(0.35), 19: WOOD.darkened(0.35), 3: IRON}


static func _eyes(b: Body, color: Color, size: float, height := 0.4, depth := 0.46) -> void:
	for side in [-1, 1]:
		b.carve("head", Body.ball(size, 6, 3), color, Vector3(0.17 * side, height, depth), Vector3.ZERO, Vector3(1, 1.25, 0.6), true)


## Pompa de quien sigue dormido: crece y encoge con la respiración.
static func _snore(b: Body) -> void:
	var bubble := b.carve("head", Body.ball(0.13, 8, 5), Color("bfe8ff"), Vector3(0.12, 0.27, 0.62), Vector3.ZERO, Vector3.ONE, true)
	var breathe := bubble.create_tween().set_loops()
	breathe.tween_property(bubble, "scale", Vector3.ONE * 1.5, 1.3).from(Vector3.ONE * 0.5).set_trans(Tween.TRANS_SINE)
	breathe.tween_property(bubble, "scale", Vector3.ONE * 0.5, 1.0).set_trans(Tween.TRANS_SINE)


static func _flame(b: Body, bone: String, at: Vector3, color: Color, size: float) -> void:
	for i in 5:
		var tongue := b.carve(bone, Body.cone(size * (0.75 if i == 0 else 0.4), size * (2.2 if i == 0 else 1.5), 6), color if i % 2 == 0 else color.lightened(0.4),
			at + Vector3(sin(i * 2.1) * size * 0.5 * minf(i, 1), size * 0.35, cos(i * 2.1) * size * 0.5 * minf(i, 1)), Vector3.ZERO, Vector3.ONE, true)
		var dance := tongue.create_tween().set_loops()
		dance.tween_property(tongue, "scale:y", 1.3, 0.22 + 0.05 * i).from(0.8)
		dance.tween_property(tongue, "scale:y", 0.8, 0.2 + 0.04 * i)


static func _ice(b: Body, bone: String, at: Vector3, amount: int, size: float) -> void:
	for i in amount:
		var lean := (i - (amount - 1) / 2.0)
		b.carve(bone, Body.cone(size * 0.3, size * (1.6 - 0.35 * absf(lean)), 4), ICE if i % 2 == 0 else Color("dff7ff"),
			at + Vector3(lean * size * 0.35, size * 0.5, 0.05 * lean), Vector3(-6, 20 * i, -20 * lean))


static func _lantern(b: Body, bone: String, at: Vector3, color: Color) -> void:
	b.carve(bone, Body.cone(0.16, 0.12, 6), INK, at + Vector3(0, 0.18, 0))
	b.carve(bone, Body.cone(0.1, 0.22, 6, 0.1), color, at, Vector3.ZERO, Vector3.ONE, true)
	b.carve(bone, Body.cone(0.14, 0.05, 6, 0.12), INK, at - Vector3(0, 0.13, 0))


static func _braid(b: Body, color: Color, at: Vector3, knots: int) -> void:
	for i in knots:
		b.carve("head", Body.ball(0.12 - 0.011 * i, 6, 3), color.darkened(0.05 * (i % 2)), at - Vector3(0, 0.17 * i, 0))
	b.carve("head", Body.cone(0.07, 0.06, 6, 0.07), GOLD, at - Vector3(0, 0.17 * knots - 0.04, 0))


static func _antler(b: Body, side: int) -> void:
	var horn := Color("b8976a")
	b.carve("head", Body.cone(0.065, 0.62, 5, 0.04), horn, Vector3(0.42 * side, 1.08, 0), Vector3(0, 0, -34 * side))
	b.carve("head", Body.cone(0.05, 0.5, 5, 0.02), horn, Vector3(0.68 * side, 1.5, 0), Vector3(0, 0, -10 * side))
	b.carve("head", Body.cone(0.04, 0.34, 5), horn, Vector3(0.44 * side, 1.38, 0.02), Vector3(0, 0, 14 * side))
	b.carve("head", Body.cone(0.04, 0.32, 5), horn, Vector3(0.84 * side, 1.4, 0), Vector3(0, 0, -62 * side))


static func _horned(b: Body, metal: Color, size: float) -> void:
	b.carve("head", Body.ball(0.57, 9, 5), metal, Vector3(0, 0.62, -0.02), Vector3(-6, 0, 0), Vector3(1, 0.9, 1))
	b.carve("head", Body.ring(0.5, 0.6, 12), metal.darkened(0.3), Vector3(0, 0.64, -0.02), Vector3(-6, 0, 0), Vector3(1, 1.3, 1))
	b.carve("head", Body.block(0.1, 0.36, 0.08), metal.darkened(0.3), Vector3(0, 0.5, 0.54))
	for side in [-1, 1]:
		b.carve("head", Body.cone(0.13, size, 6, 0.08), BONE, Vector3(0.66 * side, 0.86, 0), Vector3(0, 0, -58 * side))
		b.carve("head", Body.cone(0.085, size, 6), BONE.darkened(0.1), Vector3(0.88 * side, 1.12, 0), Vector3(0, 0, -8 * side))


static func _nightcap(b: Body, color: Color, trim: Color) -> void:
	b.carve("head", Body.ring(0.4, 0.58, 12), trim, Vector3(0, 0.74, -0.02), Vector3(-10, 0, 0), Vector3(1, 1.3, 1))
	b.carve("head", Body.cone(0.5, 0.5, 8, 0.32), color, Vector3(0, 0.98, -0.08), Vector3(-16, 0, 0))
	b.carve("head", Body.cone(0.33, 0.5, 8, 0.13), color.darkened(0.08), Vector3(0.08, 1.3, -0.3), Vector3(-58, 0, -14))
	b.carve("head", Body.cone(0.14, 0.42, 6, 0.05), color.darkened(0.14), Vector3(0.14, 1.26, -0.66), Vector3(-125, 0, -8))
	b.carve("head", Body.ball(0.13, 6, 4), trim, Vector3(0.16, 1.06, -0.8))


static func _ninja(cloth: Color, sash: Color, eyes: Color) -> Body:
	var b := Body.new(_H)
	_suit(b, _R, "Rogue_", _all(cloth, {5: sash, 6: sash.darkened(0.2), 9: cloth.lightened(0.08), 3: Color("8a90a0"), 21: cloth.darkened(0.2)}))
	b.wear(_H, "Rogue_Head_Hooded", _all(cloth, {2: cloth.darkened(0.4)}), {})
	b.carve("head", Body.block(0.62, 0.2, 0.1), cloth.darkened(0.55), Vector3(0, 0.42, 0.44))
	_eyes(b, eyes, 0.06, 0.42, 0.5)
	return b


## Yelmo samurái. crest: 0 cuernos rectos, 1 cuernos curvos, 2 gran media luna.
static func _kabuto(b: Body, color: Color, trim: Color, crest: int) -> void:
	b.carve("head", Body.ball(0.58, 9, 5), color, Vector3(0, 0.64, -0.03), Vector3.ZERO, Vector3(1, 0.88, 1))
	b.carve("head", Body.cone(0.7, 0.14, 10, 0.56), trim, Vector3(0, 0.62, 0.02), Vector3(6, 0, 0))
	for i in 3:  # Cubrenuca de láminas.
		b.carve("head", Body.cone(0.72 + 0.07 * i, 0.16, 10, 0.62 + 0.07 * i), color.darkened(0.1 * i), Vector3(0, 0.48 - 0.13 * i, -0.2), Vector3(-10, 0, 0), Vector3(1, 1, 0.72))
	b.carve("head", Body.ball(0.09, 5, 3), trim, Vector3(0, 1.16, -0.03))
	match crest:
		0:
			for side in [-1, 1]:
				b.carve("head", Body.cone(0.06, 0.6, 4), trim, Vector3(0.24 * side, 1.12, 0.46), Vector3(6, 0, -24 * side), Vector3(1, 1, 0.4))
		1:
			for side in [-1, 1]:
				b.carve("head", Body.cone(0.09, 0.42, 5, 0.06), trim, Vector3(0.3 * side, 0.96, 0.42), Vector3(8, 0, -48 * side), Vector3(1, 1, 0.5))
				b.carve("head", Body.cone(0.065, 0.42, 5), trim, Vector3(0.47 * side, 1.24, 0.42), Vector3(8, 0, -6 * side), Vector3(1, 1, 0.5))
		2:
			b.carve("head", Body.moon(0.72, 0.24, 0.09), trim, Vector3(0, 1.45, 0.5), Vector3(-6, 0, 0), Vector3(1, 1.25, 1))


## Láminas de armadura japonesa: hombros y faldón.
static func _plates(b: Body, color: Color, trim: Color, size := 1.0) -> void:
	for side in [-1, 1]:
		for i in 3:
			b.carve("chest", Body.block(0.16 * size, 0.17 * size, 0.5 * size), color if i % 2 == 0 else color.lightened(0.1), Vector3((0.46 + 0.09 * i) * side * size, 0.22 - 0.15 * i * size, 0), Vector3(0, 0, 26 * side))
		b.carve("chest", Body.block(0.18 * size, 0.04, 0.54 * size), trim, Vector3(0.44 * side * size, 0.32, 0), Vector3(0, 0, 26 * side))
	for i in 5:
		var angle := lerpf(-1.3, 1.3, i / 4.0)
		b.carve("hips", Body.block(0.24 * size, 0.34 * size, 0.06), color, Vector3(sin(angle) * 0.46 * size, 0.06, cos(angle) * 0.44 * size), Vector3(-14, rad_to_deg(angle), 0))
		b.carve("hips", Body.block(0.24 * size, 0.05, 0.07), trim, Vector3(sin(angle) * 0.5 * size, -0.1, cos(angle) * 0.48 * size), Vector3(-14, rad_to_deg(angle), 0))


static func _katana(b: Body, hand: String, size := 1.0) -> void:
	b.carve(hand, Body.cone(0.045, 0.42, 6, 0.045), Color("5a2a2a"), Vector3(0, -0.02, 0))
	b.carve(hand, Body.cone(0.13, 0.04, 8, 0.13), GOLD, Vector3(0, 0.21, 0))
	for i in 3:
		b.carve(hand, Body.block(0.085, 0.42 * size, 0.03), Color("dfe6ee"), Vector3(-0.012 * i * i, 0.4 * size + 0.4 * i * size, 0), Vector3(0, 0, 2.5 * i))
	b.carve(hand, Body.cone(0.06, 0.18, 4), Color("dfe6ee"), Vector3(-0.07, 1.48 * size, 0), Vector3(0, 0, 7), Vector3(0.8, 1, 0.3))


static func _spear(b: Body, blade: Color, shaft: Color, glow: bool) -> void:
	b.carve("handslot.r", Body.cone(0.045, 2.3, 6, 0.045), shaft, Vector3(0, 0.45, 0))
	b.carve("handslot.r", Body.cone(0.13, 0.55, 4), blade, Vector3(0, 1.85, 0), Vector3.ZERO, Vector3(1, 1, 0.35), glow)
	b.carve("handslot.r", Body.cone(0.1, 0.1, 6, 0.06), GOLD, Vector3(0, 1.56, 0))


static func _flag(b: Body, color: Color) -> void:
	b.carve("chest", Body.cone(0.035, 2.0, 5, 0.035), WOOD, Vector3(0, 0.95, -0.42))
	b.carve("chest", Body.block(0.62, 1.05, 0.03), color, Vector3(0.32, 1.38, -0.42))
	b.carve("chest", Body.ball(0.16, 8, 4), Color("f4ead0"), Vector3(0.32, 1.42, -0.42), Vector3.ZERO, Vector3(1, 1, 0.2))


## El timón que usa de escudo.
static func _wheel(b: Body) -> void:
	b.carve("handslot.l", Body.ring(0.44, 0.56, 14), WOOD, Vector3(0, 0, 0.2), Vector3(90, 0, 0))
	b.carve("handslot.l", Body.cone(0.13, 0.14, 8, 0.13), GOLD, Vector3(0, 0, 0.2), Vector3(90, 0, 0))
	for i in 4:
		b.carve("handslot.l", Body.cone(0.035, 1.5, 5, 0.035), WOOD.lightened(0.12), Vector3(0, 0, 0.2), Vector3(0, 0, 45 * i))
