extends SceneTree
## Simula 9 semanas (toda la aventura) para ver si queda fácil o difícil. No es una prueba real.

# nombre: [meta, pasos de la semana, visitas al gimnasio, clase]
const PLAYERS := {
	"Ana": [4000, [4200, 3000, 4000, 2000, 4400, 1500, 4000], [0, 1, 0, 0, 0, 0, 0], 2],
	"Beto": [9000, [11000, 9500, 13500, 8000, 9000, 15000, 4500], [1, 1, 0, 1, 1, 0, 0], 0],
	"Caro": [6000, [6000, 6600, 3000, 6000, 7200, 0, 5400], [0, 0, 0, 0, 0, 0, 0], 1],
	"Dani (poco activo)": [6000, [6500, 2000, 1500, 6000, 2500, 1000, 3000], [0, 0, 0, 0, 0, 0, 0], 1],
}


func _init() -> void:
	for party in [["Ana", "Beto", "Caro"], ["Ana", "Beto", "Caro", "Dani (poco activo)"], ["Ana"], ["Beto"], ["Caro"], ["Dani (poco activo)"]]:
		print("Juegan: ", ", ".join(party))
		var line := []
		for week in 9:
			var result := _week(party, week)
			line.append("%d%%" % roundi(100.0 * result[0] / result[1]))
		print("  daño/vida por capítulo: ", "  ".join(line))
	quit()


func _week(party: Array, week: int) -> Array:
	var hp := 0.0
	var fighters := []
	for name in party:
		var p: Array = PLAYERS[name]
		var days := []
		var active := 0
		var week_xp := 0
		for i in 7:
			var gym: bool = p[2][i] == 1
			days.append({"steps": p[1][i], "gym": gym})
			week_xp += Rules.day_xp(p[1][i], p[0], gym)
			active += 1 if Rules.is_active(p[1][i], p[0], gym) else 0
		# Aproximación de misiones y expediciones: 30 XP por día activo y 80 por semana.
		week_xp += 30 * active + 80
		var level: int = Rules.level_from_xp(week_xp * (week + 1))[0]
		hp += Rules.player_hp(level)
		var points := level - 1
		var skills := {"power": mini(points, 5), "hunter": clampi(points - 5, 0, 5)}
		# Equipo: con los cofres llega al máximo hacia el capítulo 4.
		fighters.append([p[3], level, Rules.stats(days, p[0]), mini(active, 5), skills, mini(9, week * 3)])
	if party.size() == 1:
		hp *= Story.solo_factor(week)
	var total := 0
	for attack in range(1, 6):
		for f in fighters:
			if attack <= f[3]:
				total += Rules.damage(f[0], f[2], f[1]) + f[5] + Skills.bonus(f[0], f[1], f[2], attack, total >= hp / 2, f[4])
	return [total, hp]
