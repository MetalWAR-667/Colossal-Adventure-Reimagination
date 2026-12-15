# Informe de Playtest QA — `CH_07` + `CH_10` (`CH_RESERVOIR` + `CH_Y2_WINDOWS`)

- **Corte:** `CAR-QA-007`
- **Fecha:** `2026-12-15`
- **Baseline:** `949f0299ebb00c23563be9e7c5167097f451f4d6`
- **Idioma / Runtime:** `es` (español) en Godot 4.7.2 headless (`Dummy` audio driver)
- **Script de regresión:** [test_playtest_ch07_10.gd](../../07_godot_open_adventure/godot/tests/test_playtest_ch07_10.gd) (`87 checks, 0 failures`, actualizado en `CAR-QA-007-FIX`)

---

## 1. Transcripción resumida de la partida

| Orden | Ubicación | Escena / Bioma | Respuesta observada (resumen) |
| :--- | :--- | :--- | :--- |
| `MIRAR` → `NORTE` → `NORTE` (`RESER` cerrada) | `LOC_MIRRORCANYON` → `LOC_RESERVOIR` | `LOC_RESERVOIR` / `water` | Transita al embalse (bioma `water`) y bloquea el cruce norte (*«Por ahí no se puede ir.»*). |
| `<zzword>` (`I'EFX`) → `NORTE` ×2 | `LOC_RESERVOIR` → `LOC_RESBOTTOM` → `LOC_RESNORTH` | `LOC_RESERVOIR_PARTED` / `water` | Abre las aguas (*«Las aguas se han abierto formando un sendero estrecho…»*), conmuta a `LOC_RESERVOIR_PARTED` y cruza a la orilla norte. |
| `<zzword>` en `LOC_RESBOTTOM` (aislado) | `LOC_RESBOTTOM` | `LOC_RESBOTTOM` / `water` | Activa `DEATH_PENDING` por derrumbe de las aguas. |
| `NOROESTE` → `SUBIR` ×2 → `TREPAR` | `LOC_RESNORTH` → `LOC_TREACHEROUS` → `LOC_STEEP` → `LOC_CLIFFBASE` → `LOC_CLIFFACE` | Cubiertas / `cavern` | Ascenso completo por el acantilado hasta la pared vertical. |
| `SUBIR` sin `RABBITFOOT` / con `RABBITFOOT` | `LOC_CLIFFACE` → `LOC_FOOTSLIP` / `LOC_CLIFFLEDGE` | `LOC_CLIFFLEDGE` / `cavern` | Sin pata de conejo resbala a `LOC_FOOTSLIP` (`DEATH_PENDING`); con `RABBITFOOT` atraviesa `LOC_CLIFFTOP` hasta `LOC_CLIFFLEDGE`. |
| `NORESTE` → `COGER EL EBANO` → `SUROESTE` → `BAJAR` | `LOC_REACHDEAD` → `LOC_CLIFFACE` | `LOC_REACHDEAD` / `cavern` | Recoge `Estatuilla de ébano` (`OBJ_69`) y desciende sin errores. |
| `OESTE` / `SALTAR` (`LOC_WINDOW2`) | `LOC_WINDOW2` → `LOC_THREEJUNCTION` / `LOC_NECKBROKE` | `LOC_WINDOW2` / `cavern` | Conecta al oeste con la bifurcación triple y `SALTAR` dispara `LOC_NECKBROKE` (`DEATH_PENDING`). |
| `PLUGH` (`LOC_BUILDING`) → `SUR` / `ESTE` → `ARRIBA` → `Y2` ×2 | `LOC_Y2` ↔ `LOC_JUMBLE` ↔ `LOC_MISTHALL` | `LOC_Y2` / `LOC_JUMBLE` / `cavern` | Teletransporte `LOC_FOOF3` → `LOC_Y2` (*«>>¡Puf!<<»*) y navegación bidireccional por `Y2`. |
| `OESTE` → `ESTE` → `PLUGH` | `LOC_Y2` ↔ `LOC_WINDOW1` → `LOC_BUILDING` | `LOC_WINDOW1` / `surface` | Verificada la figura sombría y retorno mágico `LOC_FOOF4` a la casita. |
| `ESTE` ×2 → `BAJAR` ×2 → `SUBIR` → `OESTE` ×2 → `BAJAR` | `LOC_DUSTY` ↔ `LOC_BROKEN` ↔ `LOC_SMALLPITBRINK` ↔ `LOC_SMALLPIT` → `LOC_COMPLEX` | `LOC_SMALLPIT` (`water`) / resto `cavern` | Bloqueo `DONT_FIT` en la ranura (*«¡No cabes por una ranura de dos pulgadas!»*). |

