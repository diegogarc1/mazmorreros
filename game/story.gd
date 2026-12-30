class_name Story
## La aventura «El Gran Letargo»: 9 mazmorras, una por semana, 3 por región. Solo datos.

const FIRST_MONDAY := "2026-12-28"  # Antes de esta fecha se juega el capítulo 1.
const PER_REGION := 3
const HARDER_PER_CHAPTER := 0.02  # Vida extra de los enemigos por capítulo, solo al jugar sin cuadrilla.

const PROLOGUE := "Morfel, el Señor del Letargo, ha empezado a dormir al mundo. La gente deja de caminar, las fraguas se enfrían y los reinos se apagan.\n\nTu cuadrilla es de las pocas que siguen despiertas. Cada paso y cada entrenamiento rompe un poco el hechizo.\n\nPara llegar hasta Morfel hay que arrebatar los tres sellos a sus generales."
const EPILOGUE := "Con los tres sellos en tu poder, el mundo abre los ojos... pero Morfel ha escapado a sus sueños. Sus criaturas volverán a levantarse, y más fuertes. No dejes de moverte."

## Las regiones siguen el orden de Themes.LIST.
const REGIONS := ["Reino de Valdeluz", "Fiordos de Hielamar", "Islas de Akane"]

const _PUNCH := "Unarmed_Melee_Attack_Punch_A"
const _CLUB := "1H_Melee_Attack_Chop"
const _CHOP := "1H_Melee_Attack_Chop"
const _SLASH := "1H_Melee_Attack_Slice_Diagonal"
const _STAB := "1H_Melee_Attack_Stab"
const _TWO := "Dualwield_Melee_Attack_Slice"
const _BIG := "2H_Melee_Attack_Chop"
const _SWEEP := "2H_Melee_Attack_Slice"
const _SPIN := "2H_Melee_Attack_Spin"
const _LANCE := "2H_Melee_Attack_Stab"
const _CAST := "Spellcast_Shoot"

