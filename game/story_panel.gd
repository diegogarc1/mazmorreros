class_name StoryPanel
extends Screen
## El diario de la aventura: el mapa dibujado y cada capítulo con su escena y sus diálogos.

const REGION_COLORS := [Color("ffb347"), Color("7cc4ff"), Color("ff9db0")]
## Dónde está cada capítulo en la lámina del mapa (900 × 1600).
const MAP_SIZE := Vector2(900, 1600)
const PLACES := [Vector2(640, 1372), Vector2(232, 1130), Vector2(716, 1130), Vector2(330, 968), Vector2(196, 868), Vector2(706, 778), Vector2(255, 600), Vector2(590, 432), Vector2(735, 512)]
const PORTRAITS := {Cast.TIZON: "tizon", Cast.MORFEL: "morfel", Cast.VERA: "vera", Cast.BRASA: "brasa"}

var _map: VBoxContainer
var _page: VBoxContainer
var _back: Button
var _current := 0
var _cleared: Array = []
var _week := 0


func _ready() -> void:
	build("El Gran Letargo", "aventura")
	_map = UI.column(14)
	body.add_child(_map)
	_page = UI.column(16)
	body.add_child(_page)
	_back = UI.button("Ver el mapa", show_map, "", "aventura")
	footer.add_child(_back)
	footer.move_child(_back, 0)


## week: semanas desde el comienzo; cleared: semanas en las que se venció la mazmorra.
func open_map(week: int, cleared: Array) -> void:
	_week = week
	_current = week % Story.CHAPTERS.size()
	_cleared = cleared
	show_map()
	show()


## Último capítulo descubierto. En la segunda vuelta ya se conocen todos.
func _known() -> int:
	return Story.CHAPTERS.size() - 1 if _week >= Story.CHAPTERS.size() else _current


func show_map() -> void:
	UI.clear(_map)
	_heading.text = "El Gran Letargo"
	_page.hide()
	_back.hide()
	_map.show()
	var width := maxf(size.x, 400.0) - 56.0
	var zoom := width / MAP_SIZE.x
	var picture := Picture.new("mapa", MAP_SIZE.y * zoom)
	picture.edge = UI.EDGE
	picture.mouse_filter = Control.MOUSE_FILTER_PASS
	_map.add_child(picture)
	# Lo que aún no se ha descubierto queda bajo la niebla.
	var region := Story.region_of(_known())
	if region < 2:
		picture.add_child(_fog(width, MAP_SIZE.y * zoom, [1010.0, 705.0][region] * zoom))
	for i in Story.CHAPTERS.size():
		if Story.region_of(i) <= region:
			picture.add_child(_node(i, PLACES[i] * zoom))
	_map.add_child(UI.title("%d. %s" % [_current + 1, Story.CHAPTERS[_current].title], 32, REGION_COLORS[Story.region_of(_current)]))
	_map.add_child(UI.button("Leer este capítulo", open_chapter.bind(_current), "Primary", "calavera"))
	_map.add_child(UI.button("Volver a ver el prólogo", open_prologue, "Quiet"))
	# Se abre a la altura del capítulo actual.
	await get_tree().process_frame
	await get_tree().process_frame
	if _map.visible and is_inside_tree():
		_scroll.scroll_vertical = roundi(PLACES[_current].y * zoom - _scroll.size.y * 0.55)


func _fog(width: float, height: float, until: float) -> Control:
	var fog := Control.new()
	fog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fog.size = Vector2(width, height)
	fog.draw.connect(func():
		var dark := Color(UI.NIGHT, 0.94)
		fog.draw_rect(Rect2(4, 4, width - 8, until - 90), dark)
		fog.draw_polygon(PackedVector2Array([Vector2(4, until - 86), Vector2(width - 4, until - 86), Vector2(width - 4, until + 60), Vector2(4, until + 60)]),
			PackedColorArray([dark, dark, Color(UI.NIGHT, 0.0), Color(UI.NIGHT, 0.0)])))
	var words := UI.title("Tierras por descubrir", 32, UI.MUTED)
	words.position = Vector2(0, until * 0.55)
	words.size = Vector2(width, 50)
	fog.add_child(words)
	return fog


