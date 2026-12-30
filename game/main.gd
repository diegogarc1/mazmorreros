extends Control

var progress := Progress.new()
var dungeon: Dungeon
var crew: Crew

var _crew_state := {}
var _crew_panel: CrewPanel
var _gym_panel: GymPanel
var _gear_panel: GearPanel
var _gym_action := ""
var _story_panel: StoryPanel
var _hero_panel: HeroPanel
var _quests_panel: QuestsPanel
var _chest_panel: ChestPanel
var _expedition_panel: ExpeditionPanel
var _settings_panel: SettingsPanel
var _rewards: RewardPanel
var _hud: Hud
var _duel: Duel
var _guide: Guide
var _boss_seen := -1  # Semana en la que ya se presentó al jefe.
var _practice_attacks := 0
var _preview_chapter := -1  # Solo en modo práctica.
var _rng := RandomNumberGenerator.new()

var _plugin: Object
var _practice := false
var _dungeon_view: SubViewport
var _practice_damage := 0
var _busy := false
var _has_steps := false
var _last_damage := 0  # El del ataque en curso; 0 si el golpe no es de la mazmorra.
var _shown_damage := 0  # Cuánto de ese daño se ha visto ya: el asalto lo reparte en tres golpes.
var _bar_before := 0.0
var _practice_energy := 0
var _back_at := -10000  # Cuándo se avisó de que otro Atrás sale del juego.
var _back_frame := -10

var _enemy_name: Label
var _enemy_bar: StatBar
var _message: Label
var _attack_button: Button
var _practice_button: CheckButton
var _permission_button: Button
var _creator: Creator
var _choices := []


func _ready() -> void:
	theme = UI.theme()
	get_tree().root.size_changed.connect(_fit_screen)
	_fit_screen()
	add_child(Sound.new())
	_build_world()
	_build_hud()
	_build_creator()
	_build_crew()
	_build_gym_and_gear()
	_build_adventure()
	_duel = Duel.new()
	add_child(_duel)
	move_child(_duel, _hud.get_index() + 1)
	_guide = Guide.new()
	add_child(_guide)
	_guide.finished.connect(func():
		progress.data.guided = true
		progress.save())
	add_child(Cover.new())
	progress.load_save()
	Sound.apply_settings(progress.data.get("settings", {}))
	_show_hero()
	dungeon.lively = true

	if Engine.has_singleton("StepsHealth"):
		_plugin = Engine.get_singleton("StepsHealth")
		_plugin.connect("steps_read", _on_steps_read)
		_plugin.connect("permission_needed", _on_permission_needed)
		_plugin.connect("unavailable", _on_unavailable)
		_plugin.connect("location_read", func(json): _on_location(JSON.parse_string(json)))
		_plugin.connect("location_permission_needed", func():
			_gym_panel.show_message("Acepta el permiso de ubicación precisa y vuelve a tocar el botón.")
			_plugin.requestLocationPermission())
		_plugin.connect("location_failed", func(reason): _gym_panel.show_message(reason))
	_refresh_steps()
	_apply()
	_sync_crew()


const WIDEST := 0.7  # Ancho máximo del juego, en partes del alto.


## En tabletas y ventanas anchas el juego es una columna centrada: a todo lo ancho, los marcadores
## taparían a los luchadores.
func _fit_screen() -> void:
	var window := get_tree().root
	var wide := window.size.x > window.size.y * WIDEST
	var base := Vector2i(roundi(1280 * WIDEST) if wide else 720, 1280)
	if window.content_scale_size != base:
		window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP if wide else Window.CONTENT_SCALE_ASPECT_EXPAND
		window.content_scale_size = base


const GROUND := 0.133  # Cuánto pisan los luchadores por debajo del centro, en partes del ancho.


func _process(delta: float) -> void:
	# La cámara encaja el ancho: la escena crece con él, y no con el alto.
	var resting := size.y / 2.0 + GROUND * size.x
	var lift := (resting - _hud.ground_line()) / size.y if _hud.visible else 0.0
	dungeon.lift = lerpf(dungeon.lift, lift, 1.0 - exp(-9.0 * delta))


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_IN and _plugin:
		_refresh_steps()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		# Android manda cada toque dos veces, en cuadros seguidos.
		var repeated := Engine.get_process_frames() - _back_frame <= 2
		_back_frame = Engine.get_process_frames()
		if not repeated:
			_go_back()


