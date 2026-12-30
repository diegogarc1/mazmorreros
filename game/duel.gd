class_name Duel
extends Control
## El asalto: tres golpes en su momento justo y dos respuestas del enemigo que esquivar.
## Hacerlo bien da monedas y energía, pero nunca cambia el daño: ese ya está decidido.

signal _decided(grade: int)

const SHARES := [0.3, 0.6, 1.0]  # Parte del daño que se ha visto tras cada golpe.
const ENERGY := 100
const SKILLS := ["Juicio del alba", "Danza de sombras", "Luna rota"]
const SKILL_ICONS := ["armadura", "equipo", "racha"]
const WORDS := ["", "¡Bien!", "¡Perfecto!"]
const GUARD_WORDS := ["¡Ay!", "¡Bloqueado!", "¡Esquivado!"]
const COLORS := [Color("d5cce0"), Color("7fd68a"), Color("ffd257")]
## Mitad del ancho de cada zona, en partes de la barra.
const GOOD := 0.15
const PERFECT := 0.05
const PASSES := 3.0  # Vueltas del marcador antes de golpear solo.
## Margen en segundos para esquivar y para bloquear.
const DODGE := 0.12
const BLOCK := 0.27

enum { IDLE, STRIKE, GUARD }

var dealt := 1.0  # Parte del daño que ya debe verse.

var _mode := IDLE
var _time := 0.0
var _period := 1.0
var _target := 0.5
var _impact := 1.0
var _tapped := -1.0
var _round := 0
var _results: Array[int] = []
var _dungeon: Dungeon
var _energy := 0
var _skill: Button
var _hint: Label
var _bar: StatBar
var _bottom: VBoxContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bottom = UI.column(12)
	add_child(_bottom)
	_bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_bottom.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_bottom.offset_left = 40
	_bottom.offset_right = -40
	_bottom.offset_top = -170
	_bottom.offset_bottom = -44
	_bar = StatBar.new(Color("6fb7ff"), 34)
	_bar.max_value = ENERGY
	_bottom.add_child(_bar)
	_skill = UI.button("", func(): _decide(3), "Primary", "racha")
	_skill.mouse_filter = Control.MOUSE_FILTER_STOP  # Si dejara pasar el toque, contaría como un golpe normal.
	_skill.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	_bottom.add_child(_skill)
	_hint = UI.title("", 32)
	_hint.add_theme_color_override("font_outline_color", UI.INK)
	_hint.add_theme_constant_override("outline_size", 12)
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hint)
	hide()


## Un combate completo. Devuelve cómo ha ido: aciertos, monedas y energía que queda.
func fight(dungeon: Dungeon, kills: bool, class_index: int, energy: int) -> Dictionary:
	_dungeon = dungeon
	_energy = clampi(energy, 0, ENERGY)
	_results = []
	_skill.text = SKILLS[class_index]
	_skill.icon = load("res://assets/ui/%s.svg" % SKILL_ICONS[class_index])
	var result := {"perfect": 0, "good": 0, "skill": 0, "dodge": 0, "block": 0, "coins": 0, "energy": 0}
	_show_energy()
	show()
	for i in 3:
		_round = i
		_dungeon.aim()
		var grade := await _strike(i)
		dealt = SHARES[i]
		_results.append(grade)
		var last: bool = kills and i == 2
		if grade == 3:
			_energy = 0
			_show_energy()
			result.skill += 1
			_shout(SKILLS[_dungeon.hero_class()], Color("ffe9a8"), true, 60)
			await _dungeon.special(last)
		else:
			if grade > 0:
				result[["", "good", "perfect"][grade]] += 1
				_shout(WORDS[grade], COLORS[grade], true)
				Sound.play("perfecto" if grade == 2 else "bien")
			_gain([5, 12, 22][grade])
			await _dungeon.strike(grade, last)
		if i < 2:
			var guard := await _guard(i)
			if guard > 0:
				result[["", "block", "dodge"][guard]] += 1
			_gain([0, 6, 14][guard])
			_shout(GUARD_WORDS[guard], [Color("ff8a78"), Color("ffe2b0"), Color("8fd8ff")][guard], false)
			await _dungeon.counter(guard)
	_mode = IDLE
	hide()
	if not kills:
		_dungeon.rest()
	dealt = 1.0
	result.coins = coins(result)
	result.energy = _energy
	return result


