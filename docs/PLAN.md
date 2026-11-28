# Plan de implementación: app de estudio gamificada para Agent Rural

*Proyecto Opos · versión 1.0 · 28 de noviembre de 2026*

## 1. Objetivo y alcance

Una app Android de uso personal, instalada como APK, que convierte la guía oficial de estudio (INT/3497/2021, 25 temas) en un camino de lecciones cortas al estilo Duolingo/DeepStash. Cada lección es un resumen seguido de un minitest; las lecciones se desbloquean en orden, se puede volver atrás y hay repaso espaciado de los errores. Los simulacros de examen van en un módulo aparte, construido con los exámenes oficiales anteriores.

**Dentro de la v1:** camino de lecciones, tests por lección, desbloqueo, estrellas, XP y racha, repaso espaciado, estadísticas, copia de seguridad, módulo de simulacros (fase tardía).

**Fuera de la v1:** cuentas, nube, sincronización, Play Store, iOS, varios usuarios.

### Decisiones de partida

| Decisión | Elección | Motivo |
| --- | --- | --- |
| Idioma del contenido | Catalán | El examen es en catalán; hay que aprender la terminología tal cual. |
| Idioma de la interfaz | Catalán (toda la app, sin otros idiomas en la v1) | Coherencia con el contenido. |
| IA dentro de la app | No | Todo el contenido se genera antes, en el ordenador. Así la app es offline, gratis de mantener y sin riesgo de respuestas inventadas en tiempo real. |
| Datos | Contenido empaquetado en el APK; progreso local con exportar/importar | Funciona sin conexión y no depende de ningún servidor. |
| Fuente de verdad | La guía en Markdown, contrastada con los epígrafes oficiales de cada tema | La guía es orientativa y puede citar normas derogadas (ver sección 5). |

## 2. Tecnología recomendada

**Flutter (Dart).** Es la opción adecuada para lo que quieres: una app con sensación de juego, con animaciones al avanzar de lección, al acertar una pregunta y al completar un tema.

Capacitor con React también puede hacer animaciones (CSS, Framer Motion, Lottie) y sería más rápido de montar para una app de contenido. Pero las animaciones de juego, con muchos elementos moviéndose a la vez, salen más fluidas y consistentes en Flutter, que dibuja su propia interfaz sin pasar por un WebView, y la sensación es más nativa. Como esa sensación es tu prioridad, la recomendación pasa de Capacitor a Flutter.

**Por qué esta opción**

- **Animaciones de juego fluidas:** Flutter dibuja cada fotograma él mismo, así que confeti, transiciones, personajes animados y efectos al acertar rinden de forma consistente.
- **Desarrollo rápido en el móvil:** `flutter run` con recarga en caliente (hot reload) sobre el propio teléfono; los cambios se ven en segundos sin recompilar el APK.
- **APK fiable:** `flutter build apk` genera el instalable. La primera compilación es lenta (descarga dependencias de Gradle); las siguientes son bastante más rápidas.
- **Offline y ligera:** el contenido son ficheros JSON dentro del paquete, sin servidor. El APK pesa algo más que el de una app web empaquetada, algo irrelevante para uso personal.
- **Buena para un agente de código:** Dart es tipado y fácil de revisar, y `flutter analyze` detecta errores antes de ejecutar.

**Alternativas valoradas**

| Opción | Ventajas | Inconvenientes | Cuándo elegirla |
| --- | --- | --- | --- |
| Flutter (elegida) | Animaciones de juego fluidas, interfaz propia y consistente, hot reload en el móvil, una sola base de código | Dart es un lenguaje nuevo; builds de Android más pesados que con una app web; APK algo más grande | Cuando la sensación nativa y las animaciones son prioridad |
| Capacitor + React + TypeScript | Desarrollo muy rápido en el navegador, ecosistema web enorme | WebView: animaciones complejas menos fluidas y sensación menos nativa | App de contenido con pocas animaciones |
| Kotlin + Jetpack Compose | Máximo rendimiento y control nativo | Solo Android, más código y ciclo de iteración más lento | App para publicar y escalar |
| Expo / React Native | Ecosistema JS, buenas herramientas | Más piezas nativas que gestionar para una app tan sencilla | Si necesitaras muchas funciones nativas |

