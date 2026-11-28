# AGENTS.md

App Flutter (Dart) personal y offline para preparar las oposiciones de Agent Rural,
con lecciones y tests gamificados. El plan completo está en docs/PLAN.md: léelo
antes de actuar y síguelo por fases.

## Reglas
- Todo el texto de la app (contenido e interfaz) en catalán.
- Fidelidad estricta a source/GUIA_ESTUDI_AGENTRURAL.pdf.md: no inventes datos legales
  ni añadas información de memoria. Cada lección y pregunta cita su fragmento de origen.
- Los epígrafes oficiales están en source/Temari-acces-Agents.md.
- Trabaja por fases y para al final de cada una esperando mi visto bueno.
- Recursos propios, sin licencias de terceros (animaciones en código, sonidos sintetizados).
- Los ficheros de source/ y exams/ son de solo lectura.
- Documenta los comandos de build en el README y haz un commit al cerrar cada fase.
- Antes de cada paso largo, dime qué vas a hacer y qué entregable esperas.
- Los exámenes oficiales están en exams/<convocatoria>/ (solo lectura); lee exams/README.md
  antes de usarlos. Las plantillas de corrección deben verificarse contra el PDF original.

## Entorno
- macOS, Flutter estable y Android SDK ya instalados (flutter doctor en verde).
- Móvil Samsung conectado por USB para pruebas con `flutter run`.