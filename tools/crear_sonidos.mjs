// Crea toda la música y los efectos del juego con matemáticas: no usa sonidos de nadie.
// Uso: node tools/crear_sonidos.mjs
import { writeFileSync } from "node:fs";
import { fileURLToPath } from "node:url";

const RATE = 22050;
const OUT = fileURLToPath(new URL("../game/assets/audio/", import.meta.url));

// Ruido repetible: los archivos salen iguales cada vez.
let seed = 7;
const noise = () => ((seed = (seed * 1103515245 + 12345) % 2147483648) / 1073741824) - 1;

const NOTES = { C: 0, D: 2, E: 4, F: 5, G: 7, A: 9, B: 11 };
function freq(name) {
  const [, letter, sign, octave] = name.match(/^([A-G])([#b]?)(\d)$/);
  const midi = 12 * (+octave + 1) + NOTES[letter] + (sign === "#" ? 1 : sign === "b" ? -1 : 0);
  return 440 * 2 ** ((midi - 69) / 12);
}

// Cada voz devuelve su valor en el segundo t de una nota de f Hz.
const saw = (f, t, partials) => { let v = 0; for (let k = 1; k <= partials && k * f < RATE / 2; k++) v += Math.sin(2 * Math.PI * k * f * t) / k; return v; };
const VOICES = {
  lead: (f, t) => { const p = 5 / (2 * Math.PI) * 0.004 * Math.sin(2 * Math.PI * 5 * t) * Math.min(1, t * 3); let v = 0; for (let k = 1; k <= 7 && k * f < RATE / 2; k += 2) v += Math.sin(2 * Math.PI * k * f * (t + p / 5)) / k; return v * 0.8; },
  bell: (f, t) => Math.exp(-2.2 * t) * (Math.sin(2 * Math.PI * f * t) + 0.45 * Math.exp(-3 * t) * Math.sin(2 * Math.PI * f * 2.76 * t) + 0.2 * Math.sin(4 * Math.PI * f * t)),
  pluck: (f, t) => { let v = 0; for (let k = 1; k <= 8 && k * f < RATE / 2; k++) v += Math.exp(-t * (2.5 + 1.6 * k)) * Math.sin(2 * Math.PI * k * f * t) / k; return v * 1.2; },
  bass: (f, t) => Math.exp(-1.2 * t) * (Math.sin(2 * Math.PI * f * t) + 0.35 * Math.sin(4 * Math.PI * f * t) + 0.15 * Math.sin(6 * Math.PI * f * t)),
  growl: (f, t) => Math.exp(-3 * t) * saw(f, t, 6) * 0.7,
  pad: (f, t) => 0.5 * (Math.sin(2 * Math.PI * f * 1.002 * t) + Math.sin(2 * Math.PI * f * 0.998 * t)) + 0.15 * Math.sin(4 * Math.PI * f * t),
};

// En la música, lo que suena más allá del final vuelve al principio: así el bucle no se corta.
function addNote(buffer, voice, f, start, length, volume, attack = 0.008, release = 0.12) {
  const from = Math.round(start * RATE);
  const count = Math.round((length + release) * RATE);
  for (let i = 0; i < count; i++) {
    const t = i / RATE;
    const env = Math.min(1, t / attack) * (t > length ? 1 - (t - length) / release : 1);
    buffer[(from + i) % buffer.length] += VOICES[voice](f, t) * env * volume;
  }
}

const DRUMS = {
  kick: t => Math.exp(-9 * t) * Math.sin(2 * Math.PI * (48 * t + 9 * (1 - Math.exp(-22 * t)) / 2)),
  taiko: t => Math.exp(-5 * t) * Math.sin(2 * Math.PI * (62 * t + 3 * (1 - Math.exp(-18 * t)))) + 0.25 * Math.exp(-45 * t) * noise(),
  snare: t => Math.exp(-17 * t) * noise() * 0.7 + Math.exp(-22 * t) * Math.sin(2 * Math.PI * 190 * t) * 0.5,
  hat: t => Math.exp(-60 * t) * noise() * 0.5,
};
function addDrum(buffer, kind, start, volume) {
  const from = Math.round(start * RATE);
  for (let i = 0; i < RATE * 0.6; i++) buffer[(from + i) % buffer.length] += DRUMS[kind](i / RATE) * volume;
}

const CHORDS = {
  Dm: ["D3", "F3", "A3"], C: ["C3", "E3", "G3"], Bb: ["Bb2", "D3", "F3"], A: ["A2", "C#3", "E3"], Gm: ["G2", "Bb2", "D3"],
  F: ["F2", "A2", "C3"], Am: ["A2", "C3", "E3"], G: ["G2", "B2", "D3"], Em: ["E2", "G2", "B2"], E: ["E2", "G#2", "B2"],
  D: ["D3", "F#3", "A3"], B: ["B2", "D#3", "F#3"], E5: ["E2", "B2", "E3"], F5: ["F2", "C3", "F3"], A5: ["A2", "E3", "A3"], C5: ["C3", "G3", "C4"],
};

// melody: compases separados por "|", cada nota como "La5:3" con su duración en corcheas.
function song({ bpm, beats, chords, melody, lead, comp, bass, drums, leadVolume = 0.3, compVolume = 0.12 }) {
  const step = 30 / bpm;
  const bars = chords.split(" ");
  const parts = melody.split("|").map(b => b.trim().split(/\s+/));
  if (bars.length !== parts.length) throw new Error(`compases: ${bars.length} acordes y ${parts.length} de melodía`);
  const buffer = new Float64Array(Math.round(bars.length * beats * step * RATE));
  bars.forEach((name, bar) => {
    const at = bar * beats * step;
    const tones = CHORDS[name].map(freq);
    let position = 0;
    for (const note of parts[bar]) {
      const [pitch, length] = note.split(":");
      if (pitch !== "-") addNote(buffer, lead, freq(pitch), at + position * step, length * step * 0.92, leadVolume);
      position += +length;
    }
    if (position !== beats) throw new Error(`el compás ${bar + 1} suma ${position} corcheas`);
    comp.split("").forEach((c, i) => c !== "." && addNote(buffer, lead === "pluck" ? "pad" : "pluck", tones[c] * 2, at + i * step, step * 0.9, compVolume));
    bass.split("").forEach((c, i) => c !== "." && addNote(buffer, bpm > 130 ? "growl" : "bass", tones[c] / (tones[0] > 100 ? 2 : 1), at + i * step, step * 1.6, 0.34));
    for (const [kind, pattern, volume] of drums) pattern.split("").forEach((c, i) => c !== "." && addDrum(buffer, kind, at + i * step, volume * (c === "o" ? 0.55 : 1)));
  });
  // Un eco suave, también circular.
  const delay = Math.round(step * 3 * RATE);
  const dry = buffer.slice();
  for (let i = 0; i < buffer.length; i++) buffer[i] += 0.22 * dry[(i - delay + buffer.length) % buffer.length] + 0.1 * dry[(i - 2 * delay + 2 * buffer.length) % buffer.length];
  return buffer;
}

// Efecto suelto: fn(t) durante "length" segundos.
function effect(length, fn) {
  const buffer = new Float64Array(Math.round(length * RATE));
  for (let i = 0; i < buffer.length; i++) buffer[i] = fn(i / RATE) * Math.min(1, (buffer.length - i) / (0.01 * RATE));
  return buffer;
}
function jingle(length, notes) {
  const buffer = new Float64Array(Math.round(length * RATE));
  for (const [voice, pitch, start, duration, volume] of notes) addNote(buffer, voice, freq(pitch), start, duration, volume, 0.004, 0.1);
  const fade = 0.05 * RATE;
  for (let i = 0; i < fade; i++) buffer[buffer.length - 1 - i] *= i / fade;
  return buffer;
}
const sweep = (from, to, time) => t => 2 * Math.PI * (from * t + (to - from) * t * t / (2 * time));
const low = amount => { let last = 0; return v => (last += amount * (v - last)); };

function write(name, buffer, peak) {
  let max = 0;
  for (const v of buffer) max = Math.max(max, Math.abs(v));
  const data = Buffer.alloc(44 + buffer.length * 2);
  data.write("RIFF", 0); data.writeUInt32LE(36 + buffer.length * 2, 4); data.write("WAVEfmt ", 8);
  data.writeUInt32LE(16, 16); data.writeUInt16LE(1, 20); data.writeUInt16LE(1, 22); data.writeUInt32LE(RATE, 24);
  data.writeUInt32LE(RATE * 2, 28); data.writeUInt16LE(2, 32); data.writeUInt16LE(16, 34); data.write("data", 36); data.writeUInt32LE(buffer.length * 2, 40);
  let square = 0;
  buffer.forEach((v, i) => { const s = v / max * peak; square += s * s; data.writeInt16LE(Math.round(s * 32767), 44 + i * 2); });
  writeFileSync(OUT + name + ".wav", data);
  const jump = Math.abs(buffer[0] - buffer[buffer.length - 1]) / max;
  console.log(`${name.padEnd(16)} ${(buffer.length / RATE).toFixed(2).padStart(6)} s  volumen medio ${(20 * Math.log10(Math.sqrt(square / buffer.length))).toFixed(1)} dB  unión ${jump.toFixed(3)}`);
}

const MUSIC = {
  musica_valdeluz: { bpm: 104, beats: 8, lead: "lead", chords: "Dm C Bb A Dm C Gm A F C Gm Dm Bb F Gm A", comp: "0.121.12", bass: "0..00.0.",
    melody: "A4:2 D5:3 E5:1 F5:2|E5:2 C5:2 G4:4|D5:2 F5:3 G5:1 F5:2|E5:3 D5:1 C#5:4|A4:2 D5:3 E5:1 F5:2|G5:3 F5:1 E5:2 C5:2|D5:2 Bb4:2 G4:2 Bb4:2|A4:6 -:2|A5:4 F5:2 C5:2|G5:4 E5:2 C5:2|Bb5:3 A5:1 G5:2 D5:2|F5:3 E5:1 D5:4|F5:2 D5:2 Bb4:2 D5:2|C5:3 D5:1 F5:4|G5:2 F5:2 E5:2 D5:2|E5:4 C#5:2 A4:2",
    drums: [["kick", "x..ox...", 0.5], ["snare", "....x...", 0.18], ["hat", "x.x.x.xo", 0.1]], leadVolume: 0.2 },
  musica_hielamar: { bpm: 84, beats: 6, lead: "bell", chords: "Am F C G Am F Em Am F C G Am Dm Am E Am", comp: "012121", bass: "0..0..",
    melody: "A4:2 C5:1 E5:3|F5:2 E5:1 C5:3|G5:3 E5:3|D5:4 B4:2|A4:2 C5:1 E5:3|A5:3 F5:3|G5:2 F#5:1 E5:3|A4:6|F5:3 A5:3|G5:3 E5:3|D5:2 E5:1 G5:3|E5:6|F5:2 E5:1 D5:3|C5:2 B4:1 A4:3|G#4:3 B4:3|A4:6",
    drums: [["taiko", "x.....", 0.3], ["hat", "..o..o", 0.08]], leadVolume: 0.34, compVolume: 0.1 },
  musica_akane: { bpm: 92, beats: 8, lead: "pluck", chords: "E5 E5 F5 E5 A5 E5 F5 E5 A5 A5 F5 E5 C5 F5 E5 E5", comp: "0...1...", bass: "0.....0.",
    melody: "E5:3 F5:1 E5:2 C5:2|B4:6 -:2|C5:2 B4:2 A4:2 F4:2|E4:4 A4:2 B4:2|C5:3 E5:1 F5:4|E5:2 C5:2 B4:4|A4:2 C5:2 B4:2 F4:2|E4:8|A5:3 F5:1 E5:4|C5:2 E5:2 F5:2 A5:2|F5:2 E5:2 C5:2 A4:2|B4:8|C5:2 B4:1 C5:1 E5:4|F5:2 E5:2 C5:2 A4:2|B4:3 C5:1 B4:2 F4:2|E4:6 -:2",
    drums: [["taiko", "x..o..oo", 0.42], ["hat", "....x...", 0.1]], leadVolume: 0.4, compVolume: 0.07 },
  musica_jefe: { bpm: 150, beats: 8, lead: "lead", chords: "Em Em C D Em Em C B Am Em C D C D B B", comp: "0.1.2.1.", bass: "00000000",
    melody: "E5:1 E5:1 G5:1 E5:1 B5:2 A5:2|G5:1 F#5:1 E5:2 B4:4|C5:1 E5:1 G5:2 E5:4|D5:1 F#5:1 A5:2 F#5:4|E5:1 E5:1 G5:1 E5:1 B5:2 A5:2|G5:1 F#5:1 E5:2 B4:4|C6:3 B5:1 A5:2 G5:2|F#5:4 D#5:4|A5:3 C6:1 B5:2 A5:2|G5:2 E5:2 B4:4|C5:2 E5:2 G5:2 C6:2|D6:4 A5:4|G5:2 E5:2 C5:4|A5:2 F#5:2 D5:4|B5:3 A5:1 F#5:2 D#5:2|B4:4 D#5:4",
    drums: [["kick", "x.x.x.xo", 0.5], ["snare", "..x...x.", 0.28], ["hat", "xoxoxoxo", 0.1]], leadVolume: 0.19 },
  musica_calma: { bpm: 66, beats: 6, lead: "bell", chords: "F Dm Bb C F Am Bb F", comp: "0.1.2.", bass: "0.....",
    melody: "C5:3 A4:3|D5:2 C5:1 A4:3|F5:3 D5:3|E5:2 D5:1 C5:3|A5:3 F5:3|E5:3 C5:3|D5:2 C5:1 Bb4:3|A4:6", drums: [], leadVolume: 0.32, compVolume: 0.1 },
};
for (const [name, data] of Object.entries(MUSIC)) write(name, song(data), 0.7);

const lp1 = low(0.35), lp2 = low(0.12), lp3 = low(0.25), lp4 = low(0.08), lp5 = low(0.3), lp6 = low(0.2);
const phase = { magic: sweep(1400, 220, 0.45), charge: sweep(260, 980, 0.35), tap: sweep(620, 880, 0.05), back: sweep(560, 360, 0.07), fail: sweep(320, 90, 0.5) };
write("toque", effect(0.07, t => Math.exp(-45 * t) * Math.sin(phase.tap(t))), 0.45);
write("volver", effect(0.09, t => Math.exp(-35 * t) * Math.sin(phase.back(t))), 0.4);
write("aire", effect(0.24, t => lp1(noise()) * Math.sin(Math.PI * Math.min(1, t / 0.24)) ** 2), 0.4);
write("golpe_espada", effect(0.42, t => 0.9 * Math.exp(-28 * t) * lp5(noise()) * 2 + Math.exp(-14 * t) * Math.sin(2 * Math.PI * (85 * t - 60 * t * t)) + 0.28 * Math.exp(-11 * t) * (Math.sin(2 * Math.PI * 1870 * t) + 0.7 * Math.sin(2 * Math.PI * 2790 * t) + 0.5 * Math.sin(2 * Math.PI * 4130 * t))), 0.9);
write("golpe_daga", effect(0.28, t => Math.exp(-38 * t) * noise() * 0.8 + Math.exp(-20 * t) * Math.sin(2 * Math.PI * (140 * t - 120 * t * t)) + 0.2 * Math.exp(-18 * t) * Math.sin(2 * Math.PI * 3300 * t)), 0.85);
write("golpe_magia", effect(0.65, t => Math.exp(-6 * t) * Math.sin(phase.magic(t) + 3 * Math.sin(2 * Math.PI * 31 * t)) + 0.7 * Math.exp(-14 * t) * lp3(noise()) + 0.8 * Math.exp(-11 * t) * Math.sin(2 * Math.PI * 70 * t)), 0.85);
write("carga_magia", effect(0.38, t => Math.min(1, t * 6) * Math.sin(phase.charge(t) + 1.5 * Math.sin(2 * Math.PI * 14 * t)) * (1 - t / 0.4)), 0.4);
write("dolor", effect(0.3, t => Math.exp(-16 * t) * lp6(noise()) * 1.6 + Math.exp(-13 * t) * Math.sin(2 * Math.PI * (120 * t - 100 * t * t))), 0.7);
write("derrota", effect(0.9, t => Math.exp(-5 * t) * lp2(noise()) * 3 + Math.exp(-4.5 * t) * Math.sin(2 * Math.PI * (75 * t - 25 * t * t)) + 0.5 * Math.exp(-3 * t) * (Math.floor(t * 17) % 2 ? noise() * 0.25 : 0)), 0.9);
write("jefe", effect(1.7, t => { const env = Math.min(1, t * 5) * Math.exp(-1.7 * t); return env * (0.8 * saw(52 + 7 * Math.sin(2 * Math.PI * 5.5 * t) / (1 + t), t, 12) + 1.6 * lp4(noise()) + Math.sin(2 * Math.PI * 41 * t)); }), 0.9);
write("fallo", effect(0.55, t => Math.exp(-4 * t) * saw(1, phase.fail(t) / (2 * Math.PI), 5)), 0.55);
write("fragua", effect(1.1, t => { let v = 0; for (const s of [0, 0.32, 0.64]) if (t >= s) { const u = t - s; v += Math.exp(-7 * u) * (Math.sin(2 * Math.PI * 1240 * u) + 0.7 * Math.sin(2 * Math.PI * 2310 * u) + 0.5 * Math.sin(2 * Math.PI * 3570 * u)) * 0.5 + Math.exp(-50 * u) * noise(); } return v; }), 0.75);
write("equipar", effect(0.3, t => Math.exp(-30 * t) * noise() * 0.6 + (t > 0.07 ? Math.exp(-16 * (t - 0.07)) * (Math.sin(2 * Math.PI * 1560 * t) + 0.6 * Math.sin(2 * Math.PI * 2480 * t)) * 0.5 : 0)), 0.6);
write("moneda", jingle(0.5, [["bell", "B5", 0, 0.07, 0.6], ["bell", "E6", 0.08, 0.3, 0.8]]), 0.55);
write("cofre", jingle(1.5, [["pluck", "C4", 0, 0.1, 0.5], ["pluck", "E4", 0.1, 0.1, 0.5], ["pluck", "G4", 0.2, 0.1, 0.5], ["bell", "C5", 0.3, 0.1, 0.6], ["bell", "E5", 0.4, 0.1, 0.6], ["bell", "G5", 0.5, 0.8, 0.8], ["bell", "C6", 0.55, 0.8, 0.6]]), 0.7);
write("premio", jingle(0.9, [["bell", "G5", 0, 0.1, 0.6], ["bell", "C6", 0.11, 0.1, 0.6], ["bell", "E6", 0.22, 0.55, 0.8]]), 0.6);
write("nivel", jingle(1.7, [["lead", "C5", 0, 0.1, 0.4], ["lead", "E5", 0.12, 0.1, 0.4], ["lead", "G5", 0.24, 0.1, 0.4], ["lead", "C6", 0.36, 0.7, 0.5], ["bell", "G5", 0.36, 1, 0.5], ["bell", "E6", 0.48, 1, 0.5]]), 0.7);
write("victoria", jingle(2.6, [["lead", "D5", 0, 0.12, 0.4], ["lead", "D5", 0.16, 0.12, 0.4], ["lead", "D5", 0.32, 0.12, 0.4], ["lead", "F5", 0.48, 0.3, 0.45], ["lead", "E5", 0.84, 0.12, 0.4], ["lead", "F5", 1.0, 0.12, 0.4], ["lead", "A5", 1.16, 1.1, 0.5], ["bass", "D3", 0, 0.4, 0.5], ["bass", "Bb2", 0.48, 0.3, 0.5], ["bass", "D3", 1.16, 1.1, 0.6], ["bell", "F#5", 1.2, 1.1, 0.4], ["bell", "D6", 1.3, 1.1, 0.4]]), 0.75);
write("abrir", effect(0.16, t => Math.sin(Math.PI * t / 0.16) * lp1(noise()) * 0.7 + 0.3 * Math.exp(-20 * t) * Math.sin(2 * Math.PI * 420 * t)), 0.3);
// Combate con toques (0.10).
write("bien", jingle(0.35, [["pluck", "G5", 0, 0.05, 0.6], ["pluck", "C6", 0.06, 0.2, 0.7]]), 0.5);
write("perfecto", jingle(0.75, [["bell", "C6", 0, 0.05, 0.6], ["bell", "G6", 0.06, 0.4, 0.8], ["pluck", "C5", 0, 0.1, 0.5]]), 0.6);
write("esquiva", effect(0.26, t => Math.sin(Math.PI * t / 0.26) ** 2 * lp1(noise()) * 0.8 + 0.25 * Math.exp(-9 * t) * Math.sin(2 * Math.PI * (500 + 1500 * t) * t)), 0.4);
write("listo", jingle(0.9, [["lead", "E5", 0, 0.08, 0.35], ["lead", "A5", 0.09, 0.08, 0.35], ["bell", "E6", 0.18, 0.6, 0.7]]), 0.55);