**Librerías previstas**

- **Animación:** todo propio y programado en Flutter: animaciones implícitas y explícitas, `flutter_animate` para encadenar efectos y `CustomPainter` para el confeti, las estrellas y la llama. Sin Rive ni Lottie, porque no se usan recursos de terceros.
- **Estado y navegación:** Riverpod y go\_router.
- **Datos:** el contenido son JSON en `assets/`, cargados por tema; el progreso se guarda en SQLite con Drift (las consultas de preguntas pendientes de repaso encajan bien en SQL) y los ajustes en `shared_preferences`.
- **Copia de seguridad:** exportar e importar el progreso en JSON con `share_plus` y `file_picker`.
- **Otros:** `flutter_local_notifications` (recordatorio diario), vibración con la API de haptics de Flutter, `audioplayers` para los sonidos (propios, ver la sección de animaciones) y la fuente por defecto de Android, sin fuentes de terceros.
- **Resúmenes:** Markdown mostrado con un renderizador que esté mantenido en el momento de empezar (el agente debe comprobarlo) o convertido a bloques propios (párrafo, lista, tabla, caja), que además permite animar cada bloque al aparecer.
- **Pruebas:** `flutter_test` y `mocktail`; `integration_test` opcional.

El agente debe fijar versiones estables y comprobarlas en pub.dev al iniciar el proyecto.

*Antes de empezar, el agente debe instalar la versión estable de Flutter y ejecutar `flutter doctor` hasta que todo salga en verde (Android SDK, JDK y licencias), y anotar los requisitos en el README.*

## 3. Estructura del repositorio

```
opos/
  source/            # guía.md original (solo lectura) + epígrafes oficiales
  pipeline/          # scripts (Node/TypeScript) que generan el contenido
    01-split/  02-lessons/  03-questions/  04-verify/  05-build/
    prompts/  schemas/  cache/  reports/
  content/           # SALIDA validada, la que consume la app
    manifest.json
    units/ g1.json ... e21.json
  app/               # proyecto Flutter (Dart)
    lib/ core/ features/ ui/   # features: path, lesson, quiz, review, exams, stats, settings
    assets/ content/ anim/ sfx/ fonts/
    android/  test/
  exams/             # exámenes oficiales anteriores y plantillas de corrección
  docs/              # decisiones, checklist de revisión, cambios de normativa
```

## 4. Modelo de datos

Todos los identificadores son **estables y legibles** (por ejemplo `e3-l04-q2`). Nunca se regeneran: así, cuando se actualiza el contenido, el progreso del usuario no se rompe. Los tipos de abajo son el esquema de referencia, escrito en TypeScript: el pipeline los valida con Zod y la app Flutter usa clases Dart equivalentes.

