# CAR-DOC-007 — Reconciliación final de documentación, licencias y exportación Web

**Fecha:** 2026-12-22
**Estado:** `CLOSED / PASS`
**Autorización humana:** Solicitud expresa del propietario (`MetalWAR`) para actualizar documentación, READMEs y licencias tras `CAR-PROD-002` y `CAR-UI-004` y generar la exportación Web final.

## Cambios realizados

1. [README.md](../../../README.md) y [07_godot_open_adventure/README.md](../../../07_godot_open_adventure/README.md): actualizados con el título definitivo (*La Cueva de la Lámpara de Latón* / *The Brass Lantern Cave*), los cortes `CAR-UI-002`–`004`, `CAR-PROD-002`, `CAR-BUILD-001`, el enlace a [THIRD_PARTY_NOTICES.md](../../../THIRD_PARTY_NOTICES.md), los conteos actuales de pruebas (`42` en `test_ui_ux.gd`, `66` en `test_boot_title_credits.gd`, `65` en `test_runtime_illustration.gd`) y el comando de exportación Web.
2. [07_godot_open_adventure/PROVENANCE.md](../../../07_godot_open_adventure/PROVENANCE.md), [07_godot_open_adventure/LICENSE](../../../07_godot_open_adventure/LICENSE) y [AUTHORS.md](../../../AUTHORS.md): reconciliados con la colaboración musical de **Grazia Pizzuto** (*Ruler of the Storm* y *Melody*, `CC BY-NC-SA 4.0`) y la preservación intacta de Open Adventure (`BSD-2-Clause`).
3. [CURRENT_STATE.md](../../CURRENT_STATE.md): actualizado al estado de cierre `CAR-DOC-007`.

## Verificación

- `git diff --check`: sin errores de espacios finales.
- `tools/finalize_cut.ps1 -CutId CAR-DOC-007`: verificación completa en verde (`verify.ps1`), commit local y sincronización con Drive.
- Exportación Web Release en `07_godot_open_adventure/godot/export/` regenerada con los últimos cambios.
