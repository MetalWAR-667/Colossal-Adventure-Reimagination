# Subsuelo (`CH_02`–`CH_11`) — Contrato de producción vectorial

`CAR-ART-006`, 2026-12-14. Extiende [CH01_VECTOR_ART_CONTRACT.md](CH01_VECTOR_ART_CONTRACT.md) sin modificar `LOC_START` ni las 11 piezas ya producidas de `CH_01` (`GPL-3.0-or-later`).

---

## 1. Continuidad con la Dirección C — Línea solar

Todo el subsuelo (`CH_02`–`CH_11`) conserva exactamente la arquitectura visual y técnica del piloto de superficie:

- **Lienzo y proporción:** **736 × 400** (`1,84:1`), escala uniforme en UI.
- **Formato de datos:** `CAR-ART-002-experimental-v1` (`room`, `grid`, `background`, `ink`, `seconds`, `lines` y `regions`). Sin dialectos ni algoritmos nuevos.
- **Trazos y relleno:** tinta verde carbón `#333d37`, contorno `2,6 px`, detalle `1,35 px`, polilíneas aplanadas (error máximo `0,25 px`), masas planas rellenas mediante BFS de 4 vecinos por región y validación determinista contra el raster Python.
- **Reproducción:** objetivo **3,5 s a 1×** (`1,4 s` contornos, `0,7 s` detalles, `1,4 s` regiones), con coincidencia exacta entre final animado y Omitir.

---

## 2. Subpaletas autorizadas del subsuelo (`CH_02`–`CH_11`)

La base cálida de cuaderno (`#f8efdc`) y la tinta `#333d37` se mantienen como ancla de lectura. Cada bioma subterráneo emplea masas planas de su subpaleta sin degradados, texturas de ruido ni luces animadas:

| Bioma / zonas | Colores hex principales | Uso previsto |
|---|---|---|
| **Roca cavernosa y pasajes** | `#d9d2c3`, `#b9b1a1`, `#8d887d`, `#686660` | Paredes calizas, túneles, laberintos, salas secas |
| **Piedra anaranjada / estalactitas** | `#e7c29e`, `#d89b6a`, `#b8764c` | `LOC_BIRDCHAMBER`, `LOC_PITBRINK`, `LOC_TOPSTALACTITE` |
| **Niebla y abismos** | `#edf3f0`, `#cfe0dc`, `#93adaa` | `LOC_MISTHALL`, `LOC_SWCHASM`, `LOC_NECHASM`, `LOC_MISTY` |
| **Cristal y espejos** | `#d6eff0`, `#9fd4d8`, `#5c959b` | `FISSURE` (puente de cristal), `LOC_MIRRORCANYON` |
| **Resplandor verde Plover** | `#a8cfa6`, `#6ca379`, `#3f6b56` | `LOC_PLOVER`, `LOC_ALCOVE` (luz lejana) |
| **Agua subterránea y embalse** | `#9bc9cc`, `#66a8ae`, `#4a858d` | `LOC_WATERFALL`, `LOC_RESERVOIR`, `LOC_RESBOTTOM`, `LOC_SMALLPIT` |
| **Volcán, lava y azufre** | `#e5a64e`, `#d96b43`, `#9c4333`, `#cfc178` | `LOC_BREATHTAKING`, `LOC_WARMWALLS`, `LOC_BOULDERS2` |
| **Madera, hierro y salas construidas** | `#92745a`, `#8f5c47`, `#737b78` | `DOOR`, `LOC_NE`, `LOC_SW`, `LOC_ANTEROOM`, puentes y vagonetas |
| **Oscuridad (`PITCH_DARK`)** | `#242b27`, `#333d37`, `#3e4942`, `#4e5b53` | Escena común cuando el jugador está sin luz |

---

## 3. Presupuesto real de salas y criterio de agrupación

Auditoría verificada sobre [structural_world.json](../07_godot_open_adventure/godot/data/structural_world.json) (`185` ubicaciones):

- **162 salas estables (*standing*):**
  - `31` en `CH_01` ya cubiertas (`10` escenas base + `2` variantes de `GRATE` + `LOC_SEWER`).
  - **`131` salas estables pendientes (`CH_02`–`CH_11`)**, que corresponden a **`104` descripciones literalmente únicas**.
- **21 salas forzadas / transitorias / letales** (`LOC_FOOF1..6`, `LOC_CRACK`, `LOC_CLIMBSTALK`, `LOC_NOCLIMB`, `LOC_PLANTTOP`, `LOC_PARALLEL1/2`, `LOC_CLIFFTOP`, `LOC_BADDIRECTION`, `LOC_NECKBROKE`, `LOC_NOMAKE`, `LOC_DOME`, `LOC_SNAKEBLOCK`, `LOC_FOOTSLIP`, `LOC_GRUESOME`, más `LOC_SEWER` ya ilustrado): **0 nuevas ilustraciones requeridas**.
- **2 salas nulas/vacías** (`LOC_NOWHERE`, `LOC_BUILDING1`): **0 ilustraciones**.

El lote de producción futuro decidirá expresamente si se ilustran las **104 descripciones únicas** o si `LOC_DIFFERENT1..11` y los callejones menores comparten plantillas modulares (`~92–96` piezas base).

---

## 4. Contrato del manifiesto de datos y estados ambientales

A partir de `CAR-ART-006`, el runtime no hardcodea rutas ni estados por sala en GDScript; consume [vector_manifest.json](../07_godot_open_adventure/godot/data/vector_manifest.json):

- `scenes`: mapa `scene_id -> res://...json` con todas las piezas progresivas compiladas.
- `aliases`: mapa `location_id -> scene_id` para salas distintas que comparten ilustración (p. ej. `LOC_ALIKE1..14`, `LOC_MAZEEND*`, `LOC_SECRET4..6`).
- `prefix_aliases`: lista ordenada `{ "prefix", "target" }` (p. ej. `LOC_FOREST* -> LOC_FOREST`).
- `state_bindings`: mapa `location_id -> { "object": "<OBJECT_ID>", "variants": { "<STATE_NAME>": "<scene_id>" } }` para enlazar estados reales del motor sin lógica específica por sala.

Candidatos naturales para `state_bindings` en producción subterránea: `FISSURE` (`LOC_EASTBANK` / `LOC_WESTBANK`), `PLANT` (`LOC_WESTPIT` / `LOC_WESTEND` / `LOC_EASTEND`), `RESER` (`LOC_RESERVOIR`), `CHASM` (`LOC_SWCHASM` / `LOC_NECHASM`), `VEND` (`LOC_DEADEND13`), `MIRROR` (`LOC_MIRRORCANYON`) y `DOOR` (`LOC_IMMENSE`).

Decisiones cerradas para los lotes `CAR-ART-007` a `CAR-ART-011`:
- **Oscuridad (`PITCH_DARK`):** escena común enlazada mediante `"dark_scene": "PITCH_DARK"` en `vector_manifest.json` cuando `interpreter._is_dark_here()` es verdadero.
- **`LOC_DIFFERENT1..11`:** 11 variaciones distintas en `CAR-ART-010`.
- **Variantes de estado ambiental (`FISSURE`, `PLANT`, `DOOR`, `RESER`, `MIRROR`, `CHASM`, `VEND`):** diferidas al corte final de pulido `CAR-ART-011`.
