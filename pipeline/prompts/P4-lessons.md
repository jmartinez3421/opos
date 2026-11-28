# P4 · Redacció de lliçons (prompt)

Has de redactar **una lliçó** a partir dels fragments (chunks) d'un tema. Treballa
només amb la informació que hi ha als fragments: **no afegeixis dades de memòria**
(articles, xifres, terminis, sancions) ni inventis contingut jurídic.

## Entrada
- `unitId`, `n` de tema i títol.
- Llista de chunks assignats (`chunkId` + `heading` + text).
- Epígrafs oficials del tema (límits del que es pot preguntar).

## Sortida (JSON, esquema `pipeline/schemas/content.ts`)
Per a cada lliçó:
- `id` estable (`g3-l04`), `unitId`, `order`, `title`, `minutes` (3–6).
- `summaryMd`: 150–300 paraules, frases curtes, llistes o taules quan hi hagi
  terminis, categories, sancions o organismes.
- `keyPoints`: 3–6 idees clau.
- `examTraps`: distincions que es confonen a l'examen (categories, terminis semblants).
- `coversTopics`: índex dels epígrafs oficials que cobreix.
- `sources`: `[{ chunkId, heading }]` de cada fragment utilitzat (mínim 1).
- `normFlags`: normes citades amb `issue` (derogada/modificada/anual/dudosa) i
  `verified` (false fins que es contrastin a P7).
- `questionIds`, `status: "draft"`.

## Regles
- Fidelitat estricta: cada afirmació ha de poder-se citar d'un chunk.
- Un tema es divideix en subbloques perquè el camí no sigui una costa eterna.
- Cobertura: tots els epígrafs oficials han de quedar coberts per alguna lliçó.
- Tot en **català**, amb la terminologia de la guia.