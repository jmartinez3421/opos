// Genera WAV propis (16-bit PCM mono, 44100 Hz) per als efectes de so.
// Ones sinusoidals senzilles; res de tercers ni llicències.
import { writeFileSync, mkdirSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const OUT = resolve(__dirname, '../../app/assets/sfx');
const RATE = 44100;

function tone(freq, ms, vol = 0.4) {
  const n = Math.floor((RATE * ms) / 1000);
  const data = new Float64Array(n);
  for (let i = 0; i < n; i++) {
    // envelope suau (fade in/out)
    const t = i / n;
    const env = Math.min(1, t * 8, (1 - t) * 8);
    data[i] = Math.sin(2 * Math.PI * freq * (i / RATE)) * vol * env;
  }
  return data;
}

function seq(notes) {
  // notes: [freq, ms][]
  let total = 0;
  for (const [, ms] of notes) total += Math.floor((RATE * ms) / 1000);
  const out = new Float64Array(total);
  let off = 0;
  for (const [f, ms] of notes) {
    const d = tone(f, ms);
    out.set(d, off);
    off += d.length;
  }
  return out;
}

function wav(samples) {
  const n = samples.length;
  const buf = Buffer.alloc(44 + n * 2);
  buf.write('RIFF', 0); buf.writeUInt32LE(36 + n * 2, 4); buf.write('WAVE', 8);
  buf.write('fmt ', 12); buf.writeUInt32LE(16, 16); buf.writeUInt16LE(1, 20); buf.writeUInt16LE(1, 22);
  buf.writeUInt32LE(RATE, 24); buf.writeUInt32LE(RATE * 2, 28); buf.writeUInt16LE(2, 32); buf.writeUInt16LE(16, 34);
  buf.write('data', 36); buf.writeUInt32LE(n * 2, 40);
  for (let i = 0; i < n; i++) {
    const s = Math.max(-1, Math.min(1, samples[i]));
    buf.writeInt16LE(Math.round(s * 32767), 44 + i * 2);
  }
  return buf;
}

mkdirSync(OUT, { recursive: true });
const sounds = {
  correct: seq([[660, 90], [880, 120]]),
  wrong: seq([[200, 160]]),
  unlock: seq([[523, 80], [659, 80], [784, 120]]),
  complete: seq([[523, 90], [659, 90], [784, 90], [1046, 160]]),
};
for (const [name, data] of Object.entries(sounds)) {
  writeFileSync(resolve(OUT, `${name}.wav`), wav(data));
  console.log(`${name}.wav`);
}