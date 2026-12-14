# CAR-CORE-012 — Sistema de pistas, modo `novice` y replay íntegro `endgame428.log`

**Estado:** `CLOSED / PASS` — fecha: 2026-12-14.
**Baseline:** `874119e803456568634678a8c56ac1076ace739c`.

## Alcance

Tercer y último corte de la serie para completar el 100 % de las salas y la lógica de juego de Open Adventure:

1. **Sistema de pistas (`main.c:checkhints`) y `novice`:**
   - Implementadas las 10 pistas del YAML (`CAVE`, `BIRD`, `SNAKE`, `MAZE`, `DARK`, `WITT`, `CLIFF`, `WOODS`, `OGRE`, `JADE`) con `hint_lc`, `hint_pending`, `hint_stage`, `blooded`, `old_obj`, `_check_hints()`, `_answer_hint()` y `_room_has_visible_objects()` en `07_godot_open_adventure/godot/src/core/interpreter.gd` y `07_godot_open_adventure/godot/src/core/game_state.gd`.
   - Implementado `apply_instructions_answer()` (`novice = true`, `lamp_energy = 1000`, `-5` puntos) y serialización completa en `_serialize_state()` / `_deserialize_state()`.
2. **Paridad exacta con `main.c` / `actions.c` / `init.c` / `misc.c`:**
   - Despacho directo de `zzword` (`submit`) y generación bit-exacta de 5 extracciones LCG (`misc.c:757-760`; semilla `1838473132` → `H'CFL`).
   - Derrota del `OGRE` en `_do_attack()` (`actions.c:140-157`), captura de líquido cuando `BOTTLE` ya está en el suelo (`actions.c:370-384`), sonidos de objetos y palabra secreta de `BIRD` en `_do_listen()` (`actions.c:959-996`), y preservación de `AXE` en `_feed_bear()` (`actions.c:730-738`).
   - Regla histórica del 5 % en `dflag == 1 -> 2` (`main.c:347`), consumo de `PCT(100)` en `no_dwarves` (`make_dungeon.py:519-520`, `main.c:721-722`), `rng.randrange(7)` al lanzar el hacha (`actions.c:1321`), inicialización `oldloc = "LOC_NOWHERE"` y comprobación `has_long_description` en `_is_forced_structural` (`init.c:38-51`), y ejecución de `_dwarfmove()` en `GO_MOVE`/`GO_TERMINATE`/`DWARF_BLOCK`/`SPEAK`/`LOOK`/`_do_fly` (`main.c:1215-1230`, `actions.c:893`).

## Verificación

- `07_godot_open_adventure/godot/tests/test_hints_and_full_endgame428.gd` (17 checks): verifica `checkhints` (`CAVE` hint 0, coste `-2` y extensión de lámpara), `novice` (`-5` puntos y `lamp_energy = 1000`), `zzword == "H'CFL"`, y la reproducción de principio a fin de los **469 comandos** de `codigo_fuente_open_adventure/tests/endgame428.log`, cerrando la cueva de forma natural y alcanzando **`428/430`** con `BONUS_VICTORY` y `VICTORY_MESSAGE`.
- Ajuste de fixtures aislados en `test_upstream_dwarf.gd` (11/11), `test_upstream_pirate.gd` (8/8), `test_upstream_axeorama.gd` (6/6), `test_upstream_wittsend.gd` (6/6) y `test_upstream_plant_door.gd` (9/9).
- Verificación cruzada adicional observada sobre los oráculos upstream completos: `dwarf.log` (57/57 → `81/430`), `axeorama.log` (111/111 → `109/430`) y `win430.log` (351/351 → `430/430`, `BONUS_VICTORY`).
- `07_godot_open_adventure/tools/verify.ps1` completo ejecutado tras la última edición: `ALL CHECKS PASSED`.