## Atrás cierra lo que esté abierto. Para salir del juego hay que tocarlo dos veces.
func _go_back() -> void:
	if _rewards.visible and not _story_panel.visible:
		_rewards.close()
		return
	# Salir a mitad de una expedición la perdería: se vuelve con su botón.
	if _expedition_panel.visible or _duel.visible:
		return
	if _guide.visible:
		_guide.finish()
		return
	for panel in [_crew_panel, _gym_panel, _gear_panel, _hero_panel, _story_panel, _quests_panel, _chest_panel, _settings_panel]:
		if panel.visible:
			panel.hide()
			return
	if _creator.visible and progress.has_character():
		_creator.hide()
		return
	if _creator.visible or Time.get_ticks_msec() - _back_at < 3000:
		get_tree().quit()
		return
	_back_at = Time.get_ticks_msec()
	var before := _message.text
	var warning := "Toca Atrás otra vez para salir."
	_message.text = warning
	await get_tree().create_timer(3.0).timeout
	if _message.text == warning:
		_message.text = before


func _refresh_all() -> void:
	_refresh_steps()
	_sync_crew()


func _refresh_steps() -> void:
	if _plugin:
		_plugin.readDailySteps(7)
	elif not OS.has_feature("android"):
		_use_example_steps()


## En la PC no hay pasos reales: se usan unos inventados para poder probar.
func _use_example_steps() -> void:
	var now := Time.get_unix_time_from_datetime_string(Time.get_date_string_from_system())
	var example := [5200, 6100, 2500, 7000, 4800, 6500, 3900]
	var steps := {}
	for i in 7:
		steps[Time.get_date_string_from_unix_time(now - i * 86400)] = example[i]
	_on_steps_read(JSON.stringify(steps))
	if progress.has_character():
		_message.text += "\n(Pasos de ejemplo: esto es una PC.)"


func _on_steps_read(json: String) -> void:
	progress.update_steps(JSON.parse_string(json), Time.get_date_string_from_system())
	_has_steps = true
	_permission_button.hide()
	_greet()
	_report()
	_apply()
	_sync_crew()


## Entrega misiones y rachas cumplidas y lo cuenta.
func _report() -> void:
	if not progress.has_character() or not _has_steps:
		return
	var news := Quests.collect(progress.data, progress.daily, progress.goal, progress.today)
	progress.save()
	if not news.is_empty():
		dungeon.cheer_up()
		_rewards.add("¡Bien hecho!", news.map(func(text):
			return ["racha", text, Color("ff8a4a")] if text.begins_with("¡Racha") else ["hecho", text, UI.GREEN]))


## Celebra el nivel nuevo. La primera vez solo lo apunta.
func _celebrate_level(level: int) -> void:
	var seen := int(progress.data.get("seen_level", level))
	if progress.data.get("seen_level") == null or level != seen:
		progress.data.seen_level = level
		progress.save()
	if level > seen:
		dungeon.cheer_up()
		_rewards.add("¡Nivel %d!" % level, [["personaje", "Tu héroe es más fuerte: +%d de daño" % (2 * (level - seen)), UI.AMBER],
			["hecho", "Tienes %d %s por repartir en «Héroe»" % [level - seen, "punto nuevo" if level - seen == 1 else "puntos nuevos"], UI.GREEN]], "nivel")


## Tizón comenta cómo va tu día.
func _greet() -> void:
	_message.text = ""
	if progress.has_character() and _has_steps:
		_message.text = Cast.tizon_says(progress.today_steps(), progress.goal, _attacks_left(), progress.went_to_gym(progress.today)).trim_prefix(Cast.TIZON + ": ")


func _on_permission_needed() -> void:
	_permission_button.show()
	_message.text = "Falta tu permiso para leer los pasos."


func _on_unavailable(reason: String) -> void:
	_message.text = reason


func _build_crew() -> void:
	crew = Crew.new()
	add_child(crew)
	_crew_panel = CrewPanel.new()
	add_child(_crew_panel)
	_crew_panel.create_requested.connect(func(crew_name, nickname):
		_crew_action("create_crew", {"p_name": crew_name, "p_nickname": nickname, "p_player": _player(),
			"p_utc_offset": Time.get_time_zone_from_system().bias}))
	_crew_panel.join_requested.connect(func(code, nickname):
		_crew_action("join_crew", {"p_code": code, "p_nickname": nickname, "p_player": _player()}))
	_crew_panel.leave_requested.connect(func(): _crew_action("leave_crew", {}))
	# Cada cierto tiempo se ven los ataques de los compañeros.
	var timer := Timer.new()
	timer.wait_time = 30
	timer.autostart = true
	timer.timeout.connect(_sync_crew)
	add_child(timer)


