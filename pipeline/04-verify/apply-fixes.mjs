// Aplica les correccions de la verificació P7 (contrast amb el BOE) als pilots.
import { readFileSync, writeFileSync } from 'node:fs';
import { resolve, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const ROOT = resolve(__dirname, '..', '..');
const U = (f) => resolve(ROOT, 'content/units', f);

const e4 = JSON.parse(readFileSync(U('e4.json'), 'utf8'));
const g3 = JSON.parse(readFileSync(U('g3.json'), 'utf8'));

const L = (doc, id) => doc.lessons.find((l) => l.id === id);
const Q = (doc, id) => doc.questions.find((q) => q.id === id);

// ---- E4: Targeta Europea (art. 113, red. 2020 -> 5 anys) ----
const l07 = L(e4, 'e4-l07');
l07.summaryMd = l07.summaryMd.replace(
  'les autoritzacions es poden concedir per a un o diversos viatges i per un termini màxim d\'un any, renovable.',
  'la Targeta Europea d\'Armes de Foc és vàlida per un període màxim de cinc anys, prorrogable mentre es mantingui la titularitat de les armes.');
l07.keyPoints[3] = 'La Targeta Europea d\'Armes de Foc és vàlida com a màxim cinc anys, prorrogable.';
const q07 = Q(e4, 'e4-l07-q4');
q07.stem = 'Quina és la validesa màxima de la Targeta Europea d\'Armes de Foc?';
q07.options = ['Un any, renovable', 'Cinc anys', 'Deu anys', 'No té límit'];
q07.correct = 1;
q07.explanation = 'La Targeta Europea d\'Armes de Foc (art. 113 del Reglament d\'armes, redacció de 2020) és vàlida per un període màxim de cinc anys, prorrogable mentre es mantingui la titularitat. La guia deia «un any», però la reforma de 2020 ho va canviar.';
q07.status = 'verified';

// ---- E4: Infraccions (arts. 155-158: molt greus/greus/lleus) ----
const l10 = L(e4, 'e4-l10');
l10.summaryMd = 'Les infraccions en matèria d\'armes es classifiquen en **molt greus, greus i lleus** (si no constitueixen delicte), segons els articles 155 a 158 del Reglament d\'armes. Alguns exemples:\n\n- **Molt greus (art. 155):** l\'ús d\'armes de foc prohibides, amb incautació de les armes i municions; l\'ús d\'armes de foc curtes sense llicència, autorització especial o guia de pertinença; la fabricació o el comerç d\'armes prohibides o de guerra sense habilitació.\n- **Greus (art. 156):** portar armes en establiments públics i llocs de reunió, llevat dels llocs habilitats; l\'ús d\'armes reglamentàries sense les mesures de seguretat obligatòries; l\'adquisició o tinença d\'armes per particulars sense autoritzacions o llicències.\n- **Lleus (art. 157):** l\'omissió de les revistes, dels dipòsits o de l\'exhibició de les armes als agents; no donar compte a la Guàrdia Civil de la pèrdua, destrucció, robatori o sostracció de les armes o de la documentació.\n\nLa Llei orgànica 4/2015 de seguretat ciutadana també tipifica infraccions en matèria d\'armes (arts. 36 i 37).';
l10.keyPoints = [
  'Les infraccions es classifiquen en molt greus, greus i lleus.',
  'L\'ús d\'armes de foc prohibides o de curtes sense llicència és infracció molt greu (art. 155).',
  'Portar armes en establiments públics o incomplir les mesures de seguretat és infracció greu (art. 156).',
  'L\'omissió de les revistes o no declarar la pèrdua és infracció lleu (art. 157).',
];
l10.examTraps = [
  'Confondre la gravetat: l\'ús d\'armes prohibides és molt greu; l\'omissió de revistes és lleu.',
  'Pensar que les infraccions sempre són penals: només ho són si constitueixen delicte.',
];
const q10a = Q(e4, 'e4-l10-q1');
q10a.stem = 'Quina d\'aquestes conductes és una infracció molt greu en matèria d\'armes?';
q10a.options = ['L\'omissió de les revistes', 'L\'ús d\'armes de foc prohibides', 'Portar armes en un establiment públic', 'No declarar la pèrdua de l\'arma'];
q10a.correct = 1;
q10a.explanation = 'L\'ús d\'armes de foc prohibides, amb incautació de les armes i municions, és infracció molt greu (art. 155.b del Reglament d\'armes). L\'omissió de revistes i no declarar la pèrdua són lleus; portar armes en establiments públics és greu.';
q10a.status = 'verified';
const q10c = Q(e4, 'e4-l10-q3');
q10c.options = ['Infracció molt greu', 'Infracció greu', 'Infracció lleu', 'Delicte en tot cas'];
q10c.correct = 2;
q10c.explanation = 'L\'omissió de les revistes, dels dipòsits o de l\'exhibició de les armes als agents es considera infracció lleu (art. 157 del Reglament d\'armes), si no constitueix delicte.';
q10c.status = 'verified';

// ---- G3: Llei de forests art. 58 (apartats 3 i 4 derogats per Llei 4/2024) ----
const l08 = L(g3, 'g3-l08');
l08.summaryMd = 'L\'article 77.5 LPACAP estableix que els documents formalitzats pels funcionaris als quals es reconeix la condició d\'**autoritat**, en què es recullin els fets constatats observant els requisits legals, fan **prova d\'aquests llevat que s\'acrediti el contrari**.\n\nPel que fa a la inspecció, no hi ha un procediment reglat amb caràcter general: les potestats d\'inspecció es regulen en lleis sectorials. La Llei 43/2003, de 21 de novembre, de forests (art. 58) encomana a les administracions les funcions de policia, custòdia i vigilància forestal.\n\n**Avís de normativa (P7):** els apartats 3 i 4 de l\'art. 58 de la Llei de forests, que atribuïen als funcionaris forestals la condició d\'agents de l\'autoritat i la presumpció de certesa, van ser **derogats** per la Llei 4/2024 (vigent des del 10/11/2024). Aquesta part de la guia està desactualitzada i no s\'ha de memoritzar com a vigent.';
l08.keyPoints = [
  'Els documents dels funcionaris amb condició d\'autoritat fan prova llevat que s\'acrediti el contrari (art. 77.5 LPACAP).',
  'No existeix un procediment d\'inspecció reglat amb caràcter general.',
  'La Llei de forests (art. 58) encomana funcions de policia, custòdia i vigilància forestal.',
  'Els apartats de l\'art. 58 sobre agents de l\'autoritat i presumpció de certesa estan derogats (Llei 4/2024).',
];
l08.examTraps = [
  'Donar per vigent l\'atribició d\'agent de l\'autoritat i presumpció de certesa de l\'art. 58 de la Llei de forests: està derogada des del 10/11/2024.',
  'Confondre la presumpció de certesa general (art. 77.5 LPACAP) amb la regulació forestal derogada.',
];
l08.normFlags = [{ norm: 'Llei 43/2003, de 21 de novembre, de forests (art. 58)', issue: 'derogada', note: 'Els apartats 3 i 4 (agents de l\'autoritat i presumpció de certesa) derogats per la Llei 4/2024, vigent 10/11/2024. La guia està desactualitzada en aquest punt.', verified: false }];
l08.status = 'draft';
const q08b = Q(g3, 'g3-l08-q2');
q08b.stem = 'Quina és una funció que la Llei de forests (art. 58) assigna a les administracions en matèria forestal?';
q08b.options = ['La recaptació d\'impostos forestals', 'Les funcions de policia, custòdia i vigilància forestal', 'La concessió de llicències d\'armes', 'La regulació del trànsit'];
q08b.correct = 1;
q08b.explanation = 'L\'art. 58 de la Llei 43/2003 assigna a les administracions les funcions de policia, custòdia i vigilància forestal. Els apartats que donaven als funcionaris la condició d\'agents de l\'autoritat van ser derogats per la Llei 4/2024.';
q08b.status = 'draft';
const q08c = Q(g3, 'g3-l08-q3');
q08c.stem = 'La condició d\'agent de l\'autoritat i la presumpció de certesa dels funcionaris forestals de l\'art. 58 de la Llei de forests:';
q08c.options = ['Estan vigents', 'Van ser derogades per la Llei 4/2024', 'Només s\'apliquen a Catalunya', 'No han existit mai'];
q08c.correct = 1;
q08c.explanation = 'Els apartats 3 i 4 de l\'art. 58 van ser derogats per la Llei 4/2024 (vigent 10/11/2024); aquesta part de la guia està desactualitzada.';
q08c.status = 'draft';

// ---- Estat de verificació ----
for (const doc of [e4, g3]) {
  for (const l of doc.lessons) {
    l.status = 'verified';
    for (const nf of l.normFlags) {
      nf.verified = !nf.norm.includes('Llei 43/2003'); // derogada -> false; resta contrastada -> true
    }
  }
  for (const q of doc.questions) q.status = 'verified';
}
// Excepcions que queden pendents de revisió (derogació de l'art. 58 Llei de forests).
L(g3, 'g3-l08').status = 'draft';
Q(g3, 'g3-l08-q2').status = 'draft';
Q(g3, 'g3-l08-q3').status = 'draft';

writeFileSync(U('e4.json'), JSON.stringify(e4, null, 2) + '\n');
writeFileSync(U('g3.json'), JSON.stringify(g3, null, 2) + '\n');
console.log('Correccions P7 aplicades a e4.json i g3.json.');