func _node(index: int, at: Vector2) -> Button:
	var known := index <= _known()
	var now := index == _current
	var color: Color = REGION_COLORS[Story.region_of(index)]
	var side := 88.0 if now else 68.0
	var button := UI.button("" if not known else str(index + 1), open_chapter.bind(index), "", "candado" if not known else "")
	button.add_theme_constant_override("icon_max_width", 30)
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.add_theme_font_size_override("font_size", 38 if now else 30)
	button.disabled = not known
	for state in ["normal", "hover", "pressed", "disabled"]:
		var style := UI.box(Color(UI.NIGHT, 0.88) if not now else color, UI.CREAM if now else (color if known else UI.MUTED), 0, 4, 22)
		style.set_border_width_all(5)
		button.add_theme_stylebox_override(state, style)
	for state in ["font_color", "font_hover_color", "font_pressed_color"]:
		button.add_theme_color_override(state, UI.INK if now else color)
	button.custom_minimum_size = Vector2(side, side)
	button.size = button.custom_minimum_size
	button.position = at - button.size / 2.0
	button.pivot_offset = button.size / 2.0
	if now:  # El de esta semana late.
		var beat := button.create_tween().set_loops()
		beat.tween_property(button, "scale", Vector2.ONE * 1.12, 0.6).set_trans(Tween.TRANS_SINE)
		beat.tween_property(button, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_SINE)
	elif known:
		var done := UI.icon("hecho", 26, UI.GREEN)
		done.position = Vector2(side - 20, -8)
		button.add_child(done)
	return button


func open_prologue() -> void:
	_turn_page("Prólogo")
	_scene("prologo")
	_tell(Story.PROLOGUE)
	show()


func open_chapter(index: int) -> void:
	var chapter: Dictionary = Story.CHAPTERS[index]
	_turn_page("%d. %s" % [index + 1, chapter.title])
	if index == 0:
		_scene("prologo")
		_tell(Story.PROLOGUE)
	_scene("escena_%d" % index)
	_tell(chapter.intro)
	_talk(Cast.INTRO[index])
	var passed := _week >= Story.CHAPTERS.size() or index < _current
	if passed or _week in _cleared:
		_page.add_child(UI.section("Después de la batalla", REGION_COLORS[Story.region_of(index)]))
		_ending(index)
	show()


## Solo el final del capítulo, justo después de vencer.
func open_victory(index: int) -> void:
	_turn_page("¡Victoria!")
	_scene("escena_%d" % index)
	_ending(index)
	show()


func _ending(index: int) -> void:
	_tell(Story.CHAPTERS[index].outro)
	_talk(Cast.OUTRO[index])
	if index == Story.CHAPTERS.size() - 1:
		_scene("epilogo")
		_tell(Story.EPILOGUE)


func _turn_page(title: String) -> void:
	_heading.text = title
	UI.clear(_page)
	_map.hide()
	_page.show()
	_back.show()
	_scroll.scroll_vertical = 0


func _scene(art: String) -> void:
	var picture := Picture.new(art, 360)
	picture.edge = UI.EDGE
	_page.add_child(picture)


func _tell(text: String) -> void:
	var words := UI.label(text, 29, Color("e9dcc4"), HORIZONTAL_ALIGNMENT_LEFT)
	words.add_theme_constant_override("line_spacing", 7)
	_page.add_child(words)


## Cada frase, en un bocadillo junto a la cara de quien habla. Morfel habla desde el otro lado.
func _talk(lines: Array) -> void:
	for line in lines:
		var who: String = line[0]
		var color := Color(Cast.COLORS[who])
		var face := Picture.new(PORTRAITS[who], 112, 112)
		face.edge = color
		var bubble := PanelContainer.new()
		bubble.add_theme_stylebox_override("panel", UI.box(UI.CARD, color.darkened(0.4), 0, 18))
		bubble.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bubble.mouse_filter = Control.MOUSE_FILTER_PASS
		var side := HORIZONTAL_ALIGNMENT_RIGHT if who == Cast.MORFEL else HORIZONTAL_ALIGNMENT_LEFT
		var words := UI.column(2)
		words.add_child(UI.title(who, 26, color, side))
		words.add_child(UI.label(line[1], 27, UI.CREAM, side))
		bubble.add_child(words)
		_page.add_child(UI.row([bubble, face] if who == Cast.MORFEL else [face, bubble], 14))