## Lo único que se envía al servidor: el personaje y sus stats. Los pasos no salen del teléfono.
func _player() -> Dictionary:
	var character: Dictionary = progress.data.get("character", {"sex": 0, "race": 0, "class": 0})
	var s := progress.stats()
	return {"sex": int(character.sex), "race": int(character.race), "class": int(character["class"]),
		"level": progress.level_info()[0], "str": s.str, "agi": s.agi, "int": s.int,
		"active_days": progress.active_days(), "gear": Loot.bonus(progress.data),
		"power": Skills.value(_skills(), "power"), "hunter": Skills.value(_skills(), "hunter")}


func _build_gym_and_gear() -> void:
	_rng.randomize()
	_gym_panel = GymPanel.new()
	add_child(_gym_panel)
	_gym_panel.location_wanted.connect(_want_location)
	_hero_panel = HeroPanel.new()
	add_child(_hero_panel)
	_hero_panel.spend_requested.connect(func(key):
		if Skills.spend(progress.data, key, progress.level_info()[0]):
			Sound.play("equipar")
			_skills_changed()
			_hero_panel.cheer())
	_hero_panel.reset_requested.connect(func():
		progress.data.skills = {}
		_skills_changed())
	_hero_panel.change_requested.connect(func():
		_hero_panel.hide()
		_edit_character())
	_story_panel = StoryPanel.new()
	add_child(_story_panel)
	_gear_panel = GearPanel.new()
	add_child(_gear_panel)
	_gear_panel.forge_requested.connect(_forge)
	_gear_panel.equip_requested.connect(func(index):
		Loot.equip(progress.data, index)
		Sound.play("equipar", 0.05)
		progress.save()
		_gear_panel.refresh(progress.data)
		_apply()
		_sync_crew())


func _build_adventure() -> void:
	_quests_panel = QuestsPanel.new()
	add_child(_quests_panel)
	_quests_panel.expedition_wanted.connect(func():
		_quests_panel.hide()
		_start_expedition())
	_quests_panel.gym_wanted.connect(func():
		_quests_panel.hide()
		_open_gym())
	_chest_panel = ChestPanel.new()
	add_child(_chest_panel)
	_chest_panel.open_requested.connect(func(type):
		var result := Chests.open(progress.data, type, _rng, _luck())
		_chests_changed()
		_chest_panel.show_result(result)
		_sync_crew())
	_chest_panel.buy_requested.connect(func(type):
		Chests.buy(progress.data, type)
		_chests_changed())
	_chest_panel.flame_requested.connect(func(index):
		progress.data.flame = index
		_chests_changed())
	_settings_panel = SettingsPanel.new()
	add_child(_settings_panel)
	_settings_panel.changed.connect(func(settings):
		progress.data.settings = settings
		progress.save()
		Sound.apply_settings(settings))
	_settings_panel.guide_wanted.connect(_start_guide)
	_practice_button = _settings_panel.practice
	_practice_button.toggled.connect(_on_practice)
	_expedition_panel = ExpeditionPanel.new()
	add_child(_expedition_panel)
	_expedition_panel.room_entered.connect(func(enemy): dungeon.face(enemy))
	_expedition_panel.resolved.connect(func(won): dungeon.react(won))
	_expedition_panel.finished.connect(_end_expedition)
	# Los premios quedan por encima de todo menos de la historia, que se lee antes.
	_rewards = RewardPanel.new()
	add_child(_rewards)
	move_child(_story_panel, -1)
	# Con una pantalla opaca delante no hace falta dibujar la mazmorra.
	for panel in [_crew_panel, _gym_panel, _gear_panel, _hero_panel, _story_panel, _quests_panel, _chest_panel, _settings_panel, _creator]:
		panel.visibility_changed.connect(_on_panels_changed)
	for panel in [_hero_panel, _gear_panel, _chest_panel]:
		panel.tab_wanted.connect(_open_tab)
	_rewards.visibility_changed.connect(_offer_guide)


func _on_panels_changed() -> void:
	var covered: bool = [_crew_panel, _gym_panel, _gear_panel, _hero_panel, _story_panel, _quests_panel, _chest_panel, _settings_panel, _creator].any(func(panel): return panel.visible)
	_dungeon_view.render_target_update_mode = SubViewport.UPDATE_DISABLED if covered else SubViewport.UPDATE_WHEN_VISIBLE
	_choose_music()
	_offer_guide()


## Pasa entre Héroe, Equipo y Cofres.
func _open_tab(key: String) -> void:
	for panel in [_hero_panel, _gear_panel, _chest_panel]:
		panel.hide()
	{"hero": _open_hero, "gear": _open_gear, "chests": _open_chests}[key].call()


