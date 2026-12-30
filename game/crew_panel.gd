class_name CrewPanel
extends Screen
## Pantalla de la cuadrilla: crear, unirse con código y ver a los compañeros.

signal create_requested(crew_name: String, nickname: String)
signal join_requested(code: String, nickname: String)
signal leave_requested

const LEAVE := "Salir de la cuadrilla"

var mine := {}  # Tu personaje, con su aspecto.

var _outside: VBoxContainer
var _inside: VBoxContainer
var _nickname: LineEdit
var _crew_name: LineEdit
var _code: LineEdit
var _code_label: Label
var _members: VBoxContainer
var _message: Label
var _leave: Button
var _code_value := ""


func _ready() -> void:
	build("Cuadrilla", "cuadrilla")
	_outside = UI.column()
	body.add_child(_outside)
	_outside.add_child(Picture.new("posada", 260))
	_nickname = _field("Tu apodo", 16)
	_outside.add_child(_nickname)
	var create := UI.card(_outside)
	create.add_child(UI.section("Crear una nueva"))
	_crew_name = _field("Nombre de la cuadrilla", 16)
	create.add_child(_crew_name)
	create.add_child(UI.button("Crear", func(): create_requested.emit(_crew_name.text, _nickname.text)))
	var join := UI.card(_outside)
	join.add_child(UI.section("O entrar con un código"))
	_code = _field("Código", 6)
	join.add_child(_code)
	join.add_child(UI.button("Unirme", func(): join_requested.emit(_code.text, _nickname.text), "Primary"))

	_inside = UI.column()
	body.add_child(_inside)
	_code_label = UI.title("", 40, UI.AMBER, HORIZONTAL_ALIGNMENT_LEFT)
	var copy := UI.button("Copiar", func():
		DisplayServer.clipboard_set(_code_value)
		show_message("Código copiado: pásaselo a tus amigos."))
	copy.custom_minimum_size.x = 170
	var invite := UI.card(_inside, UI.AMBER)
	invite.add_child(UI.label("Código para invitar", 24, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT))
	invite.add_child(UI.row([_code_label, copy]))
	_inside.add_child(UI.section("Daño de esta semana"))
	_members = UI.column(12)
	_inside.add_child(_members)
	_leave = UI.button(LEAVE, _on_leave, "Quiet")
	_inside.add_child(_leave)

	_message = UI.label("", 28, UI.AMBER)
	body.add_child(_message)
	visibility_changed.connect(func(): _leave.text = LEAVE)
	update_state({})


func _process(_delta: float) -> void:
	if visible:
		var window := DisplayServer.window_get_size().y
		_avoid_keyboard(DisplayServer.virtual_keyboard_get_height() * get_viewport_rect().size.y / maxf(window, 1.0))


## Sube la pantalla para que el teclado no tape el campo ni el botón que lleva debajo.
func _avoid_keyboard(height: float) -> void:
	var shift := 0.0
	var field := get_viewport().gui_get_focus_owner()
	if height > 0.0 and field is LineEdit and is_ancestor_of(field):
		shift = maxf(0.0, field.get_global_rect().end.y - position.y + 120.0 - (size.y - height))
	position.y = -shift


func update_state(state: Dictionary) -> void:
	var inside: bool = state.get("in_crew", false)
	_inside.visible = inside
	_outside.visible = not inside
	_heading.text = state.name if inside else "Cuadrilla"
	if not inside:
		return
	_code_value = state.code
	_code_label.text = _code_value
	UI.clear(_members)
	var best: int = state.members.reduce(func(top, m): return maxi(top, int(m.damage)), 1)
	for m in state.members:
		var words := UI.column(6)
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.add_child(UI.title("%s%s" % [m.nickname, " (tú)" if m.me else ""], 30, UI.AMBER if m.me else UI.CREAM, HORIZONTAL_ALIGNMENT_LEFT))
		words.add_child(UI.label("%s %s · nivel %d · %d %s" % [Rules.RACES[int(m.race)], Rules.CLASSES[int(m["class"])], int(m.level),
			int(m.attacks), "ataque" if int(m.attacks) == 1 else "ataques"], 23, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT))
		var bar := StatBar.new(UI.RED, 32)
		bar.max_value = best
		bar.value = int(m.damage)
		bar.text = "%d de daño" % int(m.damage)
		words.add_child(bar)
		UI.card(_members, UI.AMBER if m.me else UI.EDGE, UI.CARD, 16).add_child(
			UI.row([_face(m), words], 16))


## El retrato de cada uno. De los demás solo se sabe la raza y la clase: van con su yelmo o su sombrero.
func _face(member: Dictionary) -> Picture:
	var face := Picture.new("", 116, 116)
	face.edge = UI.AMBER if member.me else UI.EDGE
	var who := {"race": int(member.race), "class": int(member["class"]), "sex": 0, "look": {"hat": 1}}
	if member.me and not mine.is_empty():
		who = mine
	face.ready.connect(func(): Bust.into(face, who), CONNECT_ONE_SHOT)
	return face


func show_message(text: String) -> void:
	_message.text = text


## Pide un segundo toque para no salir sin querer.
func _on_leave() -> void:
	if _leave.text == LEAVE:
		_leave.text = "Toca otra vez para salir"
		return
	_leave.text = LEAVE
	leave_requested.emit()


func _field(hint: String, max_length: int) -> LineEdit:
	var field := LineEdit.new()
	field.placeholder_text = hint
	field.max_length = max_length
	field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	field.custom_minimum_size.y = 80
	field.add_theme_font_size_override("font_size", 32)
	return field
