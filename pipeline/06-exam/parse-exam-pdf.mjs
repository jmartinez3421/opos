// Parser d'exàmens a partir del text extret del PDF (pdftotext -layout).
// Font de veritat: el PDF original. Extreu preguntes/opcions i la lletra correcta
// de la plantilla (fitxer de respostes també extret del PDF).
// Ús: node parse-exam-pdf.mjs <questions.txt> <answers.txt> <id> <model A|B> [torn]
import fs from 'node:fs';
import path from 'node:path';

const [, , qPath, aPath, id, model = 'A', torn = ''] = process.argv;
if (!qPath || !aPath || !id) {
  console.error('Ús: node parse-exam-pdf.mjs <questions.txt> <answers.txt> <id> <model A|B> [torn]');
  process.exit(1);
}

const norm = (s) => s.replace(/\s+/g, ' ').trim();

const NOISE = [
  /^-- page \d+ --$/,
  /^\s*\d+\/\d+\s*$/, // peu de pàgina 3/25
  /^\s*Generalitat de Catalunya\s*$/i,
  /^\s*Departament d[’']Agricultura,?\s*$/i,
  /^\s*Ramaderia, Pesca i Alimentació\s*$/i,
  /^\s*QÜESTIONARI DE\s*$/i,
  /^\s*CONEIXEMENTS\s*$/i,
  /^\s*Model [AB]\s*$/i,
  /^\s*Convocatòria:.*$/i,
  /^\s*Torn de .*$/i,
  /^\s*Prova:.*$/i,
  /^\s*Exercici:.*$/i,
  /^\s*PREGUNTES DE\s*$/i,
  /^\s*RESERVA\s*$/i,
];
const isNoise = (l) => NOISE.some((re) => re.test(l));

function parseQuestions(md) {
  const lines = md.split('\n');
  const questions = [];
  let cur = null;
  let lastOpt = null;
  let section = 'main';

  const flush = () => {
    if (cur) {
      cur.text = norm(cur._text);
      delete cur._text;
      questions.push(cur);
    }
    cur = null;
    lastOpt = null;
  };

  for (const raw of lines) {
    if (/PREGUNTES DE/i.test(raw) || /^\s*RESERVA\s*$/i.test(raw)) {
      // canvi a reserva (només si encara no hi som)
      if (section === 'main') {
        flush();
        section = 'reserve';
      }
      continue;
    }
    if (isNoise(raw)) continue;

    const qm = raw.match(/^\s*(\d+)\.\s+(.*)$/);
    const om = raw.match(/^\s*([a-d])\)\s*(.*)$/);
    if (qm && section !== 'reserve-done') {
      // Una pregunta comença amb número + punt + espai
      flush();
      cur = { n: parseInt(qm[1], 10), reserve: section === 'reserve', options: {}, _text: qm[2] };
      lastOpt = null;
      continue;
    }
    if (om && cur) {
      lastOpt = om[1];
      cur.options[lastOpt] = om[2];
      continue;
    }
    // Continuació
    if (cur) {
      if (lastOpt != null) {
        cur.options[lastOpt] = (cur.options[lastOpt] + ' ' + raw).trim();
      } else {
        cur._text = (cur._text + ' ' + raw).trim();
      }
    }
  }
  flush();
  return questions;
}

// Plantilla: línies "1   c   1   c" (Model A | Model B). Reserva a part.
function parseAnswers(md, wantModel) {
  const main = {};
  const reserve = {};
  let reserveMode = false;
  for (const raw of md.split('\n')) {
    if (/Preguntes de reserva/i.test(raw)) { reserveMode = true; continue; }
    const m = raw.match(/^\s*(\d+)\s+([a-d])\s+(\d+)\s+([a-d])\s*$/);
    if (m) {
      const n = parseInt(m[1], 10);
      const letter = wantModel === 'B' ? m[4] : m[2];
      (reserveMode ? reserve : main)[n] = letter;
    }
  }
  return { main, reserve };
}

const qmd = fs.readFileSync(qPath, 'utf8');
const amd = fs.readFileSync(aPath, 'utf8');
const { main: ansMain, reserve: ansReserve } = parseAnswers(amd, model);

let questions = parseQuestions(qmd);
questions = questions.filter((q) => q.options.a && q.options.b && q.options.c && q.options.d);

let missing = [];
for (const q of questions) {
  const src = q.reserve ? ansReserve : ansMain;
  const a = src[q.n];
  if (a) q.correct = a;
  else missing.push(q.reserve ? `r${q.n}` : `${q.n}`);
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