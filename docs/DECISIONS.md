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