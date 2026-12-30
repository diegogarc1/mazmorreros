class_name Sound
extends Node
## Música, efectos y vibración. Sin un nodo Sound en la escena, las llamadas no hacen nada.

const FOLDER := "res://assets/audio/"
const DEFAULTS := {"music": true, "sounds": true, "vibration": true}
const MUSIC_VOLUME := -9.0
const SILENCE := -50.0

static var _me: Sound

var _settings := DEFAULTS.duplicate()
var _music: AudioStreamPlayer
var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _song := ""
var _fade: Tween


func _ready() -> void:
	_me = self
	_music = AudioStreamPlayer.new()
	add_child(_music)
	for i in 8:
		var player := AudioStreamPlayer.new()
		_players.append(player)
		add_child(player)


func _exit_tree() -> void:
	if _me == self:
		_me = null


## spread: cuánto varía el tono al azar, para que un golpe repetido no suene siempre igual.
static func play(name: String, spread := 0.0, volume := 0.0) -> void:
	if not _me or not _me._settings.sounds:
		return
	var player := _me._players[_me._next]
	_me._next = (_me._next + 1) % _me._players.size()
	player.stream = load(FOLDER + name + ".wav")
	player.pitch_scale = 1.0 + randf_range(-spread, spread)
	player.volume_db = volume
	player.play()


## Cambia de canción con un fundido. No hace nada si ya suena.
static func music(name: String) -> void:
	if _me and _me._song != name:
		_me._song = name
		_me._change_song()


static func buzz(milliseconds: int, strength := 0.5) -> void:
	if _me and _me._settings.vibration:
		Input.vibrate_handheld(milliseconds, strength)


## saved: los ajustes guardados; lo que falte queda activado.
static func apply_settings(saved: Dictionary) -> void:
	if not _me:
		return
	_me._settings = DEFAULTS.merged(saved, true)
	_me._change_song()


func _change_song() -> void:
	var wanted := _song if _settings.music else ""
	if _fade:
		_fade.kill()
	_fade = create_tween()
	if _music.playing:
		_fade.tween_property(_music, "volume_db", SILENCE, 0.5)
	_fade.tween_callback(func():
		_music.stop()
		if wanted == "":
			return
		var stream: AudioStreamWAV = load(FOLDER + "musica_" + wanted + ".wav")
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_end = roundi(stream.get_length() * stream.mix_rate)
		_music.stream = stream
		_music.volume_db = MUSIC_VOLUME
		_music.play())
