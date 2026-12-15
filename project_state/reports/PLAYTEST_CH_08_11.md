# Informe de Playtest QA — `CH_08` + `CH_11` (`CH_REPOSITORY` + `CH_SPECIAL`: Volcán, Trol, Oso y Repositorio Final)

- **Corte:** `CAR-QA-009`
- **Fecha:** `2026-12-15`
- **Baseline:** `57f8e0d84c48cfa50ed8021069ef42cdbb8945d2`
- **Idioma / Runtime:** `es` (español) en Godot 4.7.2 headless (`Dummy` audio driver)
- **Script de regresión:** [test_playtest_ch08_11.gd](../../07_godot_open_adventure/godot/tests/test_playtest_ch08_11.gd) (`85 checks, 0 failures`, actualizado en `CAR-QA-009-FIX`)

---

## 1. Transcripción resumida de la partida

| Orden | Ubicación | Escena / Bioma | Respuesta observada (resumen) |
| :--- | :--- | :--- | :--- |
| `MIRAR` → `BAJAR` / `SUBIR` (`LOC_WINDING`) | `LOC_WINDING` → `LOC_LOWROOM` / `LOC_SWCHASM` | `LOC_SWCHASM_BRIDGED` / `water` | Puente colgante sobre el abismo (*«¡Alto! Pague al trol.»*). |
| `LANZAR EL ORO` → `NORESTE` | `LOC_SWCHASM` → `LOC_NECHASM` | `LOC_NECHASM_BRIDGED` / `water` | El trol atrapa el oro y permite cruzar el puente (`Special 3`). |
| `SUROESTE` con `BEAR` / `SALTAR` sin puente (aislados) | `LOC_NECHASM` → `LOC_SWCHASM` / `LOC_NOMAKE` | `LOC_SWCHASM` / `water` | El peso del oso derrumba el puente (`BRIDGE_WRECKED`, `DEATH_PENDING`) y `SALTAR` cae a `LOC_NOMAKE`. |
| `NORESTE` → `ESTE` → `NORESTE` → `NORTE` → `SALTAR` (aislado) | `LOC_CORRIDOR` → `LOC_FORK` → `LOC_WARMWALLS` → `LOC_BREATHTAKING` | `LOC_BREATHTAKING` / `volcano` | Volcán en bioma `volcano`; `SALTAR` cae a `LOC_GRUESOME` (`DEATH_PENDING`). |
| `SUR` → `ESTE` → `COGER LAS ESPECIAS` | `LOC_BOULDERS2` | `LOC_BOULDERS2` / `volcano` | Recoge `Especias exóticas` (`OBJ_63`). |
| `SURESTE` → `SUR` → `ESTE` → `COGER LA CADENA` → `ALIMENTAR AL OSO` → `ABRIR LA CADENA` → `COGER LA CADENA` → `COGER AL OSO` | `LOC_LIMESTONE` → `LOC_BARRENFRONT` → `LOC_BARRENROOM` | `LOC_BARRENROOM` / `cavern` | Doma al oso (`SITTING_BEAR`), abre la cadena (`CHAIN_HEAP`) y ambos acompañan al jugador. |
| `OESTE` → `BIFURCACION` → `OESTE` ×2 → `SOLTAR AL OSO` → `SUROESTE` | `LOC_BARRENROOM` → `LOC_NECHASM` → `LOC_SWCHASM` | `LOC_SWCHASM_BRIDGED` / `water` | El oso ahuyenta al trol (`TROLL_GONE`) y permite cruzar de vuelta. |
| `ROMPER EL ESPEJO` / `LEER LA OSTRA` → `SI` → `SUROESTE` → `BAJAR` → `DETONAR` | `LOC_NE` → `LOC_SW` (cueva cerrada) | `LOC_NE_BROKEN` / `LOC_SW` / `cavern` | Rompe el espejo (`LOC_NE_BROKEN`), lee pista de la ostra (`WAYOUT_CLUE`), y `DETONAR`/`DINAMITAR` logra `BONUS_VICTORY` (además de `SPLATTER`, `DEFEAT` y `REQUIRES_DYNAMITE`). |

