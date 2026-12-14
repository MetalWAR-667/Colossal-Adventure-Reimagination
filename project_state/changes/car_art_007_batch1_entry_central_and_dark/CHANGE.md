# CAR-ART-007 — Lote 1 de arte vectorial subterráneo (`CH_ENTRY` + `CH_CENTRAL` + `PITCH_DARK`)

**Estado:** `CLOSED / PASS` — fecha: 2026-12-14 (`TECHNICAL VERIFICATION COMPLETE / MANUAL_VALIDATION PENDING` para aceptación visual humana).
**Baseline:** `86caca655a7cb418ed95f03a9c03c3e5c3a81e5e`.

## Alcance

Primer lote de producción vectorial del subsuelo (`25` escenas en `07_godot_open_adventure/godot/data/vector_batch1/`), manteniendo intactos `LOC_START`, `vector_ch01/`, `build_ch01_vector_art.py`, `build_grate_variants.py` y `art_ch01.json`:

1. **Contrato y compilador compartido:**
   - Actualizado [UNDERGROUND_VECTOR_ART_CONTRACT.md](../../03_reinterpretation/UNDERGROUND_VECTOR_ART_CONTRACT.md) con las decisiones aprobadas (`PITCH_DARK`, 11 variaciones en `CAR-ART-010`, variantes de estado en `CAR-ART-011`) y la subpaleta `dark`.
   - Creado [underground_vector_common.py](../../07_godot_open_adventure/tools/underground_vector_common.py) con la paleta completa de Dirección C + subsuelo, primitivas de caverna, verificación BFS 4-conexa en Python y compilador `CAR-ART-002-experimental-v1`.
2. **25 escenas del Lote 1 ([build_art_batch1.py](../../07_godot_open_adventure/tools/build_art_batch1.py)):**
   - `PITCH_DARK` (escena común cuando el jugador está sin luz).
   - `CH_ENTRY` (10 escenas): `LOC_BELOWGRATE`, `LOC_COBBLE`, `LOC_DEBRIS`, `LOC_AWKWARD`, `LOC_BIRDCHAMBER`, `LOC_PITTOP`, `LOC_MISTHALL`, `LOC_EASTBANK`, `LOC_WESTBANK`, `LOC_NUGGET`.
   - `CH_CENTRAL` (14 escenas): `LOC_KINGHALL`, `LOC_WESTEND`, `LOC_EASTEND`, `LOC_EASTPIT`, `LOC_WESTPIT`, `LOC_FLOORHOLE`, `LOC_SOUTHSIDE`, `LOC_WESTSIDE`, `LOC_CROSSOVER`, `LOC_NARROW`, `LOC_GIANTROOM`, `LOC_CAVEIN`, `LOC_IMMENSE`, `LOC_WATERFALL`.
3. **Integración en runtime y verificación:**
   - Registradas las 25 escenas y `"dark_scene": "PITCH_DARK"` en [vector_manifest.json](../../07_godot_open_adventure/godot/data/vector_manifest.json).
   - Añadido soporte `dark_scene` en [illustration_view.gd](../../07_godot_open_adventure/godot/src/ui/illustration_view.gd) y [main.gd](../../07_godot_open_adventure/godot/src/ui/main.gd) (respetando la exención `not loc.is_forced()` de `interpreter.gd` para `LOC_SEWER`).
   - Añadida la suite [test_art_batch1.gd](../../07_godot_open_adventure/godot/tests/test_art_batch1.gd) (**682 checks**: identidad, duración `3,5 s`, cobertura 100 % de `CH_ENTRY`/`CH_CENTRAL`, paridad exacta área/hash/semilla BFS en Godot y conmutación `PITCH_DARK`) y `--check` en [verify.ps1](../../07_godot_open_adventure/tools/verify.ps1).

## Verificación

- `07_godot_open_adventure/tools/verify.ps1`: ejecutado íntegramente por `tools/finalize_cut.ps1` antes del commit local (`ALL CHECKS PASSED`).
