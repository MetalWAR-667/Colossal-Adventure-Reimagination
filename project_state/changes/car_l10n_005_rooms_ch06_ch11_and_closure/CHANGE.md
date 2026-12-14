# CAR-L10N-005 — Localización de las 71 salas de CH_06 a CH_11, cobertura 100 % y cierre en español

**Estado:** `CLOSED / PASS` — fecha: 2026-12-14.
**Baseline:** `13d858095ab2f90c13a94f6f41d2ca9330ff83b0`.

## Alcance

Quinto y último corte de la serie de localización al español (`CAR-L10N-005`), completando el 100 % de las **185 salas** del juego conforme a `03_reinterpretation/CREATIVE_BIBLE.md` y `03_reinterpretation/GLOSSARY_ES.md` (`GPL-3.0-or-later`, reinterpretación original):

1. **71 salas finales en [locations.json](../../07_godot_open_adventure/godot/data/l10n_es/locations.json):**
   - Añadidos los capítulos `CH_ORIENTAL_PLOVER` (12), `CH_RESERVOIR` (12), `CH_REPOSITORY` (13), `CH_WITT_DIFFERENT` (18), `CH_Y2_WINDOWS` (9) y `CH_SPECIAL` (7), alcanzando **164 entradas** que cubren las **185 salas** (`LOC_FOREST` cubre las 22 celdas de bosque).
   - Preservadas las **11 variantes únicas** de `LOC_DIFFERENT1..11`, la orientación derecha/izquierda en `LOC_WINDOW1`/`LOC_WINDOW2`, `Y2`, `[Constructora Witt]`, los avisos del repositario y `LOC_FOOF3`/`LOC_FOOF5`/`LOC_FOOF6`.
2. **Cobertura estricta 100 % y recorrido jugable en español (`test_l10n_infrastructure.gd`):**
   - Verificación automática sobre el 100 % de las **185 salas**, **69 objetos**, **211 mensajes**, **57 acciones**, **10 pistas**, **3 obituarios** y **4 umbrales de turno** (sin ningún fallback silencioso al inglés en modo `es`).
   - Recorrido jugable íntegro en castellano desde `LOC_START` hasta `LOC_KINGHALL`, capturando la jaula, la vara y el pájaro para ahuyentar a la serpiente (`SNAKE_CHASED`), consultando `PUNTOS` y probando `XYZZY`.

## Verificación

- `07_godot_open_adventure/tools/verify.ps1`: ejecutado íntegramente por `tools/finalize_cut.ps1` antes del commit local (`ALL CHECKS PASSED`).
