/**
 * P0 · Carrega els epígrafs oficials del temari (source/Temari-acces-Agents.md)
 * a un JSON estructurat que consumiran el pipeline i la app.
 *
 * Estructura: 4 temes generals (g1..g4) + 21 específics (e1..e21).
 * Trampa coneguda: el Tema 10 específic queda partit per un salt de pàgina
 * (`### Tema 10` + continuació després del marcador `-- page N --`).
 *
 * Sortida: content/official-topics.json
 */
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const PIPELINE = resolve(__dirname, '..');
const ROOT = resolve(PIPELINE, '..');
const SRC = resolve(ROOT, 'source/Temari-acces-Agents.md');
const OUT = resolve(ROOT, 'content/official-topics.json');

const lines = readFileSync(SRC, 'utf8').split('\n');

let block: 'general' | 'especific' = 'general';
type Topic = { id: string; block: 'general' | 'especific'; n: number; text: string };
const topics: Topic[] = [];
let current: Topic | null = null;

const flush = () => {
  if (current) {
    current.text = current.text.replace(/\s+/g, ' ').trim();
    topics.push(current);
    current = null;
  }
};

for (const raw of lines) {
  const l = raw.trim();
  if (/^###\s+Temari general/i.test(l)) { block = 'general'; continue; }
  if (/^###\s+Temari específic/i.test(l)) { block = 'especific'; flush(); continue; }
  if (/^-- page \d+ --$/.test(l)) continue; // salt de pàgina: no trenca el tema

  // Capçalera de tema (pot ser `### Tema 10` per la conversió).
  const head = /^#{1,6}\s*Tema\s+(\d+)\s*$/i.exec(l);
  if (head) {
    flush();
    const n = parseInt(head[1], 10);
    current = { id: block === 'general' ? `g${n}` : `e${n}`, block, n, text: '' };
    continue;
  }
  // Línia de tema en text pla: "Tema 3 El procediment..."
  const inline = /^Tema\s+(\d+)\b(.*)$/i.exec(l);
  if (inline) {
    flush();
    const n = parseInt(inline[1], 10);
    current = { id: block === 'general' ? `g${n}` : `e${n}`, block, n, text: inline[2] ?? '' };
    continue;
  }
  // Continuació del tema actual (p. ex. Tema 10 partit).
  if (current && l && !/^\(?\d[\d.]*\)?$/.test(l) && !/^CVE-/.test(l) && !/^\d+\/\d+\s+Diari Oficial/i.test(l)) {
    current.text += ' ' + l;
  }
}
flush();

// Validació: 25 temes, ids esperats.
const expected = [
  ...['g1', 'g2', 'g3', 'g4'],
  ...Array.from({ length: 21 }, (_, i) => `e${i + 1}`),
];
const ids = topics.map((t) => t.id).sort();
const ok = JSON.stringify(ids) === JSON.stringify([...expected].sort());
if (!ok) {
  console.error('IDs inesperats:', ids);
  process.exit(1);
}

mkdirSync(resolve(ROOT, 'content'), { recursive: true });
writeFileSync(OUT, JSON.stringify({ version: 1, source: 'source/Temari-acces-Agents.md', topics }, null, 2) + '\n');
console.log(`Carregats ${topics.length} temes oficials -> content/official-topics.json`);
for (const t of topics) console.log(`  ${t.id}: ${t.text.length} car.`);