```ts
interface Unit {            // un tema del programa oficial
  id: string;               // g1..g4, e1..e21
  block: 'general' | 'especific';
  title: string;
  officialTopics: string[]; // epígrafes oficiales del tema
  lessonIds: string[];      // en orden
  reviewQuestionIds: string[]; // para el repaso de fin de tema
}

interface Lesson {
  id: string;               // e3-l04
  unitId: string;
  order: number;
  title: string;
  minutes: number;          // lectura estimada
  summaryMd: string;        // subconjunto de Markdown
  keyPoints: string[];      // 3 a 6 ideas clave
  examTraps: string[];      // errores típicos de examen
  coversTopics: number[];   // índices de epígrafes oficiales que cubre
  sources: { chunkId: string; heading: string }[];
  normFlags: NormFlag[];    // avisos de normativa dudosa o desactualizada
  questionIds: string[];
  status: 'draft' | 'verified' | 'reviewed';
}

interface Question {
  id: string;               // e3-l04-q2
  lessonId: string;
  stem: string;
  options: [string, string, string, string];
  correct: 0 | 1 | 2 | 3;
  explanation: string;      // por qué es correcta y por qué falla el distractor más tentador
  sourceChunkId: string;
  difficulty: 1 | 2 | 3;
  status: 'draft' | 'verified' | 'reviewed';
}

interface NormFlag {
  norm: string;             // ley o decreto citado
  issue: 'derogada' | 'modificada' | 'anual' | 'dudosa';
  note: string;
  verified: boolean;        // true cuando se contrastó con la norma vigente
}

interface Progress {        // lo único que guarda el móvil
  schemaVersion: number;
  lessons: Record<string, { bestScore: number; stars: 0 | 1 | 2 | 3; attempts: number; completedAt?: string }>;
  questions: Record<string, { box: 1 | 2 | 3 | 4 | 5; due: string; seen: number; wrong: number }>;
  xp: number;
  streak: { current: number; best: number; lastDay: string };
  settings: { dailyGoalLessons: number; reminderTime?: string; theme: 'auto' | 'light' | 'dark' };
}
```

## 5. Pipeline de contenido: del .md a las lecciones

Este es el trabajo más importante del proyecto: de la calidad del contenido depende que la app sirva para aprobar. Lo ejecuta un agente de código, tema a tema, con puntos de control.

### Principios

1. **Fidelidad:** el agente solo puede usar información que esté en el fragmento de guía que está procesando. Prohibido añadir datos de memoria (artículos, cifras, plazos, sanciones).
2. **Trazabilidad:** cada lección y cada pregunta cita el fragmento de origen (`chunkId` + título del apartado).
3. **Idempotencia:** el pipeline se puede detener y reanudar. Cada paso guarda su salida en caché indexada por el hash del fragmento de entrada; solo se regenera lo que cambia.
4. **Cobertura:** los epígrafes oficiales de cada tema son el límite de lo que puede preguntarse. Cada epígrafe debe quedar cubierto por al menos una lección.
5. **Catalán:** todo el contenido se escribe en catalán, con la terminología de la guía.

### Pasos

**P0. Auditoría del Markdown.** Contar palabras, listar encabezados, detectar tablas, imágenes y notas al pie, y localizar los límites de cada tema (G1 a G4, E1 a E21). Informe en `pipeline/reports/00-audit.md`. Si la conversión a Markdown dejó ruido (cabeceras repetidas, números de página, saltos de línea rotos), limpiarlo en este paso y guardar la versión limpia aparte, sin tocar el original.

**P1. División en fragmentos (chunks).** Separar por tema y luego por encabezados, con fragmentos de unas 300 a 700 palabras, sin cortar tablas ni listas. Asignar `chunkId` estable (`e3-c012`). Guardar el índice tema → fragmentos → encabezado original.

**P2. Registro de normativa.** Extraer todas las normas citadas en cada fragmento (leyes, decretos, reglamentos, resoluciones) y marcar las que la guía indica como derogadas, modificadas o de actualización anual (caza, pesca, fauna). Salida: `normas.csv` con norma, temas donde aparece y estado. Es la lista de trabajo para la verificación manual.

**P3. Plan de lecciones por tema.** Para cada tema, proponer la lista de lecciones: título, fragmentos que cubre y epígrafes oficiales que cubre. Reglas:

- Una lección = una idea o bloque coherente, de 3 a 6 minutos de lectura.
- Cálculo orientativo: una lección por cada 2 o 3 páginas de guía, lo que daría unas 200 a 300 lecciones en total. El agente debe recalcularlo con el recuento real de palabras.
- Temas muy largos (fauna salvaje, caza, el Cuerpo, bosques, residuos, protección civil) se dividen en subbloques para que el camino no sea una cuesta eterna.
- **Informe de cobertura:** matriz epígrafe oficial × lección. Si un epígrafe queda sin cubrir o un fragmento de guía queda sin usar, se avisa.
- **Punto de control humano:** revisar el plan de los dos primeros temas antes de seguir.

