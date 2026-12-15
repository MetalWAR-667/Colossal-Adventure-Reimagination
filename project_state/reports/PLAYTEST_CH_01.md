# Informe de Playtest QA — `CH_01` (`CH_SURFACE`: El Mundo de la Superficie)

- **Corte:** `CAR-QA-001`
- **Fecha:** `2026-12-15`
- **Baseline:** `66626f2a480be4544774fa29804df6600133b847`
- **Idioma / Runtime:** `es` (español) en Godot 4.7.2 headless (`Dummy` audio driver)
- **Script de regresión:** [test_playtest_ch01.gd](../../07_godot_open_adventure/godot/tests/test_playtest_ch01.gd) (`95 checks, 0 failures` tras `CAR-QA-001-FIX`)

---

## 1. Transcripción resumida de la partida

| Orden | Ubicación | Escena / Bioma | Respuesta observada (resumen) |
| :--- | :--- | :--- | :--- |
| `MIRAR` | `LOC_START` | `LOC_START` / `surface` | *«Estás al final de un camino, frente a una casita de ladrillo. Te rodean árboles…»* |
| `AYUDA` | `LOC_START` | `LOC_START` / `surface` | Lista completa de órdenes en español + sinónimos clásicos e `IDIOMA ES/EN`. |
| `INVENTARIO` / `PUNTOS` / `LICENCIAS` | `LOC_START` | `LOC_START` / `surface` | *«No llevas nada…»*, `Puntuación: 32 — … principiante`, aviso GPL-3.0. |
| `DENTRO` | `LOC_BUILDING` | `LOC_BUILDING` / `surface` | Entra en la casita y lista botella, comida, llaves y lámpara en español. |
| `COGER LLAVES` / `TOMAR LAMPARA` / `AGARRAR COMIDA` / `RECOGER BOTELLA` | `LOC_BUILDING` | `LOC_BUILDING` / `surface` | Los 4 sinónimos recogen correctamente cada objeto (`Cogido: …`). |
| `BEBER AGUA` / `LLENAR BOTELLA` / `VACIAR AGUA` | `LOC_BUILDING` | `LOC_BUILDING` / `surface` | Bebida, rellenado en el arroyo de la casita y vaciado operativo. |
| `ENCENDER LAMPARA` / `APAGAR LAMPARA` / `INV` | `LOC_BUILDING` | `LOC_BUILDING` / `surface` | Cambian `LAMP_BRIGHT` ↔ `LAMP_DARK` e `INV` lista los 4 objetos en español. |
| `SALIR` → `OESTE` ×2 → `ESTE` ×2 | `LOC_HILL` / `LOC_ROADEND` | `LOC_HILL` / `LOC_ROADEND` | Recorrido completo del camino oeste y retorno a `LOC_START`. |
| `BOSQUE` | `LOC_FOREST1` | `LOC_FOREST` / `surface` | Entra en bosque y resuelve el alias visual `LOC_FOREST`. |
| `SUR` → `SUR` → `ARROYO` | `LOC_VALLEY` → `LOC_SLIT` | `LOC_VALLEY`/`LOC_SLIT` / `water` | Cambia al bioma de audio `water`; `ARROYO` en `LOC_SLIT` dispara `LOC_SEWER`: *«¡No cabes por una ranura de dos pulgadas!»*. |
| `DEJAR LLAVES` → `SUR` → `ABRIR REJA` → `BAJAR` | `LOC_GRATE` | `GRATE_CLOSED` / `surface` | Sin llaves bloquea `ABRIR REJA` (*«¡No tienes llaves!»*) y `BAJAR` (*«reja… cerrada con llave»*). |
| `NORTE` → `COGER LLAVES` → `SUR` → `ABRIR REJA` | `LOC_GRATE` | `GRATE_OPEN` / `surface` | Abre la reja y cambia la escena a `GRATE_OPEN`. |
| `BAJAR` → `SUBIR` → `CERRAR REJA` → `ABRIR REJA` | `LOC_BELOWGRATE` ↔ `LOC_GRATE` | `LOC_BELOWGRATE` (`cavern`) ↔ `GRATE_CLOSED`/`OPEN` | Transición de bioma `surface` → `cavern`, cierre y reapertura operativos. |
| `GUARDAR` / `¡imbécil!` | `LOC_GRATE` | `GRATE_OPEN` / `surface` | Instrucciones de guardado en español; respuesta ingeniosa *«¡Le dijo la sartén al cazo!»*. |

---

## 2. Evaluación del parser en español

