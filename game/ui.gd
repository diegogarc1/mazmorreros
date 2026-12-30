class_name UI
## El aspecto del juego: noche violeta, luz de farol y esquinas talladas.

const NIGHT := Color("140d1f")
const CARD := Color("241a35")
const RAISED := Color("3a2b55")
const EDGE := Color("54407a")
const AMBER := Color("ffb347")
const CREAM := Color("f6ead6")
const MUTED := Color("b3a4c9")
const INK := Color("1d1026")
const RED := Color("d8433f")
const GREEN := Color("7fd68a")
const BLUE := Color("6fb7ff")
## Color de cada calidad: 1 común, 2 raro, 3 épico.
const RARITY := {1: Color("d5cce0"), 2: Color("5fb0ff"), 3: Color("cf86ff")}
const SLOT_ICONS := ["equipo", "armadura", "amuleto"]

static var _theme: Theme


## Caja de esquinas cortadas. depth: grosor del borde de abajo, que le da relieve.
static func box(color: Color, edge: Color, depth := 0, margin := 18, cut := 12) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = edge
	style.set_border_width_all(2)
	style.border_width_bottom = 2 + depth
	style.set_corner_radius_all(cut)
	style.corner_detail = 1
	style.set_content_margin_all(margin)
	return style


static func theme() -> Theme:
	if _theme:
		return _theme
	_theme = Theme.new()
	_theme.default_font_size = 28
	for type in ["Label", "RichTextLabel", "CheckButton"]:
		_theme.set_color("default_color" if type == "RichTextLabel" else "font_color", type, CREAM)
	var bold := FontVariation.new()
	bold.base_font = ThemeDB.fallback_font
	bold.variation_embolden = 0.7
	_theme.set_type_variation("Title", "Label")
	_theme.set_font("font", "Title", bold)
	_theme.set_color("font_color", "Title", CREAM)

	_button_style("Button", RAISED, EDGE, CREAM, bold)
	_button_style("Primary", AMBER, Color("b8671f"), INK, bold)
	_button_style("Quiet", CARD, EDGE, MUTED, bold)
	_button_style("Worn", Color("4a3524"), AMBER, CREAM, bold)
	for type in ["Primary", "Quiet", "Worn"]:
		_theme.set_type_variation(type, "Button")

	_theme.set_stylebox("panel", "PanelContainer", box(CARD, EDGE))
	_theme.set_stylebox("normal", "LineEdit", box(Color("0d0816"), EDGE, 0, 16))
	_theme.set_stylebox("focus", "LineEdit", box(Color(0, 0, 0, 0), AMBER, 0, 16))
	_theme.set_color("font_color", "LineEdit", CREAM)
	_theme.set_color("font_placeholder_color", "LineEdit", Color(MUTED, 0.75))
	_theme.set_color("caret_color", "LineEdit", AMBER)
	for state in ["checked", "checked_mirrored"]:
		_theme.set_icon(state, "CheckButton", load("res://assets/ui/encendido.svg"))
		_theme.set_icon("un" + state, "CheckButton", load("res://assets/ui/apagado.svg"))
	for state in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
		_theme.set_stylebox(state, "CheckButton", StyleBoxEmpty.new())
	for state in ["font_pressed_color", "font_hover_color", "font_hover_pressed_color", "font_focus_color"]:
		_theme.set_color(state, "CheckButton", CREAM)
	var grabber := box(EDGE, EDGE, 0, 4, 4)
	for state in ["grabber", "grabber_highlight", "grabber_pressed"]:
		_theme.set_stylebox(state, "VScrollBar", grabber)
	_theme.set_stylebox("scroll", "VScrollBar", StyleBoxEmpty.new())
	return _theme


static func _button_style(type: String, color: Color, edge: Color, text: Color, font: Font) -> void:
	var normal := box(color, edge, 6)
	var pressed := box(color.darkened(0.12), edge, 0)
	pressed.expand_margin_top = -4  # Se hunde al tocarlo.
	pressed.content_margin_top += 6
	var disabled := box(Color(color.lerp(NIGHT, 0.7), 0.9), Color(edge.lerp(NIGHT, 0.6), 0.9), 2)
	for entry in [["normal", normal], ["hover", normal], ["pressed", pressed], ["hover_pressed", pressed], ["disabled", disabled], ["focus", StyleBoxEmpty.new()]]:
		_theme.set_stylebox(entry[0], type, entry[1])
	for state in ["", "_hover", "_pressed", "_focus", "_hover_pressed"]:
		_theme.set_color("font%s_color" % state, type, text)
		_theme.set_color("icon%s_color" % ("_normal" if state == "" else state), type, text)
	_theme.set_color("font_disabled_color", type, Color(MUTED, 0.6))
	_theme.set_color("icon_disabled_color", type, Color(MUTED, 0.5))
	_theme.set_font("font", type, font)
	_theme.set_font_size("font_size", type, 30)