**P4. Redacción de lecciones.** Una por lección, con esta estructura (formato JSON validado con Zod):

- **Idea en una frase.**
- **Resumen** de 200 a 400 palabras, con frases cortas, listas y tablas cuando haya plazos, categorías, sanciones u organismos.
- **3 a 6 ideas clave.**
- **Errores típicos de examen:** distinciones que se confunden (por ejemplo, entre categorías o entre plazos parecidos).
- **Referencias** al origen.

**P5. Redacción de preguntas.** De 4 a 6 por lección (según su extensión), con el mismo formato que el examen real: **4 opciones y una sola correcta**. Reglas de calidad:

- Enunciado autosuficiente, sin referirse a la lección («según el text anterior»).
- Distractores plausibles, tomados de conceptos reales del mismo tema; nada de «totes les anteriors» ni «cap de les anteriors».
- Longitud de opciones equilibrada y posición de la correcta aleatorizada (el agente no puede poner siempre la misma).
- Mezcla de dificultad: recordar un dato, distinguir dos conceptos, aplicar a un caso corto.
- Explicación que dice por qué la respuesta es correcta y por qué falla la opción más tentadora.
- Preguntas sobre datos que cambian cada año (periodos hábiles, especies) solo si la guía los recoge, y marcadas con aviso.

**P6. Verificación automática (segunda pasada independiente).** Otra ejecución del agente, sin ver las respuestas marcadas, responde cada pregunta usando únicamente el fragmento de origen.

- Si su respuesta no coincide con la marcada, la pregunta pasa a revisión.
- Si dos opciones se pueden defender con el texto, se reformula.
- Comprobaciones mecánicas: esquema válido, 4 opciones distintas, una sola correcta, sin duplicados entre preguntas, longitud razonable.

**P7. Verificación de normativa.** Resolver las marcas de `normas.csv` contrastando con la norma vigente (BOE, DOGC, Portal Jurídic de Catalunya). Lo que no se pueda confirmar queda con `verified: false` y la app lo muestra con un icono discreto de «contrastar». Esta es la parte donde el criterio humano es imprescindible.

**P8. Revisión humana por muestreo.** Revisar todo lo marcado, más una muestra del 10 al 15% del resto, empezando por los temas más pesados. Registrar los errores encontrados por tipo para afinar los prompts y volver a pasar P4 a P6 donde haga falta.

**P9. Empaquetado.** Generar `content/units/*.json` y `manifest.json` (versión, hash, número de lecciones y preguntas por tema), validar todo con el esquema y copiarlo a `app/assets/content`. Un comando, `npm run content:build`, hace P1 a P9 de forma incremental.

### Organización del trabajo del agente

- Un trabajador por tema, en paralelo, con un fichero de estado (`pipeline/state.json`) que indica en qué paso está cada tema.
- Empezar por **dos temas piloto** (uno corto y uno largo, por ejemplo G3 y E4) para fijar los prompts antes de escalar a los 25.
- Los prompts viven en `pipeline/prompts/` y se versionan; si cambian, se regeneran solo los pasos afectados.

## 6. Diseño de producto y gamificación

### Mapa y desbloqueo

- **Camino por temas.** Cada tema es una unidad con color propio; las lecciones son nodos en un camino vertical. Dos secciones: Bloque general y Bloque específico.
- **Desbloqueo secuencial:** la lección siguiente se abre al aprobar la anterior. El tema siguiente se abre al aprobar el **repaso de fin de tema** (10 preguntas mezcladas del tema).
- **Aprobar = 80% o más** (4 de 5 aciertos). Tres estrellas sin fallos, dos con un fallo. Se puede repetir sin límite y se conserva la mejor nota.
- **Volver atrás:** cualquier lección completada se puede releer o repetir en cualquier momento.
- **Salto de nivel:** en un tema desbloqueado, un test de nivel de 10 preguntas con 90% o más permite saltar lecciones que ya dominas.
- **Orden configurable:** el orden por defecto es el del programa, pero se puede cambiar el orden de los temas (por ejemplo, empezar por los específicos, que pesan más en los últimos exámenes).

