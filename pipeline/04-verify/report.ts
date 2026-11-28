/**
 * Informes de fase 2 a partir del contingut empaquetat:
 *  - P2: pipeline/reports/normas.csv (registre de normativa citada i estat)
 *  - P3: pipeline/reports/lesson-plan.md (pla de lliçons i cobertura d'epígrafs)
 */
import { readFileSync, writeFileSync, readdirSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const PIPELINE = resolve(__dirname, '..');
const ROOT = resolve(PIPELINE, '..');
const UNITS = resolve(ROOT, 'content/units');
const REPORTS = resolve(PIPELINE, 'reports');

type Lesson = { id: string; title: string; coversTopics: number[]; sources: { chunkId: string; heading: string }[]; normFlags: { norm: string; issue: string; note: string; verified: boolean }[]; questionIds: string[] };
type UnitFile = { unit: { id: string; title: string; officialTopics: string[] }; lessons: Lesson[]; questions: { id: string }[] };

const files = readdirSync(UNITS).filter((f) => f.endsWith('.json')).sort();

// P2: CSV de normativa.
const normRows: string[] = ['norma,issue,verified,temes,nota'];
const seen = new Map<string, { issue: string; verified: boolean; note: string; units: Set<string> }>();
for (const f of files) {
  const data = JSON.parse(readFileSync(resolve(UNITS, f), 'utf8')) as UnitFile;
  for (const l of data.lessons) {
    for (const nf of l.normFlags) {
      const key = nf.norm;
      if (!seen.has(key)) seen.set(key, { issue: nf.issue, verified: nf.verified, note: nf.note, units: new Set() });
      seen.get(key)!.units.add(data.unit.id);
    }
  }
}
for (const [norm, v] of seen) {
  const units = [...v.units].sort().join(' ');
  const note = v.note.replace(/"/g, "'");
  normRows.push(`"${norm}",${v.issue},${v.verified},${units},"${note}"`);
}
writeFileSync(resolve(REPORTS, 'normas.csv'), normRows.join('\n') + '\n');

// P3: pla de lliçons + cobertura.
const md: string[] = ['# P3 · Pla de lliçons i cobertura (temes pilots)', ''];
for (const f of files) {
  const data = JSON.parse(readFileSync(resolve(UNITS, f), 'utf8')) as UnitFile;
  const u = data.unit;
  const maxTopic = Math.max(...data.lessons.flatMap((l) => l.coversTopics), 0);
  const covered = new Set(data.lessons.flatMap((l) => l.coversTopics));
  md.push(`## ${u.id} · ${u.title}`, '');
  md.push(`- Epígrafs oficials: ${u.officialTopics.length} (text complet)`);
  md.push(`- Lliçons: ${data.lessons.length} · Preguntes: ${data.questions.length}`);
  md.push(`- Cobertura d'epígrafs (índex): ${[...covered].sort((a, b) => a - b).join(', ')} / 0..${maxTopic}`);
  md.push('', '| Lliçó | Títol | Epígrafs | Fonts (chunkId) | Preguntes |', '|---|---|---|---|---|');
  for (const l of data.lessons) {
    md.push(`| ${l.id} | ${l.title} | [${l.coversTopics.join(',')}] | ${l.sources.map((s) => s.chunkId).join(', ')} | ${l.questionIds.length} |`);
  }
  md.push('');
}
writeFileSync(resolve(REPORTS, 'lesson-plan.md'), md.join('\n'));

console.log('Informes generats: reports/normas.csv, reports/lesson-plan.md');
console.log(`Normes registrades: ${seen.size}`);
for (const [n, v] of seen) console.log(`  ${n} [${v.issue}] verified=${v.verified} (${[...v.units].join(',')})`);