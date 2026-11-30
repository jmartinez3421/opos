// Parser de l'examen 01/24 (3 models A/B/C; reserva numerada 81-88).
// Text extret del PDF amb pdftotext -layout. La plantilla té 3 columnes.
// Ús: node parse-exam-0124.mjs <questions.txt> <answers.txt> <id> <model A|B|C> [torn]
import fs from 'node:fs';
import path from 'node:path';

const [, , qPath, aPath, id, model = 'A', torn = ''] = process.argv;
if (!qPath || !aPath || !id) {
  console.error('Ús: node parse-exam-0124.mjs <questions.txt> <answers.txt> <id> <model A|B|C> [torn]');
  process.exit(1);
}
const norm = (s) => s.replace(/\s+/g, ' ').trim();

const NOISE = [
  /^-- page \d+ --$/,
  /^\s*\d+\/\d+\s*$/,
  /^\s*Generalitat de Catalunya\s*$/i,
  /^\s*Departament d[’']Agricultura,?\s*$/i,
  /^\s*Ramaderia, Pesca i Alimentació\s*$/i,
  /^\s*QÜESTIONARI DE\s*$/i,
  /^\s*CONEIXEMENTS\s*$/i,
  /^\s*Model [ABC]\s*$/i,
  /^\s*Convocatòria:.*$/i,
  /^\s*Torn de .*$/i,
  /^\s*Prova:.*$/i,
  /^\s*Exercici:.*$/i,
  /^\s*PREGUNTES?\s+(DE\s+)?RESERVA\s*$/i,
  /^\s*RESERVA\s*$/i,
  /^\s*\d+$/, // número de pàgina sol
];
const isNoise = (l) => NOISE.some((re) => re.test(l));

function parseQuestions(md) {
  const lines = md.split('\n');
  const questions = [];
  let cur = null, lastOpt = null;
  const flush = () => {
    if (cur) { cur.text = norm(cur._text); delete cur._text; questions.push(cur); }
    cur = null; lastOpt = null;
  };
  for (const raw of lines) {
    if (/PREGUNTES?\s+(DE\s+)?RESERVA/i.test(raw) || /^\s*RESERVA\s*$/i.test(raw)) continue;
    if (isNoise(raw)) continue;
    const qm = raw.match(/^\s*(\d+)\.\s+(.*)$/);
    const om = raw.match(/^\s*([a-d])\)\s*(.*)$/);
    if (qm) {
      flush();
      const n = parseInt(qm[1], 10);
      cur = { n, reserve: n >= 81, options: {}, _text: qm[2] };
      lastOpt = null;
      continue;
    }
    if (om && cur) { lastOpt = om[1]; cur.options[lastOpt] = om[2]; continue; }
    if (cur) {
      if (lastOpt != null) cur.options[lastOpt] = (cur.options[lastOpt] + ' ' + raw).trim();
      else cur._text = (cur._text + ' ' + raw).trim();
    }
  }
  flush();
  return questions;
}

// Plantilla 3 columnes: "1  A  1  C  1  B" (Model A|B|C). Reserva 81-88 mateix format.
function parseAnswers(md, wantModel) {
  const dict = {};
  for (const raw of md.split('\n')) {
    const m = raw.match(/^\s*(\d+)\s+([a-dA-D])\s+(\d+)\s+([a-dA-D])\s+(\d+)\s+([a-dA-D])\s*$/);
    if (m) {
      const n = parseInt(m[1], 10);
      const letter = (wantModel === 'B' ? m[4] : wantModel === 'C' ? m[6] : m[2]).toLowerCase();
      dict[n] = letter;
    }
  }
  return dict;
}

const qmd = fs.readFileSync(qPath, 'utf8');
const amd = fs.readFileSync(aPath, 'utf8');
const answers = parseAnswers(amd, model);

let questions = parseQuestions(qmd).filter((q) => q.options.a && q.options.b && q.options.c && q.options.d);
let missing = [];
for (const q of questions) {
  const a = answers[q.n];
  if (a) q.correct = a; else missing.push(q.n);
}

const out = {
  id,
  convocatoria: id.slice(0, 5),
  model,
  torn: torn || 'Torn de lliure accés',
  source: path.relative(process.cwd(), qPath),
  answerSource: path.relative(process.cwd(), aPath),
  totals: {
    questions: questions.filter((q) => !q.reserve).length,
    reserve: questions.filter((q) => q.reserve).length,
  },
  questions,
};
fs.mkdirSync('content/exams', { recursive: true });
const outPath = `content/exams/${id}.json`;
fs.writeFileSync(outPath, JSON.stringify(out, null, 2));
console.log(`✓ ${outPath}: ${out.totals.questions} preguntes + ${out.totals.reserve} reserva`);
if (missing.length) console.log('  ⚠ sense resposta:', missing.join(', '));