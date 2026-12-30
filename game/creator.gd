class_name Creator
extends PanelContainer
## Crear o cambiar el personaje: origen, cara y ropa, viéndolo en 3D.

signal done

const TABS := ["Origen", "Cara", "Ropa"]
const RACE_NOTES := [
	"Humano: no sabe cuándo rendirse. Es su mejor virtud.",
	"Orco: levanta piedras por gusto y colmillos por genética.",
	"Elfo: lleva cuatrocientos años caminando, y sin despeinarse.",
	"No muerto: ya descansó bastante.",
]
const CLASS_NOTES := [
	"Golpea con Fuerza: crece cada vez que vas al gimnasio.",
	"Golpea con Agilidad: crece cuando cumples tu meta de pasos.",
	"Golpea con Inteligencia: crece con tu constancia.",
]
const NAMES := ["Brunilda", "Tadeo", "Lumbre", "Nieves", "Roque", "Marea", "Cardo", "Sauce", "Olmo", "Ceniza", "Trueno", "Avena", "Zarza", "Bruno", "Aurora", "Corzo"]

var choices := []  # Sexo, raza y clase.

var _look := {}  # Solo lo que ha tocado el jugador; lo demás es lo típico de su origen.
var _name: LineEdit
var _go: Button
var _view: HeroView
var _hint: Label
var _tabs: Choice
var _pages: Array[Control] = []
var _skin: Choice
var _style: Picker
var _hair: Choice
var _detail: Picker
var _detail_box: HBoxContainer
var _outfit: Choice
var _outfit_name: Label
var _hat: Choice
var _filling := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background := StyleBoxFlat.new()
	background.bg_color = UI.NIGHT
	background.set_content_margin_all(28)
	background.content_margin_top = 56
	add_theme_stylebox_override("panel", background)
	var column := UI.column(12)
	add_child(column)

	# El nombre va arriba para que el teclado no lo tape.
	_name = LineEdit.new()
	_name.placeholder_text = "Ponle nombre"
	_name.max_length = Look.MAX_NAME
	_name.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.custom_minimum_size.y = 80
	_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name.add_theme_font_size_override("font_size", 34)
	_name.text_submitted.connect(func(_text): _name.release_focus())
	var surprise := UI.button("Al azar", _surprise, "", "actualizar")
	surprise.custom_minimum_size = Vector2(200, 80)
	column.add_child(UI.row([_name, surprise], 10))

	_view = HeroView.new(260, true)
	_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(_view)

	_tabs = Choice.new(TABS, 3, 72)
	_tabs.changed.connect(_show_page)
	column.add_child(_tabs)
	var stack := MarginContainer.new()
	stack.custom_minimum_size.y = 396
	column.add_child(stack)
	for i in TABS.size():
		var page := UI.column(12)
		_pages.append(page)
		stack.add_child(page)
	_build_origin(_pages[0])
	_build_face(_pages[1])
	_build_clothes(_pages[2])
	_go = UI.button("¡A la aventura!", func():
		_name.release_focus()
		done.emit(), "Primary")
	column.add_child(_go)
	_fill()
	_show_page()


func _build_origin(page: VBoxContainer) -> void:
	for entry in [[Rules.SEXES, 2, 66], [Rules.RACES, 4, 76],
			[[[Rules.CLASSES[0], "armadura"], [Rules.CLASSES[1], "equipo"], [Rules.CLASSES[2], "racha"]], 3, 76]]:
		var choice := Choice.new(entry[0], entry[1], entry[2])
		choices.append(choice)
		page.add_child(choice)
		choice.changed.connect(_origin_changed)
	choices[1].changed.connect(func(): _look.erase("skin"); _look.erase("detail"); _origin_changed())
	_hint = UI.label("", 25, UI.AMBER)
	_hint.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(_hint)


func _build_face(page: VBoxContainer) -> void:
	_skin = Choice.new(Look.SKINS[0], 6, 64)
	page.add_child(_line("Piel", _skin))
	_style = Picker.new(Look.STYLES)
	page.add_child(_line("Pelo", _style))
	_hair = Choice.new(Look.HAIRS, 9, 64)
	page.add_child(_line("Color", _hair))
	_detail_box = _line("Rasgo", null)
	page.add_child(_detail_box)
	for entry in [[_skin, "skin"], [_style, "hair"], [_hair, "color"]]:
		entry[0].changed.connect(_trait_changed.bind(entry[0], entry[1]))


