class_name ExpeditionPanel
extends PanelContainer
## La expedición, en la mitad de abajo: arriba se ve la sala en 3D.

const STAT_ICONS := {"str": "gimnasio", "agi": "pasos", "int": "racha"}

signal room_entered(enemy: Dictionary)
signal resolved(won: bool)
signal finished(state: Dictionary)

var _title: Label
var _text: Label
var _buttons: Array[Button] = []
var _actions: Array[Callable] = [Callable(), Callable()]
var _track: Array[Control] = []  # Las monedas de cada sala.
var _state := {}
var _icons := []  # Con qué stat se intenta cada opción; vacío si no es una prueba.
var _class := 0
var _stats := {}
var _rng: RandomNumberGenerator


func _ready() -> void:
	add_theme_stylebox_override("panel", UI.box(UI.NIGHT, UI.AMBER, 0, 26, 0))
	custom_minimum_size.y = 490
	grow_vertical = Control.GROW_DIRECTION_BEGIN
	set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	var column := UI.column(12)
	add_child(column)
	_title = UI.title("", 29, UI.AMBER, HORIZONTAL_ALIGNMENT_LEFT)
	var top := UI.row([_title], 10)
	for reward in Expedition.REWARDS:
		var amount := UI.title(str(reward), 26)
		amount.autowrap_mode = TextServer.AUTOWRAP_OFF
		_track.append(UI.row([UI.icon("moneda", 26, UI.AMBER), amount], 3))
		top.add_child(_track[-1])
	column.add_child(top)
	_text = UI.label("", 27)
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(_text)
	for i in 2:
		var button := UI.button("", func(): _actions[i].call(), "", "racha")
		button.add_theme_font_size_override("font_size", 27)
		_buttons.append(button)
		column.add_child(button)
	hide()


func begin(class_index: int, s: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	_class = class_index
	_stats = s
	_rng = rng
	_state = Expedition.start(rng)
	show()
	return Expedition.PLACES[_state.place]


func enter_room() -> void:
	var event: Dictionary = Expedition.EVENTS[_state.events[_state.room]]
	_title.text = Expedition.PLACES[_state.place].name
	for i in _track.size():
		_track[i].modulate.a = 1.0 if i == _state.room else 0.35
	_text.text = event.text
	var labels := []
	for option in event.options:
		labels.append("%s · %d%%" % [option[0], roundi(100 * Expedition.chance(option[1], _stats, _class))])
	_icons = event.options.map(func(option): return STAT_ICONS[option[1]])
	_offer(labels[0], _choose.bind(event.options[0]), labels[1], _choose.bind(event.options[1]))
	room_entered.emit(Expedition.ENEMIES[event.enemy] if event.has("enemy") else {})


func _choose(option: Array) -> void:
	var won := _rng.randf() < Expedition.chance(option[1], _stats, _class)
	Expedition.settle(_state, won)
	for button in _buttons:
		button.hide()
	_text.text = option[2] if won else option[3]
	_icons = []
	resolved.emit(won)
	await get_tree().create_timer(1.7).timeout
	if not won:
		_text.text += "\nVuelves con %d monedas." % _state.loot
		_offer("Terminar", _finish)
	elif _state.room < Expedition.REWARDS.size():
		_text.text += "\nLlevas %d monedas. ¿Vas a por %d más? Si fallas, pierdes la mitad." % [
			_state.loot, Expedition.REWARDS[_state.room]]
		_offer("Seguir", enter_room, "Volver con %d monedas" % _state.loot, _finish)
	else:
		_text.text += "\n¡Expedición completa! Vuelves con %d monedas." % _state.loot
		_offer("Terminar", _finish)


func _offer(first: String, first_action: Callable, second := "", second_action := Callable()) -> void:
	_buttons[0].text = first
	_buttons[1].text = second
	_actions = [first_action, second_action]
	_buttons[0].show()
	_buttons[1].visible = second != ""
	for i in 2:
		_buttons[i].icon = load("res://assets/ui/%s.svg" % _icons[i]) if _icons else null
	_buttons[0].theme_type_variation = "" if _icons else "Primary"


func _finish() -> void:
	hide()
	finished.emit(_state)
