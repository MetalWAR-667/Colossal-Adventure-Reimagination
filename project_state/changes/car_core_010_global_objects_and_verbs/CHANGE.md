# CAR-CORE-010 — Objetos globales, inventario, presentación y verbos básicos

**Estado:** `CLOSED / PASS` — fecha: 2026-12-14.
**Baseline:** `a69859bb1840e43f5f3bbe68db3c04c0da066900`.

## Alcance

Primer corte de la serie para completar el 100 % de las salas y la lógica de
juego de Open Adventure:

1. **Presentación global de los 69 objetos (`interpreter.gd`):**
   - `_describe_current()` lista los objetos estructurales presentes además de
     los 8 de `CH_SURFACE`, respetando `STEPS` según dirección/posesión de
     `NUGGET`, `TAME_BEAR`, y ocultando `stashed_objects` en el repositorio
     cerrado hasta que se muevan (`_setup_repository()`).
   - `_do_inventory()` lista todos los objetos llevados (con respaldo en
     `_structural_inventory_label()`) y reporta `TAME_BEAR` aparte.
2. **Límite de inventario y líquidos (`game_state.gd`, `interpreter.gd`):**
   - `GameState.INVLIMIT = 7` aplicado en `_do_carry()`, junto con `MESSAG`
     (`REMOVE_MESSAGE`) y `WATER`/`OIL` con botella.
3. **Verbos básicos (`actions.c`):**
   - `FILL` ampliado a aceite (`OILY`) y `VASE` (`SHATTER_VASE`).
   - `DRINK` ampliado a botella (`EMPTY_BOTTLE`), arroyo (`DRINK_STREAM`) y
     sangre del dragón (`DRAGON_BLOODLESS`).
   - `EAT` consumiendo `FOOD` (`THANKS_DELICIOUS`) y rechazando criaturas
     (`LOST_APPETITE`).
   - `FIND`, `BRIEF`, `WASTE` y `QUIT` con confirmación (`REALLY_QUIT`) y
     cálculo `quitgame` (`_terminate_quit()`).
   - Serialización de `brief_mode`, `quit_pending` y `stashed_objects` en
     `SAVE`/`RESUME`.

## Verificación

- `07_godot_open_adventure/godot/tests/test_global_objects_and_verbs.gd`
  (31 checks) registrado en `07_godot_open_adventure/tools/verify.ps1`.
- `verify.ps1` completo ejecutado tras la última edición: `ALL CHECKS PASSED`.
