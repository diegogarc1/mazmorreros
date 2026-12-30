extends SceneTree
## Comprueba el calendario de la aventura y captura los 9 capítulos con sus tres enemigos.


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	var failures := 0
	# fecha: [semana, capítulo]
	for check in [["2026-12-24", 0, 0], ["2026-12-28", 0, 0], ["2027-01-03", 0, 0], ["2027-01-04", 1, 1],
			["2027-01-18", 3, 3], ["2027-02-22", 8, 8], ["2027-03-01", 9, 0]]:
		var got := [Story.week_number(check[0]), Story.chapter_for(check[0])]
		var ok: bool = got[0] == check[1] and got[1] == check[2]
		failures += 0 if ok else 1
		print("%s %s -> semana %d, capítulo %d" % ["ok " if ok else "MAL", check[0], got[0], got[1] + 1])
	failures += 0 if Story.CHAPTERS.size() == Story.REGIONS.size() * Story.PER_REGION else 1
	failures += 0 if is_equal_approx(Story.solo_factor(0), 1.0) and is_equal_approx(Story.solo_factor(20), Story.solo_factor(8)) else 1

	var dungeon := Dungeon.new()
	root.add_child(dungeon)
	dungeon.show_hero({"race": 0, "class": 0})
	for chapter in Story.CHAPTERS.size():
		dungeon.set_chapter(chapter)
		for enemy in 3:
			dungeon.show_enemy(enemy)
			await create_timer(0.6).timeout
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s/cap_%d_%d.png" % [out, chapter, enemy])
			# Comprueba que el modelo tiene las animaciones que se le piden.
			var player := dungeon._enemy.find_child("AnimationPlayer", true, false) as AnimationPlayer
			for animation in [Story.CHAPTERS[chapter].enemies[enemy].attack, "Idle", "Hit_A", "Death_A"]:
				if not player or not player.has_animation(animation):
					failures += 1
					print("MAL falta animación %s en capítulo %d" % [animation, chapter + 1])
	for place in Expedition.PLACES.size():
		dungeon.enter_place(Expedition.PLACES[place])
		dungeon.face(Expedition.ENEMIES[place % 2])
		if place == 3:
			dungeon.react(false)
		await create_timer(0.5).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/exp_%d.png" % [out, place])
	# Al volver, la mazmorra se reconstruye con su enemigo.
	dungeon.set_chapter(0)
	dungeon.show_enemy(0)
	failures += 0 if dungeon.enemy_name(0) == "Esqueleto" and dungeon._enemy else 1
	print("FALLOS: %d" % failures)
	quit(1 if failures else 0)