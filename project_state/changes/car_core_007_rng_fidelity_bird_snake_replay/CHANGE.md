# CAR-CORE-007 — Fidelidad RNG, pájaro-serpiente y primer replay completo

**Estado:** `CLOSED / PASS` — cierre técnico. Fecha: 2026-12-14.
**Baseline:** `60265ca71f83b0df711ba56f180e396010bb7da0`.

## Alcance y fuentes

Corte quirúrgico de fidelidad. Sin modificar JSON generados ni el YAML.

## Cambios

### T1 — Bit-exactitud del PRNG (verificada, no corregida)
- Lectura de `misc.c:get_next_lcg_value()` (764-776): el C captura `old_x`,
  actualiza `lcg_x = (A*x+C)%M` y devuelve `old_x` (estado **pre-actualización**),
  igual que `oa_rng.gd`. El PRNG ya era bit-exacto; el hallazgo de CAR-CORE-006
  ("difiere de `misc.c rnd()`") era un falso positivo.
- `test_oa_rng_bitexact.gd` (44 checks): secuencia de referencia del LCG
  calculada a mano contra `OaRng`. Sin cambios en `oa_rng.gd`.

### T2 — Reconciliación pájaro vs serpiente
- `interpreter.gd`:
  - `_is_here()` ahora refleja `HERE(OBJ) = AT(OBJ) || TOTING(OBJ)`.
  - `_drop_bird()` cubre la quema por dragon-bars, el ataque a la serpiente y
    el estado forestal/uncaged al liberar.
  - Acoplamiento pájaro-jaula al soltar; resolución intransitiva de
    `open`/`lock` (almeja/ostra/puerta/reja/cadena).

### T3 — Primer replay completo
- `test_upstream_snake_food.gd` (17 checks): replay completo de
  `codigo_fuente_open_adventure/tests/snake_food.log` (seed 1951269982) por
  CH_01–CH_04 con pájaro y serpiente, verificando ubicaciones y estado final
  contra el `.chk`.
- `verify.ps1` registra el nuevo oráculo.

## Verificación y límites

- `verify.ps1`: ALL CHECKS PASSED (7/7 fases).
- `run_tests.gd`: 865 checks.
- `BIRD_CAGED` no se setea en `_do_carry()` (divergencia preexistente de
  `vcarry()`); queda fuera del bloqueo de replay resuelto aquí.
- La divergencia `JUMP` en `LOC_EASTBANK` queda intacta.

## Pendientes observados, fuera de este corte

- Estado `BIRD_CAGED` en `_do_carry()` (divergencia de `vcarry()`).
- Divergencia `JUMP` en `LOC_EASTBANK` (corte de datos).
- CH_05 (Bedquilt) es la siguiente frontera.
