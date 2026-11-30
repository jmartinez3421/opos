// Parser d'exàmens oficials (markdown convertit) → content/exams/*.json
// Font de veritat: el PDF original (exams/originals). El markdown és una conversió
// amb soroll; aquest parser extreu preguntes i opcions i la plantilla dona la correcta.
// Ús: node pipeline/06-exam/parse-exam.mjs <questionari.md> <plantilla.md> <id> [torn]
import fs from 'node:fs';
import path from 'node:path';

const [, , qPath, aPath, id, torn = ''] = process.argv;
if (!qPath || !aPath || !id) {
  console.error('Ús: node parse-exam.mjs <questionari.md> <plantilla.md> <id> [torn]');
  process.exit(1);
}

const norm = (s) =>
  s
    .replace(/<sup>.*?<\/sup>/g, '')
    .replace(/\s+/g, ' ')
    .replace(/\b(\d)\s*\n\s*(\d)\b/g, '$1$2') // 40 m\n2 -> 40 m2 (approx)
    .trim();

// --- Plantilla: extreu les lletres correctes (1..N) ---
// La plantilla llista sovint els números en un bloc i les lletres en un altre bloc
// següent (mateix ordre), o bé número+lletra a la mateixa línia. Ho gestionem amb una cua.
function parseAnswers(md) {
  const main = {};
  const reserve = {};
  let pending = [];
  let reserveMode = false;
  for (const raw of md.split('\n')) {
    const line = raw.trim();
    if (/PREGUNTES DE RESERVA/i.test(line)) { reserveMode = true; pending = []; continue; }
    if (/^-- page \d+ --$/.test(line)) continue;
    // inline "70. c)" o "**70. c)**"
    let m = line.match(/^(?:\*\*)?(\d+)\.\s*([a-d])\)/);
    if (m) {
      const n = parseInt(m[1], 10);
      (reserveMode ? reserve : main)[n] = m[2];
      continue;
    }
    // número sol "**12.**"
    m = line.match(/^(?:\*\*)?(\d+)\.\s*(?:\*\*)?$/);
    if (m) { pending.push(parseInt(m[1], 10)); continue; }
    // lletra sola "**d)**" o "c) Anul·lada..."
    m = line.match(/^(?:\*\*)?([a-d])\)/);
    if (m) {
      if (pending.length) {
        const n = pending.shift();
        (reserveMode ? reserve : main)[n] = m[1];
      }
      continue;
    }
  }
  return { main, reserve };
}

// --- Questionari: extreu preguntes i opcions ---
function parseQuestions(md) {
  const lines = md.split('\n');
  const questions = [];
  let cur = null;
  let section = 'main'; // main | reserve
  let buf = [];

  const flushQ = () => {
    if (cur) {
      cur.text = norm(buf.join(' '));
      questions.push(cur);
    }
    cur = null;
    buf = [];
  };

  const optRe = /^\s*(?:\*\*)?([a-d])\)\s*(?:\*\*)?\s*(.*)$/;
  const qRe = /^\s*(?:#{1,4}\s*)?(?:\*\*)?(\d+)\.\.?\s*(?:\*\*)?\s*(.*)$/;

  for (const raw of lines) {
    const line = raw.replace(/\s+$/, '');
    if (/PREGUNTES DE RESERVA/i.test(line)) {
      flushQ();
      section = 'reserve';
      continue;
    }
    if (/^-- page \d+ --/.test(line.trim())) continue;

    const om = line.match(optRe);
    if (om && cur) {
      cur.options[om[1]] = norm(om[2]);
      continue;
    }
    const qm = line.match(qRe);
    if (qm) {
      const n = parseInt(qm[1], 10);
      // Evitem confondre numeració de pàgines o altres; la pregunta ha de tenir opcions després
      flushQ();
      cur = { n, reserve: section === 'reserve', options: {} };
      buf = [qm[2]];
      continue;
    }
    if (cur) buf.push(line);
  }
  flushQ();
  return questions;
}

const qmd = fs.readFileSync(qPath, 'utf8');
const amd = fs.readFileSync(aPath, 'utf8');
const { main: answers, reserve: reserveAnswers } = parseAnswers(amd);
let questions = parseQuestions(qmd);

// Neteja: descarta preguntes sense 4 opcions o sense número
questions = questions.filter((q) => q.options.a && q.options.b && q.options.c && q.options.d);

// Assigna la correcta
let missing = [];
for (const q of questions) {
  const src = q.reserve ? reserveAnswers : answers;
  const ans = src[q.n];
  if (ans) q.correct = ans;
  else missing.push(q.reserve ? `r${q.n}` : `${q.n}`);
}

const out = {
  id,
  convocatoria: id.slice(0, 5),
  model: 'A',
  torn: torn || '',
  source: path.relative(process.cwd(), qPath),
  answerSource: path.relative(process.cwd(), aPath),
  totals: { questions: questions.filter((q) => !q.reserve).length, reserve: questions.filter((q) => q.reserve).length },
  questions,
};

const outPath = `content/exams/${id}.json`;
fs.mkdirSync('content/exams', { recursive: true });
fs.writeFileSync(outPath, JSON.stringify(out, null, 2));
console.log(`✓ ${outPath}: ${out.totals.questions} preguntes + ${out.totals.reserve} reserva`);
if (missing.length) console.log('  ⚠ sense resposta a la plantilla:', missing.join(', '));