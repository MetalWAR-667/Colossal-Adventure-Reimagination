# Informe de Playtest QA — `CH_02` (`CH_ENTRY`: Entrada a la Cueva y Fisura)

- **Corte:** `CAR-QA-002`
- **Fecha:** `2026-12-15`
- **Baseline:** `afe00bcab0b58078b42fa023609cf41cca49041e`
- **Idioma / Runtime:** `es` (español) en Godot 4.7.2 headless (`Dummy` audio driver)
- **Script de regresión:** [test_playtest_ch02.gd](../../07_godot_open_adventure/godot/tests/test_playtest_ch02.gd) (`56 checks, 0 failures` tras `CAR-QA-002-FIX`)

---

## 1. Transcripción resumida de la partida

| Orden | Ubicación | Escena / Bioma | Respuesta observada (resumen) |
| :--- | :--- | :--- | :--- |
| `ENTRAR` → `ABRIR LA REJA` → `BAJAR` | `LOC_BELOWGRATE` | `LOC_BELOWGRATE` / `cavern` | Entra en la cueva tras el arreglo `CAR-QA-001-FIX` y cambia al bioma `cavern`. |
| `GATEAR` → `COGER LA JAULA` | `LOC_COBBLE` | `LOC_COBBLE` / `cavern` | *«Sigues en el paso de adoquines… Cogido: Jaula de mimbre.»* |
| `OESTE` (lámpara apagada) | `LOC_DEBRIS` | `PITCH_DARK` / `cavern` | *«Está todo negro como boca de lobo. Si sigues avanzando, probablemente caerás en un pozo.»* |
| `ENCENDER LA LAMPARA` → `COGER LA VARA` | `LOC_DEBRIS` | `LOC_DEBRIS` / `cavern` | Enciende, re-describe los escombros al instante y coge *Vara negra*. |
| `XYZZY` ×2 | `LOC_BUILDING` ↔ `LOC_DEBRIS` | `LOC_BUILDING` / `LOC_DEBRIS` | *«>>¡Puf!<<»* ida y vuelta entre la casita y la sala de escombros. |
| `SUBIR` → `OESTE` → `COGER EL PAJARO` (con vara) | `LOC_BIRDCHAMBER` | `LOC_BIRDCHAMBER` / `cavern` | El pájaro se inquieta y escapa mientras llevas la vara negra. |
| `DEJAR LA VARA` → `COGER EL PAJARO` → `COGER LA VARA` | `LOC_BIRDCHAMBER` | `LOC_BIRDCHAMBER` / `cavern` | *«Cogido: Pajarillo enjaulado.»* (`BIRD_CAGED`) y recupera la vara. |
| `OESTE` → `OESTE` (`LOC_CRACK`) → `BAJAR` | `LOC_PITTOP` → `LOC_MISTHALL` | `LOC_PITTOP` / `LOC_MISTHALL` | *«La grieta es demasiado estrecha…»* y descenso a la Sala de las Nieblas. |
| `SUR` → `COGER EL ORO` → `NORTE` → `SUBIR` | `LOC_NUGGET` → `LOC_MISTHALL` | `LOC_MISTHALL` / `cavern` | Con la pepita de oro encima, `LOC_DOME` bloquea la subida: *«La cúpula es imposible de escalar.»* |
| `DEJAR EL ORO` → `SUBIR` → `BAJAR` → `COGER EL ORO` | `LOC_PITTOP` ↔ `LOC_MISTHALL` | `LOC_MISTHALL` / `cavern` | Sin la pepita vuelve a subir sin problema. |
| `OESTE` → `CRUZAR` (sin puente) | `LOC_EASTBANK` | `LOC_EASTBANK` / `water` | Cambia a bioma `water`; *«No hay modo de cruzar la fisura.»* |
| `AGITAR LA VARA` → `CRUZAR` → `COGER LOS DIAMANTES` | `LOC_WESTBANK` | `LOC_WESTBANK_BRIDGED` / `water` | Puente de cristal activado, cruce y *«Cogido: Varios diamantes.»* |
| `CRUZAR` → `AGITAR LA VARA` | `LOC_EASTBANK` | `LOC_EASTBANK` / `cavern`/`water` | *«¡El puente de cristal se ha desvanecido!»* y vuelve a `LOC_EASTBANK`. |

---

## 2. Evaluación del parser en español

### Sinónimos validados (`PASS`)
- `GATEAR`, `OESTE`, `SUBIR`, `BAJAR`, `CRUZAR`, `XYZZY`.
- Con artículos españoles (grazias a `CAR-QA-001-FIX`): `COGER LA JAULA`, `ENCENDER LA LAMPARA`, `COGER LA VARA`, `COGER EL PAJARO`, `DEJAR LA VARA`, `COGER EL ORO`, `AGITAR LA VARA`, `COGER LOS DIAMANTES`.
- Sondeos alternativos validados: `COGER PEPITA`, `BLANDIR VARA`, `CRUZAR PUENTE`, `CRUZAR GRIETA`.

### Fricción observada en sondeo
- `PROBE [enjaular_pajaro] 'ENJAULAR PAJARO'` → **`"No sé aplicar esa palabra aquí."`** (equivalente español del histórico `CAGE BIRD`, no reconocido todavía en `_word_is_cage()`).

---

## 3. Coherencia visual, sonora y narrativa

- **Cobertura visual:** `10/10` salas estables de `CH_ENTRY` resueltas en `vector_manifest.json`.
- **Estados dinámicos:** `PITCH_DARK` en `LOC_DEBRIS` a oscuras se limpia al instante al encender la lámpara; `FISSURE` conmuta limpiamente `LOC_EASTBANK` ↔ `LOC_EASTBANK_BRIDGED` y `LOC_WESTBANK` ↔ `LOC_WESTBANK_BRIDGED`.
- **Audio por bioma:** transición automática entre `cavern` (`LOC_BELOWGRATE`, `LOC_DEBRIS`, `LOC_MISTHALL`) y `water` (`LOC_EASTBANK`, `LOC_WESTBANK`).
- **Tono literario:** descripciones vivas, claras y fieles al misterio clásico sin fugas en inglés.

---

## 4. Lista priorizada de hallazgos

| ID | Severidad | Descripción | Recomendación |
| :--- | :---: | :--- | :--- |
| `QA-02-01` | **`P1` (RESUELTO en `CAR-QA-002-FIX`)** | `ENJAULAR PAJARO` devolvía `"No sé aplicar esa palabra aquí."`. | `_preprocess_command()` acepta ahora los stems `ENJAU` y `ATRAP` junto a `_word_is_cage()` para `BIRD` cuando `CAGE` está presente. |
| `QA-02-02` | **`P2`** | `OESTE` desde `LOC_PITTOP` rebota en `LOC_CRACK` y repite la descripción corta de `LOC_PITTOP`. | Comportamiento fiel al `adventure.yaml` original (`LOC_CRACK` forzado). |

**Resumen numérico `CH_02` (actualizado tras `CAR-QA-002-FIX`):** `0 P0` · `0 P1 abiertos` (1 resuelto) · `1 P2`.