---

## 2. Evaluación del parser en español

### Sinónimos validados (`PASS`)
- Objetos y acciones: `LANZAR EL ORO`, `COGER LAS ESPECIAS`, `COGER LA CADENA`, `ALIMENTAR AL OSO`, `ABRIR LA CADENA`, `DESBLOQUEAR LA CADENA`, `COGER AL OSO`, `SOLTAR AL OSO`, `ROMPER EL ESPEJO`, `LEER LA OSTRA`, `DETONAR`, `DINAMITAR`.
- Movimientos: `BIFURCACION`, `VISTA`, `SALTAR`, `NORESTE`, `SUROESTE`, `SURESTE`, `SALIR`.

### Bug crítico detectado en sondeo (`P0`)
- `PROBE [troll_unpaid_noreste] 'NORESTE'` (en `LOC_SWCHASM` con el trol sin pagar) → **`loc=LOC_NECHASM`** (*«Sigues en el lado noreste del abismo… El trol sale de debajo del puente y te corta el paso.»*):
  `interpreter.gd:1133` evalúa la condición de viaje `"with"` mediante `state.is_here(rule.cond_object)`, que solo comprueba `state.object_place` y **no** contempla objetos multi-localidad como `TROLL` (`["LOC_SWCHASM", "LOC_NECHASM"]`). Al devolver `false`, se salta `TROLL_BLOCKS` y permite cruzar el puente gratis.

---

## 3. Coherencia visual, sonora y narrativa

- **Cobertura visual:** `13/13` salas estables de `CH_REPOSITORY` cubiertas en `vector_manifest.json` (incluyendo `LOC_SWCHASM_BRIDGED`, `LOC_NECHASM_BRIDGED`, `LOC_SWCHASM`, `LOC_NE_BROKEN`); `CH_SPECIAL` verificado con `7` pseudo-salas no estables (`0` estables).
- **Audio por bioma:** `volcano` en `LOC_WARMWALLS`, `LOC_BREATHTAKING` y `LOC_BOULDERS2`; `water` en `LOC_SWCHASM` y `LOC_NECHASM`; `cavern` en el resto.

---

## 4. Lista priorizada de hallazgos

| ID | Severidad | Descripción | Recomendación |
| :--- | :---: | :--- | :--- |
| `QA-09-01` | **`P0` (`RESOLVED CAR-QA-009-FIX`)** | **El trol sin pagar no bloquea `NORESTE` en `LOC_SWCHASM` ni `SUROESTE` en `LOC_NECHASM`** porque `interpreter.gd:1133` usa `state.is_here(...)` en lugar de `_is_here(...)` para condiciones `"with"`, ignorando objetos multi-localidad (`TROLL`). | Resuelto en `_condition_holds()` (`interpreter.gd:1133`): `"with"` evalúa `_is_here(rule.cond_object)`, bloqueando ambas orillas con *«El trol se niega a dejarte cruzar.»* hasta que sea pagado o ahuyentado. |
| `QA-09-02` | **`P2`** | `COGER AL OSO` imprime `"Cogido: BEAR."` al faltar cadena de inventario localizada para `BEAR` en `l10n_es/objects.json`. | Pulido menor opcional (se preserva la semántica histórica `inventory: null` de `BEAR`). |

**Resumen numérico `CH_08` + `CH_11`:** `0 P0` abiertos (`1 P0` resuelto en `CAR-QA-009-FIX`) · `0 P1` · `1 P2`.

---

## 5. Resolución (`CAR-QA-009-FIX`)

- `interpreter.gd` (`_condition_holds()` línea 1133): cambiado `state.is_here(rule.cond_object) or state.is_carried(rule.cond_object)` por `_is_here(rule.cond_object)` para soportar objetos multi-localidad (`TROLL`).
- `test_playtest_ch08_11.gd`: promovido el bloqueo del trol sin pagar en ambos extremos (`LOC_SWCHASM` y `LOC_NECHASM`) a aserciones reales (`85 checks, 0 failures`).
