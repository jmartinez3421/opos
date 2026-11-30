/**
 * Re-segmenta les targetes de totes les classes per SENTIT (no per longitud).
 *
 * El contingut actual (content/units/*.json) només guarda les targetes ja
 * tallades (el summaryMd original s'ha perdut), així que es reconstrueix el
 * text complet unint les targetes i es torna a agrupar en targetes coherents.
 *
 * Pas 1 (segmentar): trenca el text en blocs lògics (paràgrafs, llistes+intro,
 *   i frases per als paràgrafs molt llargs).
 * Pas 2 (agrupar): uneix blocs en targetes respectant:
 *   - no tallar a mitja frase ni partida de llista;
 *   - no començar amb minúscula ni connector;
 *   - mantenir la llista amb la frase que l'introdueix;
 *   - evitar targetes òrfenes (<25 paraules);
 *   - longitud orientativa 40–120 (màx ~170; una llista pot passar).
 *
 * Afegeix un títol curt (3–7 paraules) a cada targeta com a primera línia en
 * negreta. No reescriu ni elimina text: només decideix on comença i acaba cada
 * targeta (i afegeix el títol).
 *
 * Ús: node 01-split/resegment.mjs
 */
import { readFileSync, writeFileSync, readdirSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const PIPELINE = resolve(__dirname, '..');
const ROOT = resolve(PIPELINE, '..');
const UNITS = resolve(ROOT, 'content/units');

const CONNECTORS = [
  'i', 'però', 'però que', 'per tant', 'així doncs', 'així', 'en canvi', 'sinó',
  'doncs', 'llavors', 'a més', 'a més a més', 'també', 'per això', 'en conseqüència',
  'no obstant', 'tanmateix', 'malgrat', 'amb tot', 'de totes maneres', 'igualment',
  'a continuació', 'tot seguit', 'després', 'finalment', 'per últim', 'en primer lloc',
];
const CONNECTOR_RE = new RegExp(`^(${CONNECTORS.join('|')})([\\s,:—-]|$)`, 'i');

const words = (s) => (s.match(/\S+/g) ?? []).length;
const stripTitle = (card) => card.replace(/^\*\*[^*]+\*\*\s*\n+/, '').trim();

/** Reobre una targeta (amb títol) al text complet, unint continuacions. */
function reconstruct(cards) {
  const parts = cards.map(stripTitle);
  let out = parts[0] ?? '';
  for (let i = 1; i < parts.length; i++) {
    const prev = out;
    const next = parts[i];
    // Continuació partida a mitja idea (frase o ítem de llista).
    if (prev.endsWith('.') && /^\d/.test(next)) {
      // "(.22" o "5,6." + "22": el punt és part d'un decimal/calibre.
      const beforeDot = prev.length >= 2 ? prev[prev.length - 2] : '';
      out += (beforeDot === '(' || /\d/.test(beforeDot)) ? next : ' ' + next;
    } else if (prev.endsWith('(')) {
      out += next; // "(...": no es talla dins del parèntesi
    } else if (/^[a-zà-ÿ)]/.test(next)) {
      out += ' ' + next; // comença en minúscula o tanca parèntesi: continuació
    } else {
      out += '\n\n' + next; // paràgraf nou
    }
  }
  return out;
}

/** Divideix un text en frases (Intl.Segmenter, millor amb abreviatures). */
const segmenter = new Intl.Segmenter('ca', { granularity: 'sentence' });
function sentences(text) {
  return [...segmenter.segment(text)].map((s) => s.segment.trim()).filter(Boolean);
}

/** Expandeix llistes aplanades ("- A - B") en línies separades. */
function expandInlineLists(line) {
  if (!line.includes(' - ')) return [line];
  const parts = line.split(' - ');
  if (parts.length >= 3 || line.trimStart().startsWith('-')) {
    return [parts[0], ...parts.slice(1).map((p) => '- ' + p)].filter((x) => x.trim());
  }
  return [line];
}