func _build_clothes(page: VBoxContainer) -> void:
	_outfit_name = UI.title("", 30, UI.AMBER)
	page.add_child(_outfit_name)
	_outfit = Choice.new(range(Look.OUTFITS.size()).map(func(_i): return Color.WHITE), 7, 96)
	_outfit.changed.connect(_trait_changed.bind(_outfit, "outfit"))
	page.add_child(_outfit)
	_hat = Choice.new(["Sin nada", "Con sombrero"], 2, 76)
	_hat.changed.connect(_trait_changed.bind(_hat, "hat"))
	page.add_child(_hat)
	page.add_child(UI.label("Tu arma y tu armadura cambian solas con lo que lleves puesto en «Equipo».", 24, UI.MUTED))


func _line(text: String, control: Control) -> HBoxContainer:
	var name := UI.label(text, 25, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT)
	name.size_flags_horizontal = Control.SIZE_FILL
	name.custom_minimum_size.x = 82
	var line := UI.row([name], 10)
	if control:
		control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(control)
	return line


## Lo elegido hasta ahora.
func character() -> Dictionary:
	return {"sex": choices[0].selected, "race": choices[1].selected, "class": choices[2].selected,
		"name": _name.text.strip_edges(), "look": _look.duplicate()}


## Carga un personaje que ya existe para cambiarlo.
func edit(saved: Dictionary) -> void:
	_go.text = "Guardar"
	_look = (saved.get("look", {}) as Dictionary).duplicate()
	_name.text = saved.get("name", "")
	for i in 3:
		choices[i].mark(int(saved[["sex", "race", "class"][i]]))
	_fill()
	_tabs.select(0)


func _origin_changed() -> void:
	_fill()


func _trait_changed(control: Control, key: String) -> void:
	if _filling:
		return
	_look[key] = control.selected
	_fill()


## Pone cada control en lo que toca y rehace al héroe.
func _fill() -> void:
	if _filling or choices.size() < 3 or not _hat:
		return
	_filling = true
	var now := character()
	var look := Look.of(now)
	var race: int = now.race
	var job: int = now["class"]
	_hint.text = RACE_NOTES[race] + "\n" + CLASS_NOTES[job]
	_skin.set_colors(Look.SKINS[race])
	_skin.mark(look.skin)
	_style.select(look.hair)
	_hair.mark(look.color)
	# Los rasgos cambian con la raza: la barba no le sienta bien a un esqueleto.
	if not _detail or _detail.get_meta("race") != race:
		if _detail:
			_detail_box.remove_child(_detail)
			_detail.queue_free()
		_detail = Picker.new(Look.DETAILS[race])
		_detail.set_meta("race", race)
		_detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_detail.changed.connect(_trait_changed.bind(_detail, "detail"))
		_detail_box.add_child(_detail)
	_detail.select(look.detail)
	var home: Dictionary = Look.HOME[race][job]
	_outfit.set_colors(Look.DYES.map(func(dye): return [dye.get("main", home.main), dye.get("cape", home.cape)]))
	_outfit.mark(look.outfit)
	_outfit_name.text = Look.OUTFITS[look.outfit]
	_hat.set_text(1, "Con " + Look.HAT_NAMES[job].to_lower())
	_hat.mark(look.hat)
	_filling = false
	_preview()


func _preview() -> void:
	var now := character()
	if _tabs.selected == 1:  # Para elegir peinado hay que verlo.
		now.look.hat = 0
	_view.show_hero(now, [1, 1, 0])


func _show_page() -> void:
	for i in _pages.size():
		_pages[i].visible = i == _tabs.selected
	_view.look_close(_tabs.selected == 1)
	_preview()


## Un personaje completo al azar.
func _surprise() -> void:
	for i in 3:
		choices[i].mark(randi() % [2, 4, 3][i])
	_look = {"skin": randi() % 6, "hair": randi() % Look.STYLES.size(), "color": randi() % Look.HAIRS.size(),
		"detail": randi() % 5, "outfit": randi() % Look.OUTFITS.size(), "hat": randi() % 2}
	_name.text = NAMES.pick_random()
	_fill()
	_view.cheer()