### Sinónimos validados (`PASS`)
- Movimiento: `MIRAR`, `EXAMINAR`, `DENTRO`, `SALIR`, `NORTE`, `SUR`, `ESTE`, `OESTE`, `SUBIR`, `BAJAR`, `BOSQUE`, `ARROYO`.
- Acciones: `COGER`, `TOMAR`, `AGARRAR`, `RECOGER`, `DEJAR`, `ABRIR`, `CERRAR`, `ENCENDER`, `APAGAR`, `BEBER`, `LLENAR`, `VACIAR AGUA`, `INVENTARIO`/`INV`, `AYUDA`, `PUNTOS`, `GUARDAR`, `LICENCIAS`.

### Sondeos de lenguaje natural y fricciones observadas
- `ENTRAR` / `ENTRAR CASA` en `LOC_START` → **`"No sé aplicar esa palabra aquí."`** (`ENTRA` está ligado a `ENTRANCE` para la reja, no a `INSIDE`/`ENTER`).
- `VACIAR BOTELLA` → **`"No puedes llenar eso."`** (`POUR` exige el líquido `AGUA`; con `BOTELLA` responde un mensaje confuso de «llenar»).
- `COGER LAS LLAVES` / `ABRIR LA REJA` → **`"Limítate a órdenes de 1 o 2 palabras, por favor."`** (los artículos españoles `el`/`la`/`los`/`las` disparan la regla de 2 palabras).
- `SALIR AFUERA` en `LOC_START` → respuesta genérica `WHERE_QUERY` (*«Aquí no sé qué es dentro y qué es fuera…»*).

---

## 3. Coherencia visual, sonora y narrativa

- **Cobertura visual:** `31/31` salas estables de `CH_SURFACE` resueltas en `vector_manifest.json` (`LOC_START`, `LOC_BUILDING`, `LOC_HILL`, `LOC_ROADEND`, `LOC_VALLEY`, `LOC_SLIT`, `LOC_CLIFF`, `LOC_LEDGE`, `LOC_FOREST1..22` → alias `LOC_FOREST`, más `LOC_SEWER` y `LOC_GRATE` con `GRATE_CLOSED` ↔ `GRATE_OPEN`).
- **Coherencia de audio:** transición automática verificada entre `surface` (`LOC_START`, `LOC_BUILDING`, `LOC_GRATE`), `water` (`LOC_VALLEY`, `LOC_SLIT`) y `cavern` (`LOC_BELOWGRATE`).
- **Tono literario:** descripciones y mensajes consistentes en segunda persona, sin fugas de texto crudo en inglés en las interacciones de `CH_01`.

---

## 4. Lista priorizada de hallazgos

| ID | Severidad | Descripción | Recomendación (para `CAR-QA-001-FIX` o backlog) |
| :--- | :---: | :--- | :--- |
| `QA-01-01` | **`P1` (RESUELTO en `CAR-QA-001-FIX`)** | `VACIAR BOTELLA` devolvía `"No puedes llenar eso."` cuando `BOTTLE` tenía agua. | `_do_pour()` resuelve ahora `BOTTLE` al líquido contenido (`WATER`/`OIL`) o al mensaje de vacío `POUR`. |
| `QA-01-02` | **`P1` (RESUELTO en `CAR-QA-001-FIX`)** | `ENTRAR` / `ENTRAR CASA` en `LOC_START` devolvían `"No sé aplicar esa palabra aquí."`. | `_preprocess_command()` añade fallback contextual desde `ENTRANCE` a `INSIDE`/`ENTER` o al destino explícito cuando la sala no tiene regla `ENTRANCE`. |
| `QA-01-03` | **`P1` (RESUELTO en `CAR-QA-001-FIX`)** | Órdenes cotidianas con artículos (`ABRIR LA REJA`, `COGER LAS LLAVES`, `ENTRAR A LA CASA`) chocaban con `TWO_WORDS`. | `submit()` compacta artículos/preposiciones españoles (`_SPANISH_FILLERS`) en modo `es` sin alterar entradas inglesas ni órdenes reales de >2 palabras. |
| `QA-01-04` | **`P2`** | Pleonasmo `SALIR AFUERA` en exterior devuelve aviso genérico de interior/exterior. | Comportamiento heredado de `main.c`; aceptable salvo que se quiera suavizar. |

**Resumen numérico `CH_01` (actualizado tras `CAR-QA-001-FIX`):** `0 P0` · `0 P1 abiertos` (3 resueltos) · `1 P2`.
