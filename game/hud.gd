class_name Hud
extends MarginContainer
## La pantalla principal: quién eres arriba, el enemigo en medio y los botones abajo.

signal wanted(what: String)

## Los cuatro destinos del menú: [clave, texto, icono].
const MENU := [["today", "Hoy", "misiones"], ["hero", "Héroe", "personaje"], ["story", "Mapa", "aventura"], ["crew", "Cuadrilla", "cuadrilla"]]

var level: Label
var who: Label
var xp: StatBar
var streak: Label
var coins: Label
var steps: StatBar
var chapter: Label
var enemy_name: Label
var enemy_bar: StatBar
var message: Label
var permission: Button
var attack: Button
var attack_title: Label
var attack_note: Label
var next_chapter: Button
var leave_practice: Button
var steps_row: HBoxContainer
var menu := {}  # clave -> botón.

var _space: Control
var _bubble: PanelContainer
var _pips: Array[TextureRect] = []
var _badges := {}
var _practice_row: HBoxContainer
var _banner: Control
var _bottom: VBoxContainer
var _fighting := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in ["left", "right", "bottom"]:
		add_theme_constant_override("margin_" + side, 22)
	add_theme_constant_override("margin_top", 58)
	var all := UI.column(12)
	add_child(all)
	_build_top(all)
	_build_enemy(all)
	_space = Control.new()
	_space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	all.add_child(_space)
	_bottom = UI.column(12)
	all.add_child(_bottom)
	_build_bottom(_bottom)


func _process(_delta: float) -> void:
	_bubble.visible = message.text != ""


## Altura de la pantalla donde deben pisar los luchadores: dentro del hueco que dejan los textos y los botones.
func ground_line() -> float:
	var free := _space.get_global_rect()
	# Durante el asalto, la barra de golpear ocupa la parte de abajo.
	return minf(free.end.y - (430.0 if _fighting else 14.0), free.get_center().y + 170.0)


## En pleno asalto solo se ve al enemigo: los botones sobran.
func set_fighting(active: bool) -> void:
	_fighting = active
	_bottom.visible = not active


func _build_top(all: VBoxContainer) -> void:
	level = UI.title("1", 34, UI.INK)
	level.autowrap_mode = TextServer.AUTOWRAP_OFF
	var badge := PanelContainer.new()
	badge.add_theme_stylebox_override("panel", UI.box(UI.AMBER, Color("b8671f"), 4, 8, 14))
	badge.custom_minimum_size = Vector2(70, 70)
	badge.add_child(level)
	who = UI.title("", 28, UI.CREAM, HORIZONTAL_ALIGNMENT_LEFT)
	_outline(who)
	xp = StatBar.new(Color("9a6bff"), 30)
	var about := UI.column(4)
	about.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	about.add_child(who)
	about.add_child(xp)
	streak = UI.title("0", 28)
	coins = UI.title("0", 28)
	all.add_child(UI.row([badge, about, _chip("racha", Color("ff8a4a"), streak), _chip("moneda", UI.AMBER, coins),
		UI.icon_button("ajustes", wanted.emit.bind("settings"), 66)], 10))
	steps = StatBar.new(Color("3fa88f"), 36)
	steps_row = UI.row([UI.icon("pasos", 40, Color("7fe0c6")), steps, UI.icon_button("actualizar", wanted.emit.bind("refresh"), 56)], 10)
	all.add_child(steps_row)


func _chip(icon_name: String, color: Color, value: Label) -> PanelContainer:
	var chip := PanelContainer.new()
	chip.add_theme_stylebox_override("panel", UI.box(Color(UI.CARD, 0.9), UI.EDGE, 0, 10))
	value.autowrap_mode = TextServer.AUTOWRAP_OFF
	chip.add_child(UI.row([UI.icon(icon_name, 30, color), value], 6))
	return chip


func _build_enemy(all: VBoxContainer) -> void:
	chapter = UI.label("", 25, Color("e8c79a"))
	_outline(chapter)
	all.add_child(chapter)
	enemy_name = UI.title("", 38)
	_outline(enemy_name)
	all.add_child(enemy_name)
	enemy_bar = StatBar.new(UI.RED, 42)
	var line := UI.row([], 8)
	for i in 3:
		_pips.append(UI.icon("calavera", 34 if i < 2 else 46))
		line.add_child(_pips[i])
	line.add_child(enemy_bar)
	all.add_child(line)


