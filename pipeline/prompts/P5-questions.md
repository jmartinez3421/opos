# P5 · Redacció de preguntes (prompt)

Redacta les preguntes d'una lliçó a partir dels seus fragments. **4 opcions i una
sola correcta**, com a l'examen real.

## Regles de qualitat
- Enunciat autosuficient, sense referir-se a la lliçó («segons el text anterior»).
- Distractors plausibles, trets de conceptes reals del mateix tema. **Prohibit**
  «totes les anteriors» i «cap de les anteriors».
- Longitud de les opcions equilibrada i posició de la correcta **aleatoritzada**
  (no sempre la mateixa).
- Mescla de dificultat: recordar un fet, distingir dos conceptes, aplicar a un cas curt.
- `explanation`: per què és correcta i per què falla el distractor més temptador.
- Preguntes sobre dades que canvien cada any (periodes hàbils, especies) només si la
  guia les recull, i marcades amb avís.

## Sortida (JSON, esquema `Question`)
`id` (`g3-l04-q2`), `lessonId`, `stem`, `options` (4), `correct` (0..3),
`explanation`, `sourceChunkId`, `difficulty` (1..3), `status: "draft"`.

## Nombre
De 4 a 6 preguntes per lliçó segons la seva extensió.