static func label(text: String, font_size: int, color := CREAM, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var result := Label.new()
	result.text = text
	result.horizontal_alignment = align
	result.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	result.add_theme_font_size_override("font_size", font_size)
	result.add_theme_color_override("font_color", color)
	return result


static func title(text: String, font_size: int, color := CREAM, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var result := label(text, font_size, color, align)
	result.theme_type_variation = "Title"
	return result


## kind: "" normal, "Primary" para la acción principal, "Quiet" para lo secundario.
static func button(text: String, action: Callable, kind := "", icon_name := "") -> Button:
	var result := Button.new()
	result.text = text
	result.theme_type_variation = kind
	result.custom_minimum_size.y = 84
	result.mouse_filter = Control.MOUSE_FILTER_PASS  # Deja arrastrar la lista desde un botón.
	if icon_name != "":
		result.icon = load("res://assets/ui/%s.svg" % icon_name)
		result.expand_icon = false
		result.add_theme_constant_override("icon_max_width", 40)
		result.add_theme_constant_override("h_separation", 14)
	result.pressed.connect(func():
		Sound.play("volver" if kind == "Quiet" else "toque")
		action.call())
	return result


## Botón cuadrado solo con un dibujo.
static func icon_button(icon_name: String, action: Callable, size := 64, kind := "Quiet") -> Button:
	var result := button("", action, kind, icon_name)
	result.custom_minimum_size = Vector2(size, size)
	result.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result.add_theme_constant_override("icon_max_width", roundi(size * 0.5))
	for state in ["normal", "hover", "pressed", "disabled"]:
		var style: StyleBoxFlat = theme().get_stylebox(state, kind if kind != "" else "Button").duplicate()
		style.set_content_margin_all(6)
		result.add_theme_stylebox_override(state, style)
	return result


static func icon(name: String, size: int, color := CREAM) -> TextureRect:
	var result := TextureRect.new()
	result.texture = load("res://assets/ui/%s.svg" % name)
	result.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	result.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	result.custom_minimum_size = Vector2(size, size)
	result.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	result.modulate = color
	return result


## Dibujo de un objeto del equipo, según la primera palabra de su nombre.
static func item_icon(item: Dictionary, size: int) -> TextureRect:
	var slot := int(item.slot)
	var kind: int = maxi(0, Loot.NAMES[slot].find(String(item.name).get_slice(" ", 0)))
	var picture := AtlasTexture.new()
	picture.atlas = load("res://assets/arte/objetos.webp")
	picture.region = Rect2(kind * 320 + 22, slot * 300 + 12, 276, 276)
	var result := icon(SLOT_ICONS[slot], size, Color.WHITE)
	result.texture = picture
	return result


## Tarjeta con contenido en columna. Devuelve la columna; la tarjeta es su padre.
static func card(parent: Node, edge := EDGE, color := CARD, margin := 18) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", box(color, edge, 0, margin))
	panel.mouse_filter = Control.MOUSE_FILTER_PASS
	parent.add_child(panel)
	var content := column(10)
	panel.add_child(content)
	return content


static func column(separation := 14) -> VBoxContainer:
	var result := VBoxContainer.new()
	result.add_theme_constant_override("separation", separation)
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return result


static func row(children: Array = [], separation := 14) -> HBoxContainer:
	var result := HBoxContainer.new()
	result.add_theme_constant_override("separation", separation)
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in children:
		result.add_child(child)
	return result


## Título de una sección dentro de una pantalla.
static func section(text: String, color := AMBER) -> Label:
	return title(text, 28, color, HORIZONTAL_ALIGNMENT_LEFT)


static func clear(node: Node) -> void:
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()


## Rectángulo de esquinas cortadas, para dibujar a mano.
static func cut_rect(rect: Rect2, cut: float) -> PackedVector2Array:
	var c := minf(cut, minf(rect.size.x, rect.size.y) / 2.0)
	var a := rect.position
	var b := rect.end
	return PackedVector2Array([Vector2(a.x + c, a.y), Vector2(b.x - c, a.y), Vector2(b.x, a.y + c), Vector2(b.x, b.y - c),
		Vector2(b.x - c, b.y), Vector2(a.x + c, b.y), Vector2(a.x, b.y - c), Vector2(a.x, a.y + c)])