/** Pas 1: text complet -> blocs lògics {type:'text'|'list', text}. */
function toBlocks(fullText) {
  const paras = fullText.split(/\n\s*\n/).map((s) => s.trim()).filter(Boolean);
  const blocks = [];
  for (const p of paras) {
    const lines = p.split('\n').flatMap(expandInlineLists).map((l) => l.trim()).filter(Boolean);
    let i = 0;
    while (i < lines.length) {
      const line = lines[i];
      if (/^(-|•|\d+[.)])\s/.test(line)) {
        const items = [];
        while (i < lines.length && /^(-|•|\d+[.)])\s/.test(lines[i])) items.push(lines[i++]);
        blocks.push({ type: 'list', text: items.join('\n') });
      } else {
        // Paràgraf normal: si és molt llarg, el parteixo en frases.
        if (words(line) > 170) {
          for (const s of sentences(line)) blocks.push({ type: 'text', text: s });
        } else {
          blocks.push({ type: 'text', text: line });
        }
        i++;
      }
    }
  }
  // Fusiona blocs de llista seguits (una llista partida en vàries targetes).
  const merged = [];
  for (const b of blocks) {
    const last = merged[merged.length - 1];
    if (b.type === 'list' && last && last.type === 'list') last.text += '\n' + b.text;
    else merged.push({ ...b });
  }
  return merged;
}

/** Pas 2: agrupa blocs en targetes. */
function groupCards(blocks) {
  const cards = [];
  let cur = [];
  let curWords = 0;
  const flush = () => {
    if (cur.length) {
      cards.push(cur.join('\n'));
      cur = [];
      curWords = 0;
    }
  };

  for (const b of blocks) {
    const w = words(b.text);
    const isList = b.type === 'list';
    const startsConnector = !isList && CONNECTOR_RE.test(b.text);
    const startsLower = !isList && /^[a-zà-ÿ]/.test(b.text);

    if (cur.length === 0) {
      cur.push(b.text);
      curWords = w;
      if (isList) flush(); // llista sense intro: no se solta, però tanca targeta
      continue;
    }

    if (isList) {
      // La llista va amb la frase que l'introdueix (a la targeta actual).
      cur.push(b.text);
      curWords += w;
      flush(); // la llista tanca la idea
      continue;
    }

    if (startsConnector || startsLower) {
      // Continua la targeta actual (no pot començar amb connector/minúscula).
      cur.push(b.text);
      curWords += w;
      if (curWords > 170) flush();
      continue;
    }

    // Nova idea: si la targeta ja és prou gran, es tanca.
    if (curWords >= 90 || curWords + w > 170) {
      flush();
      cur.push(b.text);
      curWords = w;
    } else {
      cur.push(b.text);
      curWords += w;
    }
  }
  flush();

  // Fusiona targetes òrfenes (<25 paraules) amb l'anterior (o la següent).
  for (let i = cards.length - 1; i >= 0; i--) {
    if (cards.length <= 1) break;
    if (words(cards[i]) < 25) {
      if (i > 0) cards[i - 1] = cards[i - 1] + '\n' + cards[i];
      else cards[1] = cards[0] + '\n' + cards[1];
      cards.splice(i, 1);
    }
  }
  return cards;
}

