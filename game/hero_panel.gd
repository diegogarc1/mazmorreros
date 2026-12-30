class_name HeroPanel
extends Screen
## Pantalla del personaje: su forma actual, puntos para repartir y habilidades de su clase.

signal spend_requested(key: String)
signal reset_requested
signal change_requested

const STATS := [["str", "Fuerza", "gimnasio", "gimnasio"], ["agi", "Agilidad", "pasos", "meta de pasos"], ["int", "Inteligencia", "racha", "constancia"]]
const POINT_ICONS := {"power": "equipo", "hunter": "calavera", "luck": "moneda"}

var _view: HeroView
var _title: Label
var _stats: HBoxContainer
var _free: Label
var _points := {}
var _abilities: VBoxContainer


func _ready() -> void:
	build("Tu héroe", "personaje")
	add_tabs([["hero", "Héroe"], ["gear", "Equipo"], ["chests", "Cofres"]], "hero")
	_view = HeroView.new(400, true)
	body.add_child(_view)
	_title = UI.title("", 34)
	body.add_child(_title)
	_stats = UI.row([], 10)
	body.add_child(_stats)
	body.add_child(UI.label("Tu forma de los últimos 7 días, de 0 a 5.", 22, UI.MUTED))
	_free = UI.section("")
	body.add_child(_free)
	for key in Skills.POINTS:
		var info: Dictionary = Skills.POINTS[key]
		var level := UI.title("", 26, UI.AMBER, HORIZONTAL_ALIGNMENT_LEFT)
		var words := UI.column(0)
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.add_child(level)
		words.add_child(UI.label(info.text, 23, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT))
		var add := UI.button("+", spend_requested.emit.bind(key), "Primary")
		add.custom_minimum_size = Vector2(84, 76)
		add.add_theme_font_size_override("font_size", 40)
		_points[key] = [level, add]
		UI.card(body, UI.EDGE, UI.CARD, 14).add_child(UI.row([UI.icon(POINT_ICONS[key], 44, UI.AMBER), words, add]))
	body.add_child(UI.button("Repartir de nuevo", reset_requested.emit, "Quiet"))
	body.add_child(UI.section("Habilidades de clase"))
	_abilities = UI.column(10)
	body.add_child(_abilities)
	body.add_child(UI.button("Cambiar nombre y aspecto", change_requested.emit, "Quiet"))


func refresh(progress: Progress) -> void:
	var character: Dictionary = progress.data.character
	var class_index := int(character["class"])
	var level: int = progress.level_info()[0]
	var skills: Dictionary = progress.data.get("skills", {})
	_view.show_hero(character, Loot.qualities(progress.data))
	_title.text = "%s · Nivel %d" % [Look.name_of(character), level]
	UI.clear(_stats)
	var now := progress.stats()
	for i in STATS.size():
		var stat: Array = STATS[i]
		var main := i == class_index  # La que más daño le da a su clase.
		var content := UI.card(_stats, UI.AMBER if main else UI.EDGE, UI.CARD, 12)
		content.get_parent().size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var number := UI.title("%d" % now[stat[0]], 40, UI.AMBER if main else UI.CREAM)
		number.autowrap_mode = TextServer.AUTOWRAP_OFF
		number.size_flags_horizontal = Control.SIZE_FILL
		var top := UI.row([UI.icon(stat[2], 38, UI.AMBER if main else UI.CREAM), number], 10)
		top.alignment = BoxContainer.ALIGNMENT_CENTER
		content.add_child(top)
		content.add_child(UI.label(stat[1], 24))
		content.add_child(UI.label(stat[3], 20, UI.MUTED))

	var left := Skills.free_points(skills, level)
	_free.text = "Puntos por repartir: %d" % left if left > 0 else "Tus puntos (ganas uno por nivel)"
	for key in _points:
		var points := Skills.value(skills, key)
		_points[key][0].text = "%s  %d de %d" % [Skills.POINTS[key].name, points, Skills.MAX_EACH]
		_points[key][1].disabled = left == 0 or points >= Skills.MAX_EACH
	UI.clear(_abilities)
	for i in Skills.LEVELS.size():
		var ability: Array = Skills.ABILITIES[class_index][i]
		var open: bool = level >= Skills.LEVELS[i]
		var words := UI.column(0)
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.add_child(UI.title(ability[0] if open else "%s · nivel %d" % [ability[0], Skills.LEVELS[i]], 26, UI.CREAM if open else UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT))
		words.add_child(UI.label(ability[1], 23, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT))
		UI.card(_abilities, UI.GREEN if open else UI.EDGE, UI.CARD, 14).add_child(
			UI.row([UI.icon("hecho" if open else "candado", 38, UI.GREEN if open else UI.MUTED), words]))


func cheer() -> void:
	_view.cheer()
