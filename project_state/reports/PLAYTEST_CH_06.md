# Informe de Playtest QA — `CH_06` (`CH_ORIENTAL_PLOVER`: Sala Oriental, Plover y Sala de las Conchas)

- **Corte:** `CAR-QA-006`
- **Fecha:** `2026-12-15`
- **Baseline:** `f42375d9338ac2cd48523b84e5a6f34549313a53`
- **Idioma / Runtime:** `es` (español) en Godot 4.7.2 headless (`Dummy` audio driver)
- **Script de regresión:** [test_playtest_ch06.gd](../../07_godot_open_adventure/godot/tests/test_playtest_ch06.gd) (`65 checks, 0 failures`, actualizado en `CAR-QA-006-FIX`)

---

## 1. Transcripción resumida de la partida

| Orden | Ubicación | Escena / Bioma | Respuesta observada (resumen) |
| :--- | :--- | :--- | :--- |
| `MIRAR` → `COGER LA ALMOHADA` → `OESTE` → `ORIENTAL` | `LOC_SOFTROOM` → `LOC_ORIENTAL` | `LOC_SOFTROOM` → `LOC_ORIENTAL` / `cavern` | Recoge la almohada de terciopelo y entra en la Sala Oriental con el jarrón Ming. |
| `COGER EL JARRON` → `DEJAR LA ALMOHADA` → `DEJAR EL JARRON` | `LOC_ORIENTAL` | `LOC_ORIENTAL` / `cavern` | El jarrón descansa intacto (`VASE_WHOLE`) sobre la almohada (*«delicadamente, sobre una almohada de terciopelo»*). |
| `NORTE` / `BAJAR` (`LOC_INCLINE`) | `LOC_INCLINE` → `WATERFALL` / `LOWROOM` | Cubiertas / `water` / `cavern` | Verifica salidas de la rampa hacia cascada y sala baja. |
| `NORTE` → `OESTE` → `ESTE` (con carga) | `LOC_MISTY` → `LOC_ALCOVE` | `LOC_ALCOVE` / `cavern` (`LOC_MISTY` / `water`) | `Special 1` bloquea con carga: *«Algo de lo que llevas no cabe contigo por el túnel…»* |
| `DEJAR LA LAMPARA` → `DEJAR EL JARRON` → `ESTE` → `COGER LA ESMERALDA` | `LOC_ALCOVE` → `LOC_PLOVER` | `LOC_PLOVER` / `cavern` | El jarrón se rompe sin almohada en la alcoba; con las manos vacías cruza a Plover y recoge la esmeralda. |
| `OESTE` → `ESTE` (solo con `EMERALD`) | `LOC_PLOVER` ↔ `LOC_ALCOVE` | `LOC_ALCOVE` / `LOC_PLOVER` | `Special 1` permite cruzar llevando únicamente la esmeralda. |
| `PLOVER` (sin `EMERALD`, desde `LOC_Y2`) | `LOC_Y2` → `LOC_FOOF5` → `LOC_PLOVER` | `LOC_PLOVER` / `cavern` | Teletransporte correcto (*«>>¡Puf!<<»*). |
| `NORESTE` → `LEER LA TABLILLA` → `COGER LA PIRAMIDE` → `SUR` | `LOC_DARKROOM` → `LOC_PLOVER` | `LOC_DARKROOM` / `cavern` | Lee la tablilla en español y recoge la pirámide de platino. |
| `ARRIBA` → `BAJAR` → `COGER LA ALMEJA` → `SUR` | `LOC_SHELLROOM` ↔ `LOC_ARCHED` | `LOC_SHELLROOM` / `cavern` | Bloqueo `CLAM_BLOCKER`: *«¡No puedes meter esta almeja de cinco pies por ese pasadizo tan estrecho!»* |
| `DEJAR LA ALMEJA` → `ABRIR LA ALMEJA` → `BAJAR` ×2 → `COGER LA PERLA` | `LOC_SHELLROOM` → `LOC_CULDESAC` | `LOC_CULDESAC` / `cavern` | Con `TRIDENT`, convierte `CLAM` en `OYSTER` y hace rodar `PEARL` hasta `LOC_CULDESAC`. |

