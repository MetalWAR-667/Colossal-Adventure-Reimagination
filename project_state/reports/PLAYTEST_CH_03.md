# Informe de Playtest QA — `CH_03` (`CH_CENTRAL`: Salón del Rey, Dos Pozos y Sala del Gigante)

- **Corte:** `CAR-QA-003`
- **Fecha:** `2026-12-15`
- **Baseline:** `524a61d6f9a6dd68dbe1fb5ffa0791a843e69f0c`
- **Idioma / Runtime:** `es` (español) en Godot 4.7.2 headless (`Dummy` audio driver)
- **Script de regresión:** [test_playtest_ch03.gd](../../07_godot_open_adventure/godot/tests/test_playtest_ch03.gd) (`69 checks, 0 failures`, actualizado en `CAR-QA-003-FIX`)

---

## 1. Transcripción resumida de la partida

| Orden | Ubicación | Escena / Bioma | Respuesta observada (resumen) |
| :--- | :--- | :--- | :--- |
| `MIRAR` → `NORTE` (con serpiente) | `LOC_KINGHALL` | `LOC_KINGHALL` / `cavern` | *«¡Una enorme y feroz serpiente verde te cierra el paso!»* / *«No puedes pasar junto a la serpiente.»* |
| `SOLTAR AL PAJARO` | `LOC_KINGHALL` | `LOC_KINGHALL` / `cavern` | *«El pajarillo ataca a la serpiente verde y, en un revuelo asombroso, la ahuyenta.»* |
| `SUR` → `COGER LAS JOYAS` → `NORTE` ×2 → `SUR` → `OESTE` → `COGER LAS MONEDAS` → `OESTE` | `LOC_SOUTHSIDE` / `FLOORHOLE` / `WESTSIDE` / `CROSSOVER` | Todas resueltas / `cavern` | Recogidas `Joyas preciosas` y `Monedas raras`, paso por pasadizo N/S y cruce. |
| `BAJAR` → `LLENAR LA BOTELLA` → `SUBIR` → `OESTE` → `BAJAR` | `LOC_EASTPIT` → `LOC_WESTPIT` | `LOC_WESTPIT` / `cavern` | Llena aceite en pozo este y entra en pozo oeste con la plantita sedienta. |
| `TREPAR` (sedienta) / `VACIAR BOTELLA` (aceite) | `LOC_WESTPIT` | `LOC_WESTPIT` / `cavern` | Rebote `LOC_NOCLIMB` (*«Aquí no hay nada que trepar…»*) y la planta se sacude el aceite con indignación. |
| `VACIAR BOTELLA` (agua 1.ª) → `TREPAR` | `LOC_WESTPIT` → `LOC_WESTEND` | `LOC_WESTPIT_BELLOWING` / `cavern` | Pasa a `PLANT_BELLOWING` (12 pies) y `TREPAR` sube hasta el borde oeste (`LOC_PLANTTOP`). |
| `BAJAR` → `VACIAR BOTELLA` (agua 2.ª) → `TREPAR` | `LOC_WESTPIT` → `LOC_NARROW` | `LOC_WESTPIT_GROWN` / `cavern` | Pasa a `PLANT_GROWN`, actualiza `LOC_WESTPIT`/`WESTEND`/`EASTEND` y trepa al corredor estrecho. |
| `OESTE` → `COGER LOS HUEVOS` → `ESTE` → `SUR` | `LOC_GIANTROOM` / `LOC_CAVEIN` | `LOC_GIANTROOM`/`CAVEIN` / `cavern` | Recoge `Huevos de oro` y verifica derrumbe en `LOC_CAVEIN`. |
| `NORTE` → `NORTE` (oxidada) → `VACIAR BOTELLA` (aceite) → `NORTE` → `COGER EL TRIDENTE` | `LOC_IMMENSE` → `LOC_WATERFALL` | `LOC_IMMENSE_OPEN` / `water` | Desoxida la puerta (`DOOR_UNRUSTED`), cambia escena a `LOC_IMMENSE_OPEN`, entra en `LOC_WATERFALL` (bioma `water`) y recoge el tridente. |

---

## 2. Evaluación del parser en español

### Sinónimos validados (`PASS`)
- `SOLTAR AL PAJARO`, `COGER LAS JOYAS`, `COGER LAS MONEDAS`, `COGER LOS HUEVOS`, `COGER EL TRIDENTE`, `LLENAR LA BOTELLA`, `VACIAR BOTELLA`, `TREPAR`, `ECHAR AGUA`, `ACEITAR LA PUERTA`.

