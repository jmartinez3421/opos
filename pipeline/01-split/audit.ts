/**
 * P0 · Auditoría del Markdown de la guía (docs/PLAN.md §5, paso P0).
 *
 * Lee `source/GUIA_ESTUDI_AGENTRURAL.pdf.md` (solo lectura), lo analiza y:
 *  - cuenta líneas, palabras y caracteres;
 *  - lista encabezados por nivel;
 *  - detecta tablas, imágenes y notas al pie;
 *  - mide el ruido de la conversión (marcadores de página, cabeceras repetidas,
 *    palabras cortadas con guion, negritas partidas);
 *  - localiza los límites de los 25 temas (g1..g4, e1..e21);
 *  - escribe una versión limpia en `pipeline/cache/source-clean/` sin tocar el original.
 *
 * Salidas:
 *  - pipeline/reports/00-audit.json   (datos máquina)
 *  - pipeline/reports/00-audit.md      (informe legible)
 *  - pipeline/cache/source-clean/guia-clean.md
 */
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const PIPELINE = resolve(__dirname, '..');
const ROOT = resolve(PIPELINE, '..');
const SRC = resolve(ROOT, 'source/GUIA_ESTUDI_AGENTRURAL.pdf.md');
const REPORTS = resolve(PIPELINE, 'reports');
const CACHE_CLEAN = resolve(PIPELINE, 'cache/source-clean');

const raw = readFileSync(SRC, 'utf8');
const lines = raw.split('\n');

// --- Métricas básicas ---
const totalLines = lines.length;
const totalWords = (raw.match(/\S+/g) ?? []).length;
const totalChars = raw.length;

// --- Encabezados por nivel (H1..H6) ---
const headingCounts: Record<number, number> = {};
const headings: { line: number; level: number; text: string }[] = [];
for (let i = 0; i < lines.length; i++) {
  const m = /^(#{1,6})\s+(.*)$/.exec(lines[i]);
  if (m) {
    const level = m[1].length;
    headingCounts[level] = (headingCounts[level] ?? 0) + 1;
    headings.push({ line: i + 1, level, text: m[2].trim() });
  }
}

// --- Tablas, imágenes, notas al pie ---
const tableRows = lines.filter((l) => /^</.test(l) === false && /^\s*\|/.test(l)).length;
const imageCount = (raw.match(/!\[[^\]]*\]\([^)]*\)/g) ?? []).length;
const footnoteCount = (raw.match(/\[\^[^\]]+\]/g) ?? []).length;

