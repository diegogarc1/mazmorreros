class_name Guide
extends Control
## La primera visita: Tizón señala cada parte de la pantalla.

signal finished

var _steps := []  # [control que se ilumina o null, texto]
var _index := 0
var _card: PanelContainer
var _text: Label
var _next: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_card = PanelContainer.new()
	_card.add_theme_stylebox_override("panel", UI.box(UI.CARD, UI.AMBER, 4, 20, 18))
	add_child(_card)
	var content := UI.column(16)
	_card.add_child(content)
	_text = UI.label("", 29, UI.CREAM, HORIZONTAL_ALIGNMENT_LEFT)
	content.add_child(UI.row([Picture.new("tizon", 130, 130), _text], 18))
	_next = UI.button("Siguiente", next, "Primary")
	_next.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var skip := UI.button("Saltar", finish, "Quiet")
	skip.custom_minimum_size.x = 160
	content.add_child(UI.row([skip, _next], 12))
	hide()


func start(steps: Array) -> void:
	_steps = steps
	_index = -1
	show()
	next()


func next() -> void:
	_index += 1
	if _index >= _steps.size():
		finish()
		return
	_text.text = _steps[_index][1]
	_next.text = "¡Vamos!" if _index == _steps.size() - 1 else "Siguiente"
	# La tarjeta va en la mitad donde no tape lo que señala.
	var hole := _hole()
	_card.size = Vector2(size.x - 60, 0)
	await get_tree().process_frame
	_card.size = Vector2(size.x - 60, 0)
	var y := (size.y - _card.size.y) / 2.0
	if hole.size.y > 0.0:
		y = hole.end.y + 30.0 if hole.get_center().y < size.y / 2.0 else hole.position.y - _card.size.y - 30.0
	_card.position = Vector2(30, y)
	queue_redraw()


func finish() -> void:
	if visible:
		hide()
		finished.emit()


func _hole() -> Rect2:
	var target = _steps[_index][0]
	return (target as Control).get_global_rect().grow(10.0) if target else Rect2()


func _draw() -> void:
	if _index < 0 or _index >= _steps.size():
		return
	var hole := _hole()
	var dark := Color(0.03, 0.01, 0.06, 0.78)
	if hole.size.y <= 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), dark)
		return
	draw_rect(Rect2(0, 0, size.x, hole.position.y), dark)
	draw_rect(Rect2(0, hole.end.y, size.x, size.y - hole.end.y), dark)
	draw_rect(Rect2(0, hole.position.y, hole.position.x, hole.size.y), dark)
	draw_rect(Rect2(hole.end.x, hole.position.y, size.x - hole.end.x, hole.size.y), dark)
	var edge := UI.cut_rect(hole, 14)
	edge.append(edge[0])
	draw_polyline(edge, UI.AMBER, 6.0)