### Fricciones observadas en sondeo
- `PROBE [regar_planta] 'REGAR LA PLANTA'` → **`"No puedes llenar eso."`** (`plant=` vacío): `REGAR` mapea a `POUR`, que rechaza `PLANTA` como líquido y devuelve `FILL_THAT` en vez de regar `PLANT` cuando `WATER_BOTTLE` está en mano.
- `PROBE [liberar_pajaro] 'LIBERAR AL PAJARO'` → **`"No sé aplicar esa palabra aquí."`**: `LIBER` no está mapeado a `DROP` en `parser_es.json`.
- `PROBE [subir_planta] 'SUBIR PLANTA'` → **`"Sigues en el extremo oeste de la Sala de los Dos Pozos."`**: `SUBIR` mapea a `UP` (sale al borde del pozo) en vez de `CLIMB` (subir por el tallo a `LOC_NARROW`).

---

## 3. Coherencia visual, sonora y narrativa

- **Cobertura visual:** `14/14` salas estables de `CH_CENTRAL` cubiertas en `vector_manifest.json`.
- **Estados dinámicos:** `PLANT` conmuta `LOC_WESTPIT` → `LOC_WESTPIT_BELLOWING` → `LOC_WESTPIT_GROWN` (más `LOC_WESTEND_GROWN` y `LOC_EASTEND_GROWN`); `DOOR` conmuta `LOC_IMMENSE` → `LOC_IMMENSE_OPEN`.
- **Audio por bioma:** transición automática `cavern` (`LOC_IMMENSE`) → `water` (`LOC_WATERFALL`).

---

## 4. Lista priorizada de hallazgos

| ID | Severidad | Descripción | Recomendación |
| :--- | :---: | :--- | :--- |
| `QA-03-01` | **`P1` (`RESOLVED CAR-QA-003-FIX`)** | `REGAR LA PLANTA` devuelve `"No puedes llenar eso."` en lugar de verter el agua de la botella sobre `PLANT`. | Resuelto en `_do_pour()`: si el objeto directo es `PLANT` o `DOOR` presente en la sala, resuelve al líquido de la botella transportada (`WATER`/`OIL` o `POUR` si está vacía). |
| `QA-03-02` | **`P1` (`RESOLVED CAR-QA-003-FIX`)** | `LIBERAR AL PAJARO` devuelve `"No sé aplicar esa palabra aquí."` frente a la serpiente. | Añadido `"LIBER": "DROP"` (y `"ENGRA": "POUR"`) en `l10n_es/parser_es.json`. |
| `QA-03-03` | **`P1` (`RESOLVED CAR-QA-003-FIX`)** | `SUBIR PLANTA` sube al borde del pozo (`UP`) en lugar de escalar el tallo (`CLIMB`) hacia `LOC_NARROW`. | Resuelto en `_preprocess_command()`: `SUBIR PLANTA` / `ESCALAR LA PLANTA` con `PLANT` presente y regla `MOT_56` mapea a `MOT_56` (`CLIMB`); `SUBIR` simple mantiene `UP`. |
| `QA-03-04` | **`P2`** | Al vaciar `OIL_BOTTLE` (en la planta o en la puerta oxidada) el mensaje previo dice `"La botella de agua está vacía."`. | Comportamiento heredado del mensaje único de `EMPTY_BOTTLE`; pulido menor opcional. |

**Resumen numérico `CH_03`:** `0 P0` · `0 P1` abiertos (`3 P1` resueltos en `CAR-QA-003-FIX`) · `1 P2`.

---

## 5. Resolución (`CAR-QA-003-FIX`)

- `parser_es.json`: añadidos `"LIBER": "DROP"` y `"ENGRA": "POUR"` (sin tocar `"ESCAL": "MOT_10"`).
- `interpreter.gd`: `_do_pour()` resuelve `PLANT`/`DOOR` presentes al líquido de `BOTTLE`; `_preprocess_command()` mapea `SUBIR PLANTA` / `ESCALAR LA PLANTA` a `MOT_56` (`CLIMB`) cuando `PLANT` y `MOT_56` están presentes en la sala.
- `test_playtest_ch03.gd`: promovidos los sondeos a aserciones reales (`REGAR LA PLANTA` con botella llena/vacía, `ECHAR AGUA`, `SUBIR PLANTA`, `ESCALAR LA PLANTA`, `SUBIR` simple, `ACEITAR LA PUERTA`, `ENGRASAR LA PUERTA` y `LIBERAR AL PAJARO`) -> `69 checks, 0 failures`.
