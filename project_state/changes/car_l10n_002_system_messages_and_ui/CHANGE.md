# CAR-L10N-002 — Mensajes del sistema, acciones por defecto, pistas, obituarios, umbrales de turno y UI completa

**Estado:** `CLOSED / PASS` — fecha: 2026-12-14.
**Baseline:** `5fc9b2c88f5dd463c532207447cbca7888aaef69`.

## Alcance

Segundo corte de la serie de localización al español (`CAR-L10N-002`), completando al 100 % la voz del motor, las pistas, los obituarios, los umbrales de turno y la interfaz de juego completo (`CH_01`–`CH_11`):

1. **Mensajes y sistema en [messages.json](../../07_godot_open_adventure/godot/data/l10n_es/messages.json):**
   - Redacción original en español (2.ª persona presente, `GPL-3.0-or-later`, conforme a `03_reinterpretation/CREATIVE_BIBLE.md` y `03_reinterpretation/GLOSSARY_ES.md`) de los **190** `arbitrary_messages` pendientes (`211/211`) y los **16** mensajes por defecto de acciones pendientes (`57/57`, preservando `NO_MESSAGE` como centinela en `NOTHING`/`SAY` y todos los placeholders `%d`, `%s`, `%S`, `%V`).
   - Redacción en español de las **10 pistas** (`HINTS`), los **3 obituarios** (`obituaries`, conservando la broma del humo naranja) y los **4 umbrales de turno** (`350`, `500`, `1000`, `2500`).
2. **Interfaz completa en [ui.json](../../07_godot_open_adventure/godot/data/l10n_es/ui.json) y [meta.json](../../07_godot_open_adventure/godot/data/l10n_es/meta.json):**
   - Actualizados título, subtítulo, bienvenida, ayuda bilingüe (`ES`/`EN`), mapa y aviso de licencia al alcance completo `CH_01`–`CH_11`.
3. **Aislamiento de oráculos ingleses y cobertura estricta:**
   - Activado `set_locale("en")` en las 5 suites que validan cadenas inglesas literales (`test_darkness_lamp.gd`, `test_death_reincarnation.gd`, `test_hints_and_full_endgame428.gd`, `test_upstream_endgame_blast.gd`, `test_upstream_zzword.gd`) y actualizadas las aserciones bilingües de `test_global_objects_and_verbs.gd`, `test_save_resume.gd`, `run_tests.gd`, `test_upstream_dwarf.gd`, `test_upstream_pirate.gd`, `test_upstream_knife.gd`, `test_upstream_snake_food.gd`, `test_upstream_axeorama.gd` y `test_upstream_barehands.gd`.
   - Ampliado `test_l10n_infrastructure.gd` hasta **1078 checks** con cobertura estricta 100 % de mensajes/acciones/pistas/obituarios/umbrales y diálogos interactivos reales en español.

## Verificación

- `07_godot_open_adventure/tools/verify.ps1`: ejecutado íntegramente por `tools/finalize_cut.ps1` antes del commit local (`ALL CHECKS PASSED`).