### Bucle de una lección

1. Pantalla de lectura con barra de progreso, tarjetas deslizables o scroll corto, y cajas «Recorda» y «Trampa d'examen».
2. Minitest: una pregunta por pantalla, respuesta inmediata con explicación, sin penalización por error.
3. Resultado: estrellas, XP ganado, preguntas falladas enviadas al repaso, botón «Següent lliçó».

### Motivación sin agobio

- **XP** por lección y por repaso; **racha diaria** con día de gracia semanal; objetivo diario configurable (por ejemplo, 2 lecciones).
- **Sin vidas ni bloqueos por fallar:** en una oposición, penalizar el error es contraproducente.
- **Recordatorio diario** opcional (notificación local a la hora que elijas).
- **Haptics** y sonidos suaves, desactivables.

### Animaciones y sensación de juego

Cada momento clave del estudio tiene su animación, para que avanzar se note.

| Momento | Animación | Cómo se hace |
| --- | --- | --- |
| Respuesta correcta | La opción se ilumina en verde con un pequeño rebote, destello, sonido y vibración corta | Animaciones implícitas, `flutter_animate`, haptics |
| Respuesta incorrecta | Sacudida suave de la opción en rojo; la explicación sube desde abajo | `flutter_animate` |
| Fin del test | Las estrellas aparecen una a una con rebote, el contador de XP sube y hay confeti con tres estrellas | Partículas propias con `CustomPainter` |
| Lección completada en el camino | El nodo se llena, el siguiente se desbloquea con un destello y el camino se desplaza hasta él | Scroll animado y `flutter_animate` |
| Tema completado | Pantalla de celebración con una insignia dibujada como vector | `CustomPainter` y animaciones explícitas |
| Racha | Llama vectorial que se enciende al cumplir el objetivo diario | `CustomPainter` |
| Cambio de pantalla | Deslizamientos y fundidos de 200 a 300 ms | Transiciones de go\_router |

Reglas:

- Animaciones cortas (150 a 400 ms) para que no estorben; las celebraciones largas se pueden saltar tocando.
- Un ajuste **Reduir animacions** en Ajustes, que además mejora la accesibilidad.
- La fluidez se juzga en modo release o profile, nunca en debug.
- Todos los recursos son propios (ver más abajo). Una mascota es opcional y, si se hace, se dibuja también en código.

**Recursos propios, sin licencias de terceros:**

- **Visuales:** formas vectoriales dibujadas en código (`Path`): nodos del camino, estrellas, llama, insignias y candado. No hay ficheros de imagen que licenciar.
- **Confeti y destellos:** un sistema de partículas propio, un `CustomPainter` con unas pocas decenas de partículas.
- **Sonidos:** un script en Python que sintetiza ondas simples y escribe ficheros WAV: acierto (dos notas ascendentes), fallo (una nota grave corta), desbloqueo (arpegio de tres notas) y tema completado (fanfarria corta). Si prefieres, la app puede ir sin sonido.
- **Tipografía e iconos:** la fuente por defecto de Android y los iconos que incluye Flutter, o dibujados a mano.
- **Paquetes de código:** los paquetes de Flutter que se usan son de código abierto con licencias permisivas, que para un uso personal no exigen nada. Si algún día publicas la app, habría que revisarlas.

### Repaso espaciado

Sistema de cajas (Leitner) por pregunta, con 5 cajas e intervalos de 1, 3, 7, 14 y 30 días. Acertar sube de caja; fallar vuelve a la caja 1. Cada día, una sesión «Repàs» de 15 a 25 preguntas vencidas, priorizando los temas más flojos. Una pregunta que se falla en una lección entra directamente en el repaso.

### Pantallas principales

