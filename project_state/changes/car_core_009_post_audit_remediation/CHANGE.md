# CAR-CORE-009-POST — Remediación de auditoría sobre CAR-CORE-009

**Estado:** `CLOSED / PASS` — fecha: 2026-12-14.
**Baseline:** `2dd1a8e9fff628f0179242265437ee34e65b5de0`.

## Alcance y hallazgos remediados

Corte acotado para resolver los seis hallazgos (`AUD-001` a `AUD-006`) de la
auditoría técnica realizada sobre `2dd1a8e`:

1. **`AUD-001` (`ROD` vs `ROD2`):** `WorldData.find_object_ids_by_word()` y
   `Interpreter._resolve_object_id(stem, prefer_uncarried)` desambiguan por
   presencia en sala/inventario, permitiendo ejecutar `sw` → `take rod` (`ROD2`) →
   `ne` → `drop rod` → `sw` → `blast` en `LOC_NE`/`LOC_SW`.
2. **`AUD-002` (descubrimiento y `closecheck`):** `_describe_current()` marca
   los tesoros vistos con `_mark_found()` y activa `seenbigwords` al ver `EGGS`.
3. **`AUD-003` (`SAVE`/`RESUME`):** `_raw_filename_arg()` conserva los puntos
   del nombre de archivo, `_save_path_for()` normaliza a minúsculas (eliminando
   el `Case mismatch` de Godot), y `state.saved += 5` se aplica antes de
   `_serialize_state()` para persistir tras `RESUME`.
4. **`AUD-004` (`panic`, `bigwords`, `croak`, `VASE_BROKEN`):**
   - `_execute_move()` y `_do_lock()` aplican `EXIT_CLOSED`, `state.panic = true`
     y `state.clock2 = PANICTIME` durante `cave_closing`.
   - `_do_wave()` respeta `cave_closing` y `closed` (`DWARVES_AWAKEN` + fin de
     partida); `_drop_bird()` termina la partida en `DWARVES_AWAKEN`.
   - `submit()` decae `state.foobar` entre turnos; `_do_bigword()` restaura
     `TROLL` a `TROLL_PAIDONCE` al devolver `EGGS` si procede.
   - `croak` (`_consume_death_pending`, `_answer_reincarnation`) emite
     `_terminate_endgame()` al terminar por cierre, rechazo o límite de vidas.
   - `_score_detail()` excluye `VASE_BROKEN`, `RUG_DRAGON` y `CHAINING_BEAR` del
     bonus de depósito `k - 2`.
5. **`AUD-005` (documentación):** reconciliación de `README.md`,
   `07_godot_open_adventure/README.md` (eliminando `## Licencias` duplicada) y
   `project_state/CURRENT_STATE.md`.
6. **`AUD-006` (`verify.ps1`):** registro de `test_action_dispatch.gd`,
   `test_preprocess_command.gd` y `test_oa_rng_bitexact.gd` en la fase 3.

## Verificación

- `07_godot_open_adventure/tools/verify.ps1`: `ALL CHECKS PASSED` (7/7 fases,
  sin `WARNING: Case mismatch` en `test_save_resume.gd`).
- Suites ampliadas/reconciliadas: `test_death_reincarnation.gd` (34 checks),
  `test_upstream_endgame_blast.gd` (37 checks), `test_save_resume.gd` (24 checks),
  más las 3 suites registradas (`test_action_dispatch.gd` 6,
  `test_preprocess_command.gd` 14, `test_oa_rng_bitexact.gd` 44) y
  `run_tests.gd` (1.522 checks).

## Pendientes declarados fuera de corte

- Puzzles secundarios de tesoros (`CLAM`/`OYSTER` `PEARL`, `RUB URN` `AMBER`,
  `JADE`, `FLY`/`LOC_LEDGE` `SAPPH`, `UNLOCK CHAIN`).
- Disparadores en runtime para `hints_used`, `novice` y `clshnt`.
- Sonido, ilustraciones y localización española de capítulos posteriores a CH_01.
