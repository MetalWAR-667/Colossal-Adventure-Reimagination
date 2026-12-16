# CAR-LEGAL-001 â€” Relicencia del trabajo original a MIT

**Fecha:** 2026-12-16
**Estado:** `CLOSED / PASS`
**AutorizaciÃ³n humana:** Solicitud expresa del propietario (`MetalWAR`) para cambiar la licencia del trabajo original de `GPL-3.0-or-later` a **MIT License**, respetando intactas las licencias de Open Adventure y de terceros.

## Cambios realizados

1. **Licencias raÃ­z y Godot:**
   - [LICENSE](../../../LICENSE) sustituido por el texto canÃ³nico de **MIT License** (`Copyright (c) 2026 MetalWAR <metalwar_coder@proton.me>`).
   - [07_godot_open_adventure/LICENSE](../../../07_godot_open_adventure/LICENSE) actualizado a **MIT License** para el trabajo original del juego, manteniendo explÃ­cita la separaciÃ³n respecto a Open Adventure (`BSD-2-Clause`).
2. **DocumentaciÃ³n y gobernanza vigentes:**
   - Actualizados [NOTICE.md](../../../NOTICE.md), [AUTHORS.md](../../../AUTHORS.md), [AGENTS.md](../../../AGENTS.md), [README.md](../../../README.md), [07_godot_open_adventure/README.md](../../../07_godot_open_adventure/README.md), [07_godot_open_adventure/PROVENANCE.md](../../../07_godot_open_adventure/PROVENANCE.md), [GLOSSARY_ES.md](../../../03_reinterpretation/GLOSSARY_ES.md), [UNDERGROUND_VECTOR_ART_CONTRACT.md](../../../03_reinterpretation/UNDERGROUND_VECTOR_ART_CONTRACT.md) y [CURRENT_STATE.md](../../CURRENT_STATE.md).
   - Conservados sin alteraciÃ³n todos los documentos histÃ³ricos (`docs/`, `07_godot_open_adventure/reports/`, `project_state/changes/*/CHANGE.md` previos) y todas las atribuciones de terceros (`Open Adventure 2.5` `BSD-2-Clause`, documentos AsciiDoc `CC-BY-4.0`, `tapdiffer`/`tapview` `MIT-0`, `GUT 9.7.1` `MIT` + fuentes `SIL OFL 1.1`).
3. **Avisos en tiempo de ejecuciÃ³n y tests:**
   - Actualizados `help_footer` y `license_notice` en [ui.json](../../../07_godot_open_adventure/godot/data/l10n_es/ui.json) y [ui_en.json](../../../07_godot_open_adventure/godot/data/ui_en.json).
   - Actualizadas las aserciones de licencia en [run_tests.gd](../../../07_godot_open_adventure/godot/tests/run_tests.gd), [test_l10n_infrastructure.gd](../../../07_godot_open_adventure/godot/tests/test_l10n_infrastructure.gd) y [test_playtest_ch01.gd](../../../07_godot_open_adventure/godot/tests/test_playtest_ch01.gd).

## VerificaciÃ³n

- `powershell -ExecutionPolicy Bypass -File 07_godot_open_adventure\tools\verify.ps1 -Godot 07_godot_open_adventure\godot\Godot_v4.7.2-stable_win64_console.exe`: `ALL CHECKS PASSED`.