## La guía sale una sola vez, cuando la pantalla principal queda libre.
func _offer_guide() -> void:
	if not is_inside_tree() or progress.data.get("guided", false) or _guide.visible or _busy or _practice or not _hud.visible \
			or not progress.has_character() or _rewards.visible or _dungeon_view.render_target_update_mode == SubViewport.UPDATE_DISABLED:
		return
	_start_guide.call_deferred()


func _start_guide() -> void:
	if _guide.visible:
		return
	_guide.start([
		[null, "¡Hola! Soy Tizón, tu farol. Aquí tu esfuerzo de verdad es tu fuerza: caminar y entrenar suben de nivel a tu héroe."],
		[_hud.steps_row, "Tus pasos de hoy. Si te acercas a la meta, o vas al gimnasio, el día cuenta como activo."],
		[_attack_button, "Cada día activo te da un ataque. Toca cuando el marcador pase por la zona dorada, y otra vez cuando el círculo se cierre sobre ti."],
		[_hud.menu.today, "En «Hoy» están las misiones, las expediciones y el gimnasio."],
		[_hud.menu.hero, "En «Héroe» repartes puntos, cambias de equipo y abres cofres."],
		[_hud.menu.crew, "Y en «Cuadrilla» invitas a tus amigos. La mazmorra se vence entre todos."],
	])


func _choose_music() -> void:
	if _story_panel.visible or _creator.visible:
		Sound.music("calma")
	elif not _hud.visible:
		pass  # En una expedición sigue la que estaba.
	elif progress.has_character() and _current_enemy() == 2:
		Sound.music("jefe")
	else:
		Sound.music(Themes.LIST[Story.region_of(_chapter())].music)


func _current_enemy() -> int:
	return Rules.dungeon_state(_total_damage(), _hp())[0]


func _show_hero() -> void:
	if progress.has_character():
		dungeon.show_hero(progress.data.character, Loot.qualities(progress.data))
		_crew_panel.mine = progress.data.character


func _chests_changed() -> void:
	progress.save()
	_chest_panel.refresh(progress.data)
	_apply()


func _open_quests() -> void:
	if _busy or _steps_missing():
		return
	var left := _expeditions_left()
	_quests_panel.open(progress, left, _steps_to_expedition() if left == 0 else 0)


## Sin pasos leídos no hay misiones ni expediciones: se explica qué hacer.
func _steps_missing() -> bool:
	if not _has_steps:
		_message.text = "Primero da permiso para leer tus pasos." if _permission_button.visible \
			else "Aún no pude leer tus pasos. Toca Actualizar."
	return not _has_steps


func _open_chests() -> void:
	if _busy:
		return
	_chest_panel.refresh(progress.data)
	_chest_panel.show_result({})
	_chest_panel.show()


func _expeditions_left() -> int:
	return Expedition.left(progress.today_steps(), progress.goal, Quests.done_today(progress.data, progress.today, "started"))


## Pasos que faltan para otra expedición; 0 si hoy ya no hay más.
func _steps_to_expedition() -> int:
	var used := Quests.done_today(progress.data, progress.today, "started")
	return 0 if used >= 3 else maxi(1, ceili(progress.goal * (used + 1) / 2.0) - progress.today_steps())


func _start_expedition() -> void:
	if _busy or _steps_missing():
		return
	if _expeditions_left() == 0:
		var missing := _steps_to_expedition()
		_message.text = "Hoy ya no quedan expediciones. Descansa: mañana hay más." if missing == 0 \
			else "Camina %d pasos más para salir de expedición." % missing
		return
	# Se gasta al salir: cerrar la app a mitad no permite repetir.
	_busy = true
	Quests.note(progress.data, progress.today, "started")
	progress.save()
	_hud.hide()
	dungeon.enter_place(_expedition_panel.begin(int(progress.data.character["class"]), progress.stats(), _rng))
	_expedition_panel.enter_room()


func _end_expedition(result: Dictionary) -> void:
	var data := progress.data
	Quests.note(data, progress.today, "expedition")
	Quests.note(data, progress.today, "best_loot", result.loot, true)
	data.coins = int(data.get("coins", 0)) + result.loot
	var text := "Expedición: +%d monedas" % result.loot
	if result.room > 0:
		data.bonus_xp = int(data.get("bonus_xp", 0)) + Expedition.XP
		text += ", +%d XP" % Expedition.XP
	if result.room == Expedition.REWARDS.size() and _rng.randf() < Expedition.CHEST_CHANCE:
		Chests.add(data, "wood")
		text += "\n¡Y un cofre de madera!"
	_busy = false
	_hud.show()
	_message.text = text
	if result.loot > 0:
		Sound.play("moneda")
	_report()
	_apply()
	_sync_crew()


func _luck() -> float:
	return Skills.luck(int(progress.data.character["class"]), progress.level_info()[0], _skills())


