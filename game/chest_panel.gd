class_name ChestPanel
extends Screen
## Cofres y llamas de Tizón.

signal open_requested(type: String)
signal buy_requested(type: String)
signal flame_requested(index: int)

var _view: HeroView
var _coins: Label
var _result: Label
var _open := {}
var _buy := {}
var _flames: Array[Button] = []
var _shown := "wood"


func _ready() -> void:
	build("Cofres", "cofres")
	_coins = UI.title("", 34, UI.AMBER, HORIZONTAL_ALIGNMENT_LEFT)
	_heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_coins.size_flags_horizontal = Control.SIZE_SHRINK_END
	_coins.autowrap_mode = TextServer.AUTOWRAP_OFF
	_heading.get_parent().add_child(UI.icon("moneda", 40, UI.AMBER))
	_heading.get_parent().add_child(_coins)
	add_tabs([["hero", "Héroe"], ["gear", "Equipo"], ["chests", "Cofres"]], "chests")
	_view = HeroView.new(300)
	body.add_child(_view)
	_result = UI.title("", 30)
	_result.custom_minimum_size.y = 84
	body.add_child(_result)
	for type in Chests.TYPES:
		var info: Dictionary = Chests.TYPES[type]
		var card := UI.card(body, UI.AMBER if type == "gold" else UI.EDGE)
		_open[type] = UI.button("", func():
			_shown = type
			open_requested.emit(type), "Primary")
		_buy[type] = UI.button("%d" % info.price, func():
			_shown = type
			buy_requested.emit(type)
			show_result({}), "", "moneda")
		_open[type].size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_buy[type].custom_minimum_size.x = 170
		card.add_child(UI.row([_open[type], _buy[type]], 12))
		# La llama se sortea antes que el objeto, y eso reduce las demás probabilidades.
		var share := func(i): return roundi(100.0 * info.odds[i] * (1.0 - info.flame))
		card.add_child(UI.label("Común %d%% · Raro %d%% · Épico %d%% · Llama %d%%" % [
			share.call(0), share.call(1), share.call(2), roundi(100 * info.flame)], 22, UI.MUTED))
	body.add_child(UI.label("Tu Suerte mejora estas probabilidades.", 22, UI.MUTED))
	body.add_child(UI.section("Llamas de Tizón"))
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	for i in Chests.FLAMES.size():
		var button := UI.button("", flame_requested.emit.bind(i), "", "racha")
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 25)
		_flames.append(button)
		grid.add_child(button)
	body.add_child(grid)


func refresh(data: Dictionary) -> void:
	var coins := int(data.get("coins", 0))
	_coins.text = str(coins)
	for type in Chests.TYPES:
		var amount := Chests.count(data, type)
		_open[type].text = "Abrir %s (%d)" % [Chests.TYPES[type].name, amount]
		_open[type].disabled = amount == 0
		_buy[type].disabled = coins < Chests.TYPES[type].price
	var owned := Chests.flames(data)
	for i in _flames.size():
		var have: bool = i in owned
		_flames[i].text = Chests.FLAMES[i][0] if have else "???"
		_flames[i].disabled = not have
		_flames[i].theme_type_variation = "Worn" if i == int(data.get("flame", 0)) else ""
		for state in ["icon_normal_color", "icon_hover_color", "icon_pressed_color"]:
			_flames[i].add_theme_color_override(state, Chests.FLAMES[i][1])


## Vacío enseña el cofre cerrado.
func show_result(result: Dictionary) -> void:
	_view.show_chest(_shown)
	_result.text = result.get("text", "")
	if result.is_empty():
		return
	_scroll.scroll_vertical = 0
	Sound.play("cofre")
	Sound.buzz(60, 0.6)
	_view.open_chest(result.color)
	_result.add_theme_color_override("font_color", result.color)
	_result.pivot_offset = _result.size / 2
	_result.scale = Vector2.ZERO
	var tween := create_tween()
	tween.tween_interval(0.3)
	tween.tween_property(_result, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
