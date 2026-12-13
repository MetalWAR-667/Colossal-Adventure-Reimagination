# CAR-CORE-004 — Preprocesador, despacho de acciones y primer oráculo

**Estado:** `CLOSED / PASS` — cierre técnico. Fecha: 2026-12-13.
**Baseline:** `f37f63bf3a9576deaf476fc7b5d7902f27f0da2d`.

## Alcance y fuentes

Corte de implementación del motor: ordenación documental, `preprocess_command`
del original, refactor del despacho de acciones y primer test-oráculo portado
del upstream. La autoridad de datos sigue siendo el YAML de Open Adventure; no
se inventaron mensajes, condiciones ni texto (se reutilizaron las claves
existentes del YAML y de `l10n_es.json`).

## Cambios

### T1 — Ordenación documental
- `project_state/CURRENT_STATE.md`: la reserva de CH_03 pasa a
  `CAR-CORE-005 / R1` (elimina el "requiere id nuevo").
- `07_godot_open_adventure/README.md`: la tabla «Frontier de capítulo» deja de
  listar `LOC_FOOF1` (habilitado en R5C); pasa de cuatro a tres reglas.

### T2 — `preprocess_command`
- `command_parser.gd`: tokenizador público + `classify(stem)`.
- `world_data.gd`: `find_object_id_by_word(stem)` y
  `get_structural_object_locations(object_id)` (resolución sin mutar el dataset).
- `interpreter.gd::_preprocess_command`: porta `main.c:preprocess_command`
  (~1098-1185): `enter water/stream` → FEET_WET/WHERE_QUERY y re-lectura;
  reorden `<objeto> <verbo>` → `<verbo> <objeto>`; `grate` solo → motion
  (DEPRESSION en LOC_START/VALLEY/SLIT, ENTRANCE en COBBLE/DEBRIS/AWKWARD/
  BIRDCHAMBER/PITTOP); `water/oil plant/door` → `pour`; `cage bird` → `carry bird`.

### T3 — Refactor del despacho de acciones
- `interpreter.gd::_build_action_handlers` construye un `Dictionary` de
  acción → `Callable`; `_handle_action` lo consulta y, para una acción
  reconocida por el vocabulario del YAML sin handler, devuelve el fallback
  controlado (`world.action_message` → `CANT_APPLY`). El comportamiento de cada
  handler existente es idéntico al `switch` anterior.

### T4 — Primer test-oráculo del upstream
- `tests/test_upstream_death_jump.gd` (32 checks): reproduce la secuencia de
  `codigo_fuente_open_adventure/tests/death-jump.log` contra el intérprete y
  verifica locations/estados/claves de mensaje contra el `.chk`.
- `tests/test_preprocess_command.gd` (14 checks) y
  `tests/test_action_dispatch.gd` (6 checks): cobertura focalizada de T2 y T3.

## Verificación y límites

- `verify.ps1`: ALL CHECKS PASSED (fases 1-7); `run_tests.gd` sigue en 557
  checks sin regresión; nuevos 14 + 6 + 32 = 52 checks en verde.
- Test-first: los tests nuevos se escribieron antes; los fallos iniciales (stem
  `STREA` de "stream", placeholder `TAKEN`, aridad de `Callable`) se corrigieron
  en el parser/clasificador y en los wrappers del despacho.
- Sin cambios en JSON generados, YAML, scripts Python ni pipeline vectorial.

## Límite del oráculo (divergencia de datos, no de este corte)

El `.chk` de `death-jump` espera que `JUMP` en `LOC_EASTBANK` sea letal, pero el
dataset generado actual hace de ese `JUMP` un `speak` sin muerte. El test
oráculo cubre el tramo anterior a `jump` y verifica que el motor sigue siendo
jugable. La divergencia de datos se deja documentada para un corte futuro de
fidelidad de datos (no se modifica JSON en este corte).

## Pendientes observados, fuera de este corte

- Reconciliar la semántica letal de `JUMP` en `LOC_EASTBANK` contra el YAML/C
  original (divergencia de datos detectada por el oráculo).
- La tabla «Frontier de capítulo» conserva la fila `LOC_BELOWGRATE` (también
  habilitado desde R5A/R5B/R7); conviene revisarla en un corte documental.