static func coins(result: Dictionary) -> int:
	return 2 * result.perfect + result.good + 3 * result.skill + result.dodge


## Resumen de una línea para el mensaje de después.
static func summary(result: Dictionary) -> String:
	var parts := []
	for entry in [["skill", "habilidad", "habilidades"], ["perfect", "golpe perfecto", "golpes perfectos"], ["good", "golpe bueno", "golpes buenos"], ["dodge", "esquiva", "esquivas"], ["block", "bloqueo", "bloqueos"]]:
		var amount: int = result[entry[0]]
		if amount > 0:
			parts.append("%d %s" % [amount, entry[1] if amount == 1 else entry[2]])
	return ", ".join(parts)


func _strike(index: int) -> int:
	_mode = STRIKE
	_time = 0.0
	_period = [1.05, 0.95, 0.82][clampi(_dungeon.shown_enemy(), 0, 2)] * (1.0 - 0.07 * index)
	_target = randf_range(0.4, 0.8)
	_hint.text = "Toca en la zona dorada"
	_bottom.show()
	_skill.visible = _energy >= ENERGY
	_bar.visible = not _skill.visible
	queue_redraw()
	return await _decided


func _guard(index: int) -> int:
	_mode = GUARD
	_time = 0.0
	_tapped = -1.0
	_impact = randf_range(1.0, 1.45) - 0.1 * index
	_hint.text = "¡Esquiva cuando se cierre el círculo!"
	_bottom.hide()
	_dungeon.wind_up(_impact)
	queue_redraw()
	return await _decided


func _process(delta: float) -> void:
	if _mode == IDLE:
		return
	_time += delta
	if _mode == STRIKE and _time >= _period * PASSES:
		_decide(0)
	elif _mode == GUARD and _time >= _impact + (0.0 if _tapped >= 0.0 else 0.07):
		_decide(guard_grade(_tapped - _impact) if _tapped >= 0.0 else 0)
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		tap()
		accept_event()


## Un toque en cualquier parte de la pantalla.
func tap() -> void:
	if _mode == STRIKE:
		# Un toque heredado de la pantalla anterior no debe gastar el golpe.
		if _time > 0.12:
			_decide(strike_grade(_marker() - _target))
	elif _mode == GUARD and _tapped < 0.0:
		_tapped = _time
		Sound.buzz(15, 0.3)


static func strike_grade(distance: float) -> int:
	if absf(distance) <= PERFECT:
		return 2
	return 1 if absf(distance) <= GOOD else 0


static func guard_grade(delay: float) -> int:
	if absf(delay) <= DODGE:
		return 2
	return 1 if absf(delay) <= BLOCK else 0


func _decide(grade: int) -> void:
	if _mode == IDLE:
		return
	_mode = IDLE
	_hint.text = ""
	_skill.hide()
	_bar.show()
	queue_redraw()
	_decided.emit(grade)


## Dónde está el marcador: va y viene.
func _marker() -> float:
	return pingpong(_time / _period, 1.0)


func _gain(amount: int) -> void:
	var before := _energy
	_energy = mini(ENERGY, _energy + amount)
	_show_energy()
	if _energy == ENERGY and before < ENERGY:
		Sound.play("listo")


func _show_energy() -> void:
	_bar.text = "Energía"
	_bar.value = _energy


func _draw() -> void:
	if _mode == STRIKE:
		_draw_meter()
	elif _mode == GUARD:
		_draw_ring()


