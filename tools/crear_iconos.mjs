// Dibuja los iconos propios del juego (SVG). Uso: node tools/crear_iconos.mjs
import { writeFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
const OUT = fileURLToPath(new URL("../game/assets/ui/", import.meta.url));

// Formas blancas y angulosas en un cuadro de 64; el juego les pone el color.
const P = d => `<path d="${d}" fill="#fff" fill-rule="evenodd"/>`;
const ICONS = {
  misiones: P("M14 6H46L54 14V58H18L10 50V10ZM18 18V24H24V18ZM30 18V24H46V18ZM18 30V36H24V30ZM30 30V36H46V30ZM18 42V48H24V42ZM30 42V48H46V42Z"),
  expedicion: P("M22 4H42L60 22V42L42 60H22L4 42V22ZM25 12L12 25V39L25 52H39L52 39V25L39 12Z") + P("M45 19L36 37L19 45L28 27ZM32 29L29 32L32 35L35 32Z"),
  cofres: P("M14 10H50L60 20V30H38V26H26V30H4V20ZM4 35H26V42H38V35H60V54H4ZM30 30H34V38H30Z"),
  equipo: P("M60 4L58 18L30 46L24 40L18 34L46 6ZM12 32L18 34L30 46L32 52L27 57L20 50L11 59H5V53L14 44L7 37Z"),
  personaje: P("M22 5H42L55 18V44L45 58H36V38H46V27H18V38H28V58H19L9 44V18Z"),
  aventura: P("M4 12L22 5L42 12L60 5V52L42 59L22 52L4 59ZM21 13L11 17V49L21 45ZM27 13V45L37 49V17ZM43 19V51L53 47V15Z"),
  gimnasio: P("M4 24H10V18H20V28H44V18H54V24H60V40H54V46H44V36H20V46H10V40H4Z"),
  cuadrilla: P("M26 8H38L43 13V24L38 29H26L21 24V13ZM18 34H46L52 42V58H12V42Z") + P("M8 16H17V28L15 31H8L4 27V20ZM56 16H47V28L49 31H56L60 27V20ZM4 36H12L7 42V52H2V38ZM60 36H52L57 42V52H62V38Z"),
  pasos: P("M18 6H38V26L56 36L60 42V48H10V40L16 32ZM10 52H60V58H10Z"),
  racha: P("M34 3L50 22L54 38L46 54L34 61H28L16 54L10 40L16 26L22 32L26 14ZM33 30L24 42L27 52H37L41 43Z"),
  moneda: P("M22 4H42L60 22V42L42 60H22L4 42V22ZM25 12L12 25V39L25 52H39L52 39V25L39 12Z") + P("M28 19H36L41 24V40L36 45H28L23 40V24Z"),
  ajustes: P("M27 3H37L39 12L45 15L54 11L60 20L54 27V37L60 44L54 53L45 49L39 52L37 61H27L25 52L19 49L10 53L4 44L10 37V27L4 20L10 11L19 15L25 12ZM28 22L22 28V36L28 42H36L42 36V28L36 22Z"),
  actualizar: P("M34 6L52 14V26L58 26L47 40L36 26H43V20L34 15L22 20L17 32L22 44L34 49L42 46L47 53L34 58L16 51L8 32L16 13Z"),
  armadura: P("M32 4L56 12V34L48 48L32 60L16 48L8 34V12ZM32 13L16 18V32L22 43L32 51Z"),
  amuleto: P("M8 4L22 18H18L4 6ZM56 4L42 18H46L60 6ZM20 20H44L54 32L32 60L10 32ZM26 27L20 33L32 49Z"),
  forja: P("M8 8H40V14H46V24H40V20H30V34H20V20H8ZM6 38H58V44L42 48V52H50V59H16V52H24V48L6 44Z"),
  hecho: P("M54 12L60 19L27 53L5 33L11 25L26 38Z"),
  candado: P("M20 28V16L28 8H36L44 16V28H52V58H12V28ZM27 28H37V18L34 15H30L27 18ZM28 38V48H36V38Z"),
  calavera: P("M20 5H44L56 17V36L48 44V58H38V52H35V58H29V52H26V58H16V44L8 36V17ZM17 24V34H28V24ZM36 24V34H47V24ZM32 36L28 44H36Z"),
  izquierda: P("M44 6L18 32L44 58V44L32 32L44 20Z"),
  derecha: P("M20 6L46 32L20 58V44L32 32L20 20Z"),
};
for (const [name, body] of Object.entries(ICONS))
  writeFileSync(`${OUT}${name}.svg`, `<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 64 64">${body}</svg>\n`);

// Tizón, para el icono de la app y la pantalla de carga.
const tizon = `
<path d="M54 9L62 17V25L54 33H46L38 25V17L46 9ZM47 15L44 18V24L47 27H53L56 24V18L53 15Z" fill="#6d5a80"/>
<path d="M36 34H64L74 44H26Z" fill="#6d5a80"/><path d="M26 44H74V48H26Z" fill="#4d3a6b"/>
<path d="M30 48H70V84H30Z" fill="#ff8a2a"/>
<path d="M50 47L61 57L66 70L59 84H41L34 70L38 60L43 63Z" fill="#ffc95e"/>
<path d="M50 58L57 68L55 84H45L42 72Z" fill="#fff0c2"/>
<path d="M42 65H47V75H42ZM54 65H59V75H54Z" fill="#1d1026"/>
<path d="M28 48H33V84H28ZM67 48H72V84H67Z" fill="#6d5a80"/><path d="M24 84H76L72 93H28Z" fill="#4d3a6b"/>`;
const night = `<path d="M0 0H100V100H0Z" fill="#241a35"/><path d="M50 8L88 30V72L50 96L12 72V30Z" fill="#3a2852"/><path d="M50 24L74 38V68L50 84L26 68V38Z" fill="#6b3f4a"/>`;
const svg = (body, size) => `<svg xmlns="http://www.w3.org/2000/svg" width="${size}" height="${size}" viewBox="0 0 100 100">${body}</svg>\n`;
writeFileSync(OUT + "icono.svg", svg(night + `<g transform="translate(9 7) scale(.82)">${tizon}</g>`, 192));
writeFileSync(OUT + "icono_frente.svg", svg(`<g transform="translate(24 22) scale(.52)">${tizon}</g>`, 432));
writeFileSync(OUT + "icono_fondo.svg", svg(night, 432));
writeFileSync(OUT + "carga.svg", svg(`<g transform="translate(20 20) scale(.6)">${tizon}</g>`, 512));
// Interruptores de los ajustes. Los cuatro SVG de la app se pasan a PNG con Godot (Image.load_svg_from_string).
const toggle = (track, knob, x) => `<svg xmlns="http://www.w3.org/2000/svg" width="96" height="52" viewBox="0 0 96 52"><path d="M12 4H84L94 14V38L84 48H12L2 38V14Z" fill="${track}"/><path d="M${x + 8} 9H${x + 26}L${x + 34} 17V35L${x + 26} 43H${x + 8}L${x} 35V17Z" fill="${knob}"/></svg>\n`;
writeFileSync(OUT + "encendido.svg", toggle("#ffb347", "#1d1026", 54));
writeFileSync(OUT + "apagado.svg", toggle("#34264c", "#a898bd", 8));
