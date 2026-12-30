class_name Skills
## Puntos que se ganan al subir de nivel y habilidades de cada clase. No se pierden al descansar.
## Las mismas cuentas están en server/003_habilidades.sql: si cambias una, cambia la otra.

const MAX_EACH := 5
const POINTS := {
	"power": {"name": "Poder", "text": "+1 de daño en cada ataque"},
	"hunter": {"name": "Cazajefes", "text": "+2 de daño contra el jefe"},
	"luck": {"name": "Suerte", "text": "+5% de botín mejor"},
}
const LEVELS := [3, 5, 8]
## Por clase: habilidades de nivel 3, 5 y 8.
const ABILITIES := [
	[["Juramento", "+1 de daño por cada punto de Fuerza"],
		["Martillo del Alba", "+8 de daño contra el jefe"],
		["Aura Despierta", "+6 de daño en cada ataque"]],
	[["Pies Ligeros", "+1 de daño por cada punto de Agilidad"],
		["Primera Sangre", "+15 de daño en tu primer ataque de la semana"],
		["Mano Larga", "+25% de botín mejor"]],
	[["Concentración", "+1 de daño por cada punto de Inteligencia"],
		["Cometa", "+8 de daño cada segundo ataque de la semana"],
		["Saber Antiguo", "+10 de daño contra el jefe"]],
]


static func value(skills: Dictionary, key: String) -> int:
	return int(skills.get(key, 0))


static func free_points(skills: Dictionary, level: int) -> int:
	var spent := 0
	for key in POINTS:
		spent += value(skills, key)
	return maxi(0, level - 1 - spent)


## Gasta un punto. Devuelve false si no quedan o si ese atributo está al máximo.
static func spend(data: Dictionary, key: String, level: int) -> bool:
	var skills: Dictionary = data.get("skills", {})
	if free_points(skills, level) == 0 or value(skills, key) >= MAX_EACH:
		return false
	skills[key] = value(skills, key) + 1
	data.skills = skills
	return true


## Daño extra de un ataque. attack_number: 1 es el primero de la semana.
static func bonus(class_index: int, level: int, s: Dictionary, attack_number: int, boss: bool, skills: Dictionary) -> int:
	var total := value(skills, "power")
	if boss:
		total += 2 * value(skills, "hunter")
	if level >= LEVELS[0]:
		total += int([s.str, s.agi, s.int][class_index])
	if level >= LEVELS[1]:
		match class_index:
			0: total += 8 if boss else 0
			1: total += 15 if attack_number == 1 else 0
			2: total += 8 if attack_number % 2 == 0 else 0
	if level >= LEVELS[2]:
		match class_index:
			0: total += 6
			2: total += 10 if boss else 0
	return total


## Probabilidad añadida de que un objeto salga de mejor calidad.
static func luck(class_index: int, level: int, skills: Dictionary) -> float:
	return 0.05 * value(skills, "luck") + (0.25 if class_index == 1 and level >= LEVELS[2] else 0.0)
