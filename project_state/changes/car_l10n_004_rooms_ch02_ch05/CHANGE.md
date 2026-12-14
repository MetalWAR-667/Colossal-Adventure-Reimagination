# CAR-L10N-004 — Localización de las 80 salas de CH_02 a CH_05

**Estado:** `CLOSED / PASS` — fecha: 2026-12-14.
**Baseline:** `ab3bba04097ca01188c705c6c0166badd72139a1`.

## Alcance

Cuarto corte de la serie de localización al español (`CAR-L10N-004`), completando las **80 salas** de los capítulos `CH_ENTRY` (12), `CH_CENTRAL` (18), `CH_MAZE_ALIKE` (33) y `CH_BEDQUILT` (17) conforme a `03_reinterpretation/CREATIVE_BIBLE.md` y `03_reinterpretation/GLOSSARY_ES.md` (`GPL-3.0-or-later`, reinterpretación original):

1. **Salas en [locations.json](../../07_godot_open_adventure/godot/data/l10n_es/locations.json):**
   - Añadidas las 80 salas sobre las 13 existentes de `CH_01` (`93` entradas totales), conservando `XYZZY` en `LOC_DEBRIS`, `FEE FIE FOE FOO` en `LOC_GIANTROOM`, la nota de los escalones en `LOC_NUGGET`, el paso hueco en `LOC_BUILDING1`, la uniformidad deliberada de las 14 `LOC_ALIKE*` y los 12 callejones sin salida, además de `LOC_FOOF1`.
2. **Pruebas y cobertura estricta:**
   - Actualizadas las aserciones de descripciones de `LOC_FOOF1`, `LOC_BELOWGRATE`, `LOC_DEBRIS`, `LOC_CRACK` y `LOC_PITTOP` en `run_tests.gd`, `test_cave_mouth_pilot.gd` y `test_hall_of_mists_vestibule.gd`.
   - Ampliado `test_l10n_infrastructure.gd` con validación 100 % de las 80 salas de `CH_02`–`CH_05`, preservación de palabras mágicas, igualdad de `LOC_ALIKE1..14` y conmutación `ES`/`EN`.

## Verificación

- `07_godot_open_adventure/tools/verify.ps1`: ejecutado íntegramente por `tools/finalize_cut.ps1` antes del commit local (`ALL CHECKS PASSED`).