func _skills() -> Dictionary:
	return progress.data.get("skills", {})


func _skills_changed() -> void:
	progress.save()
	_open_hero()
	_apply()
	_sync_crew()


func _open_hero() -> void:
	if _busy or not progress.has_character():
		return
	_hero_panel.refresh(progress)
	_hero_panel.show()


func _forge() -> void:
	var item := Loot.forge(progress.data, _rng)
	if item.is_empty():
		return
	progress.save()
	Sound.play("fragua")
	Sound.buzz(80, 0.7)
	_gear_panel.refresh(progress.data)
	_gear_panel.say("¡listo! %s." % Loot.describe(item))
	_apply()
	_sync_crew()


func _open_gym() -> void:
	if _busy:
		return
	_gym_panel.show_message("")
	_gym_panel.refresh(progress.data)
	_gym_panel.show()


func _open_gear() -> void:
	if _busy:
		return
	_gear_panel.refresh(progress.data)
	_gear_panel.show()


func _want_location(action: String) -> void:
	_gym_action = action
	if not _plugin:
		_gym_panel.show_message("La ubicación solo funciona en el teléfono.")
		return
	_gym_panel.show_message("Buscando tu ubicación...")
	_plugin.readLocation()


func _on_location(location: Dictionary) -> void:
	var now := Time.get_unix_time_from_system()
	var date := Time.get_date_string_from_system()
	var message := ""
	match _gym_action:
		"register":
			message = Gym.register(progress.data, location, date)
		"in":
			message = Gym.check_in(progress.data, location, now, date)
		"out":
			message = Gym.check_out(progress.data, location, now)
	_gym_action = ""
	progress.save()
	_gym_panel.show_message(message)
	_gym_panel.refresh(progress.data)
	# Recalcula experiencia y stats con la visita nueva.
	_refresh_steps()


## Entrega los objetos de los enemigos vencidos, si este jugador atacó esta semana.
func _claim_loot(defeated: int) -> void:
	if _practice or _busy:
		return
	var week: String = progress.data.get("week", "")
	var attacked := int(progress.data.get("used_attacks", 0)) > 0
	if _in_crew():
		week = _crew_state.get("week", "")
		attacked = int(_crew_state.get("used_attacks", 0)) > 0
	if week == "" or not attacked:
		return
	var found := []
	for enemy in defeated:
		var item := Loot.claim(progress.data, week, enemy, _rng, Story.loot_origins(_chapter()), _luck())
		if not item.is_empty():
			found.append([item, Loot.describe(item), UI.RARITY[int(item.bonus)]])
	var wins: Dictionary = progress.data.get("week_wins", {})
	var won: bool = defeated == 3 and not wins.has(week)
	if won:
		wins[week] = true
		progress.data.week_wins = wins
	if not found.is_empty():
		_rewards.add("¡Botín!", found, "cofre")
	if won:
		dungeon.cheer_up()
	if won or not found.is_empty():
		_report()
		_apply()  # El objeto puede haberse equipado: actualiza el daño en pantalla.


## Daño del próximo ataque: depende de cuántos llevas en la semana y de si toca el jefe.
func _damage() -> int:
	var class_index := int(progress.data.character["class"])
	var s := progress.stats()
	var level: int = progress.level_info()[0]
	var boss: bool = Rules.dungeon_state(_total_damage(), _hp())[0] == 2
	var used := int(progress.data.get("used_attacks", 0))
	if _practice:
		used = _practice_attacks
	elif _in_crew():
		used = int(_crew_state.get("used_attacks", 0))
	return Rules.damage(class_index, s, level) + Loot.bonus(progress.data) \
		+ Skills.bonus(class_index, level, s, used + 1, boss, _skills())


func _in_crew() -> bool:
	return progress.data.get("in_crew", false)


func _sync_crew() -> void:
	# Sin pasos leídos todavía no se envían stats en cero encima de los buenos.
	if _busy or not _has_steps or not _in_crew() or not crew.configured():
		return
	await _crew_action("sync_crew", {"p_player": _player()})


## Llama al servidor y guarda lo que responde. Devuelve false si falló.
func _crew_action(function: String, args: Dictionary) -> bool:
	if not crew.configured():
		_crew_panel.show_message("Falta configurar la cuadrilla en supabase.cfg.")
		return false
	_crew_panel.show_message("Conectando...")
	var result := await crew.rpc_call(function, args)
	if result.has("error"):
		_crew_panel.show_message(result.error)
		_message.text = result.error
		return false
	_crew_panel.show_message("")
	_crew_state = result.data
	progress.data.in_crew = _crew_state.in_crew
	progress.save()
	_crew_panel.update_state(_crew_state)
	if not _busy:
		_apply()
	return true


