# CAR-L10N-001 — Infraestructura modular de localización, modo bilingüe ES/EN, parser en español y glosario canónico

**Estado:** `CLOSED / PASS` — fecha: 2026-12-14.
**Baseline:** `c4fbf78f9fc08ba3c9cadaa99923052ade22c5ac`.

## Alcance

Primer corte de la serie de localización al español (`CAR-L10N-001`), centrado en arquitectura, hooks de motor, parser bilingüe y glosario canónico (sin traducir todavía las 190 cadenas de sistema, 61 objetos ni 151 salas pendientes de `CH_02`–`CH_11`):

1. **Glosario canónico (`03_reinterpretation/GLOSSARY_ES.md`):**
   - Fija las reglas de voz (2.ª persona presente, humor contenido que nunca oculta pistas), la preservación intacta de las palabras mágicas (`XYZZY`, `PLUGH`, `PLOVER`, `FEE FIE FOE FOO`, `Z'ZZZ`) y la tabla única de nombres y stems para los **69 objetos reales**, verbos de movimiento/acción y regiones (`CH_01`–`CH_11`).
2. **Estructura modular bajo `07_godot_open_adventure/godot/data/l10n_es/`:**
   - Migración literal de los textos existentes de `CH_01` a `meta.json`, `ui.json`, `messages.json`, `objects.json`, `locations.json` y `parser_es.json`.
   - Creación de `07_godot_open_adventure/godot/data/ui_en.json` y conversión de `07_godot_open_adventure/godot/data/l10n_es.json` en un stub de redirección retrocompatible hacia `res://data/l10n_es`.
3. **Soporte bilingüe `ES` / `EN` y hooks en `WorldData`, `Interpreter` y `main.gd`:**
   - `WorldData.set_locale("es" | "en")` y órdenes en juego `IDIOMA` / `IDIOMA ES` / `IDIOMA EN` (además de `MAPA`, `LICENCIAS` / `ACERCA`), refrescando título y subtítulo en `main.gd`.
   - Hooks completos en `WorldData` e `Interpreter` para objetos estructurales (`descriptions`, `changes`, `texts`, `sounds`, `inventory`), `HINTS`, `obituaries`, `TURN_THRESHOLDS`, `classes` y respuestas `SÍ`/`NO`.
4. **Parser bilingüe (`CommandParser`):**
   - Plegado de diacríticos españoles (`á/é/í/ó/ú/ü/ñ/ç`) y limpieza de `¡` y `¿` en `tokenize()`.
   - Carga de sinónimos españoles de movimiento, acción y los 69 objetos desde `parser_es.json` sin colisiones con stems ingleses (`NO` se mantiene como `ACTION: NO`; `ENTRA` conserva `ENTRANCE`).

## Verificación

- `07_godot_open_adventure/godot/tests/test_l10n_infrastructure.gd` (553 checks tras añadir las comprobaciones del stub de redirección): verifica carga modular, redirección de `l10n_es.json`, conmutación `es`/`en`, hooks estructurales y de sistema, plegado de tildes, cero colisiones de stems en `parser_es.json`, cobertura de los 69 objetos, partida en español hasta `LOC_BELOWGRATE`, confirmación `SÍ`/`NO` y preservación de placeholders (`%d`, `%s`, `%S`, `%V`, `{...}`).
- `07_godot_open_adventure/godot/tests/run_tests.gd`: actualizada la aserción heredada de `AYUDA` (`Command.Kind.ACTION` -> `HELP`).
- `07_godot_open_adventure/tools/verify.ps1`: ejecutado íntegramente por `tools/finalize_cut.ps1` antes del commit local.
