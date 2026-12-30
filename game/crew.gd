class_name Crew
extends Node
## Habla con Supabase: sesión sin contraseña y las funciones de server/cuadrilla.sql.

var session_path := "user://session.json"
var url := ""
var key := ""
var _session := {}


func _ready() -> void:
	var config := ConfigFile.new()
	if config.load("res://supabase.cfg") == OK:
		url = str(config.get_value("supabase", "url", "")).trim_suffix("/")
		key = str(config.get_value("supabase", "key", ""))
	if FileAccess.file_exists(session_path):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(session_path))
		if parsed is Dictionary:
			_session = parsed


func configured() -> bool:
	# Una clave secreta dentro de la app daría control total de la base de datos.
	return url.begins_with("https://") and key != "" and not key.begins_with("sb_secret_")


## Devuelve {"data": ...} si salió bien o {"error": "texto"} si no.
func rpc_call(function: String, args: Dictionary) -> Dictionary:
	var problem := await _ensure_session()
	if problem != "":
		return {"error": problem}
	var response := await _post("/rest/v1/rpc/" + function, args, str(_session.access_token))
	if response.status == 200:
		return {"data": response.body}
	return {"error": _error_text(response)}


func _ensure_session() -> String:
	if _session.has("access_token") and Time.get_unix_time_from_system() < float(_session.expires_at) - 60:
		return ""
	var response: Dictionary
	if _session.has("refresh_token"):
		response = await _post("/auth/v1/token?grant_type=refresh_token",
			{"refresh_token": _session.refresh_token})
		# Solo se empieza de cero si el servidor rechaza la sesión; sin internet se conserva.
		if response.status != 200 and not response.status in [400, 401, 403]:
			return _error_text(response)
	if response.is_empty() or response.status != 200:
		response = await _post("/auth/v1/signup", {})
	if response.status != 200 or not response.body is Dictionary or not response.body.has("access_token"):
		return _error_text(response)
	_session = {
		"access_token": response.body.access_token,
		"refresh_token": response.body.refresh_token,
		"expires_at": Time.get_unix_time_from_system() + float(response.body.expires_in),
	}
	var file := FileAccess.open(session_path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(_session))
	return ""


func _post(path: String, body: Dictionary, token := "") -> Dictionary:
	var request := HTTPRequest.new()
	request.timeout = 15
	add_child(request)
	var headers := ["apikey: " + key, "Content-Type: application/json"]
	if token != "":
		headers.append("Authorization: Bearer " + token)
	var started := request.request(url + path, headers, HTTPClient.METHOD_POST, JSON.stringify(body))
	if started != OK:
		request.queue_free()
		return {"status": 0, "body": null}
	var result: Array = await request.request_completed
	request.queue_free()
	return {"status": result[1], "body": JSON.parse_string(result[3].get_string_from_utf8())}


func _error_text(response: Dictionary) -> String:
	if response.status == 0:
		return "Sin conexión con la cuadrilla."
	if response.body is Dictionary:
		for field in ["message", "msg", "error_description"]:
			if response.body.has(field):
				return str(response.body[field])
	return "Error del servidor (%d)." % response.status
