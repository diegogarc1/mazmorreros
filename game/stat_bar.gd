class_name StatBar
extends Control
## Barra que se vacía o se llena poco a poco; al bajar deja un rastro claro.

var color := UI.RED
var text := "":
	set(new_text):
		text = new_text
		queue_redraw()
var max_value := 1.0
var value := 0.0:
	set(new_value):
		var falling := new_value < value
		value = new_value
		_move(falling)

var _shown := 0.0
var _trail := 0.0
var _tween: Tween


func _init(bar_color := UI.RED, height := 40.0) -> void:
	color = bar_color
	custom_minimum_size.y = height
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _move(falling: bool) -> void:
	if _tween:
		_tween.kill()
	var share := clampf(value / maxf(max_value, 1.0), 0.0, 1.0)
	if not is_inside_tree():
		_draw_at(share, share)
		return
	_tween = create_tween()
	if falling:
		_tween.tween_method(func(s): _draw_at(s, _trail), _shown, share, 0.12)
		_tween.tween_interval(0.25)
		_tween.tween_method(func(s): _draw_at(_shown, s), maxf(_trail, share), share, 0.35)
	else:
		_tween.tween_method(func(s): _draw_at(s, s), _shown, share, 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _draw_at(shown: float, trail: float) -> void:
	_shown = shown
	_trail = trail
	queue_redraw()


func _draw() -> void:
	var cut := size.y * 0.28
	draw_colored_polygon(UI.cut_rect(Rect2(Vector2.ZERO, size), cut), Color("0d0816"))
	var inside := Rect2(Vector2(3, 3), size - Vector2(6, 6))
	for part in [[_trail, Color("ffe2b0")], [_shown, color]]:
		var width: float = inside.size.x * part[0]
		if width >= 2.0:
			draw_colored_polygon(UI.cut_rect(Rect2(inside.position, Vector2(width, inside.size.y)), cut * 0.8), part[1])
	if _shown * inside.size.x > 20:
		# Brillo de arriba.
		draw_rect(Rect2(inside.position + Vector2(cut, 2), Vector2(inside.size.x * _shown - cut * 2, size.y * 0.14)), Color(1, 1, 1, 0.25))
	if text != "":
		var font := ThemeDB.fallback_font
		var font_size := roundi(size.y * 0.62)
		var at := Vector2(0, (size.y + font.get_ascent(font_size) - font.get_descent(font_size)) / 2.0)
		draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_CENTER, size.x, font_size, 8, UI.INK)
		draw_string(font, at, text, HORIZONTAL_ALIGNMENT_CENTER, size.x, font_size, Color.WHITE)
