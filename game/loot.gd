class_name Loot
## Objetos que sueltan los enemigos. El equipado suma daño.

const SLOTS := ["Arma", "Armadura", "Amuleto"]
const RARITIES := {1: "común", 2: "raro", 3: "épico"}
const NAMES := [
	["Hoja", "Maza", "Daga", "Lanza", "Hacha"],
	["Coraza", "Capa", "Yelmo", "Escudo", "Botas"],
	["Amuleto", "Anillo", "Talismán", "Colgante", "Broche"],
]
const ORIGINS := ["de hueso", "del guerrero", "del Nigromante"]


## enemy: 0 y 1 son monstruos, 2 es el jefe (suelta mejores objetos).
static func roll(enemy: int, rng: RandomNumberGenerator, origins: Array = ORIGINS, luck := 0.0) -> Dictionary:
	var slot := rng.randi_range(0, 2)
	var bonus: int
	if enemy == 2:
		bonus = 3 if rng.randf() < 0.3 + luck else 2
	else:
		bonus = 2 if rng.randf() < 0.2 + luck else 1
	return {"slot": slot, "bonus": bonus, "name": "%s %s" % [NAMES[slot][rng.randi_range(0, NAMES[slot].size() - 1)], origins[enemy]]}


## Entrega el objeto de un enemigo una sola vez por semana. Devuelve {} si ya se entregó.
static func claim(data: Dictionary, week: String, enemy: int, rng: RandomNumberGenerator, origins: Array = ORIGINS, luck := 0.0) -> Dictionary:
	var key := "%s:%d" % [week, enemy]
	var claimed: Array = data.get("claimed", [])
	if key in claimed:
		return {}
	claimed.append(key)
	data.claimed = claimed
	var item := roll(enemy, rng, origins, luck)
	add(data, item)
	return item


static func add(data: Dictionary, item: Dictionary) -> void:
	var items: Array = data.get("items", [])
	items.append(item)
	data.items = items
	# Se equipa solo si el hueco estaba vacío; lo demás lo decide el jugador.
	if equipped_index(data, item.slot) < 0:
		equip(data, items.size() - 1)


static func equip(data: Dictionary, index: int) -> void:
	var equipped: Dictionary = data.get("equipped", {})
	equipped[str(int(data.items[index].slot))] = index
	data.equipped = equipped


static func equipped_index(data: Dictionary, slot: int) -> int:
	return int(data.get("equipped", {}).get(str(slot), -1))


static func bonus(data: Dictionary) -> int:
	var total := 0
	for slot in SLOTS.size():
		var index := equipped_index(data, slot)
		if index >= 0:
			total += int(data.items[index].bonus)
	return total


## Calidad (0 a 3) de lo que lleva en cada hueco: arma, armadura y amuleto.
static func qualities(data: Dictionary) -> Array:
	return range(SLOTS.size()).map(func(slot):
		var index := equipped_index(data, slot)
		return int(data.items[index].bonus) if index >= 0 else 0)


## Los 3 objetos sueltos (sin equipar) que se usarían en la forja: los más viejos de la misma calidad.
static func forge_candidates(data: Dictionary) -> Array:
	var items: Array = data.get("items", [])
	for quality in [1, 2]:
		var found := []
		for index in items.size():
			if int(items[index].bonus) == quality and equipped_index(data, int(items[index].slot)) != index:
				found.append(index)
		if found.size() >= 3:
			return found.slice(0, 3)
	return []


## Doña Brasa funde 3 objetos sueltos en uno de mejor calidad. Devuelve {} si no alcanza.
static func forge(data: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var used := forge_candidates(data)
	if used.is_empty():
		return {}
	var items: Array = data.items
	var slot := int(items[used[0]].slot)
	var result := {"slot": slot, "bonus": int(items[used[0]].bonus) + 1,
		"name": "%s de Doña Brasa" % NAMES[slot][rng.randi_range(0, NAMES[slot].size() - 1)]}
	var kept := []
	var equipped := {}
	for index in items.size():
		if index in used:
			continue
		# Al quitar objetos cambian las posiciones: se corrige lo equipado.
		if equipped_index(data, int(items[index].slot)) == index:
			equipped[str(int(items[index].slot))] = kept.size()
		kept.append(items[index])
	kept.append(result)
	data.items = kept
	data.equipped = equipped
	if equipped_index(data, slot) < 0:
		equip(data, kept.size() - 1)
	return result


static func describe(item: Dictionary) -> String:
	return "%s (%s, %s) +%d" % [item.name, SLOTS[int(item.slot)].to_lower(), RARITIES[int(item.bonus)], int(item.bonus)]
