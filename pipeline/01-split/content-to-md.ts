/**
 * Bootstrap: converteix el contingut actual (content/units/*.json) a fitxers
 * source/clases/<lessonId>.md (format de MD-FORMAT.md). A partir d'ara el .md
 * és la font de veritat; aquest script només s'usa per arrencar.
 */
import { readFileSync, writeFileSync, readdirSync, mkdirSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import YAML from 'yaml';

const __dirname = dirname(fileURLToPath(import.meta.url));
const PIPELINE = resolve(__dirname, '..');
const ROOT = resolve(PIPELINE, '..');
const UNITS = resolve(ROOT, 'content/units');
const OUT = resolve(ROOT, 'source/clases');

function splitCards(md: string): string[] {
  const paras = md.split(/\n\s*\n/).map((s) => s.trim()).filter(Boolean);
  const cards: string[] = [];
  for (const p of paras) {
    if (p.length <= 600) { cards.push(p); continue; }
    const sents = p.match(/[^.!?]+[.!?]+|[^.!?]+$/g) ?? [p];
    let buf = '';
    for (const s of sents) {
      if ((buf + ' ' + s).length > 500 && buf) { cards.push(buf.trim()); buf = s.trim(); }
      else buf += (buf ? ' ' : '') + s.trim();
    }
    if (buf.trim()) cards.push(buf.trim());
  }
  return cards;
}

mkdirSync(OUT, { recursive: true });
const files = readdirSync(UNITS).filter((f) => f.endsWith('.json'));
let count = 0;

for (const f of files) {
  const doc = JSON.parse(readFileSync(resolve(UNITS, f), 'utf8'));
  const unit = doc.unit;
  for (const l of doc.lessons) {
    const fm = YAML.stringify({
      id: l.id, unit: l.unitId, block: unit.block, order: l.order, minutes: l.minutes,
      keyPoints: l.keyPoints, examTraps: l.examTraps ?? [], sources: l.sources,
      normFlags: (l.normFlags ?? []).map((n: any) => ({ norm: n.norm, issue: n.issue, note: n.note, verified: n.verified })),
    }).trimEnd();
    const cards = splitCards(l.summaryMd ?? '');
    const out: string[] = [`---`, fm, `---`, '', `# ${l.title}`, ''];
    cards.forEach((c, i) => { out.push(`## Targeta ${i + 1}`, c, ''); });
    out.push('## Preguntes', '');
    for (const q of doc.questions.filter((x: any) => l.questionIds.includes(x.id))) {
      const letters = ['A', 'B', 'C', 'D'];
      out.push(`### ${q.id}`, q.stem);
      q.options.forEach((o: string, i: number) => out.push(`- ${letters[i]}) ${o}`));
      out.push(`Correcta: ${letters[q.correct]}`, `Explicació: ${q.explanation}`, '');
    }
    writeFileSync(resolve(OUT, `${l.id}.md`), out.join('\n') + '\n');
    count++;
  }
}
console.log(`Escrits ${count} fitxers MD a source/clases/.`);