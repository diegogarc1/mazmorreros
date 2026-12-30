class_name Gym
## Visitas al gimnasio: se comprueba la ubicación al entrar y al salir.
## La ubicación se guarda solo en el teléfono; nunca se envía.

const RADIUS_METERS := 150.0
const MAX_ACCURACY := 100.0
const MIN_SECONDS := 30 * 60
const MAX_SECONDS := 4 * 60 * 60
const DAYS_BETWEEN_MOVES := 7


## Distancia en metros entre dos puntos (fórmula de haversine).
static func distance(lat1: float, lng1: float, lat2: float, lng2: float) -> float:
	var a := pow(sin(deg_to_rad(lat2 - lat1) / 2), 2) \
		+ cos(deg_to_rad(lat1)) * cos(deg_to_rad(lat2)) * pow(sin(deg_to_rad(lng2 - lng1) / 2), 2)
	return 6371000.0 * 2 * asin(sqrt(a))


## location: {lat, lng, accuracy, mock}. Devuelve "" si sirve o el motivo si no.
static func location_problem(location: Dictionary) -> String:
	if location.get("mock", false):
		return "La ubicación es simulada; no cuenta."
	if float(location.accuracy) > MAX_ACCURACY:
		return "La señal es poco precisa. Activa la ubicación precisa y prueba cerca de una ventana."
	return ""


## data es lo que se guarda en el teléfono; las tres funciones devuelven el mensaje a mostrar.
static func register(data: Dictionary, location: Dictionary, date: String) -> String:
	var problem := location_problem(location)
	if problem != "":
		return problem
	# Sin este límite bastaría con "mover" el gimnasio a donde uno esté.
	if data.has("gym") and Rules.days_between(data.gym.date, date) < DAYS_BETWEEN_MOVES:
		return "Solo puedes cambiar de gimnasio una vez por semana."
	data.gym = {"lat": location.lat, "lng": location.lng, "date": date}
	data.erase("checkin")
	return "Gimnasio guardado en tu teléfono."


static func check_in(data: Dictionary, location: Dictionary, now: float, date: String) -> String:
	var problem := _at_gym(data, location)
	if problem != "":
		return problem
	if data.get("gym_days", {}).has(date):
		return "La visita de hoy ya cuenta."
	data.checkin = {"time": now, "date": date}
	return "Entrada registrada. Vuelve a esta pantalla a los 30 minutos y marca la salida."


static func check_out(data: Dictionary, location: Dictionary, now: float) -> String:
	if not data.has("checkin"):
		return "Primero marca la entrada."
	var elapsed := now - float(data.checkin.time)
	if elapsed > MAX_SECONDS:
		data.erase("checkin")
		return "Pasaron más de 4 horas; la visita no cuenta. Marca la entrada de nuevo."
	if elapsed < MIN_SECONDS:
		return "Faltan %d minutos para que cuente." % ceili((MIN_SECONDS - elapsed) / 60.0)
	var problem := _at_gym(data, location)
	if problem != "":
		return problem
	var date: String = data.checkin.date
	data.erase("checkin")
	var days: Dictionary = data.get("gym_days", {})
	var week := Rules.monday_of(date)
	if days.keys().filter(func(d): return Rules.monday_of(d) == week).size() >= Rules.MAX_PER_WEEK:
		return "Ya llevas 5 visitas esta semana. ¡Descansa!"
	days[date] = true
	data.gym_days = days
	return "¡Visita completada! +100 XP y Fuerza."


static func _at_gym(data: Dictionary, location: Dictionary) -> String:
	if not data.has("gym"):
		return "Primero guarda la ubicación de tu gimnasio."
	var problem := location_problem(location)
	if problem != "":
		return problem
	var meters := distance(location.lat, location.lng, data.gym.lat, data.gym.lng)
	if meters > RADIUS_METERS:
		return "Estás a %d m de tu gimnasio." % roundi(meters)
	return ""