---

## 2. Evaluación del parser en español

### Sinónimos validados (`PASS`)
- Objetos y verbos: `COGER LA ALMOHADA`, `COGER EL COJIN`, `COGER EL JARRON`, `COGER LA VASIJA`, `COGER LA ESMERALDA`, `COGER LA PIRAMIDE`, `COGER LA ALMEJA`, `COGER LA PERLA`, `ABRIR LA ALMEJA`, `LEER LA TABLILLA`.
- Movimientos clave: `ORIENTAL`, `OSCURO`, `CONCHAS`, `ENTRAR EN EL PASADIZO`, `PLOVER` (desde `LOC_Y2` sin esmeralda).
- Comportamientos históricos exactos: `ABRIR LA ALMEJA` sin tridente (*«No llevas nada lo bastante fuerte para abrir la almeja.»*), `ROMPER LA ALMEJA` (*«Hacer eso está fuera de tu alcance.»*), `LEER LA OSTRA` fuera del endgame (*«Me temo que no lo entiendo.»*).

### Bug crítico detectado en sondeo (`P0`)
- `PROBE [special2_plover_emerald] 'PLOVER'` (llevando `EMERALD` en `LOC_PLOVER` o `LOC_Y2`) → **`loc=LOC_PLOVER emerald= outcome=6 out=`**:
  `interpreter.gd:943` comprueba `world.objects.has("EMERALD")` en lugar de `world.world_object("EMERALD")` (los objetos de capítulos posteriores a `CH_01` viven en el catálogo estructural, no en `world.objects`). Al fallar esa comprobación, `_pending_dependency("special_2: global EMERALD state")` deja `state.travel_outcome = DEPENDENCY_PENDING` (`6`), **congelando por completo la sesión de juego** y haciendo imposible sacar la esmeralda de la Sala Plover mediante `PLOVER`.

---

## 3. Coherencia visual, sonora y narrativa

- **Cobertura visual:** `11/11` salas estables de `CH_ORIENTAL_PLOVER` cubiertas en `vector_manifest.json`.
- **Audio por bioma:** `cavern` en todo el capítulo salvo `LOC_MISTY` (`water`, coherente con el lago subterráneo / bruma).
- **Tono literario:** descripciones de la Sala Blanda, rotura del jarrón Ming, tablilla del cuarto oscuro y transformación almeja→ostra→perla íntegras en español.

---

## 4. Lista priorizada de hallazgos

| ID | Severidad | Descripción | Recomendación |
| :--- | :---: | :--- | :--- |
| `QA-06-01` | **`P0` (`RESOLVED CAR-QA-006-FIX`)** | **`Special 2` (`PLOVER` llevando `EMERALD`) congela la partida en `DEPENDENCY_PENDING` (`outcome=6`)** porque `interpreter.gd:943` exige `world.objects.has("EMERALD")` cuando `EMERALD` es un objeto estructural (igual que ocurría antes de `CAR-CORE-008`). | Resuelto en `interpreter.gd:943`: llama a `_ensure_structural_object("EMERALD")` y acepta `not world.get_structural_object("EMERALD").is_empty()` junto a `world.objects.has("EMERALD")`, desbloqueando `LOC_PLOVER` → `LOC_FOOF6` → `LOC_Y2` y viceversa dejando la esmeralda en el origen. |

**Resumen numérico `CH_06`:** `0 P0` abiertos (`1 P0` resuelto en `CAR-QA-006-FIX`) · `0 P1` · `0 P2`.

---

## 5. Resolución (`CAR-QA-006-FIX`)

- `interpreter.gd` (líneas 942–946): `Special 2` invoca `_ensure_structural_object("EMERALD")` y valida `not world.objects.has("EMERALD") and world.get_structural_object("EMERALD").is_empty()`, manteniendo compatibilidad con fixtures sintéticos (`test_travel_cycle.gd`) y sesiones reales.
- `test_playtest_ch06.gd`: promovido `Special 2` (`PLOVER` con `EMERALD` tanto desde `LOC_PLOVER` como desde `LOC_Y2`) a aserciones de regresión (`65 checks, 0 failures`).
