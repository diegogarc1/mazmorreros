class_name Choice
extends GridContainer
## Elegir una opción entre varias a la vista: con texto, con dibujo o por colores.

signal changed

var selected := 0

var _buttons: Array[Button] = []
var _colors := []  # Vacío si no son muestras de color.


## options: textos, [texto, icono] o colores (uno o dos por muestra).
func _init(options: Array, per_row: int, height := 70.0) -> void:
	columns = per_row
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("h_separation", 8)
	add_theme_constant_override("v_separation", 8)
	for i in options.size():
		var option = options[i]
		var button := UI.button("", select.bind(i))
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size.y = height
		if option is String:
			button.text = option
		elif option is Array and option[0] is String:
			button.text = option[0]
			button.icon = load("res://assets/ui/%s.svg" % option[1])
			button.add_theme_constant_override("icon_max_width", 34)
		else:
			_colors.append(option)
		button.add_theme_font_size_override("font_size", 25)
		_buttons.append(button)
		add_child(button)
	_refresh()


func select(index: int) -> void:
	selected = clampi(index, 0, _buttons.size() - 1)
	_refresh()
	changed.emit()


func set_text(index: int, text: String) -> void:
	_buttons[index].text = text


## Marca una opción sin avisar.
func mark(index: int) -> void:
	selected = clampi(index, 0, _buttons.size() - 1)
	_refresh()


func set_colors(colors: Array) -> void:
	_colors = colors
	_refresh()


func _refresh() -> void:
	for i in _buttons.size():
		var on := i == selected
		if _colors.is_empty():
			_buttons[i].theme_type_variation = "Worn" if on else ""
			for state in ["normal", "hover", "pressed"]:
				var style: StyleBoxFlat = UI.theme().get_stylebox(state, "Worn" if on else "Button").duplicate()
				style.set_content_margin_all(8)
				_buttons[i].add_theme_stylebox_override(state, style)
			continue
		var pair: Array = _colors[i] if _colors[i] is Array else [_colors[i]]
		var swatch := UI.box(pair[0], UI.CREAM if on else pair[0].darkened(0.45), 0, 0, 10)
		swatch.set_border_width_all(6 if on else 3)
		for state in ["normal", "hover", "pressed", "hover_pressed"]:
			_buttons[i].add_theme_stylebox_override(state, swatch)
		UI.clear(_buttons[i])
		if pair.size() > 1:
			var half := Panel.new()
			half.add_theme_stylebox_override("panel", UI.box(pair[1], pair[1], 0, 0, 5))
			half.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_buttons[i].add_child(half)
			half.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 12)
			half.anchor_top = 0.5
			half.offset_top = 2
