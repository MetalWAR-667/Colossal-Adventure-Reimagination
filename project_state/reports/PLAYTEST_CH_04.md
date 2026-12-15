# Informe de Playtest QA — `CH_04` (`CH_MAZE_ALIKE`: Laberinto *All Alike* y Galería Larga)

- **Corte:** `CAR-QA-004`
- **Fecha:** `2026-12-15`
- **Baseline:** `285709c62f0d4c457e63850a1bfd48099be848f1`
- **Idioma / Runtime:** `es` (español) en Godot 4.7.2 headless (`Dummy` audio driver)
- **Script de regresión:** [test_playtest_ch04.gd](../../07_godot_open_adventure/godot/tests/test_playtest_ch04.gd) (`109 checks, 0 failures`, actualizado en `CAR-QA-004-FIX`)

---

## 1. Transcripción resumida de la partida

| Orden | Ubicación | Escena / Bioma | Respuesta observada (resumen) |
| :--- | :--- | :--- | :--- |
| `MIRAR` → `NORTE` → `OESTE` | `LOC_MISTWEST` → `LOC_WESTBANK` → `LOC_MISTWEST` | `LOC_MISTWEST` / `cavern` (`LOC_WESTBANK` / `water`) | Transita por `LOC_PARALLEL2` (puente bajo) hasta `LOC_WESTBANK` y regresa al oeste. |
| `OESTE` → `OESTE` → `SUR` | `LOC_LONGEAST` → `LOC_LONGWEST` → `LOC_DIFFERENT1` | `LOC_LONG*` / `cavern` | Recorre la galería larga y cruza hacia `LOC_DIFFERENT1` (`nodwarves`). |
| `NORTE` / `SALIR` (`LOC_DEADEND7`) | `LOC_LONGWEST` / `LOC_DEADEND7` → `LOC_CROSSOVER` | `LOC_CROSSOVER` / `cavern` | Conecta con el cruce norte-sur / este-oeste. |
| `SUR` → `VOLVER` / `ATRAS` | `LOC_MISTWEST` → `LOC_ALIKE1` | `LOC_ALIKE1` / `cavern` | `NOBACK`: *«Perdona, el camino dio tantas vueltas que no sé por dónde se vuelve.»* |
| `DEJAR LA COMIDA` → `MIRAR` | `LOC_ALIKE1` | `LOC_ALIKE1` / `cavern` | Suelta `Comida sabrosa` como miga de pan (*«Hay comida aquí.»*). |
| `ESTE` → `SUR` → `ABAJO` → `SALIR` → `SUR` ×2 → `NORTE` → `ESTE` | `LOC_ALIKE1`..`LOC_ALIKE10` → `LOC_PITBRINK` | `LOC_ALIKE1` / `LOC_MAZEEND1` / `LOC_PITBRINK` / `cavern` | Recorre el laberinto, visita `LOC_MAZEEND3` y sale hasta el borde del pozo (`LOC_PITBRINK`). |
| `SUR` → `SALIR` → `ESTE` → `NOROESTE` | `LOC_PITBRINK` → `LOC_MAZEEND6` → `LOC_ALIKE13` → `LOC_MAZEEND12` | `LOC_MAZEEND1` / `cavern` | Llega al escondite del pirata (`LOC_MAZEEND12`). |
| `MIRAR` → `COGER EL COFRE` → `SURESTE` → `NORTE` → `BAJAR` | `LOC_MAZEEND12` → `LOC_BIRDCHAMBER` | `LOC_MAZEEND1` → `LOC_BIRDCHAMBER` / `cavern` | Recoge `Cofre del tesoro` y sale hacia la cámara del pájaro. |
| Robo del pirata (`ESTE` en `LOC_ALIKE2`) | `LOC_ALIKE2` → `LOC_ALIKE4` | `LOC_ALIKE1` / `cavern` | El pirata roba `JADE` y deposita `CHEST` + tesoro en `LOC_MAZEEND12` en español. |
| Combate enano (`LANZAR EL HACHA` en `LOC_ALIKE4`) | `LOC_ALIKE4` | `LOC_ALIKE1` / `cavern` | Lanza `AXE` contra el enano con mensaje de combate en español. |
| `BAJAR` / `NORTE` (`LOC_TOPSTALACTITE`) | `LOC_TOPSTALACTITE` → `LOC_ALIKE6` / `LOC_SECRET2` | `LOC_TOPSTALACTITE` / `cavern` | Descenso aleatorio válido (`LOC_ALIKE6`/`9`/`4`) y salida norte a `LOC_SECRET2`. |
| `APAGAR LA LAMPARA` (`LOC_ALIKE1`) | `LOC_ALIKE1` | `PITCH_DARK` / `cavern` | Conmuta a escena `PITCH_DARK` y avisa del peligro de caer en un pozo. |

