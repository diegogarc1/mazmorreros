class_name Expedition
## Salidas cortas en solitario: 3 salas, y en cada una decides si arriesgas o vuelves con lo ganado.

const REWARDS := [3, 6, 12]  # Monedas por superar cada sala.
const XP := 10  # Por superar al menos una sala.
const CHEST_CHANCE := 0.15  # De traer un cofre de madera al superar las 3.
const STATS := {"str": "Fuerza", "agi": "Agilidad", "int": "Inteligencia"}

const PLACES := [
	{"name": "La bodega de la posada", "region": 0, "room": "bodega"},
	{"name": "La mina de sal", "region": 1, "room": "mina"},
	{"name": "El almacén del puerto", "region": 2, "room": "puerto"},
	{"name": "La cámara del tesoro", "region": 0, "room": "tesoro"},
]

const ENEMIES := [
	{"name": "Esqueleto con sueño", "look": "dormilon", "attack": "Unarmed_Melee_Attack_Punch_A", "scale": 1.05},
	{"name": "Ladrón sonámbulo", "look": "ladron", "attack": "1H_Melee_Attack_Stab", "scale": 1.05},
]

## text, enemy (si hay pelea) y dos opciones: [qué haces, stat, si sale bien, si sale mal].
const EVENTS := [
	{"text": "Una puerta atrancada. Detrás se oye un ronquido enorme.", "options": [
		["Empujarla", "str", "La puerta cede. El que roncaba era un barril de cerveza.", "La puerta gana. Tu hombro opina lo mismo."],
		["Colarte por arriba", "agi", "Pasas por el hueco como un gato.", "El hueco era para un gato más pequeño."]]},
	{"text": "Un esqueleto bosteza y se te planta delante.", "enemy": 0, "options": [
		["Plantarle cara", "str", "Lo desmontas de un golpe.", "Te devuelve el golpe y sales corriendo."],
		["Leerle un cuento", "int", "Se queda frito antes del final.", "Se sabía el cuento. Y no le gustaba."]]},
	{"text": "El suelo está lleno de baldosas flojas.", "options": [
		["Cruzar corriendo", "agi", "Tus pies apenas tocan el suelo.", "La última baldosa no era una baldosa."],
		["Buscar el patrón", "int", "Las pisadas viejas te marcan el camino.", "Era un patrón precioso. Y falso."]]},
	{"text": "Alguien camina dormido, abrazado a un saco de monedas.", "enemy": 1, "options": [
		["Quitárselo sin despertarlo", "agi", "Ni se entera. Sigue abrazado a una piedra.", "Tenía el sueño muy ligero."],
		["Darle un susto", "str", "Suelta el saco y corre dando gritos.", "El susto te lo llevas tú."]]},
	{"text": "Tizón señala una pared: «Aquí huele a aceite del bueno».", "options": [
		["Tirar la pared", "str", "Detrás había una despensa olvidada.", "La pared sostenía el techo. Lo descubres enseguida."],
		["Buscar el resorte", "int", "Clic. La pared gira sola.", "Clac. No era ese resorte."]]},
	{"text": "Una cuerda cuelga sobre un foso negro.", "options": [
		["Balancearte", "agi", "Aterrizas de pie. Tizón aplaude sin manos.", "Aterrizas. De pie, no."],
		["Trepar a pulso", "str", "Subes sin despeinarte.", "Tus brazos piden un día de descanso."]]},
	{"text": "Un acertijo grabado: «Cuanto más la usas, más tienes».", "options": [
		["Responder «la energía»", "int", "La piedra se aparta, satisfecha.", "La piedra esperaba otra palabra."],
		["Mover la piedra", "str", "También era una respuesta.", "La piedra no acepta esa respuesta."]]},
	{"text": "Hay huellas recientes de Vera junto a una trampa desarmada.", "options": [
		["Seguir sus huellas", "int", "Te ha dejado el camino limpio. No lo admitirá.", "Ella salta más lejos que tú."],
		["Correr por el atajo", "agi", "Llegas antes que el polvo.", "Era un atajo hacia la salida."]]},
	{"text": "Un guardia dormido bloquea el pasillo, espada en mano.", "enemy": 0, "options": [
		["Rodearlo", "agi", "Pasas entre un ronquido y el siguiente.", "Pisas la única tabla que cruje."],
		["Apartarlo", "str", "Lo sientas en un rincón y te da las gracias en sueños.", "Pesa más de lo que ronca."]]},
	{"text": "Dos cofres iguales. Uno respira.", "options": [
		["Escuchar con calma", "int", "Eliges el que no ronca.", "Los dos roncaban."],
		["Abrir y saltar atrás", "agi", "¡Rápido! Solo muerde el aire.", "Muerde algo más que el aire."]]},
]


## Una por cada mitad de tu meta caminada hoy: 3 como máximo.
static func left(steps: int, goal: int, used: int) -> int:
	return maxi(0, floori(minf(float(steps) / goal, 1.5) * 2.0) - used)


static func start(rng: RandomNumberGenerator) -> Dictionary:
	var pool := range(EVENTS.size())
	var events := []
	for i in REWARDS.size():
		events.append(pool.pop_at(rng.randi_range(0, pool.size() - 1)))
	return {"place": rng.randi_range(0, PLACES.size() - 1), "events": events, "room": 0, "loot": 0, "failed": false}


## Del 45% con el stat en 0 al 95% con el stat al máximo y siendo el principal de tu clase.
static func chance(stat: String, s: Dictionary, class_index: int) -> float:
	var main: bool = stat == ["str", "agi", "int"][class_index]
	return minf(0.95, 0.45 + 0.08 * int(s[stat]) + (0.1 if main else 0.0))


## Al superar una sala se suma su premio; al fallar se pierde la mitad y se acaba.
static func settle(state: Dictionary, won: bool) -> void:
	if won:
		state.loot += REWARDS[state.room]
		state.room += 1
	else:
		state.loot = floori(state.loot / 2.0)
		state.failed = true
