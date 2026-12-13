# CAR-DOC-004 — Guía Maestra de Capítulos CH_02–CH_11

**Estado:** `CLOSED / PASS` — cierre documental. Fecha: 2026-12-13.
**Baseline:** `24c5da5ee31a59a49168ebde2556770578652fcf`.

## Alcance y fuentes

Corte puramente documental/analítico. No modifica código Godot ni JSON
generados. Se extrajo del YAML histórico, del C original y de los manifiestos
canónicos una guía de referencia por capítulo (CH_02–CH_11) para los próximos
cortes de motor. La autoridad de datos sigue siendo el YAML de Open Adventure
(`06_reconstruccion_drawio/Open_Adventure.yaml`); no se inventaron conexiones,
condiciones, objetos ni textos, y las incertidumbres se declaran explícitamente.

La extracción se realizó con tres exploraciones read-only independientes
(CH_02–04, CH_05–07, CH_08–11) contra el YAML, `main.c`/`actions.c`/`score.c`,
`structural_world.json` y `canonical_inventory/`.

## Cambios

- `02_archaeology/CHAPTERS_02_11_WALKTHROUGH_GUIDE.md` (nuevo): guía maestra
  con, por capítulo (CH_02–CH_11), cuatro secciones: alcance espacial
  (locations y puntos de entrada/salida), objetos y tesoros, puzles y bloqueos
  lógicos con su resolución exacta según el código original (serpiente, dragón,
  puente del trol, planta, oso, batería, cierre de la cueva, Witt's End, `pct`
  aleatorio), y sistemas transversales necesarios en `src/core/`.
- Sección de oráculos de regresión: documenta los walkthrough/logs del upstream
  (`codigo_fuente_open_adventure/tests/`, 108 `.chk` + 107 `.log`, `make check`,
  `make testlist`, `make buildchecks`, `make coverage`, `coverage_dungeon.py`)
  y su uso como oráculo para los próximos cortes de motor.
- `project_state/CURRENT_STATE.md`: registro del corte.

## Verificación y límites

- `git diff --check`: PASS.
- La guía se contrastó contra el YAML, el C y los manifiestos canónicos mediante
  tres exploraciones read-only independientes; cada afirmación lleva referencia
  `path:line` o se marca como inferida.
- No se repitió la suite Godot ni el exportador: el corte no modifica código,
  JSON, YAML ni scripts Python.
- Incertidumbres declaradas en la guía: `game.chloc`/`game.chloc2` del pirata,
  visibilidad de `PLANT2`, ubicación de `OBJ_26`, reconocimiento de sinónimos
  de movimiento, y la ausencia de mecánica de "depósito" en el repositorio
  (los tesoros puntúan en `LOC_BUILDING`; el endgame ocurre en `LOC_NE`).

## Pendientes observados, fuera de este corte

- La guía consolida 13 mecánicas globales del original aún no implementadas en
  `interpreter.gd` (enanos, pirata, hacha/combate, `pct`, `nodwarves`,
  `preprocess_command`, special travel 3, palabra mágica dinámica `Z'ZZZ`,
  `closecheck`, `croak` completo, scoring completo, máquina expendedora,
  `SAYS_PLUGH`). Cada una requerirá su propio corte de implementación.
- La tabla «Frontier de capítulo» del README del capítulo sigue pendiente de
  reconciliación (señalada en CAR-CORE-003).
