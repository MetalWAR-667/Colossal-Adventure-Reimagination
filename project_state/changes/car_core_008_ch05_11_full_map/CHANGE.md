# CAR-CORE-008 — Mapa completo CH_05–CH_11 + puzles + BIRD_CAGED

**Estado:** `CLOSED / PASS` — cierre técnico. Fecha: 2026-12-14.
**Baseline:** `6358a05f04f42ed5e48c8f0ace6ef51eb69eb4ec`.

## Alcance y fuentes

Corte de implementación: habilitación completa del mapa (CH_05–CH_11), puzles e
interacciones de esos capítulos, y reconciliación de `BIRD_CAGED`. Autoridad de
datos: YAML de Open Adventure; sin inventar mensajes, condiciones ni texto.

## Cambios

### T1 — Mapa completo
- `world_data.gd`: 88 locations de CH_05–CH_11 agregadas a
  `AUTHORIZED_ADDITIONAL_LOCATIONS`. Mundo jugable 97 → 185 (0 inertes).
- Tests de aislamiento/frontera actualizados a 185/0 sin debilitar el invariante.
- `README.md`: la tabla «Frontier de capítulo» se reemplaza por «Cobertura del
  mapa» (no quedan fronteras: las 185 locations son jugables).

### T2 — Interacciones de CH_05–CH_11
- `interpreter.gd` + `game_state.gd`:
  - `BIRD_CAGED` en `_do_carry()` (acoplamiento pájaro-jaula, `vcarry()`).
  - Dragón: `ATTACK` a manos desnudas + liberación de la alfombra
    (`attack_pending` + confirmación).
  - Planta/habichuela: ciclo `WATER`/`OIL` (`THIRSTY→BELLOWING→GROWN`) para trepar.
  - Puerta oxidada: `OIL` la desoxida (`_do_pour` reescrito).
  - Grieta: `WAVE` rod conmuta el puente de cristal.
  - Pie de conejo: ascenso al acantilado; Witt's End: bonus de la revista.

### T3 — Tests-oráculo
- 6 nuevos: `test_upstream_barehands.gd` (dragón), `footslip.gd` (pie de
  conejo), `wittsend.gd` (revista), `plant_door.gd` (planta+puerta),
  `fissure.gd` (vara/puente), `bird_cage.gd` (BIRD_CAGED).
- `verify.ps1` registra los seis.

## Verificación y límites

- `verify.ps1`: ALL CHECKS PASSED (7/7); `run_tests.gd` 1522 checks.
- **La divergencia `JUMP` en `LOC_EASTBANK` quedó resuelta de forma natural** al
  habilitar CH_SPECIAL (`LOC_NOMAKE` ahora jugable): el salto sobre la grieta sin
  puente resuelve a `LOC_NOMAKE` (muerte), coincidiendo con `death-jump.chk`.
  Sin cambios en datos estructurales.

## Pendientes observados, fuera de este corte

- Sin fronteras pendientes: el mapa completo (185 locations) está habilitado.
- El scoring de endgame y los sistemas de actores avanzados (dwarves en salas
  profundas, cierre de la cueva) siguen pendientes de cortes específicos.
