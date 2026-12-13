# CAR-CORE-006 — CH_04 Maze + RNG determinista + enanos/pirata/hacha

**Estado:** `CLOSED / PASS` — cierre técnico. Fecha: 2026-12-13.
**Baseline:** `d123343e91fdf09648938587ce9219b3f9e33df4`.

## Alcance y fuentes

Corte de implementación: habilitación de CH_04 (Maze All Alike), RNG determinista
compatible con el LCG del upstream, y los sistemas transversales de enanos,
pirata y hacha. Autoridad de datos: YAML de Open Adventure; no se inventaron
mensajes, condiciones ni texto.

## Cambios

### T1 — Habilitación de CH_04
- `world_data.gd`: 33 locations de `CH_MAZE_ALIKE` agregadas a
  `AUTHORIZED_ADDITIONAL_LOCATIONS`. Mundo jugable 64 → 97; inertes 121 → 88.
- Tests de aislamiento/frontera actualizados a 97/88 sin debilitar el invariante.
- La tabla «Frontier de capítulo» de CH_01 no cambió (sigue listando `LOC_FOOF3`
  y `LOC_NOMAKE`); CH_04 no altera las reglas de salida de CH_01.

### T2 — RNG determinista + `nodwarves`
- `oa_rng.gd` (nuevo): LCG del upstream (`A=1093, C=221587, M=1048576`),
  `randrange`, `pct`, `set_seed` con semilla configurable por sesión.
- `nodwarves` soportado en el estado del intérprete.

### T3 — Enanos, pirata y hacha
- `game_state.gd` + `interpreter.gd`: `dwarfmove()`, `spotted_by_pirate()`,
  lanzamiento de cuchillos, `throwit()`/`attack()`, aparición progresiva
  (`dflag`), robo del pirata al cofre en el laberinto.

### T4 — Tests-oráculo
- `test_upstream_dwarf.gd`, `test_upstream_pirate.gd`, `test_upstream_axeorama.gd`,
  `test_upstream_knife.gd` (escenarios focales sembrados de cada `.log`).
- `verify.ps1` registra los cuatro.

## Verificación y límites

- `verify.ps1`: ALL CHECKS PASSED (7/7 fases); 22 scripts de engine en verde.
- Counts jugable/inerte reconciliados a 97/88.

## Límites honestos (declarados, no ocultos)

1. **PRNG no bit-exacto:** `OaRng.randrange()` devuelve el valor del estado
   pre-actualización, lo que difiere de la semántica de `misc.c rnd()`. Las
   seeds de los `.log` no reproducen byte-a-byte el resultado del C; los tests
   usan escenarios focales, no replay completo. La exactitud bit del PRNG queda
   pendiente.
2. **Replay completo de `.log` no intentado:** la divergencia preexistente
   pájaro-vs-serpiente impide el replay determinista completo; los tests
   ejercitan la mecánica con escenarios focales sembrados.
3. La divergencia `JUMP` en `LOC_EASTBANK` sigue intacta (corte de datos).

## Pendientes observados, fuera de este corte

- Exactitud bit-a-bit del PRNG (`randrange` post-update vs pre-update).
- Reconciliar la divergencia pájaro-vs-serpiente para permitir replay completo.
- CH_05 (Bedquilt) es la siguiente frontera.
