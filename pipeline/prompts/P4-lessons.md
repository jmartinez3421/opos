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

## Divisió en targetes (com s'ha d'escriure el `summaryMd`)
Les targetes es generen a partir del `summaryMd` amb un tall **per sentit**, no
per longitud. Perquè el tall quedi bé, escriu el `summaryMd` així:
- **Un paràgraf = una idea**, separat per una línia en blanc. No barregis dues
  idees al mateix paràgraf.
- **Frases senceres**: cap paràgraf ni targeta pot acabar a mitja frase, a mitja
  idea, dins d'un parèntesi o d'un decimal (p. ex. `(.22 americà)`), ni començar
  amb minúscula o amb un connector (`i`, `però`, `per tant`, `així doncs`…).
- **Llistes enteres**: introdueix la llista amb una frase que acabi en `:` i posa
  cada ítem en una línia pròpia començant per `- `. Mai una llista en línia
  separada per ` - `, i mai partida entre targetes. Si és molt llarga (>8 ítems),
  agrupa-la per subcategories amb sentit.
- **No separis** una definició del seu exemple/aclaració, una norma de la seva
  excepció, un article dels seus apartats, ni els terminis/cifres/sancions del
  concepte al qual pertanyen.
- **Taules i comparacions** (infraccions lleus/graus/molt graus): un sol bloc o
  una targeta per categoria, mai partida a mitja categoria.
- **Respects els encapçalaments** del document original: són els talls naturals.
- **Longitud orientativa** 40–120 paraules (màx ~170 si ho exigeix una llista).
  Entre 5 i 10 targetes per lliçó: una inicial (de què va i què aprendràs), les de
  contingut en ordre lògic i una final de resum (idees clau).
- **Títol curt** (3–7 paraules) per targeta; el contingut comença amb la idea
  principal, no amb un connector.
- **No deixis targetes òrfenes** (<25 paraules): fusiona-les amb la del costat.
- **No canviïs el contingut**: només decideix on comença i acaba cada targeta (i
  afegeix el títol). No reescriure, resumir ni eliminar text legal o tècnic.

## Regles
- Fidelitat estricta: cada afirmació ha de poder-se citar d'un chunk.
- Un tema es divideix en subbloques perquè el camí no sigui una costa eterna.
- Cobertura: tots els epígrafs oficials han de quedar coberts per alguna lliçó.
- Tot en **català**, amb la terminologia de la guia.