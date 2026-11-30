# Registro de decisiones

Decisiones tomadas durante el desarrollo, con fecha y fase. Se añaden al final; no se
reescriben las anteriores. El plan de referencia es `docs/PLAN.md`.

## Fase 0 · Preparación y auditoría (28/11/2026)

- **Entorno verificado** con `flutter doctor`: Flutter 3.50.1 (Dart 3.14.0), Android SDK
  37.0.0, JDK 17, Node 24.15 / npm 11.12. Todo en verde. No se fijan versiones de
  paquetes de Flutter hasta la fase 1 (se hará en `pubspec.yaml` y se comprobará en pub.dev).
- **Móvil no conectado** durante la fase 0/1: `adb devices` vacío; Flutter solo ve macOS y
  Chrome. Se compila el APK debug pero la instalación en el Samsung queda pendiente de que
  el usuario conecte el teléfono por USB.
- **Pipeline en TypeScript** (Node 24) con `tsx` como runner y `zod` para validación, según
  `docs/PLAN.md` §2–§3. Se versiona en `pipeline/`.
- **Auditoría (P0)** en `pipeline/01-split/audit.ts` → `pipeline/reports/00-audit.{md,json}`.
  Resultados: 14.804 líneas, ~276.9k palabras, 25 temas (4+21), 595 marcadores de página,
  69 cabeceras de página repetidas, 8 negritas partidas, 1 palabra cortada con guion.
- **Versión limpia** de la guía en `pipeline/cache/source-clean/guia-clean.md`: se quitan
  `-- page N --` y cabeceras repetidas y se unen palabras cortadas; **no** se tocan tablas
  ni el original (`source/` es de solo lectura).
- **Epígrafes oficiales** cargados desde `source/Temari-acces-Agents.md` a
  `content/official-topics.json` (25 temas). Se maneja la trampa del Tema 10 específico,
  partido por un salto de página, y se filtran las cabeceras del DOGC.
- **`.gitignore`**: se añaden `node_modules/`, artefactos de build y ficheros del SO
  (`.DS_Store`). Los originales PDF siguen ignorados.

## Fase 1 · Esqueleto andante (28/11/2026)

- **Proyecto Flutter** en `app/` (`flutter create`, org `com.opos`, solo Android).
- **Flutter 3.50 mueve `material.dart` al paquete `material_ui`**: se usa
  `package:material_ui/material_ui.dart` a tot arreu (import `material.dart` queda
  deprecado). Es la convenció del template nou.
- **Dependència d'animació fixada**: `flutter_animate 4.5.2` (estable a pub.dev,
  llicència BSD-3). La resta d'estat/navegació (Riverpod, go_router) s'afegeix a la fase 3.
- **Lliçó de prova** `g1-l01` a `app/lib/data/test_lesson.dart`: contingut real de la
  guia (apartat 1.1.1 «La Constitució espanyola») amb cita d'origen `g1-c001` i 2 preguntes
  de 4 opcions amb una sola correcta. No s'inventa cap dada legal.
- **Flux**: Camí → Lliçó (resum + idees clau + font) → Minitest → Resultat. Animació
  d'encert (verd + rebot elàstic + check + hàptics) i de fallada (vermell + sacsejada)
  amb `flutter_animate`.
- **Qualitat**: `flutter analyze` sense incidències; `flutter test` amb prova de fums del
  flux complet.
- **Instal·lació al mòbil pendent**: el Samsung no està connectat per USB; es compila
  l'APK debug però cal connectar el telèfon per instal·lar-lo.

## Fase 2 · Contingut pilot (temes G3 i E4) (28/11/2026)

