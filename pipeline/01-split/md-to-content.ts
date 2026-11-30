/**
 * Parser de classes (source/clases/*.md) -> content/units/<unit>.json.
 * Format definit a 01-split/MD-FORMAT.md. Agrupa les classes per tema (unit).
 */
import { readFileSync, writeFileSync, readdirSync, mkdirSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import YAML from 'yaml';

const __dirname = dirname(fileURLToPath(import.meta.url));
const PIPELINE = resolve(__dirname, '..');
const ROOT = resolve(PIPELINE, '..');
const SRC = resolve(ROOT, 'source/clases');
const OUT = resolve(ROOT, 'content/units');

type Card = string;
type Q = { id: string; lessonId: string; stem: string; options: string[]; correct: number; explanation: string; sourceChunkId: string; difficulty: number; status: string };
type Lesson = {
  id: string; unitId: string; order: number; title: string; minutes: number;
  cards: Card[]; keyPoints: string[]; examTraps: string[];
  coversTopics: number[];
  sources: { chunkId: string; heading: string }[];
  normFlags: { norm: string; issue: string; note: string; verified: boolean }[];
  questionIds: string[]; status: string;
};

function parseFile(path: string): { meta: any; lesson: Lesson; questions: Q[] } {
  const raw = readFileSync(path, 'utf8');
  const m = /^---\n([\s\S]*?)\n---\n?/.exec(raw);
  if (!m) throw new Error(`${path}: falta el front-matter ---`);
  const meta = YAML.parse(m[1]);
  const body = raw.slice(m[0].length);
  const lines = body.split('\n');

  let title = '';
  const cards: Card[] = [];
  const questions: Q[] = [];
  let mode: 'card' | 'questions' = 'card';
  let cardBuf: string[] = [];
  let q: Partial<Q> | null = null;
  let qLines: string[] = [];

  const flushCard = () => {
    const t = cardBuf.join('\n').trim();
    if (t) cards.push(t);
    cardBuf = [];
  };
  const flushQ = () => {
    if (!q) return;
    const opts = qLines.filter((l) => /^-\s/.test(l)).map((l) => l.replace(/^-\s*/, ''));
    const letters = ['A', 'B', 'C', 'D'];
    const correctLine = qLines.find((l) => /^Correcta:/i.test(l));
    const explLine = qLines.find((l) => /^Explicació:/i.test(l));
    const correctLetter = correctLine ? correctLine.split(':')[1].trim().toUpperCase() : 'A';
    const correct = Math.max(0, letters.indexOf(correctLetter));
    const stem = qLines.find((l) => l.trim() && !/^(-|\s*$)/.test(l) && !/^Correcta:/i.test(l) && !/^Explicació:/i.test(l)) ?? '';
    questions.push({
      id: q.id!, lessonId: q.lessonId!, stem: stem.trim(),
      options: opts.slice(0, 4), correct,
      explanation: explLine ? explLine.replace(/^Explicació:\s*/i, '').trim() : '',
      sourceChunkId: (q as any).sourceChunkId ?? meta.sources?.[0]?.chunkId ?? '',
      difficulty: 2, status: 'draft',
    });
    q = null; qLines = [];
  };

  for (const line of lines) {
    if (/^#\s+/.test(line) && !/^##/.test(line)) {
      if (!title) title = line.replace(/^#\s+/, '').trim();
      continue;
    }
    if (/^##\s+Targeta/i.test(line)) { flushCard(); mode = 'card'; continue; }
    if (/^##\s+Preguntes/i.test(line)) { flushCard(); mode = 'questions'; continue; }
    if (/^###\s+/.test(line)) {
      flushQ();
      const id = line.replace(/^###\s+/, '').trim();
      q = { id, lessonId: meta.id };
      mode = 'questions';
      continue;
    }
    if (mode === 'card') cardBuf.push(line);
    else if (q) qLines.push(line);
  }
  flushCard();
  flushQ();

  const lesson: Lesson = {
    id: meta.id, unitId: meta.unit, order: meta.order ?? 0, title: title || meta.id,
    minutes: meta.minutes ?? 4, cards,
    keyPoints: meta.keyPoints ?? [], examTraps: meta.examTraps ?? [],
    coversTopics: meta.coversTopics ?? [],
    sources: meta.sources ?? [], normFlags: (meta.normFlags ?? []).map((n: any) => ({
      norm: n.norm, issue: n.issue, note: n.note ?? '', verified: n.verified ?? false,
    })),
    questionIds: questions.map((x) => x.id), status: 'draft',
  };
  return { meta, lesson, questions };
}

mkdirSync(OUT, { recursive: true });
const files = readdirSync(SRC).filter((f) => f.endsWith('.md')).sort();
const byUnit = new Map<string, { block: string; lessons: Lesson[]; questions: Q[] }>();

for (const f of files) {
  const { meta, lesson, questions } = parseFile(resolve(SRC, f));
  if (lesson.cards.length === 0) throw new Error(`${f}: cap targeta`);
  if (questions.length === 0) throw new Error(`${f}: cap pregunta`);
  const unit = lesson.unitId;
  if (!byUnit.has(unit)) byUnit.set(unit, { block: meta.block ?? 'general', lessons: [], questions: [] });
  const u = byUnit.get(unit)!;
  u.lessons.push(lesson);
  u.questions.push(...questions);
}

for (const [unit, u] of byUnit) {
  u.lessons.sort((a, b) => a.order - b.order);
  // Repàs de fi: 1a pregunta de cada lliçó (fins a 10).
  const review = u.lessons.map((l) => l.questionIds[0]).filter(Boolean).slice(0, 10) as string[];
  const doc = {
    unit: { id: unit, block: u.block, title: u.lessons[0]?.title ?? unit, officialTopics: [], lessonIds: u.lessons.map((l) => l.id), reviewQuestionIds: review },
    lessons: u.lessons,
    questions: u.questions,
  };
  writeFileSync(resolve(OUT, `${unit}.json`), JSON.stringify(doc, null, 2) + '\n');
  console.log(`${unit}: ${u.lessons.length} classes, ${u.questions.length} preguntes, ${u.lessons.reduce((a, l) => a + l.cards.length, 0)} targetes`);
}
console.log(`Contingut generat a content/units/ des de ${files.length} fitxers MD.`);