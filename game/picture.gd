class_name Picture
extends Control
## Lámina que llena su hueco, con las esquinas cortadas del juego.

const FOLDER := "res://assets/arte/"

var texture: Texture2D:
	set(new_texture):
		texture = new_texture
		queue_redraw()
var cut := 14.0
var focus := 0.5  # Qué parte se ve si sobra alto: 0 la de arriba, 1 la de abajo.
var shade := 0.0  # Cuánto se oscurece por abajo, para leer un texto encima.
var edge := Color(0, 0, 0, 0)


func _init(art := "", height := 200.0, width := 0.0) -> void:
	if art != "":
		texture = load(FOLDER + art + ".webp")
	custom_minimum_size = Vector2(width, height)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_horizontal = Control.SIZE_EXPAND_FILL if width == 0.0 else Control.SIZE_SHRINK_CENTER
	size_flags_vertical = Control.SIZE_SHRINK_BEGIN if width > 0.0 else Control.SIZE_FILL


func _draw() -> void:
	if not texture or size.x < 2.0 or size.y < 2.0:
		return
	var points := UI.cut_rect(Rect2(Vector2.ZERO, size), cut)
	var picture := texture.get_size()
	var shown := size / maxf(size.x / picture.x, size.y / picture.y) / picture
	var from := Vector2((1.0 - shown.x) / 2.0, (1.0 - shown.y) * focus)
	var uvs := PackedVector2Array()
	for point in points:
		uvs.append(from + point / size * shown)
	draw_polygon(points, PackedColorArray([Color.WHITE]), uvs, texture)
	if shade > 0.0:
		var top := size.y * 0.3
		var dark := Color(UI.NIGHT, shade)
		var clear := Color(UI.NIGHT, 0.0)
		draw_polygon(PackedVector2Array([Vector2(0, top), Vector2(size.x, top), Vector2(size.x, size.y - cut), Vector2(size.x - cut, size.y), Vector2(cut, size.y), Vector2(0, size.y - cut)]),
			PackedColorArray([clear, clear, dark, dark, dark, dark]))
	if edge.a > 0.0:
		points.append(points[0])
		draw_polyline(points, edge, 4.0)
