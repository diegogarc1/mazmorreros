class_name Cover
extends Control
## La portada. Se quita sola o con un toque.

signal closed

const TIME := 2.2


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var picture := Picture.new("portada", 0)
	picture.cut = 0.0
	picture.focus = 0.6
	picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(picture)
	var name := UI.title("MAZMORREROS", 86, Color("ffe2b0"))
	name.add_theme_color_override("font_outline_color", UI.INK)
	name.add_theme_constant_override("outline_size", 28)
	name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	name.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	name.offset_top = 66
	add_child(name)
	var tween := create_tween()
	tween.tween_property(name, "modulate:a", 1.0, 0.4).from(0.0)
	tween.tween_interval(TIME - 0.4)
	tween.tween_callback(leave)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		leave()


func leave() -> void:
	if mouse_filter == Control.MOUSE_FILTER_IGNORE:
		return
	mouse_filter = Control.MOUSE_FILTER_IGNORE  # Ya no estorba mientras se desvanece.
	closed.emit()
	var fade := create_tween()
	fade.tween_property(self, "modulate:a", 0.0, 0.3)
	fade.tween_callback(queue_free)
