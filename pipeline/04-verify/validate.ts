/**
 * P6 (mecànic) + validació d'esquema (docs/PLAN.md §5 P6 i §10).
 *
 * Valida tots els fitxers content/units/*.json amb els esquemes Zod i fa les
 * comprovacions mecàniques: 4 opcions diferents, una sola correcta, IDs únics i
 * coherents, enllaços lliçó<->pregunta, i cites d'origen presents.
 *
 * Sortida: pipeline/reports/validate.md  (i exit 1 si hi ha errors).
 */
import { readFileSync, writeFileSync, readdirSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { z } from 'zod';
import { unitSchema, lessonSchema, questionSchema, checkQuestion } from '../schemas/content.ts';

const __dirname = dirname(fileURLToPath(import.meta.url));
const PIPELINE = resolve(__dirname, '..');
const ROOT = resolve(PIPELINE, '..');
const UNITS = resolve(ROOT, 'content/units');

const unitFileSchema = z.object({
  unit: unitSchema,
  lessons: z.array(lessonSchema),
  questions: z.array(questionSchema),
});

const errors: string[] = [];
const warnings: string[] = [];
const summary: string[] = [];

const files = readdirSync(UNITS).filter((f) => f.endsWith('.json')).sort();
if (!files.length) {
  console.error('No hi ha fitxers a content/units/');
  process.exit(1);
}

const allQ = new Set<string>();
const allL = new Set<string>();

for (const file of files) {
  const path = resolve(UNITS, file);
  const parsed = unitFileSchema.safeParse(JSON.parse(readFileSync(path, 'utf8')));
  if (!parsed.success) {
    for (const e of parsed.error.issues) errors.push(`${file}: ${e.path.join('.')} → ${e.message}`);
    continue;
  }
  const { unit, lessons, questions } = parsed.data;
  const lessonIds = new Set(lessons.map((l) => l.id));
  const qIds = new Set(questions.map((q) => q.id));

  if (lessonIds.size !== lessons.length) errors.push(`${file}: IDs de lliçó duplicats`);
  if (qIds.size !== questions.length) errors.push(`${file}: IDs de pregunta duplicats`);

  // Coherència lliçó <-> pregunta.
  for (const l of lessons) {
    for (const qid of l.questionIds) {
      if (!qIds.has(qid)) errors.push(`${file}: ${l.id} referencia pregunta inexistent ${qid}`);
    }
    if (l.questionIds.length < 3) warnings.push(`${file}: ${l.id} té < 3 preguntes`);
    if (!l.sources.length) errors.push(`${file}: ${l.id} sense cites d'origen`);
  }
  for (const q of questions) {
    if (!lessonIds.has(q.lessonId)) errors.push(`${file}: ${q.id} referencia lliçó inexistent ${q.lessonId}`);
    if (!q.id.startsWith(q.lessonId + '-')) errors.push(`${file}: ${q.id} id no coincideix amb lessonId`);
    errors.push(...checkQuestion(q).map((e) => `${file}: ${e}`));
    if (q.status === 'draft') warnings.push(`${file}: ${q.id} encara draft`);
    if (allQ.has(q.id)) errors.push(`${file}: pregunta duplicada global ${q.id}`);
    allQ.add(q.id);
  }
  for (const lid of lessonIds) {
    if (allL.has(lid)) errors.push(`${file}: lliçó duplicada global ${lid}`);
    allL.add(lid);
  }

  // Cobertura: cada lliçó cobreix algun epígraf.
  const covered = new Set(lessons.flatMap((l) => l.coversTopics));
  summary.push(`${unit.id}: ${lessons.length} lliçons, ${questions.length} preguntes, epígrafs coberts [${[...covered].sort().join(',')}]`);
}

const md = `# P6 · Validació de contingut

Fitxers: ${files.join(', ')}

## Resum per unitat
${summary.map((s) => '- ' + s).join('\n')}

## Errors (${errors.length})
${errors.length ? errors.map((e) => '- ' + e).join('\n') : 'Cap.'}

## Avisos (${warnings.length})
${warnings.length ? warnings.map((w) => '- ' + w).join('\n') : 'Cap.'}
`;
writeFileSync(resolve(PIPELINE, 'reports/validate.md'), md);

console.log(md);
if (errors.length) {
  console.error(`\n${errors.length} errors de validació.`);
  process.exit(1);
}
console.log('\nValidació OK.');