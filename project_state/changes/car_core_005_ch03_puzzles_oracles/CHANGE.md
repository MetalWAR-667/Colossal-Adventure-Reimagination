# CAR-CORE-005 — CH_03 Central Complex + puzles + oráculos

**Estado:** `CLOSED / PASS` — cierre técnico. Fecha: 2026-12-13.
**Baseline:** `73825d97c558bdfd7a9f62030f11b18e20b8e06e`.

## Alcance y fuentes

Corte de implementación: habilitación de CH_03 (Central Complex), puzles
deterministas de sala/objeto y oráculos del upstream. Autoridad de datos: YAML
de Open Adventure; no se inventaron mensajes, condiciones ni texto.

## Cambios

### T1 — Habilitación de CH_03 y frontera
- `world_data.gd`: las 18 locations de `CH_CENTRAL` agregadas a
  `AUTHORIZED_ADDITIONAL_LOCATIONS` (idempotente; CH_01/CH_02 intactos). El
  mundo jugable pasa de 46 a 64 locations; las inertes, de 139 a 121.
- `07_godot_open_adventure/README.md`: fila `LOC_BELOWGRATE` retirada de la
  tabla «Frontier de capítulo» (habilitada desde R5A/R5B/R7).

### T2 — Handlers de puzle
- `interpreter.gd`:
  - `special 3` (puente del trol / oso): cálculo del lado opuesto, estado
    `TROLL_PAIDONCE`, colapso del puente + muerte al cruzar con el oso
    (`main.c:807-863`).
  - `THROW`, `FEED`, `RELEASE`/`FREE` para oso/trol.
  - `Z'ZZZ`: palabra mágica por partida (generada con la semilla determinista);
    `SAY <zzword>` abre `WATERS_PARTED` en el embalse.
  - Vending: `DROP`/`INSERT` coins → `FRESH_BATTERIES` + recarga de la lámpara.
  - `SAYS_PLUGH` contextual.

### T3 — Tests-oráculo
- `test_upstream_troll_bear.gd` (20 checks), `test_upstream_zzword.gd` (9),
  `test_upstream_vending.gd` (9).
- `verify.ps1` registra los tres nuevos oráculos y el death-jump.

## Verificación y límites

- `verify.ps1`: ALL CHECKS PASSED (7/7 fases, incluyendo los nuevos oráculos).
- `run_tests.gd`: 665 checks (557 → 665 por las nuevas salas habilitadas).
- Tests de aislamiento/loader/freeze actualizados a la división 64/121 sin
  debilitar aserciones (mismo invariante, nueva frontera).
- Sin cambios en JSON generados, YAML ni Python. La divergencia `JUMP` en
  `LOC_EASTBANK` queda intacta.

## Nota de alcance

`tools/verify.ps1` quedó editado (registro de los tests nuevos). Estaba fuera
de las superficies inicialmente acotadas al worker (`godot/src/core/`,
`godot/tests/`), pero es un cambio necesario para que la suite ejecute los
oráculos; se incluye en el commit y se declara aquí.

## Pendientes observados, fuera de este corte

- La divergencia `JUMP` en `LOC_EASTBANK` (documentada en CAR-CORE-004) sigue
  pendiente de un corte específico de datos.
- CH_04 (Maze All Alike) es la siguiente frontera por habilitar.
