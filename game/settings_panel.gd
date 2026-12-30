class_name SettingsPanel
extends Screen
## Sonido, vibración, forma de combatir y modo práctica.

signal changed(settings: Dictionary)
signal guide_wanted

var practice: CheckButton

var _switches := {}


func _ready() -> void:
	build("Ajustes", "ajustes")
	var sound := UI.card(body)
	for entry in [["music", "Música"], ["sounds", "Efectos de sonido"], ["vibration", "Vibración"]]:
		_switches[entry[0]] = _switch(entry[1])
		_switches[entry[0]].toggled.connect(func(_on): _send())
		sound.add_child(_switches[entry[0]])
	var play := UI.card(body)
	_switches.duel = _switch("Combate con toques")
	_switches.duel.toggled.connect(func(_on): _send())
	play.add_child(_switches.duel)
	play.add_child(UI.label("Golpea y esquiva tocando en el momento justo. Hacerlo bien da monedas; el daño es el mismo.", 24, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT))
	practice = _switch("Modo práctica")
	practice.toggled.connect(func(on): if on: hide())
	play.add_child(practice)
	play.add_child(UI.label("Pelea sin gastar ataques. No cuenta ni da premios.", 24, UI.MUTED, HORIZONTAL_ALIGNMENT_LEFT))
	body.add_child(UI.button("Ver la guía otra vez", func():
		hide()
		guide_wanted.emit(), "Quiet"))
	body.add_child(UI.label("Mazmorreros %s" % ProjectSettings.get_setting("application/config/version", ""), 22, UI.MUTED))


func refresh(settings: Dictionary) -> void:
	for key in _switches:
		_switches[key].set_pressed_no_signal(settings.get(key, true))


func _send() -> void:
	var settings := {}
	for key in _switches:
		settings[key] = _switches[key].button_pressed
	changed.emit(settings)


func _switch(text: String) -> CheckButton:
	var result := CheckButton.new()
	result.text = text
	result.custom_minimum_size.y = 72
	result.mouse_filter = Control.MOUSE_FILTER_PASS
	result.add_theme_font_size_override("font_size", 30)
	result.toggled.connect(func(_on): Sound.play("toque"))
	return result