func _open_crew() -> void:
	if _busy:
		return
	_crew_panel.show_message("" if crew.configured() else "Falta configurar la cuadrilla en supabase.cfg.")
	_crew_panel.show()
	_sync_crew()


## Vida de los tres enemigos: de la cuadrilla, o en solitario si no hay.
func _hp() -> Array:
	if _in_crew() and _crew_state.get("in_crew", false):
		return Rules.split_hp(int(_crew_state.hp_total))
	var week := 0 if _practice else _week_number()
	if _practice:
		week = _chapter()
	return Rules.split_hp(roundi(Rules.player_hp(progress.level_info()[0]) * Story.solo_factor(week)))


func _total_damage() -> int:
	if _practice:
		return _practice_damage
	if _in_crew():
		return int(_crew_state.get("damage", 0))
	return int(progress.data.get("damage", 0))


func _attacks_left() -> int:
	if not _in_crew():
		return progress.attacks_left()
	if not _crew_state.get("in_crew", false):
		return 0
	return maxi(0, progress.active_days() - int(_crew_state.used_attacks))


## Semana de la aventura (la de la cuadrilla, si hay).
func _week_number() -> int:
	var date := Time.get_date_string_from_system()
	if _in_crew() and _crew_state.has("week"):
		date = _crew_state.week
	return Story.week_number(date)


## El capítulo de esta semana, o el que se esté repasando en práctica.
func _chapter() -> int:
	if _practice and _preview_chapter >= 0:
		return _preview_chapter
	return _week_number() % Story.CHAPTERS.size()


## Último capítulo que ya se puede ver (sin adelantar la historia).
func _known_chapter() -> int:
	return mini(_week_number(), Story.CHAPTERS.size() - 1)


func _next_chapter() -> void:
	if _busy:
		return
	_preview_chapter = (_chapter() + 1) % (_known_chapter() + 1)
	_practice_damage = 0
	_practice_attacks = 0
	_apply()


func _open_story() -> void:
	if _busy:
		return
	_story_panel.open_map(_week_number(), progress.data.get("cleared", []))


## La primera vez de cada semana se cuenta el capítulo; al vencerlo, su final.
func _tell_story(won: bool) -> void:
	if _practice or _busy or not _has_steps:
		return
	var week := _week_number()
	var key := "cleared" if won else "seen"
	var told: Array = progress.data.get(key, [])
	# Los números guardados vuelven del archivo como decimales.
	if told.any(func(w): return int(w) == week):
		return
	told.append(week)
	progress.data[key] = told
	progress.save()
	_story_panel.open_map(week, progress.data.get("cleared", []))
	if won:
		_story_panel.open_victory(week % Story.CHAPTERS.size())
	else:
		_story_panel.open_chapter(week % Story.CHAPTERS.size())

## Pone en pantalla el estado actual.
func _apply() -> void:
	_creator.visible = not progress.has_character()
	# Durante una expedición la escena es otra: se actualiza al volver.
	if not progress.has_character() or not _hud.visible:
		return
	dungeon.set_flame(Chests.FLAMES[int(progress.data.get("flame", 0))][1])
	_show_hero()
	var character: Dictionary = progress.data.character
	var level := progress.level_info()
	_hud.level.text = str(level[0])
	_hud.who.text = Look.name_of(character)
	_set_bar(_hud.xp, level[1], level[2], "%d / %d XP" % [level[1], level[2]])
	_set_bar(_hud.steps, progress.today_steps(), progress.goal,
		"%d / %d pasos" % [progress.today_steps(), progress.goal] if _has_steps else "sin leer")
	_hud.streak.text = str(Quests.streak(progress.data.get("active_log", {}), progress.today).count if _has_steps else 0)
	_hud.coins.text = str(int(progress.data.get("coins", 0)))

	var points := Skills.free_points(_skills(), level[0])
	var chests := Chests.count(progress.data, "wood") + Chests.count(progress.data, "gold")
	_hud.set_badge("hero", str(points + chests) if points + chests > 0 else "")
	if _has_steps:
		_hud.set_badge("today", str(_expeditions_left()) if _expeditions_left() > 0 else "")
		_celebrate_level(level[0])

	var hp := _hp()
	var state := Rules.dungeon_state(_total_damage(), hp)
	var chapter := _chapter()
	dungeon.set_chapter(chapter)
	dungeon.show_enemy(state[0])
	_hud.set_pips(state[0])
	var won: bool = state[0] >= hp.size()
	if won:
		_enemy_name.text = "¡Mazmorra superada!"
		_set_bar(_enemy_bar, 0, 1, "Hasta el lunes")
	else:
		_enemy_name.text = dungeon.enemy_name(state[0])
		_set_bar(_enemy_bar, state[1], hp[state[0]], "%d / %d" % [state[1], hp[state[0]]])
	_hud.chapter.text = "%d. %s" % [chapter + 1, Story.CHAPTERS[chapter].title]
	if _practice:
		_hud.chapter.text += " · práctica"
	elif _in_crew():
		if _crew_state.get("in_crew", false):
			_hud.chapter.text += " · %s" % _crew_state.name
		else:
			_enemy_name.text = "Sin conexión con tu cuadrilla"
	_hud.set_practice(_practice, _known_chapter() > 0)

	var left := _attacks_left()
	var note := "%d de daño" % _damage()
	if won:
		note = "Ya has vencido esta semana" if not _practice else "Has vencido en la práctica"
	elif not _practice and not _has_steps:
		note = "Faltan tus pasos"
	elif not _practice and left == 0:
		note = "Camina o entrena para ganar otro ataque"
	elif not _practice:
		note = "%s · %s" % ["1 ataque listo" if left == 1 else "%d ataques listos" % left, note]
	_hud.set_attack("¡Atacar!", note, not (_busy or won or (not _practice and (left == 0 or not _has_steps))))
	_choose_music()

	_tell_story(false)
	if won:
		_tell_story(true)
	# Va al final: si entrega un objeto, vuelve a dibujar toda la pantalla.
	_claim_loot(state[0])
	if state[0] == 2 and not _busy:
		_present_boss()


