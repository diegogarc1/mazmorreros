class_name Cast
## Los personajes propios del juego y lo que dicen en cada capítulo.

const TIZON := "Tizón"
const MORFEL := "Morfel"
const VERA := "Vera"
const BRASA := "Doña Brasa"
const COLORS := {TIZON: "ffb347", MORFEL: "b08cff", VERA: "7fd6c2", BRASA: "ff7a5c"}

## Diálogos al empezar cada capítulo: [quién, qué dice].
const INTRO := [
	[[TIZON, "¡Por fin alguien despierto! Soy Tizón, el último farol encendido de Valdeluz. No duermo nunca. Es... mi único talento."],
		[MORFEL, "Shhh. Qué pasos tan ruidosos. Ya te cansarás. Todos se cansan."]],
	[[BRASA, "Si traes hierro viejo, te lo devuelvo hecho algo decente. La fragua no se enciende sola, criatura."],
		[VERA, "¿Otra vez con espadas? Yo también corría detrás de Morfel. Hasta que me senté un momento."]],
	[[TIZON, "Huele a vela y a siesta. No me gusta nada."],
		[VERA, "El sello de la torre se lo prometí a Morfel. Apártate y nadie tendrá que sudar."]],
	[[TIZON, "¡Un farol en la nieve! Si me apago, dile a Doña Brasa que me debe aceite."],
		[MORFEL, "Un sello, qué aplicación. El frío da mucho sueño, ¿verdad?"]],
	[[VERA, "Ese salón fue el último sitio donde paré a descansar. Llevo años diciendo «mañana»."],
		[TIZON, "Pues mañana ya es hoy. ¿Vienes o miras?"]],
	[[VERA, "Conozco un paso por el hielo. No lo hago por ti. Me apetece estirar las piernas."],
		[MORFEL, "Vera, querida, vuelve a la cama. Te he guardado el sitio."]],
	[[TIZON, "Una aldea entera sin faroles. Esto ya es personal."],
		[BRASA, "He seguido vuestras huellas hasta aquí, con el yunque a cuestas. ¡Eso sí que es entrenar!"]],
	[[VERA, "Me pesan los ojos. Seguid vosotros... solo un momento..."],
		[MORFEL, "¿Ves? Siempre vuelven. Tú también volverás."]],
	[[TIZON, "Vera duerme en la puerta del castillo. Si cae el Shogun, quizá la oigamos roncar un poco menos."],
		[MORFEL, "Último aviso: aquí dentro hay almohadas."]],
]

## Diálogos al vencer cada capítulo.
const OUTRO := [
	[[TIZON, "¡Lo has logrado! Y sin sentarte ni una vez. Bueno, una."]],
	[[VERA, "No has parado ni a respirar. Hacía mucho que no veía eso."]],
	[[MORFEL, "Quédate el sello. Me quedan dos... y todo el invierno."], [TIZON, "¿Ha dicho invierno? Yo soy de fuego pequeño."]],
	[[TIZON, "En el diario del Timonel hay un nombre tachado: Vera."]],
	[[VERA, "Está bien. Un paso. Solo quiero ver si me acuerdo."]],
	[[VERA, "Se me había olvidado: cansarse también sienta bien."], [MORFEL, "Disfrútalo, Vera. Sé dónde duermes."]],
	[[BRASA, "Ese puñal está mejor cuidado que mis martillos. Respeto."]],
	[[TIZON, "¡Tenemos las llaves! Pero Vera no contesta. Está dormida de pie."]],
	[[VERA, "...¿Cuánto he dormido? No, no me lo digas. Pásame las botas."], [TIZON, "¡Somos uno más!"],
		[MORFEL, "Tres sellos. Bien. Entonces iré yo en persona."]],
]


## Convierte los diálogos en texto con el nombre de cada uno en su color.
static func script_text(lines: Array) -> String:
	var parts := []
	for line in lines:
		parts.append("[color=#%s]%s[/color]\n«%s»" % [COLORS[line[0]], line[0], line[1]])
	return "\n\n".join(parts)


## Lo que comenta Tizón en la pantalla principal según tu día.
static func tizon_says(steps: int, goal: int, attacks: int, gym_today: bool) -> String:
	var line: String
	if gym_today:
		line = "¡Gimnasio hecho! Morfel acaba de bostezar del susto."
	elif steps >= goal * 1.5:
		line = "¡%d pasos! Me mareo solo de seguirte." % steps
	elif steps >= goal:
		line = "¡Meta cumplida! Hoy el Letargo no pasa por aquí."
	elif steps >= goal * 0.7:
		line = "Día activo. Te faltan %d pasos para la meta." % (goal - steps)
	elif attacks > 0:
		line = "Tienes ataques guardados. ¡A la mazmorra!"
	elif steps > 0:
		line = "Llevas %d pasos. ¿Damos una vuelta? Yo alumbro." % steps
	else:
		line = "Sigo encendido. Cuando quieras, salimos."
	return "%s: %s" % [TIZON, line]
