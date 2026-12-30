class_name Themes
## El aspecto de cada región de la aventura (colores y nombres del botín).

const LIST := [
	{
		"name": "Fantasía",
		"background": Color(0.04, 0.02, 0.07),
		"ambient": Color(0.45, 0.45, 0.65),
		"sun": Color.WHITE,
		"flame": Color(1.0, 0.6, 0.25),
		"stone": Color.WHITE,
		"air": {"color": Color(1.0, 0.72, 0.35), "size": 0.035, "fall": -0.5},
		"origins": ["de hueso", "del guerrero", "del Nigromante"],
		"music": "valdeluz",
	},
	{
		"name": "Vikingos",
		"background": Color(0.02, 0.06, 0.1),
		"ambient": Color(0.5, 0.65, 0.85),
		"sun": Color(0.75, 0.85, 1.0),
		"flame": Color(0.45, 0.75, 1.0),
		"stone": Color(0.72, 0.85, 1.0),
		"air": {"color": Color(0.92, 0.97, 1.0), "size": 0.06, "fall": 0.9},
		"origins": ["de escarcha", "del saqueador", "del rey draugr"],
		"music": "hielamar",
	},
	{
		"name": "Samuráis",
		"background": Color(0.1, 0.02, 0.04),
		"ambient": Color(0.75, 0.5, 0.55),
		"sun": Color(1.0, 0.85, 0.8),
		"flame": Color(1.0, 0.3, 0.3),
		"stone": Color(1.0, 0.82, 0.78),
		"air": {"color": Color(1.0, 0.62, 0.72), "size": 0.075, "fall": 0.7},
		"origins": ["del ashigaru", "del oni", "del shogun"],
		"music": "akane",
	},
]
