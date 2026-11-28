# Opos · App de estudio para Agent Rural

App **Flutter (Dart)** personal y offline para preparar las oposiciones a Agent Rural
de la Generalitat de Catalunya. Convierte la guía oficial (INT/3497/2021, 25 temas) en
un camino de lecciones cortas con minitest, desbloqueo, estrellas, XP y repaso espaciado.

- Todo el contenido y la interfaz, **en catalán**.
- Contenido **fiel a la guía**: cada lección y pregunta cita su fragmento de origen.
- Offline: contenido empaquetado en el APK; progreso local con exportar/importar.
- Plan completo por fases en [`docs/PLAN.md`](docs/PLAN.md); decisiones en
  [`docs/DECISIONS.md`](docs/DECISIONS.md).

## Requisitos

| Herramienta | Versión usada | Comprobación |
|---|---|---|
| Flutter (stable) | 3.50.1 · Dart 3.14.0 | `flutter --version` |
| Node.js | 24.x (npm 11.x) | `node --version` |
| JDK | 17 (Temurin/Homebrew) | `java -version` |
| Android SDK | 37.0.0 | `flutter doctor` |

Antes de empezar: `flutter doctor` debe salir **todo en verde** (Android toolchain,
licencias aceptadas). Para instalar en el móvil Samsung hace falta depuración USB
activada y, si está activo el *Auto Blocker*, desactivarlo temporalmente.

## Estructura

```
source/      # guía y temario oficiales (solo lectura)
exams/       # exámenes oficiales anteriores (solo lectura)
pipeline/    # scripts Node/TypeScript que generan el contenido (P0–P9)
content/     # salida validada que consume la app (JSON)
app/         # proyecto Flutter (Dart)
docs/        # plan, decisiones, informes
```

## Pipeline de contenido

Desde `pipeline/`:

```
npm install
npm run audit           # P0: audita el Markdown -> reports/00-audit.md + versión limpia
npm run temari          # P0: epígrafes oficiales -> content/official-topics.json
npm run chunk -- g3 e4  # P1: fragmenta los temas indicados -> cache/chunks/
npm run content:validate# P6: valida esquema + mecánica -> reports/validate.md
npm run content:build   # P9: empaqueta -> content/manifest.json + app/assets/content/
```

Scripts previstos (P1–P9): `content:validate`, `content:build` (ver `docs/PLAN.md` §5).

## App (Flutter)

Desde `app/` (a partir de la fase 1):

```
flutter pub get                                # dependencias
flutter run                                    # prueba en el móvil con hot reload
flutter run --release                          # para juzgar la fluidez de las animaciones
flutter analyze                                # análisis estático
flutter test                                   # tests
flutter build apk --debug                      # APK debug (fase 1)
flutter build apk --release --split-per-abi    # APK de uso diario (fase 7)
```

El APK queda en `app/build/app/outputs/flutter-apk/`. Con `--split-per-abi` se genera
uno por arquitectura; para un móvil actual vale el `arm64-v8a`. Se instala con el móvil
conectado por USB (`adb install -r <apk>`) o pasando el fichero al teléfono.

> La fluidez de las animaciones se juzga **siempre** en `--release` o profile, nunca en
> debug.