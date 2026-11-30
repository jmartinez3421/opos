/**
 * P9 · Empaquetatge (docs/PLAN.md §5, pas P9).
 *
 * Valida les unitats, genera content/manifest.json (versió, hash, recompte de
 * lliçons i preguntes per tema) i copia les unitats a app/assets/content/ perquè
 * la app les consumeixi. És el pas final del pipeline (P1–P9).
 */
import { readFileSync, writeFileSync, readdirSync, mkdirSync, copyFileSync } from 'node:fs';
import { createHash } from 'node:crypto';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { z } from 'zod';
import { unitSchema, lessonSchema, questionSchema, checkQuestion } from '../schemas/content.ts';

const __dirname = dirname(fileURLToPath(import.meta.url));
const PIPELINE = resolve(__dirname, '..');
const ROOT = resolve(PIPELINE, '..');
const UNITS = resolve(ROOT, 'content/units');
const EXAMS = resolve(ROOT, 'content/exams');
const APP_ASSETS = resolve(ROOT, 'app/assets/content');

const unitFileSchema = z.object({
  unit: unitSchema,
  lessons: z.array(lessonSchema),
  questions: z.array(questionSchema),
});

const files = readdirSync(UNITS).filter((f) => f.endsWith('.json')).sort();
const manifestUnits: {
  id: string;
  title: string;
  block: string;
  lessons: number;
  questions: number;
  sha256: string;
}[] = [];
const errors: string[] = [];

mkdirSync(APP_ASSETS, { recursive: true });

for (const file of files) {
  const raw = readFileSync(resolve(UNITS, file), 'utf8');
  const parsed = unitFileSchema.safeParse(JSON.parse(raw));
  if (!parsed.success) {
    for (const e of parsed.error.issues) errors.push(`${file}: ${e.path.join('.')} → ${e.message}`);
    continue;
  }
  const { unit, lessons, questions } = parsed.data;
  // Checks mecànics.
  for (const q of questions) errors.push(...checkQuestion(q));
  const qIds = new Set(questions.map((q) => q.id));
  for (const l of lessons) for (const qid of l.questionIds) if (!qIds.has(qid)) errors.push(`${file}: ${l.id} -> ${qid} inexistent`);

  const sha256 = createHash('sha256').update(raw).digest('hex').slice(0, 16);
  manifestUnits.push({
    id: unit.id,
    title: unit.title,
    block: unit.block,
    lessons: lessons.length,
    questions: questions.length,
    sha256,
  });
  copyFileSync(resolve(UNITS, file), resolve(APP_ASSETS, file));
}

if (errors.length) {
  console.error('Errors de validació (no s\'empaqueta):');
  for (const e of errors) console.error(' - ' + e);
  process.exit(1);
}

const manifest = {
  schemaVersion: 1,
  generatedAt: new Date().toISOString(),
  units: manifestUnits,
  totals: {
    units: manifestUnits.length,
    lessons: manifestUnits.reduce((a, u) => a + u.lessons, 0),
    questions: manifestUnits.reduce((a, u) => a + u.questions, 0),
  },
};
writeFileSync(resolve(ROOT, 'content/manifest.json'), JSON.stringify(manifest, null, 2) + '\n');
writeFileSync(resolve(APP_ASSETS, 'manifest.json'), JSON.stringify(manifest, null, 2) + '\n');

// --- Exàmens oficials (simulacres) ---
const examFiles = readdirSync(EXAMS).filter((f) => f.endsWith('.json') && f !== 'manifest.json').sort();
const examManifest: {
  id: string;
  convocatoria: string;
  model: string;
  torn: string;
  questions: number;
  reserve: number;
}[] = [];
mkdirSync(resolve(APP_ASSETS, 'exams'), { recursive: true });
for (const file of examFiles) {
  const raw = readFileSync(resolve(EXAMS, file), 'utf8');
  const e = JSON.parse(raw);
  const totals = e.totals ?? {
    questions: (e.questions ?? []).filter((q: any) => !q.reserve).length,
    reserve: (e.questions ?? []).filter((q: any) => q.reserve).length,
  };
  examManifest.push({
    id: e.id,
    convocatoria: e.convocatoria ?? '',
    model: e.model ?? 'A',
    torn: e.torn ?? '',
    questions: totals.questions,
    reserve: totals.reserve,
  });
  copyFileSync(resolve(EXAMS, file), resolve(APP_ASSETS, 'exams', file));
}
writeFileSync(
  resolve(ROOT, 'content/exams/manifest.json'),
  JSON.stringify({ generatedAt: new Date().toISOString(), exams: examManifest }, null, 2) + '\n',
);
writeFileSync(
  resolve(APP_ASSETS, 'exams/manifest.json'),
  JSON.stringify({ generatedAt: new Date().toISOString(), exams: examManifest }, null, 2) + '\n',
);

console.log('Empaquetat OK:');
console.log(JSON.stringify(manifest.totals));
for (const u of manifestUnits) console.log(`  ${u.id}: ${u.lessons} lliçons, ${u.questions} preguntes (${u.sha256})`);
console.log(`Copiat a app/assets/content/`);