class_name Screen
extends PanelContainer
## Pantalla completa con título, contenido que se desplaza y un botón para volver.

## El jugador ha tocado otra pestaña de esta misma sección.
signal tab_wanted(key: String)

var body: VBoxContainer
var footer: VBoxContainer

var _heading: Label
var _scroll: ScrollContainer


func build(heading: String, icon_name: String) -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background := StyleBoxFlat.new()
	background.bg_color = UI.NIGHT
	background.set_content_margin_all(28)
	background.content_margin_top = 60
	add_theme_stylebox_override("panel", background)
	var all := UI.column(18)
	add_child(all)
	_heading = UI.title(heading, 44, UI.CREAM, HORIZONTAL_ALIGNMENT_LEFT)
	all.add_child(UI.row([UI.icon(icon_name, 52, UI.AMBER), _heading], 18))
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.scroll_deadzone = 14  # Un toque con un poco de temblor sigue siendo un toque.
	_scroll.follow_focus = true
	all.add_child(_scroll)
	body = UI.column(16)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(body)
	footer = UI.column(12)
	all.add_child(footer)
	footer.add_child(UI.button("Volver", hide, "Quiet"))
	hide()
	visibility_changed.connect(_on_visibility)


## Pestañas bajo el título: [clave, texto]. Devuelve sus botones, por si llevan aviso.
func add_tabs(entries: Array, active: String) -> void:
	var line := UI.row([], 8)
	for entry in entries:
		var on: bool = entry[0] == active
		var button := UI.button(entry[1], func(): if not on: tab_wanted.emit(entry[0]), "Worn" if on else "Quiet")
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size.y = 72
		button.add_theme_font_size_override("font_size", 28)
		line.add_child(button)
	var all := _scroll.get_parent()
	all.add_child(line)
	all.move_child(line, 1)


func _on_visibility() -> void:
	if not is_visible_in_tree():
		return
	_scroll.scroll_vertical = 0
	Sound.play("abrir")
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.14)