Camino · Lección · Test · Resultado · Repaso · Estadísticas por tema (dominio, puntos débiles) · Simulacros · Ajustes (tema oscuro, tamaño de letra, recordatorio, copia de seguridad, reinicio). Diseño para uso con una mano, objetivos táctiles grandes y modo oscuro.

## 7. Módulos de la app

| Módulo | Contenido | Fase |
| --- | --- | --- |
| M1 Camí | Mapa de temas y lecciones, desbloqueo, estrellas | 3 |
| M2 Lliçó i test | Lector de resumen y minitest | 3 |
| M3 Repàs | Repaso espaciado y repaso de fin de tema | 4 |
| M4 Progrés | XP, racha, estadísticas por tema | 4 |
| M5 Simulacres | Modo examen: 80 preguntas y 8 de reserva, 4 opciones, temporizador de 1 h 45 min, penalización por error y nota final | 6 |
| M6 Ajustes i còpia | Exportar e importar progreso, notificaciones, apariencia | 7 |

**Detalle de M5 (simulacros).** Se alimenta de los exámenes oficiales anteriores (01/20, 04/22, 01/23 y 01/24) con sus plantillas de corrección, en un formato propio de datos de examen. Las reglas de puntuación (0 a 22 puntos, mínimo 11, descuento por error y preguntas en blanco) deben leerse de las bases de la convocatoria 01/26 antes de implementar, no darse por supuestas. Los simulacros usan preguntas reales, así que el contenido de `exams/` se mantiene separado de las lecciones.

## 8. Fases y entregables

| Fase | Objetivo | Entregable y criterio de «hecho» |
| --- | --- | --- |
| 0. Preparación | Entorno y auditoría | Node, JDK y Android SDK instalados; informe de auditoría del .md; epígrafes oficiales cargados en `source/` |
| 1. Esqueleto andante | Probar toda la cadena cuanto antes | APK debug instalado en tu móvil con una pantalla, una lección de prueba y una animación de acierto, para validar la sensación de juego; comando de build documentado |
| 2. Contenido piloto | Validar la calidad | Dos temas completos (plan, lecciones, tests, verificación) revisados por ti; prompts ajustados |
| 3. Motor de lecciones | Lectura, test, progreso y desbloqueo | Camino funcional con los temas piloto; lógica de desbloqueo y estrellas con pruebas unitarias |
| 4. Gamificación y repaso | Engancharse a estudiar | XP, racha, repaso espaciado, estadísticas, notificación diaria y animaciones de juego (acierto, estrellas, desbloqueo, celebración de tema) |
| 5. Contenido completo | Los 25 temas | Los 25 temas generados y verificados; informe de cobertura al 100%; normativa marcada y contrastada; revisión por muestreo hecha |
| 6. Simulacros | Preparar el examen real | Módulo de examen con los exámenes oficiales, nota y repaso de fallos |
| 7. Pulido y release | Dejarla lista para el día a día | APK release firmado; copia de seguridad probada (exportar, desinstalar, importar); revisión de accesibilidad y rendimiento |

La fase 1 es deliberadamente temprana: demostrar que el APK se compila e instala en tu móvil antes de invertir en contenido evita sorpresas de entorno.

## 9. Build, firma e instalación del APK

**Comandos habituales** (desde `app/`):

```
flutter pub get                               # dependencias
flutter run                                   # prueba en el móvil, con hot reload
flutter run --release                         # para juzgar la fluidez de las animaciones
flutter build apk --release --split-per-abi   # APK firmado para uso diario
```

El APK queda en `build/app/outputs/flutter-apk/`. Con `--split-per-abi` se genera uno por arquitectura; para un móvil actual vale el `arm64-v8a`, que pesa menos. Se instala conectando el móvil por USB con la depuración activada (`adb install -r`) o pasando el fichero al móvil.

**Compilar rápido:** durante el desarrollo no hace falta compilar APK; se usa `flutter run` con el móvil conectado y recarga en caliente, que refleja los cambios en segundos. Para Gradle, activar en `gradle.properties` el daemon, la compilación en paralelo y la caché, y subir la memoria de la JVM (por ejemplo `-Xmx4g`). Las animaciones se juzgan siempre con `flutter run --release` o en modo profile, porque el modo debug es más lento y engaña.

