class_name Chests
## Cofres: se ganan o se compran con monedas del juego (nunca con dinero real).

## odds: probabilidad de que el objeto sea común, raro o épico. flame: de que salga una llama para Tizón.
const TYPES := {
	"wood": {"name": "cofre de madera", "price": 100, "odds": [0.65, 0.30, 0.05], "flame": 0.10},
	"gold": {"name": "cofre dorado", "price": 300, "odds": [0.0, 0.60, 0.40], "flame": 0.25},
}
const ORIGINS := {1: "del camino", 2: "del vigía", 3: "del alba"}
const DUPLICATE_COINS := 40
## La primera llama la tiene todo el mundo.
const FLAMES := [
	["Ámbar", Color(1.0, 0.6, 0.18)], ["Azul", Color(0.25, 0.6, 1.0)], ["Esmeralda", Color(0.25, 0.95, 0.45)],
	["Violeta", Color(0.7, 0.35, 1.0)], ["Rosa", Color(1.0, 0.4, 0.7)], ["Plata", Color(0.85, 0.92, 1.0)],
]


static func count(data: Dictionary, type: String) -> int:
	return int(data.get("chests", {}).get(type, 0))


static func add(data: Dictionary, type: String, amount := 1) -> void:
	var chests: Dictionary = data.get("chests", {})
	chests[type] = count(data, type) + amount
	data.chests = chests


static func buy(data: Dictionary, type: String) -> bool:
	var coins := int(data.get("coins", 0))
	if coins < TYPES[type].price:
		return false
	data.coins = coins - TYPES[type].price
	add(data, type)
	return true


static func flames(data: Dictionary) -> Array:
	# Los números guardados vuelven del archivo como decimales.
	return [0] + data.get("flames", []).map(func(i): return int(i))


## Abre un cofre. Devuelve {} si no hay, o {text, color}.
static func open(data: Dictionary, type: String, rng: RandomNumberGenerator, luck := 0.0) -> Dictionary:
	if count(data, type) == 0:
		return {}
	add(data, type, -1)
	if rng.randf() < TYPES[type].flame:
		return _give_flame(data, rng)
	var roll := rng.randf()
	var quality := 1
	for chance in TYPES[type].odds:
		if roll < chance:
			break
		roll -= chance
		quality += 1
	# La suerte puede subir el objeto un escalón.
	if rng.randf() < luck:
		quality += 1
	quality = mini(quality, 3)
	var slot := rng.randi_range(0, 2)
	var names: Array = Loot.NAMES[slot]
	var item := {"slot": slot, "bonus": quality, "name": "%s %s" % [names[rng.randi_range(0, names.size() - 1)], ORIGINS[quality]]}
	Loot.add(data, item)
	return {"text": Loot.describe(item), "color": [Color.WHITE, Color(0.45, 0.7, 1.0), Color(0.85, 0.5, 1.0)][quality - 1]}


static func _give_flame(data: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var owned := flames(data)
	var missing := range(FLAMES.size()).filter(func(i): return i not in owned)
	if missing.is_empty():
		data.coins = int(data.get("coins", 0)) + DUPLICATE_COINS
		return {"text": "Una llama repetida: +%d monedas" % DUPLICATE_COINS, "color": FLAMES[0][1]}
	var index: int = missing[rng.randi_range(0, missing.size() - 1)]
	data.flames = data.get("flames", []) + [index]
	data.flame = index
	return {"text": "¡Llama %s para Tizón!" % FLAMES[index][0], "color": FLAMES[index][1]}
