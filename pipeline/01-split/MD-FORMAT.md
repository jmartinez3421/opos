# Format del contingut de les classes (source/clases/*.md)

Cada fitxer és una **classe** (una lliçó curta, 3–5 min) d'un tema. El parser
`pipeline/01-split/md-to-content.ts` el converteix a `content/units/<id>.json`.

## Estructura

```
---
id: g3-l01            # id estable de la lliçó
unit: g3              # tema al qual pertany
block: general        # general | especific
order: 0              # ordre dins del tema
minutes: 4
keyPoints:            # 3–6 idees clau
  - La Constitució és la norma suprema.
  - ...
examTraps:            # errors típics d'examen (opcional)
  - ...
sources:              # cites d'origen (obligatòries)
  - chunkId: g3-c001
    heading: 3.1. El procediment administratiu
normFlags:            # normativa dubtosa/desactualitzada (opcional)
  - norm: Llei 39/2015 (LPACAP)
    issue: modificada
    note: ...
    verified: true
---

# Títol de la classe

## Targeta 1
Una idea per targeta, màxim 3–4 frases. Els termes clau van en **negreta**.

## Targeta 2
...

## Preguntes

### g3-l01-q1
Enunciat autosuficient de la pregunta.
- A) Opció A
- B) Opció B
- C) Opció C
- D) Opció D
Correcta: B
Explicació: Per què B és correcta i per què falla el distractor més temptador.

### g3-l01-q2
...
```

## Regles del parser
- El **front-matter** (entre `---`) és YAML amb: `id, unit, block, order, minutes,
  keyPoints[], examTraps[], sources[{chunkId,heading}], normFlags[{norm,issue,note,verified}]`.
- `# ` = títol de la classe.
- `## Targeta N` = una targeta (el text fins a la següent `##`/`#`).
- `## Preguntes` introdueix el bloc de preguntes.
- `### <qid>` = una pregunta: línia d'enunciat, 4 opcions `- X) ...`, `Correcta: <ltra>`
  i `Explicació: ...`.
- Les targetes es divideixen **per sentit** (no per longitud): una idea completa
  per targeta, llistes senceres amb la frase que les introdueix, sense tallar a
  mitja frase/parèntesi/decimal. Vegeu `pipeline/prompts/P4-lessons.md`.
- Tot en **català**. Fidelitat estricta a la guia; cites d'origen obligatòries.