# CAR-ART-006 — Manifiesto vectorial de datos, resolvedor genérico de estados y contrato del subsuelo

**Estado:** `CLOSED / PASS` — fecha: 2026-12-14.
**Baseline:** `af719011a40ada68709a2a057a2f57cb9794bb0f`.

## Alcance

Preparación técnica y contractual previa a la producción en lote de ilustraciones para `CH_02`–`CH_11` (sin añadir todavía ilustraciones de salas nuevas):

1. **Contrato del subsuelo ([UNDERGROUND_VECTOR_ART_CONTRACT.md](../../03_reinterpretation/UNDERGROUND_VECTOR_ART_CONTRACT.md)):**
   - Extiende `03_reinterpretation/CH01_VECTOR_ART_CONTRACT.md` bajo la **Dirección C — Línea solar** (mismo lienzo `736 × 400`, formato `CAR-ART-002-experimental-v1`, tintas, grosores, BFS por región y raster determinista).
   - Define 8 subpaletas subterráneas (roca cavernosa, piedra anaranjada, niebla/abismos, cristal/espejos, resplandor verde Plover, agua/embalse, volcán/lava/azufre y madera/hierro), documenta el presupuesto auditado (`162` salas estables, `131` pendientes / `104` descripciones únicas en `CH_02`–`CH_11`, `21` transitorias/letales, `2` nulas) y fija el esquema del manifiesto.
2. **Manifiesto y resolvedor genérico ([vector_manifest.json](../../07_godot_open_adventure/godot/data/vector_manifest.json), [illustration_view.gd](../../07_godot_open_adventure/godot/src/ui/illustration_view.gd), [main.gd](../../07_godot_open_adventure/godot/src/ui/main.gd)):**
   - Sustituye los `if/elif` hardcoded por `scenes`, `aliases`, `prefix_aliases` y `state_bindings` cargados desde `res://data/vector_manifest.json`, con `resolve_visual_state()` y `resolve_scene_id()` genéricos (preservando `PROGRESSIVE_SOURCES` y compatibilidad con las pruebas de `CH_01`).
3. **Suite de verificación ([test_vector_manifest.gd](../../07_godot_open_adventure/godot/tests/test_vector_manifest.gd)):**
   - Registrada en `07_godot_open_adventure/tools/verify.ps1`: valida el esquema del manifiesto, existencia e identidad de las 12 piezas `CH_01`, resolución de alias, `state_bindings` de `GRATE`, extensibilidad con datos sintéticos (`LOC_ALIKE7`, `FISSURE`) y fallback heredado.

## Verificación

- `07_godot_open_adventure/tools/verify.ps1`: ejecutado íntegramente por `tools/finalize_cut.ps1` antes del commit local (`ALL CHECKS PASSED`).