- **Pilots escollits**: G3 (El procediment administratiu, 8 lliçons) i E4 (El Reglament
  d'armes, 10 lliçons), segons `docs/PLAN.md` §5 (un de mitjà i un de llarg).
- **P1 fragmentació** (`pipeline/01-split/chunk.ts`): G3 → 14 chunks, E4 → 17 chunks
  (~300–700 paraules, per apartats `#####`, sense tallar taules ni llistes). Sortida a
  `pipeline/cache/chunks/`.
- **P2 normativa** (`pipeline/04-verify/report.ts` → `reports/normas.csv`): 5 normes
  citades, totes `verified:false` pendents de contrastar (P7). Es marquen als `normFlags`
  de cada lliçó i la app les mostrarà amb icona de «contrastar».
- **P3 pla i cobertura** (`reports/lesson-plan.md`): G3 cobreix els 7 epígrafs (3.1–3.7);
  E4 cobreix els 2 epígrafs oficials. Matriu lliçó × epígrafs × fonts.
- **P4/P5 redacció**: 18 lliçons i 77 preguntes (4 opcions, 1 correcta, dificultat
  repartida, posició de la correcta variada, explicació del distractor). Tot en català i
  amb `sources` (chunkId + apartat). Fitxers `content/units/g3.json` i `e4.json`.
- **P6 validació** (`pipeline/04-verify/validate.ts`): 0 errors d'esquema i mecànics.
  Els `status` queden `draft` pendents de la revisió independent (P6) i humana (P8).
- **P9 empaquetat** (`pipeline/05-build/build.ts`): `content/manifest.json` + còpia a
  `app/assets/content/` (2 unitats, 18 lliçons, 77 preguntes). `pubspec.yaml` declara
  `assets/content/`.
- **Prompts versionats** a `pipeline/prompts/` (P4, P5, P6).
- **Pendiente (P7/P8)**: contrast de normativa amb BOE/DOGC i revisió humana per mostreig.
  Es presenta al usuari per al vistiplau abans de passar a la fase 3.

## Fase 2 · Verificació de normativa (P7) (28/11/2026)

- **Fonts contrastades** (text consolidat del BOE, 28/11/2026): LPACAP (Llei 39/2015),
  Llei 43/2003 de forests, RD 137/1993 (Reglament d'armes) i LO 4/2015.
- **G3**: tota la LPACAP verificada i correcta (arts. 4, 5, 7, 13, 14, 29, 30, 33, 34,
  35, 47, 58, 63, 64, 76, 77, 79, 84, 86, 109, 112, 121–124). **Llei de forests art.
  58**: apartats 3 i 4 (agents de l'autoritat / presumpció de certesa) **derogats** per
  la Llei 4/2024 → `g3-l08` i `g3-l08-q2/q3` queden `draft` i marcats.
- **E4**: Reglament d'armes verificat (definicions, categories, prohibides, guerra,
  llicències D/E/C, menors, Targeta Europea, revistes, infraccions). Dues correccions:
  (1) Targeta Europea = **5 anys** (art. 113 red. 2020), no «un any»; (2) ús d'armes
  prohibides / curtes sense llicència = infracció **molt greu** (art. 155), no greu.
  LO 4/2015 (art. 36.10 greu; 37.8 lleu) correcta.
- **Estat**: e4 10L/40Q `verified`; g3 7L/35Q `verified` + `g3-l08` draft.
- Script `pipeline/04-verify/apply-fixes.mjs` (reproduïble) i informe
  `pipeline/reports/07-verification.md`.

## Fase 3 · Motor de lliçons (28/11/2026)

- **Capa de contingut**: `ContentRepository` carrega `assets/content/manifest.json` i
  cada unitat (g3, e4) a `Unit`/`Lesson`/`Question` (models a `lib/core/models.dart`).
- **Progrés**: `Progress` + `ProgressStore` (shared_preferences, un JSON amb
  `schemaVersion`). Drift/SQLite pendent per a fases posteriors.
- **Política pura** (`lib/core/progress_policy.dart`): aprovar ≥80%, estrelles
  (3 sense fallos, 2 amb un, 1 si aprova), desbloqueig de lliçó (seqüencial) i de
  tema (repàs de fi superat). **19 tests unitaris** a `test/progress_policy_test.dart`.
- **Estat** `AppState` (ChangeNotifier): connecta contingut + progrés, registra
  resultats, XP i desbloqueig, i persisteix després de cada canvi.
- **UI**: Camí (temes per blocs, lliçons amb bloqueig i estrelles, botó de repàs),
  Lliçó (resum, idees clau, trampes, fonts, avís de normativa), Minitest (feedback +
  animació d'encert/fallada), Resultat (estrelles animades) i Repàs de fi de tema.
- **Verificació al dispositiu**: APK debug instal·lat i arrencat a l'emulador Pixel_10
  (`topResumedActivity`, sense excepcions de Flutter). `flutter analyze` net i
  `flutter test` (19) en verd.
- **Pendents**: Riverpod/go_router (ara ChangeNotifier + Navigator), Drift, i la resta
  de pantalles (stats, settings, notificacions) a fases 4+.

## Fase 4 · Gamificació i repàs (30/11/2026)

- **Repàs espaciat (Leitner)** a `lib/core/leitner.dart` (lògica pura) + `QuestionProgress`
  (caixa 1–5, `due`, `seen`, `wrong`) al `Progress`. Intervals 1/3/7/14/30 dies; encertar
  puja caixa, fallar torna a 1. **Tests** a `test/leitner_test.dart`.
- **Racha diària**: `_touchStreak()` amb dia de gràcia (gap 1 o 2 dies manté; altre trenca).
  Es mostra la llama al capçal del camí.
- **XP**: per encert, per estrelles i per repàs (ja a `completeLesson/Review/Session`).
- **Estadístiques** (`features/stats`): domini per tema (% lliçons superades), estrelles i
  punts febles (preguntes més fallades).
- **Pantalla de repàs** (`features/review/repaso_screen.dart`): sessió amb les preguntes
  que vencen avui (fins a 20), amb banner al camí que mostra quantes queden.
- **Ajustos** (`features/settings`): tema (auto/clar/fosc), reduir animacions, objectiu
  diari i reinici del progrés (amb confirmació). El tema s'aplica via `themeMode`.
- **Animacions**: encert/fallada (ja), estrelles animades al resultat, celebració de tema
  (repàs superat) i racha.
- **Verificació**: APK debug instal·lat i arrencat a l'emulador Pixel (`topResumedActivity`,
  sense excepcions); contingut empaquetat a `assets/flutter_assets/assets/content/`.
  `flutter analyze` net; `flutter test` 28/28 (política + Leitner).
- **Pendents**: notificació diària (flutter_local_notifications), Drift, export/import
  (còpia de seguretat) i Riverpod/go_router.

## Redisseny «estil DeepStash» (30/11/2026)

- **Contingut en `.md`**: nou format `source/clases/<id>.md` (front-matter YAML +
  `## Targeta N` + `## Preguntes` amb `### qid`, opcions `- A) ...`, `Correcta:`,
  `Explicació:`). Format documentat a `pipeline/01-split/MD-FORMAT.md`.
  - `content-to-md.ts` (bootstrap) converteix el JSON previ a `.md` (divideix el
    resum en targetes).
  - `md-to-content.ts` (parser) genera `content/units/*.json` amb `cards`.
  - Ara el `.md` és la font de veritat; `npm run content:parse-md` + `content:build`.
- **Model**: `Lesson.cards` (targetes curtes, 1 idea, **negreta** via `core/markdown.dart`).
- **UI joc**: `ClassEntryScreen` (títol, nº targetes, progrés previ) → `CardReaderScreen`
  (PageView per targetes, barra de progrés, «Següent», transicions) → `QuizScreen`
  (feedback + animació + so) → `ResultScreen` (aciertos/fallos, XP, racha, celebració,
  botons «Repetir errors» i «Següent classe»).
- **So propi**: `pipeline/tools/make-sfx.mjs` sintetitza WAV (correct/wrong/unlock/complete)
  a `app/assets/sfx/`; es reprodueixen amb `audioplayers`.
- **Nota**: cada **lliçó** es tracta com una «classe» (sesió 3–5 min); un tema agrupa
  diverses classes. `source/clases/` és carpeta nova (els originals de `source/` no es toquen).
- **Verificació**: APK debug instal·lat i arrencat a l'emulador; contingut i so empaquetats.
  `flutter analyze` net; `flutter test` 28/28.

## Millora de navegació i comoditat (30/11/2026)

- **Sessió persistet** (`ClassSession` al `Progress`): desa targeta actual, respostes,
  pregunta i fase. Permet sortir i **retomar on ho vas deixar** (ofereix «Continuar» /
  «Començar de nou» a l'entrada).
- **Sortir d'una classe**: botó **X** a lectura i test + **back del sistema** (PopScope)
  amb diàleg «Vols sortir de la classe? El progrés es guardarà» [Continuar]/[Sortir].
- **Moure's entre targetes**: botó «Enrere» (desactivat a la 1a), lliscar en ambdós
  sentits, **barra de progrés tappable** i **punts** per saltar a una targeta.
- **Test**: «Pregunta X de Y» sempre visible, **«Tornar a la teoria»** sense perdre
  respostes, **saltar** pregunta i tornar-hi al final, un cop respesa no es canvia però
  es pot **reviscolar la explicació** (punts tappables).
- **Pantalla final**: «Repetir errors», «Tornar a la classe», «Següent classe», «Inici».
- **Comoditat**: àrees tàctils de 48 px (punts i botons), transicions inverses (PageView),
  res destructiu sense confirmació, tot en català.
- **Tests**: `class_session_test.dart` (round-trip de sessió i progrés). Total 30 tests.
- **Nota**: cada lliçó = una classe; `source/clases/` intacte (no es canvia el format).

## Fase 5 · Contingut complet (completada) (30/11/2026)

- **Comiat del format**: cada tema es genera com a classes `.md` a `source/clases/`
  (front-matter + `## Targeta` + `## Preguntes`), amb targetes tallades per sentit
  (resegment.mjs) i títol curt.
- **Bloque general completat (g1–g4)**:
  - g1 (8 classes, 34 preguntes): Constitució, Estatut, organització/competències, medi ambient.
  - g2 (6 classes, 25 preguntes): organització de l'Administració, institucions, òrgans, departaments, ens locals.
  - g3 (8 classes, 37 preguntes): procediment administratiu (pilot previ).
  - g4 (7 classes, 28 preguntes): personal, funció pública, drets/deures, situacions, mobilitat, incompatibilitats, règim disciplinari, igualtat.
- **Pipeline**: `content:parse-md` (md→JSON) + `resegment.mjs` + `content:build` + `content:validate`.
- **Bloc específic completat (e1–e21)** en lots:
  - Lote A (e1–e3), Lote B (e5–e9), Lote C (e10–e14), Lote D (e15–e21); e4 pilot previ.
  - Cobertura de tots els epígrafs de cada tema, cites `chunkId` + apartat, IDs estables.
- **Estat final Fase 5**: **25 unitats, 161 classes, 652 preguntes, 0 errors**.
  `flutter analyze` net; `flutter test` 47/47; APK debug instal·lat i arrencat a l'emulador.
- **Pendents**: revisió humana (P8) i contrast de normativa (P7) del bloc específic.
## P7 · Contraste normatiu del bloc específic (30/11/2026)

- **13 normes** del bloc específic contrastades amb el text consolidat del BOE/DOGC.
- **Estables marcades `verified:true`** (12 normes / 25 flags): Codi penal (arts. 319,
  321–323, 325–331, 332–340, 340 bis/ter, 351–358), Llei 1/1970 de caça, Llei 22/2009 de
  pesca, Decret legislatiu 2/2008 + Llei 7/2023 (benestar animal), Decret 172/2022 (Catàleg
  de fauna) i Llei 17/2003 + Decret 266/2007 (Agents Rurals).
- **Perecederes mantingudes `verified:false`** (5): estructura del Govern (Decret 184/2022
  i 12/2023, canvi 2024-2028), Ordre ARP/122/2017 (aprofitaments), Resolució de vedes de
  caça i Resolució de pesca. Es mostren amb l'icona «contrastar» i s'actualitzen cada
  Govern/temporada.
- **Informe**: `pipeline/reports/07-verification.md` (secció del bloc específic).
- Contingut regenerat i validat (0 errors). Cap dada legal inventada; tot surt de la guia.

## Fase 6 · Simulacres (mòdul d'examen) (30/11/2026)

- **Format de dades d'examen** propi a `content/exams/<id>.json` (id, convocatòria,
  model, torn, `questions[]` amb `n`, `reserve`, `text`, `options{a..d}`, `correcta`).
- **Parser** `pipeline/06-exam/parse-exam.mjs` (markdown → JSON): extreu preguntes i
  opcions del qüestionari i la lletra correcta de la plantilla (fer zip de blocs de
  números i lletres; separa reserva). La font de veritat és el PDF original.
- **Exàmens empaquetats**: 01/20 TLA (80 preguntes + 8 reserva) i 01/20 promoció
  interna (50 + 5, amb la q18 reconstruïda del markdown). El 04/22 queda pendent
  (conversió molt corrupta; cal re-extraure del PDF).
- **Build**: `content:build` còpia `content/exams/` a `app/assets/content/exams/` i
  genera `exams/manifest.json`. `pubspec.yaml` inclou `assets/content/exams/`.
- **App**: `ExamRepository` + models (`exam_models.dart`), `ExamListScreen` (accés des
  de la AppBar del camí) i `ExamRunnerScreen` (temporitzador, full de respostes,
  navegació, resultat amb repàs de fallades). Puntuació **PROVISIONAL** i configurable
  (`ExamConfig`: penalització/error, llindar, duració) fins a les bases 01/26.
- **Tests**: `exam_scoring_test.dart` (compte encerts/errors/blancs, penalització,
  llindar). Total 51 tests. `flutter analyze` net; APK debug a l'emulador sense errors.
- **Pendents**: bases 01/26 (regles exactes), examen 01/24, 04/22 (re-extracció PDF),
  i substituir preguntes anul·lades per les de reserva.

## P6 · Recuperació del 04/22 des del PDF (30/11/2026)

- **Extracció amb `pdftotext -layout`** dels PDF originals (molt més nets que el
  markdown): `Model-A.pdf`, `Model-B-.pdf` i `Respostes-test-coneixements_AB.pdf`.
- **Parser** `pipeline/06-exam/parse-exam-pdf.mjs` (text PDF → JSON): extreu preguntes
  i opcions del qüestionari i la lletra correcta de la plantilla (Model A o B).
- **Exàmens 04/22** recuperats: Model A (80+8) i Model B (80+8). Correctes contrastades
  amb la plantilla del PDF (coincideixen exactament). Total simulacres: 4 (01/20 TLA,
  01/20 PI, 04/22 A, 04/22 B).
- `content:build` (exclou `manifest.json`) còpia els 4 exàmens als assets. App a l'emulador
  sense errors; `flutter analyze` net; 51 tests.

## Fase 7 · Pulido i APK instal·lable (30/11/2026)

- **Copia de seguretat** (portapaples, sense dependències noves):
  - `AppState.exportProgress()` / `importProgress()` (JSON amb `app`, `schemaVersion`,
    `exportedAt` i `data`).
  - Ajustos: «Exporta el progrés» (copia al portapaples) i «Importa el progrés»
    (enganxa JSON, valida esquema). Reemplaçament del progrés amb confirmació implícita.
  - Tests `backup_test.dart` (anada i tornada, JSON invàlid, esquema incompatible).
- **Accessibilitat**: etiquetes `Semantics` als nodes del camí (classe/repàs, estat
  bloquejada/completada), àrees tàctils de 48 px, opció «reduir animacions», text que
  respecta l'escala del sistema.
- **Rendiment**: contingut carregat per tema des dels assets; llistes `ListView`
  virtualitzades; arrencada ràpida a l'emulador.
- **APK instal·lable**: `flutter build apk --debug` (no cal release signat; l'usuari el
  vol per instal·lar al mòbil). APK a `app/build/app/outputs/flutter-apk/app-debug.apk`.
- Estat: `flutter analyze` net; `flutter test` 54/54; app a l'emulador sense errors.

## Disseny · Logotip i icones (30/11/2026)

- **Logotip**: PNG original a `design/agents-rurals-original.png` (1440×1200, fons blanc,
  emblema fosc + verds propis del Cos).
- **SVG vectorial a color** generat amb `vtracer` → `assets/logo/agents-rurals.svg`.
- **Icona de l'app**: `design/logo-master-1024.png` (quadrat 1024 amb marge blanc) i
  `ic_launcher.png` per densitat (mdpi 48, hdpi 72, xhdpi 96, xxhdpi 144, xxxhdpi 192) a
  `app/android/app/src/main/res/mipmap-*/`. Màster 512 per a la botiga a `design/logo-512.png`.
- **A la app**: `assets/logo/logo-512.png` (declarat a pubspec) es mostra al capçal de
  Ajustos amb el nom «Opos · Agent Rural».
- Verificat: APK amb els 5 `ic_launcher` i l'asset del logo; `flutter analyze` net;
  54 tests; app a l'emulador sense errors.

## P6 · Examen 01/24 (3 models) (30/11/2026)

- **PDFs afegits** a `exams/originals/`: `Model_A.pdf`, `Model_B.pdf`, `Model_C.pdf` i
  `Plantilla-correccio-coneixements.pdf` (convocatòria 01/24, torn lliure).
- **Parser** `pipeline/06-exam/parse-exam-0124.mjs` (3 models A/B/C; plantilla en
  majúscules; reserva numerada 81-88). Text extret amb `pdftotext -layout`.
- **01/24 A/B/C** (80+8 cada) amb correctes contrastades amb la plantilla (coincideixen).
  Total simulacres: 7 (01/20 ×2, 01/24 ×3, 04/22 ×2).
- **Nota sobre les bases 01/26**: el PDF `source/originals/2182329.pdf` és la Resolució
  ISP/4327/2026 de **llistes provisionals** d'admesos/exclosos, NO les bases amb la
  puntuació. Les bases reals són la Resolució ISP/3680/2026 (DOGC núm. 9774, 16.10.2026);
  cal aquest document per fixar les regles (penalització, temps, nota). La puntuació
  segueix **provisional** fins llavors.
- `flutter analyze` net; 54 tests; APK amb els 7 exàmens; app a l'emulador sense errors.

## Tancament · APK de release (30/11/2026)

- `flutter build apk --release` (signingConfig de debug, sense keystore) → APK instal·lable
  de **52,3 MB** a `../app/build/app/outputs/flutter-apk/Opos_v1.apk`.
- Verificat: instal·lat i arrencat a l'emulador (topResumedActivity, sense errors).
- La puntuació dels simulacres queda **provisional** (pendent de les bases 01/26 si algun dia
  estan disponibles). Tanca les fases 0–7 i el material d'exàmens (7 simulacres).

## Icona adaptativa i nom de l'app (30/11/2026)

- **Nom**: `android:label="Opos"` (confirmat per aapt2: application-label 'Opos').
- **Icona adaptativa** (API 26+): `mipmap-anydpi-v26/ic_launcher.xml` i
  `ic_launcher_round.xml` amb `background` (color blanc), `foreground`
  (`drawable-*/ic_launcher_foreground.png`, logo a color dins la zona segura 66%) i
  **`monochrome`** (`drawable-*/ic_launcher_monochrome.png`, silueta blanca) per als
  iconos temàtics d'Android 13+. Generat amb un script Node (decode/encode PNG).
- APK release reconstruït (52,6 MB), instal·lat i arrencat a l'emulador sense errors.
