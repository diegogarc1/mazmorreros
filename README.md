# Mazmorreros

Un RPG que solo avanza si te mueves: entrena, camina y baja a mazmorras con tu equipo.

![Portada, héroe, combate y equipo, con jugadores inventados](docs/capturas/juego.png)

## Cómo se juega

1. **Muévete.** Camina al menos el 70% de tu meta de pasos o pasa 30 minutos en el gimnasio: eso es un día activo. La meta es personal, entre 3,000 y 10,000 pasos, según lo que caminas normalmente.
2. **Ataca.** Cada día activo da un ataque para la mazmorra de la semana, hasta cinco. Quedan dos días para descansar sin castigo.
3. **Avancen juntos.** De lunes a domingo, todo el equipo golpea a los mismos tres enemigos. Nadie gana por caminar el doble: cuenta la constancia.

Cada clase premia un hábito: el paladín crece con el gimnasio, el pícaro con los pasos y el mago con la constancia. Además hay misiones, rachas, botín, expediciones y una historia de nueve capítulos: Morfel, el Señor del Letargo, está durmiendo al mundo y tus pasos rompen el hechizo.

Las reglas completas están en [docs/reglas.md](docs/reglas.md).

## Cómo está hecho

| Carpeta | Contenido |
|---|---|
| `game` | El juego, en Godot 4.8 y GDScript |
| `game/tests` | Pruebas de reglas, combate, botín y navegación, y simulación de balance |
| `android-plugin` | Complemento en Kotlin que lee los pasos de Health Connect |
| `server` | Base de datos del equipo, en PostgreSQL con Supabase |
| `tools` | Scripts que crean los iconos, la música y los efectos |

**Privacidad:** los pasos y la ubicación del gimnasio no salen del teléfono. El servidor solo recibe el apodo, la zona horaria, el personaje, sus atributos, los días activos y los ataques.

## Pruébalo en tu computadora

Abre la carpeta `game` con [Godot 4.8](https://godotengine.org) y presiona F5. En la computadora usa pasos inventados.

Para jugar en equipo necesitas tu propio proyecto de Supabase: activa el acceso anónimo, ejecuta `cuadrilla.sql`, `002_botin.sql` y `003_habilidades.sql`, en ese orden, y copia `game/supabase.ejemplo.cfg` como `game/supabase.cfg` con tus datos.

Las pruebas se corren una por una:

```
godot --headless --path game --script tests/test_rules.gd
```

## Estado

Versión 0.10, en pruebas entre amigos y solo para Android. Falta probar a fondo esta versión en teléfonos reales, ajustar la dificultad con partidas de verdad y añadir cuentas con contraseña antes de publicarla.

## Créditos

Idea, decisiones y pruebas: Diego. El código está hecho con [Claude Code](https://claude.com/claude-code) y las ilustraciones con Google Flow. La música y los efectos se generan con código propio.

Los personajes, esqueletos y piezas de mazmorra son de [KayKit](https://kaylousberg.itch.io), de Kay Lousberg, con licencia CC0.

El código se comparte para consulta. No tiene licencia de uso: si quieres reutilizarlo, pregúntame.
