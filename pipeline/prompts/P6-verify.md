# P6 · Verificació independent (segona passada)

Una execució **independent** respon cada pregunta **sense veure la resposta marcada**,
usant només el fragment d'origen (`sourceChunkId`).

- Si la resposta no coincideix amb la marcada → la pregunta passa a revisió.
- Si dues opcions es poden defensar amb el text → es reformula.
- Comprovacions mecàniques (automàtiques, `npm run content:validate`):
  esquema vàlid, 4 opcions diferents, una sola correcta, IDs únics, enllaços
  lliçó↔pregunta, cites d'origen presents.

La verificació de normativa (P7) contrasta `normas.csv` amb la norma vigent
(BOE, DOGC, Portal Jurídic de Catalunya). El que no es pugui confirmar queda amb
`verified: false` i la app ho marca amb un icona de «contrastar».