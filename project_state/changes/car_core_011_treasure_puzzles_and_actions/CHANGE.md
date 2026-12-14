# CAR-CORE-011 — Puzzles finales de tesoros y verbos restantes

**Estado:** `CLOSED / PASS` — fecha: 2026-12-14.
**Baseline:** `ff80a68f8c787318fa001033920d4de558ab0bb9`.

## Alcance

Segundo corte de la serie para completar la lógica de Open Adventure:

1. **`CLAM` / `OYSTER` → `PEARL` (`actions.c:lock`):**
   - `UNLOCK CLAM` con `TRIDENT` destruye `CLAM`, crea `OYSTER` en la sala y
     deposita `PEARL` en `LOC_CULDESAC`.
2. **`CHAIN` / `BEAR` (`actions.c:chain`, `_do_carry`):**
   - Movilidad dinámica para `BEAR` (`CONTENTED_BEAR`), `CHAIN` (`CHAIN_HEAP`),
     `RUG` (`RUG_FLOOR`) y `VASE` (`VASE_WHOLE`); `UNLOCK`/`LOCK CHAIN` con
     `KEYS` y mensajes específicos para objetos inamovibles.
3. **`URN` + `OIL` + `LIGHT` + `RUB` → `AMBER` + `CAVITY`:**
   - `FILL URN` con agua/aceite, `LIGHT`/`EXTINGUISH URN`, `RUB URN` generando
     `AMBER` (`AMBER_IN_ROCK`) y `CAVITY_FULL`, y liberación de `CAVITY` al
     coger gemas (`GSTONE`).
4. **`EMERALD` / `RUBY` + `CAVITY` + `RUG` + `FLY` → `LOC_LEDGE` → `SAPPH`:**
   - Elevar/posar `RUG` (`RUG_HOVER` / `RUG_FLOOR`) y verbo `FLY` entre
     `LOC_CLIFF` y `LOC_LEDGE`.
5. **`WAVE ROD` + `BIRD` → `JADE`:**
   - Aparición de `JADE` junto a `STEPS` (`LOC_PITTOP`) con `NECKLACE_FLY`.
6. **`VASE` / `PILLOW` / `BREAK` / `WAKE` / `READ OYSTER`:**
   - Caída de `VASE` con/sin `PILLOW` (`VASE_WHOLE` / `VASE_DROPPED`), `BREAK`
     (`VASE_BROKEN` y `MIRROR_BROKEN` en repositorio con `DWARVES_AWAKEN`),
     `WAKE DWARF` en repositorio (`PROD_DWARF` + `DWARVES_AWAKEN`), y lectura de
     `OYSTER` en repositorio (`CLUE_QUERY` → `clshnt` y `-10` puntos).
   - Exclusión de `VASE_DROPPED` junto a `VASE_BROKEN` del bonus `k - 2`.

## Verificación

- `07_godot_open_adventure/godot/tests/test_treasure_puzzles.gd` (40 checks)
  registrado en `07_godot_open_adventure/tools/verify.ps1`.
- `verify.ps1` completo ejecutado tras la última edición: `ALL CHECKS PASSED`.
