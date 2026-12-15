# Informe de Playtest QA — `CH_05` (`CH_BEDQUILT`: Bedquilt y Cañones Secretos)

- **Corte:** `CAR-QA-005`
- **Fecha:** `2026-12-15`
- **Baseline:** `c788810e944b657f46d83052b7ee3292062e86dd`
- **Idioma / Runtime:** `es` (español) en Godot 4.7.2 headless (`Dummy` audio driver)
- **Script de regresión:** [test_playtest_ch05.gd](../../07_godot_open_adventure/godot/tests/test_playtest_ch05.gd) (`87 checks, 0 failures`)

---

## 1. Transcripción resumida de la partida

| Orden | Ubicación | Escena / Bioma | Respuesta observada (resumen) |
| :--- | :--- | :--- | :--- |
| `MIRAR` → `ARRIBA` / `NORTE` / `ESTE` | `LOC_COMPLEX` → `DUSTY` / `SHELLROOM` / `ANTEROOM` | `LOC_COMPLEX`.. / `cavern` | Verificados enlaces del cruce complejo con capítulos adyacentes. |
| `OESTE` → `OESTE` → `NORESTE` | `LOC_COMPLEX` → `LOC_BEDQUILT` ↔ `LOC_SWISSCHEESE` | `LOC_BEDQUILT` / `cavern` | Navegación entre Bedquilt y Sala del Queso Suizo. |
| `CANON` → `OESTE` → `SUR` → `ESTE` → `SUR` → `NORTE` | `LOC_TALL` / `BOULDERS1` / `WIDEPLACE` / `TIGHTPLACE` | Todas cubiertas / `cavern` | Recorrido completo por los cañones alto, ancho y estrecho. |
| `LOSA` → `SUR` / `SUBIR` | `LOC_BEDQUILT` → `LOC_SLAB` → `LOC_WESTEND` / `LOC_SECRET1` | `LOC_SLAB` / `LOC_SECRET1` / `cavern` | Acceso a la Sala de la Losa y subida al cañón secreto oeste. |
| `NORTE` → `SALIR` → `COLCHA` / `SUROESTE` / `SURESTE` | `LOC_LOWROOM` ↔ `LOC_DEADCRAWL` / `BEDQUILT` / `WINDING` / `ORIENTAL` | Cubiertas / `cavern` | Salidas de la gran sala baja verificadas en español. |
| `SUR` → `SUR` / `NORTE` / `SE` | `LOC_THREEJUNCTION` → `LOC_SECRET2` / `WINDOW2` / `BEDQUILT` | Cubiertas / `cavern` | Conexiones de la bifurcación triple y retorno a `LOC_TOPSTALACTITE`. |
| `ESTE` / `BAJAR` / `OESTE` → `NORTE` | `LOC_SECRET3` → `KINGHALL` / `WIDEPLACE` / `LOC_SECRET6` | `LOC_SECRET3` / `LOC_SECRET4` / `cavern` | Lado este del cañón secreto bloqueado por el dragón (*«El dragón tiene muy mala pinta…»*). |
| `SUR` (`LOC_SECRET1`) → `COGER LA ALFOMBRA` → `TIRAR EL HACHA` | `LOC_SECRET4` | `LOC_SECRET4` / `cavern` | El hacha rebota en las escamas (`CAR-QA-004-FIX` validado) y la alfombra sigue protegida (*«¡No hablarás en serio!»*). |
| `MATAR AL DRAGON` → `NO` → `MATAR AL DRAGON` → `SI` | `LOC_SECRET4` → `LOC_SECRET5` | `LOC_SECRET4` / `cavern` | Confirmación a manos desnudas, derrota del dragón (`DRAGON_DEAD`), liberación de `RUG` (`RUG_FLOOR`) y derrame de `BLOOD`. |
| `COGER LA ALFOMBRA` → `MATAR AL DRAGON` → `NORTE`/`ESTE` | `LOC_SECRET5` ↔ `LOC_SECRET1` / `LOC_SECRET3` | `LOC_SECRET4` / `cavern` | Recoge `Alfombra persa`, confirma mensaje *«ya está muerta»* y abre el paso entre cañones. |

---

## 2. Evaluación del parser en español

### Sinónimos validados (`PASS`)
- **Navegación y palabras clave:** `ARRIBA`, `SUBIR`, `BAJAR`, `SALIR`, `SE`, `SUROESTE`, `SURESTE`, `NORESTE`, `CANON`, `CAÑON`, `LOSA`, `COLCHA`, `EDREDON`, `ORIENTAL`, `SECRETO`.
- **Puzle del dragón y objetos:** `MATAR AL DRAGON`, `GOLPEAR AL DRAGON`, `ATACAR AL DRAGON`, `TIRAR EL HACHA`, `COGER EL HACHA`, `COGER LA ALFOMBRA`, `COGER EL TAPETE`, `ALIMENTAR AL DRAGON`, `BEBER LA SANGRE` (*«La cabeza te zumba de forma extraña durante un momento.»*).
- **Confirmación Sí/No:** `SI`, `SÍ` (acentuado), `S` (una letra) y `NO` funcionan correctamente en `attack_pending`.

### Fricciones observadas
- Ninguna fricción de parser bloqueante ni de severidad `P0`/`P1`.

---

## 3. Coherencia visual, sonora y narrativa

- **Cobertura visual:** `17/17` salas estables de `CH_BEDQUILT` cubiertas en `vector_manifest.json`.
- **Audio por bioma:** `17/17` salas clasificadas como `cavern`.
- **Tono literario:** mensajes de rechazo del dragón, rebote del hacha, muerte a manos desnudas, sangre y alfombra persa completamente en español.

---

## 4. Lista priorizada de hallazgos

| ID | Severidad | Descripción | Recomendación |
| :--- | :---: | :--- | :--- |
| `QA-05-01` | **`P2`** | `LOC_SECRET4`, `LOC_SECRET5` y `LOC_SECRET6` comparten la escena estática `LOC_SECRET4` (sin variante visual específica tras derrotar al dragón). | Pulido artístico opcional futuro; la narrativa textual describe el cambio con claridad. |

**Resumen numérico `CH_05`:** `0 P0` · `0 P1` · `1 P2`.
