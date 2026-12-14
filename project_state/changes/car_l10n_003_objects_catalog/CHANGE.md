# CAR-L10N-003 — Localización completa del catálogo de 69 objetos

**Estado:** `CLOSED / PASS` — fecha: 2026-12-14.
**Baseline:** `e83dbafe1590c9bd027c2d9dab151a31ab891d94`.

## Alcance

Tercer corte de la serie de localización al español (`CAR-L10N-003`), completando al 100 % los **69 objetos reales** del juego (`CH_01`–`CH_11`, excluyendo el centinela `NO_OBJECT`) conforme a `03_reinterpretation/CREATIVE_BIBLE.md` y `03_reinterpretation/GLOSSARY_ES.md` (`GPL-3.0-or-later`, reinterpretación original):

1. **Catálogo completo en [objects.json](../../07_godot_open_adventure/godot/data/l10n_es/objects.json):**
   - Añadidos los **61 objetos pendientes** sobre los 8 existentes de `CH_01` (`69/69`).
   - Traducidas todas las etiquetas de inventario (`inventory`), descripciones por estado (`descriptions`), mensajes de cambio (`changes`, 16 objetos), textos legibles (`texts`, 7 objetos: tablilla, revista *Spelunker Today*, mensaje del segundo laberinto, máquina expendedora, barro `XYZZY`, nota, letreros) y sonidos (`sounds`, 8 objetos, preservando `%s` para `zzword` en `BIRD`).
   - Paridad exacta de longitud, índices vacíos (`""`) y placeholders respecto a `structural_world.json`.
2. **Pruebas y cobertura estricta:**
   - Actualizadas las aserciones de objetos en `test_global_objects_and_verbs.gd` y `test_upstream_axeorama.gd`.
   - Ampliado `test_l10n_infrastructure.gd` con validación 100 % de los 69 objetos (etiquetas, arrays, huecos vacíos y placeholders) y pruebas jugables en español (`COGER JAULA`, `COGER VARA`, `INVENTARIO`, `LEER REVISTA`, `ESCUCHAR` con `zzword`, `LEER TABLILLA` y conmutación `IDIOMA EN`).

## Verificación

- `07_godot_open_adventure/tools/verify.ps1`: ejecutado íntegramente por `tools/finalize_cut.ps1` antes del commit local (`ALL CHECKS PASSED`).
