# CAR-CORE-009 — Cierre de cueva, endgame, scoring completo, croak y Save/Resume

**Estado:** `CLOSED / PASS` — cierre técnico. Fecha: 2026-12-14.
**Baseline:** `14c925f3bea951bfb7dd7b70e9dcb275ac5c62c6`.

## Alcance y fuentes

Corte final de motor lógico. Autoridad de datos: el YAML de Open Adventure; no se
inventaron condiciones ni textos fuera de las claves existentes.

## Cambios

### T1 — `closecheck` y endgame `BLAST`
- `_closecheck()` porta `main.c:closecheck` (~935-990): descuentos por umbral de
  turnos, `clock1`/`clock2`, aviso `CAVE_CLOSING` con cierre de la reja, retirada
  del puente de cristal, muerte de enanos/pirata, retirada del trol y el oso,
  liberación de cadena y hacha; cierre definitivo (`CAVE_CLOSED`) con traslado
  al depósito final vía `_setup_repository()`.
- `_do_blast()` implementa la detonación con sus desenlaces (`BONUS_SPLATTER`,
  `BONUS_DEFEAT`, `BONUS_VICTORY`) según ubicación y estado del objeto.
- `_do_bigword()` para la secuencia `FEE`/`FIE`/`FOE`/`FOO`/`FUM`.

### T2 — Scoring completo y `croak` completo
- `_score()`/`_score_detail()` cubren `score.c` al 100 %: tesoros depositados,
  vistos y llevados, `dflag`, cierre de la cueva, bonus de `BLAST`, penalización
  por muertes y `saved`, revista de Witt's End y descuento por pistas
  (`HINT_PENALTIES`); clases por umbral del YAML. El máximo verificado es 430 y
  la partida completa puntúa 428 (`endgame428`).
- `croak`: pérdida/reubicación de objetos portados y límite de reencarnaciones.

### T3 — Save / Resume
- `_serialize_state()` / `_deserialize_state()` serializan el estado completo:
  ubicación y ubicaciones previas, `visited`, `object_place`, `object_state`,
  turnos, lámpara, muertes, `dflag`/`dtotal`/`dkill`/`knfloc`/`chloc`/`chloc2`,
  `dwarves`, `pirate_seen`, `tally`, `clock1`/`clock2`, `closed`, `bonus`,
  `clshnt`, `novice`, `saved`, `trnluz`, `panic`, `foobar`, `seenbigwords`,
  `found_objects`, `hints_used`, el **estado LCG** (`rng.state`) y `zzword`.
- `oa_rng.gd`: `set_state()` restaura el valor exacto del generador.
- `SAVE`/`RESUME` escriben y leen JSON bajo `user://`, con nombre saneado.

### T4 — Tests y documentación
- `test_upstream_endgame_blast.gd`: oráculo de `endgame428.log` (10 checks),
  incluida la puntuación de 428/430 y los tres desenlaces de `BLAST`.
- `test_save_resume.gd` (nuevo, 20 checks): round-trip completo, determinismo
  del RNG tras restaurar, coste de 5 puntos por guardar, y rechazo de archivo
  ausente o corrupto sin mover al jugador ni alterar el inventario.
- `verify.ps1` registra ambos. `README.md` documenta scoring completo, cierre de
  cueva, mapa completo y Save/Resume.

## Verificación y límites

- `verify.ps1`: ALL CHECKS PASSED (7/7 fases); `run_tests.gd` 1522 checks;
  endgame blast 10/10; save/resume 20/20.
- Test-first en lo añadido por el padre: el test de save/resume se escribió
  primero y reveló un **bug real** en `_save_path_for()` — usaba
  `is_valid_identifier()` por carácter, que descarta los dígitos sueltos, de modo
  que un nombre como `car_core_009_roundtrip` se guardaba como
  `car_core__roundtrip`. Corregido con una lista blanca explícita; se corrigió
  también una aserción propia que contradecía la regla ya establecida (un comando
  rechazado consume un turno).

## Divergencia declarada respecto al upstream

El build histórico reconstruido **declara `SAVERESUME_DISABLED`** ("Save and
resume are disabled"). `SAVE`/`RESUME` aquí son una **extensión deliberada del
proyecto**, no una fidelidad al original, y así queda documentado en
`07_godot_open_adventure/README.md`. Se implementan con las claves de mensaje ya
existentes (`RESUME_HELP`, `BAD_SAVE`).

## Nota de proceso

La implementación la inició un subagente que quedó bloqueado por cuota del
proveedor (429) dejando trabajo parcial. El padre inspeccionó ese estado, retiró
un archivo de depuración (`_dbg_witt.gd`), registró los tests en `verify.ps1`,
añadió la cobertura faltante de Save/Resume y completó la verificación.

## Pendientes observados, fuera de este corte

- Sonido e ilustraciones de capítulos posteriores al CH_01.
- `BIRD_CAGED` y otros detalles menores de `vcarry` ya quedaron cubiertos por
  CAR-CORE-008; no se reabren aquí.