## room: escenario de Rooms.LIST. look: aspecto de cada enemigo en Foes.
const CHAPTERS := [
	{
		"title": "La cripta de la aldea",
		"intro": "En la aldea nadie se levanta de la cama. Bajo el cementerio se oye cavar: alguien está despertando a los que sí deberían dormir.",
		"outro": "El Sepulturero cae. En su bolsillo hay una orden firmada con una luna negra: «Lleva las armas a la vieja armería».",
		"loot": "del Sepulturero",
		"room": "cripta",
		"enemies": [
			{"name": "Esqueleto", "look": "esqueleto", "attack": _CLUB, "scale": 1.00},
			{"name": "Saqueatumbas", "look": "saqueatumbas", "attack": _STAB, "scale": 1.05},
			{"name": "Jefe: el Sepulturero", "look": "sepulturero", "attack": _SWEEP, "scale": 1.32},
		],
	},
	{
		"title": "La armería olvidada",
		"intro": "Los soldados del rey se quedaron dormidos con la armadura puesta. Ahora caminan en sueños y obedecen a la luna negra.",
		"outro": "El Capitán Hueco suelta su espada y, por fin, descansa de verdad. Antes susurra: «La torre... el primer sello está en la torre».",
		"loot": "del Capitán Hueco",
		"room": "armeria",
		"enemies": [
			{"name": "Guerrero óseo", "look": "guerrero_oseo", "attack": _CHOP, "scale": 1.05},
			{"name": "Caballero dormido", "look": "caballero_dormido", "attack": _SLASH, "scale": 1.10},
			{"name": "Jefe: el Capitán Hueco", "look": "capitan_hueco", "attack": _BIG, "scale": 1.34},
		],
	},
	{
		"title": "La torre del Nigromante",
		"intro": "El primer general de Morfel lleva cien noches sin dejar de recitar. Mientras su voz suene, Valdeluz no despertará.",
		"outro": "La voz se apaga y en la aldea canta un gallo. ¡El primer sello es tuyo! Un cuervo trae noticias: los puertos del norte se han congelado.",
		"loot": "del Nigromante",
		"room": "torre",
		"enemies": [
			{"name": "Aprendiz dormido", "look": "aprendiz", "attack": _CAST, "scale": 1.00},
			{"name": "Guardián de la torre", "look": "golem", "attack": _PUNCH, "scale": 1.18},
			{"name": "Jefe: el Nigromante", "look": "nigromante", "attack": _CAST, "scale": 1.28},
		],
	},
	{
		"title": "El muelle helado",
		"intro": "Los barcos de Hielamar están atrapados en el hielo. Sus tripulaciones se han levantado... sin haber despertado.",
		"outro": "El hielo del muelle cruje y se abre. El diario del Timonel habla de un banquete que no termina nunca, tierra adentro.",
		"loot": "del Timonel",
		"room": "muelle",
		"enemies": [
			{"name": "Draugr", "look": "draugr", "attack": _SLASH, "scale": 1.02},
			{"name": "Saqueador", "look": "saqueador", "attack": _CHOP, "scale": 1.10},
			{"name": "Jefe: el Timonel Ahogado", "look": "timonel", "attack": _SLASH, "scale": 1.34},
		],
	},
	{
		"title": "El salón del hidromiel",
		"intro": "Un banquete eterno: los guerreros brindan con los ojos cerrados mientras una völva les canta para que no despierten.",
		"outro": "La canción se corta y los guerreros despiertan con un hambre enorme. Te señalan la montaña donde espera el Rey Draugr.",
		"loot": "de la Völva",
		"room": "salon",
		"enemies": [
			{"name": "Guerrero sonámbulo", "look": "sonambulo", "attack": _CLUB, "scale": 1.08},
			{"name": "Berserker", "look": "berserker", "attack": _TWO, "scale": 1.18},
			{"name": "Jefe: la Völva Dormida", "look": "volva", "attack": _CAST, "scale": 1.26},
		],
	},
	{
		"title": "El trono de escarcha",
		"intro": "El segundo general se sienta en un trono de hielo. Dice que quien duerme no envejece. Demuéstrale que quien se mueve no se congela.",
		"outro": "El trono se parte en dos. ¡El segundo sello es tuyo! En el hielo ves reflejadas unas islas donde hace meses que no se enciende un farol.",
		"loot": "del Rey Draugr",
		"room": "trono",
		"enemies": [
			{"name": "Guardia de escarcha", "look": "guardia_hielo", "attack": _LANCE, "scale": 1.10},
			{"name": "Campeón del rey", "look": "campeon", "attack": _BIG, "scale": 1.20},
			{"name": "Jefe: el Rey Draugr", "look": "rey_draugr", "attack": _SPIN, "scale": 1.36},
		],
	},
	{
		"title": "La aldea sin faroles",
		"intro": "En Akane nadie enciende la luz: es más fácil seguir durmiendo. Entre las casas vacías algo entrena en silencio.",
		"outro": "La Sombra se inclina ante ti: hacía mucho que nadie la obligaba a esforzarse. «El Oni guarda el camino del castillo», advierte.",
		"loot": "de la Sombra",
		"room": "aldea",
		"enemies": [
			{"name": "Ashigaru maldito", "look": "ashigaru", "attack": _SLASH, "scale": 1.00},
			{"name": "Lancero sin sueño", "look": "lancero", "attack": _LANCE, "scale": 1.08},
			{"name": "Jefe: la Sombra del Dojo", "look": "sombra", "attack": _TWO, "scale": 1.28},
		],
	},
	{
		"title": "El templo del Oni",
		"intro": "El Oni engorda con la pereza ajena. Hoy está más grande que nunca. Llega con las piernas calientes.",
		"outro": "El Oni se desinfla entre ronquidos y deja caer las llaves del castillo. Solo queda un general.",
		"loot": "del Oni",
		"room": "templo",
		"enemies": [
			{"name": "Monje sonámbulo", "look": "monje", "attack": _CLUB, "scale": 1.08},
			{"name": "Guardián rojo", "look": "tengu", "attack": _LANCE, "scale": 1.15},
			{"name": "Jefe: el Oni", "look": "oni", "attack": _BIG, "scale": 1.38},
		],
	},
	{
		"title": "El castillo del Shogun",
		"intro": "El último general cambió su alma por no volver a cansarse. Tiene el tercer sello. Tú tienes todo lo que has caminado.",
		"outro": "La armadura vacía cae al suelo. ¡El tercer sello es tuyo!",
		"loot": "del Shogun",
		"room": "castillo",
		"enemies": [
			{"name": "Samurái dormido", "look": "samurai", "attack": _SLASH, "scale": 1.10},
			{"name": "Ninja de la corte", "look": "kitsune", "attack": _TWO, "scale": 1.10},
			{"name": "Jefe: el Shogun sin alma", "look": "shogun", "attack": _SWEEP, "scale": 1.32},
		],
	},
]


## Semanas jugadas desde el comienzo (0 = la primera). Igual en todos los teléfonos.
static func week_number(date: String) -> int:
	return maxi(0, floori(Rules.days_between(FIRST_MONDAY, Rules.monday_of(date)) / 7.0))


## Capítulo (0 a 8) que toca en esa fecha; al acabar los 9 vuelven a empezar.
static func chapter_for(date: String) -> int:
	return week_number(date) % CHAPTERS.size()


static func region_of(chapter: int) -> int:
	return floori(float(chapter) / PER_REGION)


## Cuánta vida más tienen los enemigos jugando solo. En la segunda vuelta se queda en el máximo.
static func solo_factor(week: int) -> float:
	return 1.0 + HARDER_PER_CHAPTER * mini(week, CHAPTERS.size() - 1)


## Cómo se llaman los objetos que sueltan los tres enemigos del capítulo.
static func loot_origins(chapter: int) -> Array:
	var origins: Array = Themes.LIST[region_of(chapter)].origins
	return [origins[0], origins[1], CHAPTERS[chapter].loot]
