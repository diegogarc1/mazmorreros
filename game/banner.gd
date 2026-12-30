class_name Banner
extends Button
## Tarjeta grande con una lámina de fondo que se puede tocar.

var title: Label
var note: Label
var badge: Label

var _picture: Picture


func _init(art: String, text_title: String, action: Callable, height := 190.0) -> void:
	custom_minimum_size.y = height
	mouse_filter = Control.MOUSE_FILTER_PASS
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for state in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]:
		add_theme_stylebox_override(state, StyleBoxEmpty.new())
	_picture = Picture.new(art, height)
	_picture.shade = 0.95
	_picture.edge = UI.EDGE
	_picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_picture)
	title = UI.title(text_title, 34, UI.CREAM, HORIZONTAL_ALIGNMENT_LEFT)
	note = UI.label("", 24, Color("e8d9b8"), HORIZONTAL_ALIGNMENT_LEFT)
	var words := UI.column(0)
	words.add_child(title)
	words.add_child(note)
	words.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	words.grow_vertical = Control.GROW_DIRECTION_BEGIN
	words.offset_left = 20
	words.offset_right = -20
	words.offset_bottom = -14
	add_child(words)
	badge = UI.title("", 26, UI.INK)
	badge.autowrap_mode = TextServer.AUTOWRAP_OFF
	badge.add_theme_stylebox_override("normal", UI.box(UI.AMBER, Color("b8671f"), 2, 8, 10))
	badge.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	badge.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	badge.offset_top = 12
	badge.offset_right = -12
	badge.hide()
	add_child(badge)
	button_down.connect(func(): _picture.modulate = Color(0.75, 0.75, 0.75))
	button_up.connect(func(): _picture.modulate = Color.WHITE)
	pressed.connect(func():
		Sound.play("toque")
		action.call())


## available: apagada, la tarjeta sigue contando por qué no se puede.
func set_available(available: bool) -> void:
	disabled = not available
	_picture.modulate = Color.WHITE if available else Color(0.5, 0.48, 0.58)