---

## 2. Evaluación del parser en español

### Sinónimos validados (`PASS`)
- Objetos y verbos: `COGER EL EBANO`, `COGER LA ESTATUILLA`, `COGER LA PATA`, `ROMPER EL ESPEJO` (*«Está demasiado alto para que alcances.»*).
- Movimientos y atajos: `EMBALSE`, `CRUZAR`, `Y2`, `PLUGH`, `RANURA`, `TREPAR`, `SALTAR`, `<zzword>` suelto.

### Fricciones observadas en sondeo
- `PROBE [decir_zzword]` / `[di_zzword]` / `[pronunciar_zzword]` (`'DECIR I'EFX'`, `'DI I'EFX'`, `'PRONUNCIAR I'EFX'`) → **`"De acuerdo, «I EFX»."`** (`reser=WATERS_UNPARTED`): al anteponer `DECIR`/`DI`/`PRONUNCIAR`, la tokenización separa o sustituye el apóstrofo `'` por espacio antes de `_do_say()`, rompiendo la coincidencia exacta con `zzword`. En cambio, escribir el `<zzword>` solo (`I'EFX`) sí abre las aguas.
- `PROBE [coger_pata_conejo] 'COGER LA PATA DE CONEJO'` → **`"Limítate a órdenes de 1 o 2 palabras, por favor."`**: la preposición `"DE"` no se compacta en nombres compuestos (`COGER LA PATA`, `COGER EL CONEJO` y `COGER EL APENDICE` funcionan).

---

## 3. Coherencia visual, sonora y narrativa

- **Cobertura visual:** `11/11` salas estables de `CH_RESERVOIR` + `7/7` de `CH_Y2_WINDOWS` (`18/18`) cubiertas en `vector_manifest.json`, incluyendo estados dinámicos `LOC_MIRRORCANYON_BROKEN` y `LOC_RESERVOIR_PARTED`.
- **Audio por bioma:** `water` en `LOC_RESERVOIR`, `LOC_RESBOTTOM`, `LOC_RESNORTH` y `LOC_SMALLPIT`; `cavern` en el resto de salas subterráneas.

---

## 4. Lista priorizada de hallazgos

| ID | Severidad | Descripción | Recomendación |
| :--- | :---: | :--- | :--- |
| `QA-07-01` | **`P1` (`RESOLVED CAR-QA-007-FIX`)** | `DECIR <zzword>` / `DI <zzword>` / `PRONUNCIAR <zzword>` devuelve `"De acuerdo, «I EFX»."` sin abrir las aguas del embalse por pérdida del apóstrofo al tokenizar (`<zzword>` suelto sí funciona). | Resuelto en `_do_say()` (`interpreter.gd`): recupera el argumento tras el primer espacio directamente de `command.raw` (soportando comillas `""` y `«»`) para cualquier verbo `SAY` en inglés o español. |
| `QA-07-02` | **`P2`** | `COGER LA PATA DE CONEJO` supera el límite de 2 palabras por la preposición `"DE"` (`COGER LA PATA` / `COGER EL APENDICE` funcionan). | Pulido menor opcional para locuciones con `"DE"`. |

**Resumen numérico `CH_07` + `CH_10`:** `0 P0` · `0 P1` abiertos (`1 P1` resuelto en `CAR-QA-007-FIX`) · `1 P2`.

---

## 5. Resolución (`CAR-QA-007-FIX`)

- `interpreter.gd` (`_do_say()`): generalizada la extracción del argumento hablado tras el primer espacio en `command.raw` en lugar de comprobar solo el prefijo `"SAY"`, preservando apóstrofos en `DECIR`, `DI`, `PRONUNCIAR` y `HABLAR`.
- `test_playtest_ch07_10.gd`: promovidos `DECIR <zzword>` (incluyendo muerte en `LOC_RESBOTTOM`), `DI <zzword>`, `PRONUNCIAR <zzword>` y `<zzword>` suelto a aserciones reales (`87 checks, 0 failures`).
