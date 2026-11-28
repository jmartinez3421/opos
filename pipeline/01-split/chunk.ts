/**
 * P1 · Divisió en fragments (chunks) per tema (docs/PLAN.md §5, pas P1).
 *
 * Per a cada tema indicat (per defecte els pilots g3 i e4):
 *  - llegeix els límits del tema des de reports/00-audit.json (fitxer original),
 *  - retira el soroll de conversió (-- page N --, capçaleres de pàgina repetides),
 *  - separa per apartats (`##### ...`) i agrupa en fragments de ~300–700 paraules
 *    sense tallar taules ni llistes,
 *  - assigna chunkId estable (`g3-c001`, `e4-c012`).
 *
 * Sortida: pipeline/cache/chunks/<id>.json  +  pipeline/cache/chunks/index.json
 */
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const PIPELINE = resolve(__dirname, '..');
const ROOT = resolve(PIPELINE, '..');
const SRC = resolve(ROOT, 'source/GUIA_ESTUDI_AGENTRURAL.pdf.md');
const AUDIT = resolve(PIPELINE, 'reports/00-audit.json');
const OUT = resolve(PIPELINE, 'cache/chunks');

const MIN = 300;
const MAX = 700;

type Chunk = { chunkId: string; heading: string; text: string; words: number };
type Audit = { temas: { id: string; contentStart: number; contentEnd: number }[] };

const audit = JSON.parse(readFileSync(AUDIT, 'utf8')) as Audit;
const lines = readFileSync(SRC, 'utf8').split('\n');

const isNoise = (l: string) =>
  /^-- page \d+ --$/.test(l.trim()) ||
  /^#{4,6}\s+Temari\s+(General|Específic|GENERAL|ESPECÍFIC)/i.test(l);

const words = (s: string) => (s.match(/\S+/g) ?? []).length;

/** Divide un text llarg en trossos per paràgrafs, sense tallar taules/llistes. */
function splitLong(text: string): string[] {
  if (words(text) <= MAX) return [text];
  const paras = text.split(/\n\s*\n/);
  const out: string[] = [];
  let buf = '';
  for (const p of paras) {
    // No tallem una taula ni una llista: si el paràgraf sol és massa gran, l'acceptem.
    if (words(buf + p) > MAX && buf.trim()) {
      out.push(buf.trim());
      buf = p;
    } else {
      buf += (buf ? '\n\n' : '') + p;
    }
  }
  if (buf.trim()) out.push(buf.trim());
  return out;
}

function chunkTopic(id: string, start: number, end: number): Chunk[] {
  // Retira soroll i queda els apartats (`#####`) com a caps de secció.
  const body = lines.slice(start - 1, end).filter((l) => !isNoise(l));
  const sections: { heading: string; lines: string[] }[] = [];
  let cur = { heading: '', lines: [] as string[] };
  for (const l of body) {
    const h = /^#{5}\s+(.*)$/.exec(l);
    if (h) {
      if (cur.heading || cur.lines.some((x) => x.trim())) sections.push(cur);
      cur = { heading: h[1].trim(), lines: [] };
    } else {
      cur.lines.push(l);
    }
  }
  if (cur.heading || cur.lines.some((x) => x.trim())) sections.push(cur);

  // Agrupa seccions en chunks de MIN..MAX paraules.
  const chunks: Chunk[] = [];
  let buf = '';
  let heading = '';
  const flush = () => {
    if (!buf.trim()) return;
    for (const piece of splitLong(buf.trim())) {
      chunks.push({
        chunkId: '',
        heading: heading || '(sense apartat)',
        text: piece,
        words: words(piece),
      });
    }
    buf = '';
  };
  for (const s of sections) {
    const text = [s.heading ? `### ${s.heading}` : '', s.lines.join('\n').trim()]
      .filter(Boolean)
      .join('\n');
    if (!text.trim()) continue;
    if (!heading) heading = s.heading;
    if (words(buf) + words(text) > MAX && words(buf) >= MIN) {
      flush();
      heading = s.heading;
    }
    buf += (buf ? '\n\n' : '') + text;
  }
  flush();

  // Assigna chunkId estable i compta paraules.
  return chunks.map((c, i) => ({
    ...c,
    chunkId: `${id}-c${String(i + 1).padStart(3, '0')}`,
  }));
}

const ids = process.argv.slice(2);
const targets = ids.length ? ids : ['g3', 'e4'];

mkdirSync(OUT, { recursive: true });
const index: Record<string, { chunks: number; words: number }> = {};

for (const id of targets) {
  const t = audit.temas.find((x) => x.id === id);
  if (!t) {
    console.error(`Tema no trobat a l'auditoria: ${id}`);
    process.exit(1);
  }
  const chunks = chunkTopic(id, t.contentStart, t.contentEnd);
  writeFileSync(resolve(OUT, `${id}.json`), JSON.stringify({ unitId: id, chunks }, null, 2) + '\n');
  index[id] = { chunks: chunks.length, words: chunks.reduce((a, c) => a + c.words, 0) };
  console.log(`${id}: ${chunks.length} chunks, ${index[id].words} paraules`);
}

writeFileSync(resolve(OUT, 'index.json'), JSON.stringify(index, null, 2) + '\n');
console.log(`Chunks escrits a pipeline/cache/chunks/`);