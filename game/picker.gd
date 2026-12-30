class_name Picker
extends HBoxContainer
## Elegir una opción con flechas a los lados.

signal changed

var selected := 0

var _options: Array = []
var _value: Label


func _init(options: Array) -> void:
	_options = options
	add_theme_constant_override("separation", 12)
	add_child(UI.icon_button("izquierda", _step.bind(-1), 76, ""))
	_value = UI.title("", 34)
	add_child(_value)
	add_child(UI.icon_button("derecha", _step.bind(1), 76, ""))
	select(0)


func select(index: int) -> void:
	selected = index
	_value.text = _options[index]
	changed.emit()


func _step(by: int) -> void:
	select(posmod(selected + by, _options.size()))
