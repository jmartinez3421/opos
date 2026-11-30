# AGENTS.md

App Flutter (Dart) personal y offline para preparar las oposiciones de Agent Rural,
con lecciones y tests gamificados. El plan completo está en `docs/PLAN.md`: léelo
antes de actuar y síguelo por fases (la tabla de fases y entregables está en §8).

## Estado actual
- Solo existen `docs/`, `source/` y `exams/`. `app/` (Flutter) y `pipeline/`
  (Node/TS) todavía no existen: se crean según `docs/PLAN.md` §3 en las fases 0–1.
  No busques `pubspec.yaml` ni `package.json` hasta entonces.
- No hay README, CI, linter ni tests configurados. Flutter estable y Node están
  instalados; el móvil Samsung va por USB.
- Rama `master`, sin remoto. El historial se escribe en español.

## Reglas del proyecto
- Todo el texto de la app (contenido e interfaz) en catalán.
- Fidelidad estricta a `source/GUIA_ESTUDI_AGENTRURAL.pdf.md`: no inventes datos
  legales ni añadas información de memoria. Cada lección y pregunta cita su
  fragmento de origen (`chunkId` + título del apartado).
- Los epígrafes oficiales de `source/Temari-acces-Agents.md` limitan lo que puede
  preguntarse; cada epígrafe debe quedar cubierto por al menos una lección.
- La v1 es offline, sin cuentas ni IA en tiempo real. Recursos propios: animaciones
  dibujadas en código, sonidos sintetizados; nada de Rive, Lottie ni fuentes de terceros.
- IDs estables y legibles (`g1`–`g4`, `e1`–`e21`, `e3-l04-q2`). Nunca los regeneres
  al actualizar contenido: son la clave del progreso guardado.
- `source/` y `exams/` son de solo lectura. Los PDF de `source/originals/` y
  `exams/originals/` están en `.gitignore`: no los fuerces con `git add -f`.
- Trabaja por fases y para al final de cada una esperando mi visto bueno; haz un
  commit al cerrar cada fase. Antes de cada paso largo, dime qué vas a hacer y qué
  entregable esperas.
- Documenta los comandos de build en `README.md` (aún no existe; créalo en la fase 1)
  y deja las decisiones en `docs/`.

## Trampas de las fuentes
- Temario oficial: 25 temas = 4 generales + 21 específicos (ids `g1`–`g4`, `e1`–`e21`).
  En `source/Temari-acces-Agents.md` el Tema 10 queda partido por un salto de página;
  no cuentes líneas que empiecen por `Tema N` para enumerar temas.
- La guía (≈14,8k líneas) es una conversión con ruido: portada truncada, índice con
  números de página (no lo uses para localizar), marcadores `-- page N --`, encabezados
  repetidos en cada página y palabras cortadas con guion. Cada tema aparece dos veces:
  un primer `#### Tema N` con su índice de apartados y otro después con el contenido.
- `exams/README.md`: no hay examen de 01/23 y 01-24 está pendiente de descargar.
  01-20 tiene el Model A en dos turnos (TLA = torn lliure accés, y promoción interna),
  cada uno con cuestionario y plantilla propios; 04-22 tiene modelos A y B con una
  plantilla común.
- Los `.md` de `exams/` están peor convertidos que la guía (numeración rota, opciones
  en tablas, encabezados sueltos). No derives recuentos ni respuestas del Markdown:
  contrasta siempre con `exams/originals/*.pdf`. Las plantillas de corrección son
  columnas de números y letras que se desalinean en los saltos de página.
- Las reglas de puntuación de los simulacros (preguntas, reserva, tiempo, penalización)
  deben leerse de las bases de la convocatoria 01/26 antes de implementar M5; no las
  supongas a partir de exámenes antiguos.

## Comandos
- Desde `app/`: `flutter pub get`, `flutter run`, `flutter analyze`, `flutter test`
  (un test: `flutter test test/archivo_test.dart`), `flutter build apk --release
  --split-per-abi` (APK en `build/app/outputs/flutter-apk/`).
- La fluidez de las animaciones se juzga solo con `flutter run --release` o en profile,
  nunca en debug.
- Desde `pipeline/` (cuando exista): `npm run content:validate` antes de empaquetar y
  `npm run content:build` para encadenar P1–P9 de forma incremental.
