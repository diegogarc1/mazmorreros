class_name GymPanel
extends Screen
## Pantalla del gimnasio: guardar ubicación, marcar entrada y salida.

signal location_wanted(action: String)  # "register", "in" u "out"

var _visits: StatBar
var _status: Label
var _message: Label
var _register: Button
var _check: Button
var _checked_in := false


func _ready() -> void:
	build("Gimnasio", "gimnasio")
	body.add_child(Picture.new("entreno", 300))
	var card := UI.card(body)
	card.add_child(UI.section("Visitas esta semana"))
	_visits = StatBar.new(UI.AMBER.darkened(0.15), 44)
	_visits.max_value = 5
	card.add_child(_visits)
	_status = UI.label("", 28)
	card.add_child(_status)
	_check = UI.button("Marcar entrada", func(): location_wanted.emit("out" if _checked_in else "in"), "Primary", "gimnasio")
	_check.custom_minimum_size.y = 110
	body.add_child(_check)
	_message = UI.label("", 28, UI.AMBER)
	body.add_child(_message)
	_register = UI.button("Guardar mi gimnasio aquí", func(): location_wanted.emit("register"))
	body.add_child(_register)
	body.add_child(UI.label("Marca la entrada al llegar y la salida al terminar. Cuenta a partir de 30 minutos y da 100 XP y Fuerza.", 24, UI.MUTED))
	body.add_child(UI.label("Tu ubicación se guarda solo en este teléfono.", 24, UI.MUTED))


func refresh(data: Dictionary) -> void:
	_checked_in = data.has("checkin")
	_check.text = "Marcar salida" if _checked_in else "Marcar entrada"
	_check.disabled = not data.has("gym")
	var week: String = data.get("week", "")
	var visits: int = data.get("gym_days", {}).keys().filter(func(d): return d >= week).size()
	_visits.value = visits
	_visits.text = "%d de 5" % visits
	_status.visible = true
	if not data.has("gym"):
		_status.text = "Estando en tu gimnasio, guarda su ubicación."
	elif _checked_in:
		_status.text = "Llevas %d minutos." % int((Time.get_unix_time_from_system() - float(data.checkin.time)) / 60)
	else:
		_status.visible = false


func show_message(text: String) -> void:
	_message.text = text
