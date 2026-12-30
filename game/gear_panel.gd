class_name GearPanel
extends Screen
## Pantalla del equipo: tu héroe con lo que lleva puesto, lo demás y la forja.

signal equip_requested(index: int)
signal forge_requested

var _view: HeroView
var _summary: Label
var _list: VBoxContainer
var _forge: Button
var _brasa: Label


func _ready() -> void:
	build("Equipo", "equipo")
	add_tabs([["hero", "Héroe"], ["gear", "Equipo"], ["chests", "Cofres"]], "gear")
	_view = HeroView.new(340, true)
	body.add_child(_view)
	_summary = UI.title("", 30, UI.AMBER)
	body.add_child(_summary)
	_list = UI.column(12)
	body.add_child(_list)
	var forge := UI.column(10)
	footer.add_child(forge)
	footer.move_child(forge, 0)
	_brasa = UI.label("", 25, UI.CREAM, HORIZONTAL_ALIGNMENT_LEFT)
	var face := Picture.new("brasa", 92, 92)
	face.edge = Color(Cast.COLORS[Cast.BRASA])
	forge.add_child(UI.row([face, _brasa], 14))
	_forge = UI.button("Forjar", forge_requested.emit, "Primary", "forja")
	forge.add_child(_forge)


func say(text: String) -> void:
	_brasa.text = "%s: %s" % [Cast.BRASA, text]


func refresh(data: Dictionary) -> void:
	var used := Loot.forge_candidates(data)
	_forge.disabled = used.is_empty()
	if used.is_empty():
		say("tráeme 3 objetos sin usar de la misma calidad y te forjo uno mejor.")
	else:
		say("puedo fundir en uno mejor: %s." % ", ".join(used.map(func(i): return data.items[i].name)))
	if data.has("character"):
		_view.show_hero(data.character, Loot.qualities(data))
	var items: Array = data.get("items", [])
	_summary.text = "Tu equipo suma +%d de daño" % Loot.bonus(data) if not items.is_empty() \
		else "Vence enemigos para conseguir objetos."
	UI.clear(_list)
	# Primero lo puesto; después, lo más nuevo.
	var worn := range(Loot.SLOTS.size()).map(func(slot): return Loot.equipped_index(data, slot)).filter(func(i): return i >= 0)
	for index in worn:
		_list.add_child(_item(data, index, true))
	for index in range(items.size() - 1, -1, -1):
		if index not in worn:
			_list.add_child(_item(data, index, false))


func _item(data: Dictionary, index: int, on: bool) -> Button:
	var item: Dictionary = data.items[index]
	var color: Color = UI.RARITY[int(item.bonus)]
	var button := UI.button("", func(): if not on: equip_requested.emit(index), "Worn" if on else "")
	button.custom_minimum_size.y = 112
	var words := UI.column(0)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	words.add_child(UI.title(item.name, 28, color, HORIZONTAL_ALIGNMENT_LEFT))
	var note := "Puesto"
	if not on:
		var current: int = data.items[Loot.equipped_index(data, int(item.slot))].bonus if Loot.equipped_index(data, int(item.slot)) >= 0 else 0
		note = "Mejor que el tuyo" if int(item.bonus) > current else "Tocar para equipar"
	words.add_child(UI.label("%s · %s · %s" % [Loot.SLOTS[int(item.slot)], Loot.RARITIES[int(item.bonus)], note], 22,
		UI.AMBER if on else (UI.GREEN if note.begins_with("Mejor") else UI.MUTED), HORIZONTAL_ALIGNMENT_LEFT))
	var bonus := UI.title("+%d" % int(item.bonus), 36, color)
	bonus.autowrap_mode = TextServer.AUTOWRAP_OFF
	bonus.size_flags_horizontal = Control.SIZE_SHRINK_END
	var line := UI.row([UI.item_icon(item, 88), words, bonus], 14)
	line.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 18)
	line.offset_bottom = -20
	button.add_child(line)
	return button