// --- Ruido de conversión ---
const pageMarkers = lines.filter((l) => /^-- page \d+ --$/.test(l.trim())).length;
// Cabeceras de página repetidas: `##### Temari ...-Tema N`
const runningHeaders = lines.filter((l) => /^#{4,6}\s+Temari\s+(General|Específic|GENERAL|ESPECÍFIC)/i.test(l)).length;
// Palabras cortadas con guion al final de línea (word- \n word)
let hyphenBreaks = 0;
for (let i = 0; i < lines.length - 1; i++) {
  if (/[A-Za-zÀ-ÿ]-$/.test(lines[i]) && /^[a-zà-ÿ]/.test(lines[i + 1])) hyphenBreaks++;
}
// Negritas partidas: `**t**ítol` (cierre y apertura de ** en medio de palabra)
const brokenBold = (raw.match(/\*\*[A-Za-zÀ-ÿ]\*\*[A-Za-zÀ-ÿ]/g) ?? []).length;

// --- Localización de los 25 temas ---
// Estructura: `### Temari general` / `### Temari específic`, y cada tema aparece
// dos veces como `#### Tema N` (1º = índice de apartats, 2º = contenido).
const generalLine = lines.findIndex((l) => /^###\s+Temari general/i.test(l)) + 1;
const specificLine = lines.findIndex((l) => /^###\s+Temari específic/i.test(l)) + 1;

const temaH4: { line: number; n: number }[] = [];
for (let i = 0; i < lines.length; i++) {
  const m = /^####\s+Tema\s+(\d+)\s*$/i.exec(lines[i]);
  if (m) temaH4.push({ line: i + 1, n: parseInt(m[1], 10) });
}

// Agrupar por bloque y número; el 1º es índice, el 2º contenido.
type TemaInfo = {
  id: string;
  block: 'general' | 'especific';
  n: number;
  indexLine: number;
  contentStart: number;
  contentEnd: number;
  words: number;
};
const byKey = new Map<string, { line: number; n: number }[]>();
for (const h of temaH4) {
  const block = h.line < specificLine ? 'general' : 'especific';
  const key = `${block}-${h.n}`;
  const arr = byKey.get(key) ?? [];
  arr.push(h);
  byKey.set(key, arr);
}

const temas: TemaInfo[] = [];
// Ordenar por línea de contenido para calcular contentEnd.
const ordered = [...byKey.entries()].map(([key, arr]) => {
  const block = key.startsWith('general') ? 'general' : 'especific';
  const n = arr[0].n;
  const content = arr[1] ?? arr[0]; // si solo hay uno, es el contenido
  return { key, block, n, contentStart: content.line, indexLine: arr[0].line };
});
ordered.sort((a, b) => a.contentStart - b.contentStart);
for (let i = 0; i < ordered.length; i++) {
  const cur = ordered[i];
  const nextLine = i + 1 < ordered.length ? ordered[i + 1].contentStart : totalLines + 1;
  const contentEnd = nextLine - 1;
  const body = lines.slice(cur.contentStart - 1, contentEnd).join('\n');
  const words = (body.match(/\S+/g) ?? []).length;
  const id = cur.block === 'general' ? `g${cur.n}` : `e${cur.n}`;
  temas.push({
    id,
    block: cur.block as 'general' | 'especific',
    n: cur.n,
    indexLine: cur.indexLine,
    contentStart: cur.contentStart,
    contentEnd,
    words,
  });
}

// --- Versión limpia ---
// Quita marcadores `-- page N --` y cabeceras de página repetidas; une palabras
// cortadas con guion al final de línea. No toca tablas ni el resto del contenido.
const clean: string[] = [];
for (let i = 0; i < lines.length; i++) {
  const l = lines[i];
  if (/^-- page \d+ --$/.test(l.trim())) continue;
  if (/^#{4,6}\s+Temari\s+(General|Específic|GENERAL|ESPECÍFIC)/i.test(l)) continue;
  // Unir palabra cortada: "senso-" + "rials" -> "sensorials"
  if (i > 0 && /[A-Za-zÀ-ÿ]-$/.test(clean[clean.length - 1]) && /^[a-zà-ÿ]/.test(l)) {
    clean[clean.length - 1] = clean[clean.length - 1].replace(/-$/, '') + l;
    continue;
  }
  clean.push(l);
}
mkdirSync(CACHE_CLEAN, { recursive: true });
mkdirSync(REPORTS, { recursive: true });
writeFileSync(resolve(CACHE_CLEAN, 'guia-clean.md'), clean.join('\n'));

// --- Informe JSON ---
const audit = {
  source: 'source/GUIA_ESTUDI_AGENTRURAL.pdf.md',
  metrics: { totalLines, totalWords, totalChars, tableRows, imageCount, footnoteCount },
  headings: headingCounts,
  noise: { pageMarkers, runningHeaders, hyphenBreaks, brokenBold },
  structure: { generalLine, specificLine, temaH4Count: temaH4.length },
  temas,
};
writeFileSync(resolve(REPORTS, '00-audit.json'), JSON.stringify(audit, null, 2) + '\n');

// --- Informe Markdown ---
const g = temas.filter((t) => t.block === 'general');
const e = temas.filter((t) => t.block === 'especific');
const fmt = (n: number) => n.toLocaleString('es-ES');
const table = (arr: TemaInfo[]) =>
  arr
    .map((t) => `| ${t.id} | ${fmt(t.words)} | ${t.contentStart} | ${t.contentEnd} |`)
    .join('\n');

const md = `# P0 · Informe d'auditoria del Markdown de la guia

Origen: \`${audit.source}\` (només lectura; no s'ha modificat).
Versió neta generada: \`pipeline/cache/source-clean/guia-clean.md\`.

## Mètriques generals

| Mètrica | Valor |
|---|---|
| Línies | ${fmt(totalLines)} |
| Paraules | ${fmt(totalWords)} |
| Caràcters | ${fmt(totalChars)} |
| Files de taula (\`|\`) | ${fmt(tableRows)} |
| Imatges | ${imageCount} |
| Notes al peu | ${footnoteCount} |

## Encapçalaments per nivell

${Object.entries(headingCounts)
  .sort((a, b) => Number(a[0]) - Number(b[0]))
  .map(([lvl, n]) => `- H${lvl}: ${n}`)
  .join('\n')}

## Riu de la conversió (a netejar)

| Tipus | Ocurrències |
|---|---|
| Marcadors \`-- page N --\` | ${pageMarkers} |
| Capçaleres de pàgina repetides (\`##### Temari ...-Tema N\`) | ${runningHeaders} |
| Paraules tallades amb guion al final de línia | ${hyphenBreaks} |
| Negretes partides (\`**t**ítol\`) | ${brokenBold} |

## Estructura

- \`### Temari general\` a la línia ${generalLine}; \`### Temari específic\` a la ${specificLine}.
- \`#### Tema N\` detectats: ${temaH4.length} (25 temes × 2: índex + contingut).
- Temes totals: ${temas.length} (${g.length} generals + ${e.length} específics).

### Temari general

| ID | Paraules (contingut) | Inici | Fi |
|---|---|---|---|
${table(g)}

### Temari específic

| ID | Paraules (contingut) | Inici | Fi |
|---|---|---|---|
${table(e)}

## Notes

- Els \`####\` de portada (títol, índex, presentació) no són temes i es descarten.
- El riu es corregeix a la versió neta: es treuen els \`-- page N --\`, les capçaleres
  de pàgina repetides i s'uneixen les paraules tallades amb guion. No es toquen taules.
- Les negretes partides (\`**t**ítol\`) es marquen aquí però no es reescriuen a la
  versió neta: caldria un pas de neteja semàntic a P1/P4.
`;
writeFileSync(resolve(REPORTS, '00-audit.md'), md);

console.log(`Auditoria completada: ${temas.length} temes, ${fmt(totalWords)} paraules.`);
console.log(`Informe: pipeline/reports/00-audit.md`);
console.log(`Versio neta: pipeline/cache/source-clean/guia-clean.md`);