---

## 2. Evaluación del parser en español

### Sinónimos validados (`PASS`)
- Direcciones y navegación: `NOROESTE`, `SURESTE`, `SE`, `VOLVER`, `ATRAS`, `RETROCEDER`, `REGRESAR`, `SALIR`, `ABAJO`, `BAJAR`, `BAJAR LA ESTALACTITA`.
- Objetos y combate: `DEJAR LA COMIDA`, `COGER EL COFRE`, `COGER EL BAUL`, `COGER EL TESORO`, `MIRAR EL COFRE`, `LANZAR EL HACHA`, `APAGAR LA LAMPARA`.
- Respuestas históricas esperadas: `ABRIR EL COFRE` (*«No sé cómo se abre o se cierra eso.»*), `ATACAR AL ENANO` (*«¿Con qué? ¿Con tus propias manos desnudas?»*).

### Fricciones observadas en sondeo
- `PROBE [tirar_hacha] 'TIRAR EL HACHA'` (con enano en `LOC_ALIKE4`) → **`"Soltado: Hacha del enano."`** (`axe_carried=false`): `TIRAR` mapea a `DROP` en `parser_es.json`, por lo que intentar «tirar el hacha» a un enano la deja caer al suelo en vez de lanzarla (`THROW AXE`).
- `PROBE [no_abbr] 'NO'` (en `LOC_ALIKE13` con salida `NOROESTE`) → **`"De acuerdo."`** (`loc=LOC_ALIKE13`): `NO` se interpreta como negación (`NO` → `OK` / *«De acuerdo.»*), mientras que `SE` sí funciona como `SURESTE` y `NOROESTE` completo funciona sin problemas.

---

## 3. Coherencia visual, sonora y narrativa

- **Cobertura visual:** `31/31` salas estables de `CH_MAZE_ALIKE` cubiertas en `vector_manifest.json` (incluyendo las alias compartidas `LOC_ALIKE1` y `LOC_MAZEEND1`) y transición a `PITCH_DARK` verificada al apagar la lámpara.
- **Audio por bioma:** `31/31` salas clasificadas como `cavern` (`LOC_WESTBANK` adyacente en `water`).
- **Tono literario:** descripciones de `NOBACK`, migas de pan, cofre del pirata, robo del pirata y combate con enanos íntegros en español.

---

## 4. Lista priorizada de hallazgos

| ID | Severidad | Descripción | Recomendación |
| :--- | :---: | :--- | :--- |
| `QA-04-01` | **`P1` (`RESOLVED CAR-QA-004-FIX`)** | `TIRAR EL HACHA` ante un enano ejecuta `DROP AXE` (*«Soltado: Hacha del enano.»*) en lugar de `THROW AXE`, desarmando al jugador en combate. | Resuelto en `_preprocess_command()`: si el stem es `TIRA`/`TIRAR` con objeto `AXE` y hay objetivo enemigo en la sala (enano activo, dragón, trol, ogro u oso), reescribe a `THROW AXE`; sin enemigos conserva `DROP AXE`. |
| `QA-04-02` | **`P2`** | `NO` como abreviatura de `NOROESTE` devuelve `"De acuerdo."` por colisión con la negación `"no"` (`SE`, `NE`, `SO` o `NOROESTE` completo no colisionan). | Documentado como limitación natural del español (`no` = negación); `NOROESTE` completo funciona. |

**Resumen numérico `CH_04`:** `0 P0` · `0 P1` abiertos (`1 P1` resuelto en `CAR-QA-004-FIX`) · `1 P2`.

---

## 5. Resolución (`CAR-QA-004-FIX`)

- `interpreter.gd`: en `_preprocess_command()`, `TIRAR`/`TIRA` + `AXE` se reescribe a `THROW AXE` cuando hay objetivo enemigo en la sala (enano activo, dragón, trol, ogro u oso sin domar), preservando `DROP AXE` fuera de combate.
- `test_playtest_ch04.gd`: promovido `TIRAR EL HACHA` a aserciones de regresión tanto frente a enano (`THROW AXE`) como sin enemigos (`DROP AXE`) -> `109 checks, 0 failures`.
