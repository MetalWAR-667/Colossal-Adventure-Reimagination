# Informe de Playtest QA — `CH_09` (`CH_WITT_DIFFERENT`: Fin de Witt, Laberinto *All Different* y Ogro)

- **Corte:** `CAR-QA-008`
- **Fecha:** `2026-12-15`
- **Baseline:** `30559c6f4488c332616b51c928840fc505e3c15f`
- **Idioma / Runtime:** `es` (español) en Godot 4.7.2 headless (`Dummy` audio driver)
- **Script de regresión:** [test_playtest_ch09.gd](../../07_godot_open_adventure/godot/tests/test_playtest_ch09.gd) (`75 checks, 0 failures`)

---

## 1. Transcripción resumida de la partida

| Orden | Ubicación | Escena / Bioma | Respuesta observada (resumen) |
| :--- | :--- | :--- | :--- |
| `MIRAR` → `ARRIBA` / `OESTE` (`LOC_ANTEROOM`) | `LOC_ANTEROOM` → `COMPLEX` / `BEDQUILT` | `LOC_ANTEROOM` / `cavern` | Salidas de la antecámara verificadas. |
| `LEER LA REVISTA` → `COGER LA REVISTA` → `ESTE` → `DEJAR LA REVISTA` | `LOC_ANTEROOM` → `LOC_WITTSEND` | `LOC_WITTSEND` / `cavern` | *«Spelunker Today»* dejada en el Fin de Witt; suma `+1` punto de bonificación. |
| `OESTE` / `ESTE` ×N (`LOC_WITTSEND`) | `LOC_WITTSEND` → `LOC_ANTEROOM` | `LOC_ANTEROOM` / `cavern` | `OESTE` bloqueado (`WAY_BLOCKED`), `FUTILE_CRAWL` en 95 % de intentos y salida final al este. |
| `BAJAR` (`LOC_DIFFERENT1`) / `SUR` → `ESTE` → `SUR` | `LOC_DIFFERENT1`..`3` → `LOC_DIFFERENT2` → `LOC_DEADEND13` | Cubiertas / `cavern` | Navegación por el laberinto *All Different* hasta la expendedora. |
| `SUR` (bloqueada) → `DEJAR LAS MONEDAS` → `COGER LAS PILAS` | `LOC_DEADEND13` | `LOC_DEADEND13` / `cavern` | Rebote `LOC_BADDIRECTION`; monedas dispensan `FRESH_BATTERIES` y recargan la lámpara. |
| `ATACAR LA MAQUINA` → `SUR` ×2 | `LOC_DEADEND13` → `LOC_ROUGHHEWN` → `LOC_LARGE` | `LOC_DEADEND13_UNBLOCKED` / `cavern` | Conmuta `VEND_UNBLOCKS`, cambia la ilustración y abre paso al sur. |
| `NORTE` / `TIRAR EL HACHA` / `ATACAR AL OGRO` (sin y con enano) | `LOC_LARGE` → `LOC_STOREROOM` | `LOC_LARGE` → `LOC_STOREROOM` / `cavern` | El ogro esquiva el hacha (`CAR-QA-004-FIX`), huye ante el pánico del enano (`OGRE_PANIC`) y desbloquea la despensa con el rubí. |

---

## 2. Evaluación del parser en español

### Sinónimos validados (`PASS`)
- Revista y Witt's End: `LEER LA REVISTA`, `COGER LA REVISTA`, `DEJAR LA REVISTA`.
- Laberinto y expendedora: `VOLVER` (`NOBACK` en `LOC_DIFFERENT1`), `DEJAR LAS MONEDAS`, `COGER LAS PILAS`, `COGER LAS BATERIAS`, `LEER LA MAQUINA`, `ATACAR LA MAQUINA`, `GOLPEAR LA MAQUINA`.
- Ogro: `TIRAR EL HACHA` (esquivada), `ATACAR AL OGRO`.

### Fricciones observadas en sondeo
- `PROBE [insertar_monedas] 'INSERTAR LAS MONEDAS'` → **`"No sé aplicar esa palabra aquí."`** (`battery=LOC_NOWHERE`): la máquina dice *«Introduzca monedas aquí para recibir pilas nuevas.»*, pero `INSERTAR`/`INTRODUCIR` no están mapeados en `parser_es.json`.
- `PROBE [meter_monedas] 'METER LAS MONEDAS'` → **`"Aquí no sé qué es dentro y qué es fuera…"`** (`METER` mapea a `INSIDE` en vez de `DROP COINS` ante la expendedora).
- `PROBE [echar_monedas] 'ECHAR LAS MONEDAS'` → **`"No puedes llenar eso."`** (`ECHAR` mapea a `POUR` en vez de `DROP COINS`).

---

## 3. Coherencia visual, sonora y narrativa

- **Cobertura visual:** `17/17` salas estables de `CH_WITT_DIFFERENT` cubiertas en `vector_manifest.json`, incluyendo transición dinámica `LOC_DEADEND13` → `LOC_DEADEND13_UNBLOCKED`.
- **Audio por bioma:** `17/17` salas clasificadas como `cavern`.
- **Tono literario:** humor de *Spelunker Today*, *Fin de Witt*, instrucciones de la expendedora y combate con el ogro íntegros en español.

---

## 4. Lista priorizada de hallazgos

| ID | Severidad | Descripción | Recomendación |
| :--- | :---: | :--- | :--- |
| `QA-08-01` | **`P1`** | El cartel en español invita a *«Introduzca monedas aquí»*, pero `INSERTAR LAS MONEDAS`, `INTRODUCIR LAS MONEDAS`, `METER LAS MONEDAS` y `ECHAR LAS MONEDAS` fallan frente a la expendedora (`LOC_DEADEND13`). | Añadir `"INSER": "DROP"` / `"INTRO": "DROP"` (o reescribir en `_preprocess_command()` `INSER`/`INTRO`/`METER`/`ECHAR` + `COINS` cuando `_is_here("VEND")` y `is_carried("COINS")` a `DROP COINS`). |

**Resumen numérico `CH_09`:** `0 P0` · `1 P1` · `0 P2`.
