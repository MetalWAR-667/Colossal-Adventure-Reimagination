# CAR-BUILD-001 — Preset de exportación Web (itch.io)

**Fecha:** 2026-12-18
**Estado:** `CLOSED / PASS`
**Autorización humana:** Solicitud y validación del propietario (`MetalWAR`) tras exportar, subir y probar la build Web en itch.io.

## Cambios realizados

1. **Preset Web single-threaded ([export_presets.cfg](../../../07_godot_open_adventure/godot/export_presets.cfg)):**
   - Añadido `[preset.1]` `Web` con `variant/thread_support=false` (apto para itch.io y servidores HTTP sin cabeceras COOP/COEP).
   - Configurados `include_filter="*.json"`, `exclude_filter="tests/*,addons/gut/*,tools/*,captures/*,*.md"` y `export_path="export/index.html"`.
2. **Exclusión de artefactos generados ([.gitignore](../../../.gitignore)):**
   - Añadido `/07_godot_open_adventure/godot/export/` para no versionar binarios HTML/WASM/PCK generados localmente.

## Verificación

- Exportación Release Web con Godot 4.7.2: `index.pck` (`5,12 MB`), `index.wasm` (`37,68 MB`), `index.js` (`0,27 MB`).
- Subida y prueba funcional confirmadas por el propietario en itch.io.
- `powershell -ExecutionPolicy Bypass -File 07_godot_open_adventure\tools\verify.ps1`: ejecutado por `finalize_cut.ps1` (`ALL CHECKS PASSED`).
