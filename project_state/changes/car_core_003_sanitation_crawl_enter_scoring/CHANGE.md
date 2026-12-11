# CAR-CORE-003 — Engine Sanitation: CRAWL, locked-ENTER location, scoring doc

**Estado:** `CLOSED / PASS` — cierre técnico. Fecha: 2026-12-11.
**Baseline:** `81049de61bcf01199603be856bb9df3c0b7fd0ce`.

## Alcance y fuentes

Corte de saneamiento del motor y de la documentación del Capítulo 01, sin
alterar el pipeline determinista `YAML -> JSON -> Godot` ni el pipeline
vectorial. La autoridad de datos sigue siendo el YAML de Open Adventure; el
corte corrige dos brechas de fidelidad detectadas en la auditoría estructural
y un sobreprometido documental. No se reinterpreta ninguna fuente ni se
inventa contenido histórico.

## Cambios

- `07_godot_open_adventure/godot/src/core/interpreter.gd`: el fallo de
  movimiento del verbo `CRAWL` sin regla aplicable devuelve ahora el mensaje
  histórico `WHICH_WAY` («¿Por dónde?») en lugar de caer a `CANT_APPLY`, igual
  que la rama `CRAWL` del fallo de movimiento en
  `codigo_fuente_open_adventure/main.c`. El mensaje ya existía en
  `06_reconstruccion_drawio/Open_Adventure.yaml` (`WHICH_WAY: 'Which way?'`) y
  en `07_godot_open_adventure/godot/data/l10n_es.json`
  (`"WHICH_WAY": "¿Por dónde?"`), pero el motor nunca lo mostraba.
- `07_godot_open_adventure/godot/tests/run_tests.gd`: dos aserciones nuevas.
  En `_test_grate_and_keys`, se verifica que un `ENTER` con la reja cerrada no
  solo produce el texto «reja» sino que además **no cambia** la localización del
  jugador (sigue en `LOC_GRATE`). En `_test_movement`, un intérprete nuevo en
  `LOC_START` verifica que `CRAWL` devuelve «¿Por dónde?» y no mueve al jugador.
- `07_godot_open_adventure/README.md`: la puntuación se describe ahora como un
  subconjunto del `score.c` original acotado al Capítulo 1 (supervivencia,
  tesoro entregado y redondeo), en lugar de «la puntuación es la del original»;
  se enumeran los componentes omitidos por pertenecer a capítulos no presentes.

## Verificación y límites

- Baseline `verify.ps1` (antes de los cambios): 7 etapas en verde; la suite del
  motor `run_tests.gd` reportó **554 checks** (el «448» histórico del primer
  corte público ya creció con R5A–R7).
- Re-verificación `verify.ps1` tras los cambios: 7 etapas en verde;
  `run_tests.gd` reporta **557 checks** (554 + 1 por la localización del ENTER
  bloqueado + 2 por el CRAWL).
- `git diff --check`: PASS.
- No se repitió el exportador determinista con alteración de datos: no se
  modificaron `*.json`, el YAML ni los scripts Python.
- Sin cambios en el contrato reproducible, el pipeline vectorial ni el estado
  operativo.

## Pendientes observados, fuera de este corte

- **Colisión de ID:** `project_state/CURRENT_STATE.md` reservaba
  «CAR-CORE-003 / R1 — CH_03 Central Complex» como `PROPOSED / NOT AUTHORIZED`.
  Este saneamiento consume el ID `CAR-CORE-003` por instrucción explícita; la
  reserva de CH_03 debe reenumerarse (por ejemplo `CAR-CORE-004`). La línea
  «Next Decision Gate» no se alteró: requiere decisión humana.
- La tabla «Frontier de capítulo» del README del capítulo sigue listando
  `LOC_FOOF1` como límite anunciado, pero R5C ya lo habilitó para el tránsito
  `XYZZY`; está obsoleta y conviene reconciliarla en un corte documental.
- Siguen pendientes, señalados por la auditoría: el dispatch de acciones
  hardcodeado en `interpreter.gd` (las acciones nuevas del YAML no se manejarían)
  y el preprocesador de comandos de `main.c` (`preprocess_command`), que son
  brechas de fidelidad mayores y requieren su propio corte.