func _build_bottom(all: VBoxContainer) -> void:
	message = UI.label("", 27, UI.CREAM, HORIZONTAL_ALIGNMENT_LEFT)
	_bubble = PanelContainer.new()
	_bubble.add_theme_stylebox_override("panel", UI.box(Color(UI.NIGHT, 0.88), UI.EDGE, 0, 12))
	_bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var face := Picture.new("tizon", 84, 84)
	face.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_bubble.add_child(UI.row([face, message], 16))
	all.add_child(_bubble)
	permission = UI.button("Dar permiso", wanted.emit.bind("permission"), "Primary", "pasos")
	permission.hide()
	all.add_child(permission)

	next_chapter = UI.button("Otro capítulo", wanted.emit.bind("next_chapter"))
	leave_practice = UI.button("Dejar la práctica", wanted.emit.bind("leave_practice"), "Quiet")
	_practice_row = UI.row([next_chapter, leave_practice], 10)
	for button in [next_chapter, leave_practice]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size.y = 70
	_practice_row.hide()
	all.add_child(_practice_row)

	attack = UI.button("", wanted.emit.bind("attack"), "Primary")
	attack.custom_minimum_size.y = 116
	attack_title = UI.title("¡Atacar!", 42, UI.INK)
	attack_note = UI.label("", 25, UI.INK)
	var words := UI.column(-4)
	words.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.add_child(attack_title)
	words.add_child(attack_note)
	attack.add_child(words)
	all.add_child(attack)

	var line := UI.row([], 10)
	for entry in MENU:
		line.add_child(_menu_button(entry[0], entry[1], entry[2]))
	all.add_child(line)


func _menu_button(key: String, text: String, icon_name: String) -> Button:
	var button := UI.button(text, wanted.emit.bind(key), "", icon_name)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size = Vector2(0, 112)
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	button.add_theme_font_size_override("font_size", 24)
	button.add_theme_constant_override("icon_max_width", 46)
	button.add_theme_color_override("icon_normal_color", UI.AMBER)
	button.add_theme_color_override("icon_hover_color", UI.AMBER)
	for state in ["normal", "hover", "pressed"]:
		var style: StyleBoxFlat = UI.theme().get_stylebox(state, "Button").duplicate()
		style.set_content_margin_all(8)
		style.bg_color.a = 0.95
		button.add_theme_stylebox_override(state, style)
	var badge := UI.title("", 22, Color.WHITE)
	badge.autowrap_mode = TextServer.AUTOWRAP_OFF
	badge.custom_minimum_size = Vector2(34, 32)
	badge.add_theme_stylebox_override("normal", UI.box(UI.RED, Color("7d1f24"), 0, 5, 8))
	badge.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	badge.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	badge.offset_top = -6
	badge.offset_right = 5
	badge.hide()
	button.add_child(badge)
	_badges[key] = badge
	menu[key] = button
	return button


## Aviso pequeño sobre un botón del menú. Vacío lo quita.
func set_badge(key: String, text: String) -> void:
	_badges[key].text = text
	_badges[key].visible = text != ""


## Calaveras de los tres enemigos: vencidos apagados, el actual en rojo.
func set_pips(current: int) -> void:
	for i in 3:
		_pips[i].modulate = Color(UI.MUTED, 0.35) if i < current else (Color("ff6b5e") if i == current else Color(UI.CREAM, 0.8))


func set_practice(active: bool, can_change: bool) -> void:
	_practice_row.visible = active
	next_chapter.visible = can_change


func set_attack(title: String, note: String, enabled: bool) -> void:
	attack_title.text = title
	attack_note.text = note
	attack_note.visible = note != ""
	attack.disabled = not enabled
	for text in [attack_title, attack_note]:
		text.add_theme_color_override("font_color", UI.INK if enabled else Color(UI.MUTED, 0.8))


## Rótulo grande que cruza la pantalla: la entrada de un jefe.
func announce(over: String, name: String) -> void:
	if _banner:
		_banner.queue_free()
	var band := PanelContainer.new()
	_banner = band
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.09, 0.02, 0.05, 0.86)
	style.border_color = UI.RED
	style.border_width_top = 4
	style.border_width_bottom = 4
	style.set_content_margin_all(20)
	band.add_theme_stylebox_override("panel", style)
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	band.top_level = true
	var words := UI.column(0)
	words.add_child(UI.title(over, 30, Color("ff8a78")))
	words.add_child(UI.title(name, 54))
	band.add_child(words)
	add_child(band)
	band.size.x = get_viewport_rect().size.x
	band.position.y = get_viewport_rect().size.y * 0.6
	var tween := band.create_tween()
	tween.tween_property(band, "position:x", 0.0, 0.22).from(-band.size.x).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_interval(1.7)
	tween.tween_property(band, "position:x", band.size.x, 0.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.tween_callback(band.queue_free)
	band.tree_exited.connect(func(): if _banner == band: _banner = null)


func _outline(text: Label) -> void:
	text.add_theme_color_override("font_outline_color", UI.INK)
	text.add_theme_constant_override("outline_size", 10)