**Firma (importante).** Crea una **keystore propia una sola vez**, configúrala en `android/key.properties` (sin subirla al repositorio) y guárdala, junto a su contraseña, en un lugar seguro y con copia. Android solo deja actualizar una app instalada si el APK nuevo está firmado con la misma clave; si la pierdes, habría que desinstalar y se perdería el progreso (de ahí la copia de seguridad exportable).

**Instalación en el móvil.** Hay que permitir instalar apps de orígenes desconocidos para la aplicación desde la que abras el APK. En móviles Samsung, si tienes activado el Bloqueador automático (Auto Blocker), tendrás que desactivarlo temporalmente para instalar el APK.

**Alternativa sin Android Studio local:** un flujo de GitHub Actions que compile el APK en la nube y lo deje como descarga, útil si el ordenador va justo de recursos.

## 10. Calidad y pruebas

- **Contenido:** `npm run content:validate` comprueba esquema, IDs únicos, cobertura de epígrafes, una sola correcta por pregunta y enlaces a fuentes. Debe pasar siempre antes de empaquetar.
- **Lógica:** pruebas unitarias (flutter test) para desbloqueo, estrellas, cajas del repaso espaciado, racha y migración del esquema de progreso.
- **Dispositivo:** lista de comprobación manual en tu móvil (instalar, completar lección, cerrar la app y reabrir, modo avión, modo oscuro, copia y restauración).
- **Rendimiento:** cargar el contenido por tema (no todo de golpe), listas virtualizadas si hace falta, arranque en pocos segundos. Las animaciones se juzgan en modo release o profile, no en debug.

## 11. Riesgos y mitigaciones

| Riesgo | Mitigación |
| --- | --- |
| Preguntas o resúmenes con errores que se aprenden mal | Fidelidad estricta a la fuente, verificación independiente (P6), revisión humana (P8), botón «Reporta error» que deja marcada la pregunta |
| La guía cita normas derogadas o desactualizadas | Registro de normativa (P2), verificación contra la norma vigente (P7), avisos visibles en la app |
| Temas con datos anuales (caza, pesca, fauna) | Marcarlos y actualizarlos con cada temporada; no memorizar fechas sin fuente |
| Perder el progreso al reinstalar | Misma keystore siempre y copia de seguridad exportable |
| Alcance que crece sin fin | Entregar por fases; la v1 es el camino de lecciones y el repaso, lo demás espera |
| Coste y tiempo de generar 25 temas | Pipeline incremental con caché, temas en paralelo, pilotos antes de escalar |
| Derechos de la guía y de los exámenes | Uso personal; no publicar la app ni el contenido sin comprobar las condiciones de reutilización de Interior |
| Cambio del temario en una futura convocatoria | Contenido modular por tema y epígrafes oficiales cargados como datos, para reajustar sin rehacer la app |

## 12. Prompt de arranque para el agente

Puedes pegar esto al iniciar el trabajo, junto con el repositorio y el Markdown de la guía:

> Eres el agente de desarrollo del proyecto Opos. Lee este plan completo. Trabajaremos por fases y no pasarás a la siguiente sin mi visto bueno. Empieza por la fase 0 y la fase 1: prepara el entorno, audita el Markdown de la guía en `source/` y deja un APK debug instalable con una lección de prueba. Reglas del contenido: usa únicamente información presente en los fragmentos de la guía, cita siempre el origen, escribe todo en catalán (contenido e interfaz), desarrolla la app en Flutter (Dart), genera preguntas de 4 opciones con una sola correcta y marca cualquier norma dudosa o desactualizada. No inventes datos legales. Documenta en `docs/` cada decisión y deja los comandos de build en el README. Antes de cada paso largo, dime qué vas a hacer y qué entregable esperas.