/** Títol curt (3–7 paraules) a partir de la primera frase. */
function makeTitle(body) {
  let first = sentences(body)[0] ?? body;
  first = first
    .replace(/[*_`]/g, '')
    .replace(/^\s*[-•]\s*/, '')
    .replace(/^\s*\d+[.)]\s*/, '')
    .trim();
  let w = first.split(/\s+/).filter(Boolean);
  if (w.length > 7) w = w.slice(0, 7);
  // No deixis el títol penjant d'un connector o article final.
  while (w.length > 3 && CONNECTOR_RE.test(w[w.length - 1])) w.pop();
  let title = w.join(' ').replace(/[,;:.!?]+$/, '').trim();
  title = title.charAt(0).toUpperCase() + title.slice(1);
  return title || 'Resum';
}

/** Valida una targeta i retorna els casos sospitosos. */
function validateCard(body) {
  const issues = [];
  const w = words(body);
  const last = body.trim().slice(-1);
  if (!/[.!?;:)»”"]/.test(last)) issues.push('acaba_sense_punt');
  if (/^[a-zà-ÿ]/.test(body.trim())) issues.push('comenca_minuscula');
  if (CONNECTOR_RE.test(body.trim())) issues.push('comenca_connector');
  if (/^-\s/.test(body.trim())) issues.push('llista_sense_intro');
  if (/^(\d|[)]|\()/.test(body.trim())) issues.push('comenca_fragment');
  if (/[(\-,]$/.test(body.trim()) || /\(\.$/.test(body.trim())) issues.push('acaba_a_mitja_idea');
  if (/^([a-z0-9]+[.)]|apartat)\s/i.test(body.trim())) issues.push('apartat_sense_capcalera');
  if (w < 25) issues.push('massa_curt');
  if (w > 200) issues.push('massa_llarg');
  return issues;
}

// ---- Main ----
function main() {
const files = readdirSync(UNITS).filter((f) => f.endsWith('.json')).sort();
const report = [];
let totalLessons = 0;
let totalCardsBefore = 0;
let totalCardsAfter = 0;
const examples = [];

for (const f of files) {
  const path = resolve(UNITS, f);
  const doc = JSON.parse(readFileSync(path, 'utf8'));
  for (const l of doc.lessons) {
    totalLessons++;
    const before = l.cards ?? [];
    totalCardsBefore += before.length;
    const full = l.summaryMd ?? reconstruct(before);
    const blocks = toBlocks(full);
    let cards = groupCards(blocks).map((body) => `**${makeTitle(body)}**\n\n${body}`);
    if (cards.length === 0) cards = ['**Resum**\n\n' + full];
    totalCardsAfter += cards.length;

    // Validació ( sobre el cos, sense el títol ).
    const flagged = [];
    cards.forEach((c, idx) => {
      const body = stripTitle(c);
      const issues = validateCard(body);
      if (issues.length) flagged.push({ card: idx + 1, issues, words: words(body) });
    });

    if (examples.length < 3 && before.length !== cards.length) {
      examples.push({ lesson: l.id, before, after: cards });
    }

    report.push({ unit: f, lesson: l.id, before: before.length, after: cards.length, flagged });
    l.cards = cards;
  }
  writeFileSync(path, JSON.stringify(doc, null, 2) + '\n');
}

// Informe.
const flaggedCount = report.filter((r) => r.flagged.length).length;
const md = [];
md.push('# Informe de re-segmentació de targetes', '');
md.push(`- Classes revisades: ${totalLessons}`);
md.push(`- Targetes abans: ${totalCardsBefore} · després: ${totalCardsAfter}`);
md.push(`- Classes amb casos sospitosos: ${flaggedCount}`, '');
md.push('## Casos sospitosos', '');
for (const r of report) {
  if (!r.flagged.length) continue;
  md.push(`### ${r.lesson} (${r.before} → ${r.after})`);
  for (const fl of r.flagged) md.push(`- targeta ${fl.card} (${fl.words} p.): ${fl.issues.join(', ')}`);
}
md.push('', '## 3 exemples abans/després', '');
for (const ex of examples) {
  md.push(`### ${ex.lesson}`, '', '**Abans:**');
  ex.before.forEach((c, i) => md.push(`${i + 1}. ${stripTitle(c).slice(0, 160)}…`));
  md.push('', '**Després:**');
  ex.after.forEach((c, i) => md.push(`${i + 1}. ${stripTitle(c).slice(0, 160)}…`));
  md.push('');
}
writeFileSync(resolve(PIPELINE, 'reports/resegment.md'), md.join('\n') + '\n');

console.log(`Classes revisades: ${totalLessons}`);
console.log(`Targetes: ${totalCardsBefore} -> ${totalCardsAfter}`);
console.log(`Classes amb casos sospitosos: ${flaggedCount}`);
for (const ex of examples) console.log(`  ex ${ex.lesson}: ${ex.before.length} -> ${ex.after.length} targetes`);
console.log('Informe a pipeline/reports/resegment.md');
}

const isMain = process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href;
if (isMain) main();

export { toBlocks, groupCards, makeTitle, reconstruct, stripTitle, words };