## text: lo que se lee encima de la barra.
func _set_bar(bar: StatBar, value: float, maximum: float, text: String) -> void:
	bar.text = text
	if bar.value != value or bar.max_value != maximum:
		bar.max_value = maximum
		bar.value = value


## Una vez por semana, y cada vez que toca en la práctica.
func _present_boss() -> void:
	var key := _week_number() if not _practice else 1000 + _chapter()
	if _boss_seen == key or _story_panel.visible or _creator.visible or not is_inside_tree():
		return
	_boss_seen = key
	var name := dungeon.enemy_name(2).trim_prefix("Jefe: ")
	_hud.announce("JEFE", name.left(1).to_upper() + name.substr(1))
	dungeon.present_boss()


## El daño salta por encima de quien lo recibe.
func _on_struck(on_hero: bool) -> void:
	if on_hero or _last_damage <= 0:
		return
	var total := roundi(_last_damage * _duel.dealt)
	var number := UI.title(str(total - _shown_damage), 92, Color("fff0c2"))
	_shown_damage = total
	number.autowrap_mode = TextServer.AUTOWRAP_OFF
	number.add_theme_color_override("font_outline_color", Color("8a1f1f"))
	number.add_theme_constant_override("outline_size", 22)
	number.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(number)
	move_child(number, _hud.get_index() + 1)
	number.reset_size()
	number.pivot_offset = number.size / 2
	number.position = dungeon.head_position(false) * size - number.size / 2
	var tween := number.create_tween().set_parallel()
	tween.tween_property(number, "scale", Vector2.ONE, 0.18).from(Vector2.ONE * 2.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(number, "position:y", number.position.y - 90, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(number, "modulate:a", 0.0, 0.3).set_delay(0.7)
	tween.chain().tween_callback(number.queue_free)
	# La barra baja a la vez que llega el golpe.
	var state := Rules.dungeon_state(_total_damage(), _hp())
	var same: bool = state[0] == dungeon.shown_enemy()
	var rest := roundi(lerpf(_bar_before, state[1] if same else 0, _duel.dealt))
	_set_bar(_enemy_bar, rest, _enemy_bar.max_value, "%d / %d" % [rest, int(_enemy_bar.max_value)])


func _on_attack() -> void:
	var damage := _damage()
	var before := Rules.dungeon_state(_total_damage(), _hp())
	_busy = true
	_hud.set_attack("¡Atacar!", "", false)
	_message.text = ""
	if _practice:
		_practice_damage += damage
		_practice_attacks += 1
	elif _in_crew():
		# El daño de la cuadrilla lo calcula el servidor.
		var previous := _total_damage()
		if not await _crew_action("crew_attack", {"p_player": _player()}):
			_busy = false
			var reason := _message.text
			await _sync_crew()
			_apply()  # Sin conexión tampoco debe quedarse el botón apagado.
			_message.text = reason
			return
		damage = _total_damage() - previous
	else:
		progress.data.damage = _total_damage() + damage
		progress.data.used_attacks = int(progress.data.get("used_attacks", 0)) + 1
		progress.save()
	var after := Rules.dungeon_state(_total_damage(), _hp())

	_last_damage = damage
	_shown_damage = 0
	_bar_before = before[1]
	var kills: bool = after[0] != before[0]
	var report := ""
	if progress.data.get("settings", {}).get("duel", true):
		report = await _fight(kills)
	else:
		await dungeon.attack(kills)
	_last_damage = 0
	_busy = false
	if not _practice:
		Quests.note(progress.data, progress.today, "attack")
		_report()
	_apply()
	if report != "":
		_message.text = report


## El asalto con toques. El daño ya está decidido: jugar bien solo da monedas y energía.
func _fight(kills: bool) -> String:
	_hud.set_fighting(true)
	var energy := _practice_energy if _practice else int(progress.data.get("energy", 0))
	var result: Dictionary = await _duel.fight(dungeon, kills, int(progress.data.character["class"]), energy)
	_hud.set_fighting(false)
	var words := Duel.summary(result)
	if _practice:
		_practice_energy = result.energy
		return "Práctica: %s." % words if words != "" else "Toca cuando el marcador esté en la zona dorada."
	progress.data.energy = result.energy
	progress.data.coins = int(progress.data.get("coins", 0)) + result.coins
	progress.save()
	if result.coins == 0:
		return ""
	Sound.play("moneda")
	return "%s. +%d %s." % [words.left(1).to_upper() + words.substr(1), result.coins, "moneda" if result.coins == 1 else "monedas"]


func _on_practice(active: bool) -> void:
	_practice = active
	_practice_energy = Duel.ENERGY  # Así se puede probar la habilidad.
	_practice_damage = 0
	_practice_attacks = 0
	_preview_chapter = -1
	_boss_seen = -1 if active else _boss_seen
	_message.text = "Práctica: no gasta ataques ni cuenta." if active else ""
	_apply()


func _create_character() -> void:
	var chosen := _creator.character()
	progress.set_character(chosen.sex, chosen.race, chosen["class"], chosen.name, chosen.look)
	_show_hero()
	_greet()
	_report()
	_apply()
	_sync_crew()


func _edit_character() -> void:
	if _busy:
		return
	_creator.edit(progress.data.character)
	_creator.show()


func _build_world() -> void:
	var container := SubViewportContainer.new()
	container.set_anchors_preset(Control.PRESET_FULL_RECT)
	container.stretch = true
	container.stretch_shrink = 2  # Menos resolución: aspecto retro y va más ligero.
	container.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(container)
	var viewport := SubViewport.new()
	container.add_child(viewport)
	_dungeon_view = viewport
	dungeon = Dungeon.new()
	viewport.add_child(dungeon)
	dungeon.struck.connect(_on_struck)
	# Sombra arriba y abajo para que se lean los textos.
	for side in [Control.PRESET_TOP_WIDE, Control.PRESET_BOTTOM_WIDE]:
		var fade := GradientTexture2D.new()
		fade.gradient = Gradient.new()
		fade.gradient.set_color(0, Color(UI.NIGHT, 0.85))
		fade.gradient.set_color(1, Color(UI.NIGHT, 0.0))
		fade.width = 8
		fade.height = 128
		fade.fill_from = Vector2(0, 0 if side == Control.PRESET_TOP_WIDE else 1)
		fade.fill_to = Vector2(0, 1 if side == Control.PRESET_TOP_WIDE else 0)
		var shade := TextureRect.new()
		shade.texture = fade
		shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(shade)
		shade.set_anchors_and_offsets_preset(side)
		if side == Control.PRESET_TOP_WIDE:
			shade.offset_bottom = 420
		else:
			shade.offset_top = -520


func _build_hud() -> void:
	_hud = Hud.new()
	add_child(_hud)
	_enemy_name = _hud.enemy_name
	_enemy_bar = _hud.enemy_bar
	_message = _hud.message
	_attack_button = _hud.attack
	_permission_button = _hud.permission
	var actions := {
		"attack": _on_attack, "today": _open_quests, "hero": _open_hero, "story": _open_story, "crew": _open_crew, "refresh": _refresh_all,
		"next_chapter": _next_chapter,
		"permission": func(): _plugin.requestStepsPermission(),
		"leave_practice": func(): if not _busy: _practice_button.button_pressed = false,
		"settings": func():
			if _busy:
				return
			_settings_panel.refresh(progress.data.get("settings", {}))
			_settings_panel.show(),
	}
	_hud.wanted.connect(func(what): actions[what].call())


func _build_creator() -> void:
	_creator = Creator.new()
	add_child(_creator)
	_choices = _creator.choices
	_creator.done.connect(_create_character)
