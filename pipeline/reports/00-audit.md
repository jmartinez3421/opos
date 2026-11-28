# P0 · Informe d'auditoria del Markdown de la guia

Origen: `source/GUIA_ESTUDI_AGENTRURAL.pdf.md` (només lectura; no s'ha modificat).
Versió neta generada: `pipeline/cache/source-clean/guia-clean.md`.

## Mètriques generals

| Mètrica | Valor |
|---|---|
| Línies | 14.804 |
| Paraules | 276.913 |
| Caràcters | 1.815.692 |
| Files de taula (`|`) | 638 |
| Imatges | 0 |
| Notes al peu | 0 |

## Encapçalaments per nivell

- H2: 1
- H3: 3
- H4: 58
- H5: 1175

## Riu de la conversió (a netejar)

| Tipus | Ocurrències |
|---|---|
| Marcadors `-- page N --` | 595 |
| Capçaleres de pàgina repetides (`##### Temari ...-Tema N`) | 69 |
| Paraules tallades amb guion al final de línia | 1 |
| Negretes partides (`**t**ítol`) | 8 |

## Estructura

- `### Temari general` a la línia 256; `### Temari específic` a la 1957.
- `#### Tema N` detectats: 50 (25 temes × 2: índex + contingut).
- Temes totals: 25 (4 generals + 21 específics).

### Temari general

| ID | Paraules (contingut) | Inici | Fi |
|---|---|---|---|
| g1 | 11.693 | 277 | 628 |
| g2 | 7216 | 629 | 1093 |
| g3 | 6896 | 1094 | 1422 |
| g4 | 13.664 | 1423 | 1983 |

### Temari específic

| ID | Paraules (contingut) | Inici | Fi |
|---|---|---|---|
| e1 | 16.942 | 1984 | 3070 |
| e2 | 6097 | 3071 | 3407 |
| e3 | 23.909 | 3408 | 4331 |
| e4 | 9415 | 4332 | 4804 |
| e5 | 14.253 | 4805 | 5605 |
| e6 | 10.250 | 5606 | 6206 |
| e7 | 16.791 | 6207 | 7120 |
| e8 | 5594 | 7121 | 7589 |
| e9 | 8817 | 7590 | 8046 |
| e10 | 6505 | 8047 | 8440 |
| e11 | 16.648 | 8441 | 9513 |
| e12 | 8206 | 9514 | 9974 |
| e13 | 10.733 | 9975 | 10553 |
| e14 | 4781 | 10554 | 10911 |
| e15 | 11.351 | 10912 | 11503 |
| e16 | 9260 | 11504 | 12026 |
| e17 | 10.075 | 12027 | 12530 |
| e18 | 15.748 | 12531 | 13300 |
| e19 | 8101 | 13301 | 13695 |
| e20 | 14.084 | 13696 | 14430 |
| e21 | 8279 | 14431 | 14804 |

## Notes

- Els `####` de portada (títol, índex, presentació) no són temes i es descarten.
- El riu es corregeix a la versió neta: es treuen els `-- page N --`, les capçaleres
  de pàgina repetides i s'uneixen les paraules tallades amb guion. No es toquen taules.
- Les negretes partides (`**t**ítol`) es marquen aquí però no es reescriuen a la
  versió neta: caldria un pas de neteja semàntic a P1/P4.