func _draw_meter() -> void:
	var width := minf(size.x - 80.0, 720.0)
	var rect := Rect2((size.x - width) / 2.0, size.y - 300.0, width, 74.0)
	_hint.position = Vector2(20, rect.position.y - 118)
	_hint.size = Vector2(size.x - 40, 44)
	# Un rombo por golpe: los dados, el actual y los que faltan.
	for i in 3:
		var at := Vector2(size.x / 2.0 + (i - 1) * 46.0, rect.position.y - 40.0)
		var color := Color(UI.MUTED, 0.45)
		if i < _results.size():
			color = COLORS[mini(_results[i], 2)]
		elif i == _round:
			color = UI.CREAM
		var r := 17.0 if i == _round else 12.0
		draw_colored_polygon(PackedVector2Array([at + Vector2(0, -r), at + Vector2(r, 0), at + Vector2(0, r), at + Vector2(-r, 0)]), color)
	draw_colored_polygon(UI.cut_rect(rect.grow(6), 18), UI.INK)
	draw_colored_polygon(UI.cut_rect(rect, 14), Color("2b1f42"))
	for zone in [[GOOD, Color("4fae6a")], [PERFECT, Color("ffc940")]]:
		var from := maxf(0.0, _target - zone[0])
		var to := minf(1.0, _target + zone[0])
		draw_rect(Rect2(rect.position + Vector2(from * width, 6), Vector2((to - from) * width, rect.size.y - 12)), zone[1])
	draw_rect(Rect2(rect.position + Vector2((_target - PERFECT) * width, 6), Vector2(PERFECT * 2 * width, 14)), Color(1, 1, 1, 0.4))
	var x := rect.position.x + _marker() * width
	draw_colored_polygon(UI.cut_rect(Rect2(x - 9, rect.position.y - 14, 18, rect.size.y + 28), 6), UI.INK)
	draw_colored_polygon(UI.cut_rect(Rect2(x - 5, rect.position.y - 10, 10, rect.size.y + 20), 4), Color.WHITE)


## El círculo que se cierra sobre el héroe: hay que tocar cuando encaja con el marcado.
func _draw_ring() -> void:
	var at := _dungeon.head_position(true) * size + Vector2(0, 0.09 * size.x)
	var goal := 0.125 * size.x
	_hint.position = Vector2(20, size.y - 330)
	_hint.size = Vector2(size.x - 40, 44)
	var left := _impact - _time
	var color: Color = Color("ff6b5e")
	if absf(left) <= DODGE:
		color = Color("8fd8ff")
	elif absf(left) <= BLOCK:
		color = Color("ffd257")
	draw_arc(at, goal, 0, TAU, 48, Color(UI.INK, 0.8), 20.0)
	draw_arc(at, goal, 0, TAU, 48, Color(color, 0.95), 10.0)
	if _tapped < 0.0:
		var radius := goal + maxf(left, -0.05) * size.x * 0.34
		draw_arc(at, radius, 0, TAU, 56, Color(UI.INK, 0.55), 16.0)
		draw_arc(at, radius, 0, TAU, 56, Color.WHITE, 7.0)


## Palabra grande que salta sobre quien la provoca.
func _shout(text: String, color: Color, on_enemy: bool, font_size := 54) -> void:
	var word := UI.title(text, font_size, color)
	word.autowrap_mode = TextServer.AUTOWRAP_OFF
	word.add_theme_color_override("font_outline_color", UI.INK)
	word.add_theme_constant_override("outline_size", 18)
	word.mouse_filter = Control.MOUSE_FILTER_IGNORE
	word.set_meta("word", true)
	add_child(word)
	word.reset_size()
	word.pivot_offset = word.size / 2.0
	# A los pies de cada uno: arriba taparía la vida del enemigo y el número del daño.
	var x := size.x / 2.0 if font_size > 54 else _dungeon.head_position(not on_enemy).x * size.x
	word.position = Vector2(x, size.y - 440.0) - word.size / 2.0
	word.position.x = clampf(word.position.x, 16.0, maxf(16.0, size.x - word.size.x - 16.0))
	var tween := word.create_tween()
	tween.tween_property(word, "scale", Vector2.ONE, 0.16).from(Vector2.ONE * 1.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_interval(0.45)
	tween.tween_property(word, "modulate:a", 0.0, 0.25)
	tween.tween_callback(word.queue_free)
