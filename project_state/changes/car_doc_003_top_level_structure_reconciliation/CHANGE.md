# CAR-DOC-003 — Top-Level Structure Reconciliation

**Estado:** `CLOSED / PASS` — cierre documental. Fecha: 2026-12-11.
**Baseline:** `75d7a8f99b3165e7db9c23448fd915c90f92a9de`.

## Alcance y fuentes

Se actualizó exclusivamente la tabla de estructura del README público de la
raíz para que coincida con los directorios de primer nivel realmente
versionados. La reconciliación parte del inventario de Git
(`git ls-files`) y contrasta la tabla con el árbol real.

Este registro documenta el corte. No modifica el estado operativo del
proyecto, no sustituye los informes técnicos de los cortes citados y no
reinterpreta ninguna fuente histórica.

## Cambios

La tabla `## Estructura` documentaba 11 directorios sobre 14 existentes.
Se añadieron las tres filas que faltaban:

- `08_Design_notes/` — registro de fricciones de diseño observadas y su
  decisión asociada (`08_Design_notes/frictions.md`).
- `project_state/` — estado actual del proyecto, registro de cortes cerrados
  e informes por cambio.
- `tools/` — finalizador de cortes locales y sus verificaciones
  (`tools/finalize_cut.ps1`).

Las filas existentes no se modificaron. La tabla conserva su orden: primero
los directorios numerados (`00_` a `08_`) y después los nombrados en orden
alfabético (`codigo_fuente_open_adventure/`, `contracts/`, `docs/`,
`project_state/`, `tools/`).

`project_state/` no aparecía en el mapa documental pese a ser el directorio
donde se registra el estado del proyecto y los cortes cerrados; `tools/`
tampoco figuraba aunque `AGENTS.md` describe su uso. La omisión se corrige en
el README, no en `AGENTS.md`, que ya estaba completo.

No se renombró, movió ni eliminó ningún directorio o archivo.

## Verificación y límites

- `git diff --check`: PASS.
- La tabla contiene ahora 14 filas, una por directorio de primer nivel
  versionado; la comprobación se hizo contra la salida de `git ls-files`.
- `tools/finalize_cut.ps1` no ejecutó el exportador ni `verify.ps1`: el corte
  no toca `07_godot_open_adventure/godot/(src|data|tests)/` ni
  `06_reconstruccion_drawio/Open_Adventure.yaml`, que son las condiciones que
  activan esas verificaciones.
- Sin cambios en código, pruebas, recursos, manifiesto, datos canónicos ni
  estado operativo.
- Finalización mediante CAR-AUTO-001 con inventario explícito; commit local y
  sincronización a Drive. **NO PUSH.**

## Pendientes observados, fuera de este corte

Sin cambios por no pertenecer al alcance autorizado:

- `project_state/CURRENT_STATE.md` no registra todavía este corte.
- Siguen versionados artefactos generados marcados como no editables a mano
  (`07_godot_open_adventure/godot/data/chapter_01_surface.json` y otros). Es
  intencional para el modo `--check`, pero conviene señalarlo en el README del
  capítulo.
- Coexisten `contracts/` (roles) y `project_state/contracts/` (contrato
  estructural congelado) con nombres similares y contenidos disjuntos.
