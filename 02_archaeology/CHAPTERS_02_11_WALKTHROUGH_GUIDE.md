# Guía Maestra de Capítulos CH_02–CH_11

Documento de referencia arqueológica para los próximos cortes de motor de
`07_godot_open_adventure`. Corte `CAR-DOC-004` — puramente documental; no
modifica código ni JSON generados.

> **Autoridad de datos:** el YAML de Open Adventure es la autoridad de los datos
> históricos (`AGENTS.md`). Esta guía deriva de `06_reconstruccion_drawio/Open_Adventure.yaml`,
> del C original (`codigo_fuente_open_adventure/`), de
> `07_godot_open_adventure/godot/data/structural_world.json` y de los manifiestos
> `07_godot_open_adventure/canonical_inventory/`. No inventa conexiones,
> condiciones, objetos ni textos. Las incertidumbres se marcan explícitamente.

---

## Fuentes y método

- **YAML**: `06_reconstruccion_drawio/Open_Adventure.yaml` (4239 líneas) — reglas
  de viaje (`verbs` / `cond` / `action`), objetos y mensajes. Es idéntica a
  `codigo_fuente_open_adventure/adventure.yaml` (el exportador aborta si difieren).
- **C original**: `main.c` (`playermove`, `traveleq`, special travel 1/2/3,
  `preprocess_command`, `dwarfmove`, `closecheck`, `croak`), `actions.c`
  (`attack`, `throwit`, `reservoir`, vending, snake/bird, plant/beanstalk),
  `score.c` (puntuación completa).
- **Proyección estructural**: `structural_world.json` — `chapters` (id, title,
  `members`), `travel` (623), `objects` (70), `structural_dependencies`.
- **Manifiestos canónicos**: `canonical_inventory/{chapters,locations,objects,travel,structural_dependencies}.json`.

Los 11 capítulos editoriales del inventario (orden `structural_world.json.chapters`):
`CH_SURFACE` (01), `CH_ENTRY` (02), `CH_CENTRAL` (03), `CH_MAZE_ALIKE` (04),
`CH_BEDQUILT` (05), `CH_ORIENTAL_PLOVER` (06), `CH_RESERVOIR` (07),
`CH_REPOSITORY` (08), `CH_WITT_DIFFERENT` (09), `CH_Y2_WINDOWS` (10),
`CH_SPECIAL` (11). Esta guía cubre CH_02 a CH_11 (151 locations; CH_SURFACE,
34 locations, ya está jugable en el corte actual).

---

## CH_02 — Cave Entry (`CH_ENTRY`, 12 members)

### Alcance espacial
`LOC_AWKWARD`, `LOC_BELOWGRATE`, `LOC_BIRDCHAMBER`, `LOC_COBBLE`, `LOC_CRACK`,
`LOC_DEBRIS`, `LOC_EASTBANK`, `LOC_FOOF1`, `LOC_MISTHALL`, `LOC_NUGGET`,
`LOC_PITTOP`, `LOC_WESTBANK`.

- Entrada desde superficie: `LOC_GRATE` → `LOC_BELOWGRATE` con `[not, GRATE, GRATE_CLOSED]`.
- Salida a superficie: `LOC_BELOWGRATE` `OUT/UPWAR` → `LOC_GRATE`; también
  `LOC_DEBRIS` / `LOC_AWKWARD` / `LOC_BIRDCHAMBER` / `LOC_PITTOP` vía `DEPRE`.
- Salidas hacia delante: `LOC_MISTHALL` `STAIR/DOWN/NORTH` → `LOC_KINGHALL`
  (CH_CENTRAL); `LOC_WESTBANK` `NORTH` → `LOC_PARALLEL1` y `WEST` →
  `LOC_MISTWEST` (CH_MAZE_ALIKE).

### Objetos y tesoros
- No tesoros: `GRATE`, `STEPS`, `BIRD`, `FISSURE`.
- Tesoros: `NUGGET` (`treasure: true`), diamantes (`OBJ_51`).

### Puzles y bloqueos lógicos
- **Reja**: bloquea hasta `UNLOCK GRATE` con `KEYS` (condición `[not, GRATE, GRATE_CLOSED]`).
- **Peso del NUGGET**: bajar por `LOC_PITTOP` con él → `LOC_NECKBROKE` (muerte);
  subir por `LOC_MISTHALL` con él → `LOC_DOME` (`cond_carry`, `main.c:650-657`).
- **Puente de la grieta**: `JUMP/FORWA/OVER/ACROSS` bloqueados salvo grieta
  unida; se une agitando la `ROD` ante la grieta (`actions.c:1360-1389`).
- `XYZZY` desde `LOC_DEBRIS` → `LOC_FOOF2` (superficie); `LOC_FOOF1` → `LOC_DEBRIS`.

### Sistemas transversales necesarios en `src/core/`
- **Enanos/pirata/hacha**: ausentes de `interpreter.gd`. Se activan en la primera
  sala `INDEEP` (`main.c:322-324`); `LOC_MISTHALL` es la primera alcanzable.
- **`pct`**: implementado (`interpreter.gd:361-362`).
- **`preprocess_command`**: ausente. Necesario para alias `GRATE`→motion según
  esté encima/debajo (`main.c:1135-1179`) y `WATER/OIL PLANT`→`POUR`, `CAGE BIRD`→`CARRY`.
- **Scoring completo**: ausente (solo subconjunto tesoro/supervivencia/redondeo).

---

## CH_03 — Hall of Mountain King & Twopit (`CH_CENTRAL`, 18 members)

### Alcance espacial
`LOC_BUILDING1`, `LOC_CAVEIN`, `LOC_CLIMBSTALK`, `LOC_CROSSOVER`, `LOC_EASTEND`,
`LOC_EASTPIT`, `LOC_FLOORHOLE`, `LOC_GIANTROOM`, `LOC_IMMENSE`, `LOC_KINGHALL`,
`LOC_NARROW`, `LOC_NOCLIMB`, `LOC_PLANTTOP`, `LOC_SOUTHSIDE`, `LOC_WATERFALL`,
`LOC_WESTEND`, `LOC_WESTPIT`, `LOC_WESTSIDE`.

- Entradas: `LOC_MISTHALL` → `LOC_KINGHALL`; `LOC_WESTSIDE` `WEST/UPWAR` → `LOC_CROSSOVER`.
- Salidas: `LOC_KINGHALL` `STAIR/UPWAR/EAST` → `LOC_MISTHALL` (CH_ENTRY);
  `LOC_WESTSIDE` `WEST/UPWAR` → `LOC_CROSSOVER` (CH_MAZE_ALIKE);
  `LOC_FLOORHOLE` `NORTH/Y2` → `LOC_Y2` y `DOWN/HOLE` → `LOC_BROKEN` (CH_Y2_WINDOWS);
  `LOC_WATERFALL` `WEST` → `LOC_INCLINE` (CH_ORIENTAL_PLOVER).

### Objetos y tesoros
- No tesoros: `SNAKE`, `PLANT`, `PLANT2`, `DOOR`.
- Tesoros: `OBJ_53` (joyas), `COINS`, `EGGS`, `TRIDENT`.

### Puzles y bloqueos lógicos
- **Serpiente**: bloquea salidas mientras `SNAKE_BLOCKS`; soltar el `BIRD` la
  ahuyenta (`actions.c:540-560`, `SNAKE_CHASED`).
- **Planta / habichuela**: `CLIMB` en `LOC_WESTPIT` solo con `PLANT_GROWN`
  (`PLANT` `THIRSTY→BELLOWING→GROWN`; regar con agua cicla estados, el aceite no
  la hace crecer, `actions.c:1092-1114`).
- **Puerta de hierro oxidada**: `NORTH/ENTER/CAVER` exige `[not, DOOR, DOOR_RUSTED]`;
  echar `OIL` la desoxida (`actions.c:1113-1114`).
- **Salida secreta aleatoria**: `LOC_KINGHALL` `SW` `[pct, 35]` → `LOC_SECRET3`
  (CH_BEDQUILT); con serpiente → `LOC_SNAKEBLOCK`.

### Sistemas transversales necesarios en `src/core/`
- **Enanos**: `LOC_KINGHALL` es posición inicial de enano; `LOC_MISTHALL` activa `dflag`.
- **Pirata**: `spotted_by_pirate()` (`main.c:231`) mueve cofre/mensaje. Ausente.
- **Hacha**: `throwit()` (`actions.c:1268`) es la única forma de matar enanos. Ausente.
- **Puente del trol (special 3)**: pendiente explícito en `interpreter.gd:311-312`.
- **`preprocess_command`** y **scoring completo**: mismos huecos que CH_02.

---

## CH_04 — Maze (All Alike) (`CH_MAZE_ALIKE`, 33 members)

### Alcance espacial
`LOC_ALIKE1`–`LOC_ALIKE14`, `LOC_DEADEND7`, `LOC_LONGEAST`, `LOC_LONGWEST`,
`LOC_MAZEEND1`–`LOC_MAZEEND6`, `LOC_MAZEEND8`–`LOC_MAZEEND12`, `LOC_MISTWEST`,
`LOC_PARALLEL1`, `LOC_PARALLEL2`, `LOC_PITBRINK`, `LOC_TOPSTALACTITE`.

- Entradas: `LOC_WESTBANK` → `LOC_PARALLEL1` / `LOC_MISTWEST` (CH_ENTRY);
  `LOC_WESTSIDE` → `LOC_CROSSOVER` (CH_CENTRAL).
- Salidas: a CH_ENTRY (`LOC_MISTWEST`, `LOC_PITBRINK`, `LOC_PARALLEL2`), a
  CH_CENTRAL (`LOC_CROSSOVER`, `LOC_LONGEAST`, `LOC_LONGWEST`), a CH_BEDQUILT
  (`LOC_TOPSTALACTITE` `NORTH` → `LOC_SECRET2`), a CH_WITT_DIFFERENT
  (`LOC_LONGWEST` `SOUTH` `["nodwarves"]` → `LOC_DIFFERENT1`).

### Objetos y tesoros
- Sin objetos ni tesoros fijos en las salas del laberinto. El pirata deposita
  `CHEST`/`MESSAG` en esta región al robar; `LOC_MAZEEND12` es ancla enano/pirata
  (`actor_relevant_data`). Diamantes (`OBJ_51`) en `LOC_WESTBANK` (adyacente).

### Puzles y bloqueos lógicos
- **NOBACK / ALLALIKE**: todo `LOC_ALIKE*` tiene `NOBACK` y `ALLALIKE`; `BACK`
  prohibido (`main.c:600-603`).
- **`nodwarves`**: `LOC_LONGWEST` `SOUTH` → `LOC_DIFFERENT1` solo sin enanos
  siguiendo (`main.c:388-393`). `interpreter.gd:363-364` lo trata siempre-true
  (insuficiente para el pathfinding de actores).
- **Descenso aleatorio**: `LOC_TOPSTALACTITE` `DOWN/JUMP/CLIMB` `[pct,40]`→`LOC_ALIKE6`,
  `[pct,50]`→`LOC_ALIKE9`, sino `LOC_ALIKE4`.

### Sistemas transversales necesarios en `src/core/`
- **Enanos** (`dwarfmove`, `main.c:312`) esenciales: respetan `NOARRR`, `NOBACK`,
  `nodwarves`. **Pirata** (`spotted_by_pirate`), **hacha** (`throwit`). Ausentes.
- **`nodwarves`** hardcodeado como siempre-true: insuficiente para actores.
- **Scoring completo**: ausente; el cofre del pirata afecta al tesoro del cofre (14 pts).

---

## CH_05 — Bedquilt & Secret Canyons (`CH_BEDQUILT`, 17 members)

### Alcance espacial
`LOC_BEDQUILT`, `LOC_BOULDERS1`, `LOC_COMPLEX`, `LOC_DEADCRAWL`, `LOC_LOWROOM`,
`LOC_SECRET1`–`LOC_SECRET6`, `LOC_SLAB`, `LOC_SWISSCHEESE`, `LOC_TALL`,
`LOC_THREEJUNCTION`, `LOC_TIGHTPLACE`, `LOC_WIDEPLACE`.

- Salidas: `LOC_COMPLEX` → `LOC_DUSTY` (CH_Y2_WINDOWS), `LOC_SHELLROOM`
  (CH_ORIENTAL_PLOVER), `LOC_ANTEROOM` (CH_WITT_DIFFERENT); `LOC_SWISSCHEESE` →
  `LOC_EASTEND` (CH_CENTRAL) y `LOC_SOFTROOM`/`LOC_ORIENTAL` (CH_ORIENTAL_PLOVER);
  `LOC_SLAB` → `LOC_WESTEND` (CH_CENTRAL); `LOC_SECRET1` →
  `LOC_MIRRORCANYON`/`LOC_RESERVOIR` (CH_RESERVOIR); `LOC_LOWROOM` →
  `LOC_WINDING` (CH_REPOSITORY) y `LOC_ORIENTAL`; `LOC_SECRET3` → `LOC_KINGHALL`.
- Entrada: `LOC_KINGHALL` `SW` `[pct,35]` → `LOC_SECRET3` (o `SECRE` siempre).

### Objetos y tesoros
- `DRAGON` (inmovilizable) en `LOC_SECRET4`/`LOC_SECRET6`; `RUG` (tesoro,
  inmovilizable) en `LOC_SECRET4`/`LOC_SECRET6`.

### Puzles y bloqueos lógicos
- **Direcciones aleatorias**: `LOC_BEDQUILT` usa varias reglas `[pct, N]` con
  fallback `FUTILE_CRAWL` (ej. `SOUTH [pct,65]`, `UP [pct,60]→[pct,70]→LOC_SECRET2`,
  `NORTH [pct,50]→[pct,75]→LOC_LOWROOM`). `LOC_SWISSCHEESE` también.
- **Dragón**: bloquea `LOC_SECRET1` `SOUTH` y `LOC_SECRET3` `WEST` con
  `[not, DRAGON, DRAGON_BARS]`. Matarlo con `attack` (`actions.c:108-129`) lo
  mueve con el `RUG` a `LOC_SECRET5`.

### Sistemas transversales necesarios en `src/core/`
- **Enanos/pirata**: `LOC_COMPLEX` es posición inicial de enano. Ausentes.
- **Hacha**: `throwit`/`attack`. Ausente.
- **`pct`**: `interpreter.gd:361` usa RNG sembrado; no reproduce el `PCT(N)`
  original (`advent.h:126`, `main.c:719`) ni la activación de enanos.
- **`preprocess_command`** y **scoring completo**: ausentes.

---

## CH_06 — Oriental Room & Plover Passage (`CH_ORIENTAL_PLOVER`, 12 members)

### Alcance espacial
`LOC_ALCOVE`, `LOC_ARCHED`, `LOC_CULDESAC`, `LOC_DARKROOM`, `LOC_FOOF5`,
`LOC_INCLINE`, `LOC_MISTY`, `LOC_ORIENTAL`, `LOC_PLOVER`, `LOC_SHELLROOM`,
`LOC_SLOPING1`, `LOC_SOFTROOM`.

- Salidas: `LOC_INCLINE` → `LOC_WATERFALL` (CH_CENTRAL) / `LOC_LOWROOM`
  (CH_BEDQUILT); `LOC_SOFTROOM` → `LOC_SWISSCHEESE`; `LOC_ORIENTAL` →
  `LOC_SWISSCHEESE`/`LOC_LOWROOM`; `LOC_PLOVER` → `LOC_FOOF6` (CH_Y2_WINDOWS);
  `LOC_SHELLROOM` → `LOC_COMPLEX`.
- Entradas: `LOC_COMPLEX` → `LOC_SHELLROOM`; `LOC_LOWROOM` → `LOC_ORIENTAL`;
  `LOC_Y2` `PLOVE` → `LOC_FOOF5`.

### Objetos y tesoros
- No tesoros: `PILLOW`, `OBJ_13` (tablilla), `CLAM`, `OBJ_29` (dibujos), `OBJ_40`.
- Tesoros: `VASE` (`LOC_ORIENTAL`), `EMERALD` (`LOC_PLOVER`), `PYRAMID` (`LOC_DARKROOM`).

### Puzles y bloqueos lógicos
- **Pasadizo Plover↔Alcove (special 1)**: permite pasar solo sin nada o solo con
  la `EMERALD`; si no, `MUST_DROP` (`main.c:767-784`).
- **Transporte con esmeralda (special 2)**: `LOC_PLOVER` `PLOVE` `[carry, EMERALD]`
  suelta la esmeralda y reintenta (`main.c:785-806`). Es la forma de sacarla.
- **Bloqueo de almeja/ostra**: `LOC_SHELLROOM` `SOUTH` bloquea con
  `[carry, CLAM]`/`[carry, OYSTER]` (`main.c:727-746`).

### Sistemas transversales necesarios en `src/core/`
- **Enanos/pirata/hacha**, **`pct`**, **`preprocess_command`**, **scoring completo**:
  mismos huecos (capítulo `DEEP`).
- **Special 1 y 2**: ya implementados en `interpreter.gd:239-255`. Special 3 no
  aparece aquí.

---

## CH_07 — Reservoir & Cliff Ascent (`CH_RESERVOIR`, 12 members)

### Alcance espacial
`LOC_CLIFFACE`, `LOC_CLIFFBASE`, `LOC_CLIFFLEDGE`, `LOC_CLIFFTOP`,
`LOC_MIRRORCANYON`, `LOC_REACHDEAD`, `LOC_RESBOTTOM`, `LOC_RESERVOIR`,
`LOC_RESNORTH`, `LOC_STEEP`, `LOC_TREACHEROUS`, `LOC_WINDOW2`.

- Salidas: `LOC_MIRRORCANYON` → `LOC_SECRET1` (CH_BEDQUILT); `LOC_WINDOW2` →
  `LOC_THREEJUNCTION` (CH_BEDQUILT); `LOC_WINDOW2` `JUMP` → `LOC_NECKBROKE`
  (muerte); `LOC_CLIFFACE` `UP` → `LOC_FOOTSLIP` (muerte).
- Entradas: `LOC_SECRET1` → `LOC_MIRRORCANYON`/`LOC_RESERVOIR`; `LOC_THREEJUNCTION`
  → `LOC_WINDOW2`.

### Objetos y tesoros
- No tesoros: `MIRROR`, `RESER`, `OBJ_27` (figura), `RABBITFOOT`.
- Tesoro: `OBJ_69` (estatuilla de ébano, `LOC_REACHDEAD`, `treasure: true`).

### Puzles y bloqueos lógicos
- **Aguas del embalse**: `LOC_RESERVOIR` `NORTH/ACROS/CROSS` y `LOC_RESNORTH`
  `SOUTH/ACROS/CROSS` bloquean con `[not, RESER, WATERS_PARTED]`; se abren con la
  palabra mágica `Z'ZZZ` regenerada por partida (`actions.c:1204-1212`,
  `misc.c:756-758`). `interpreter.gd` solo maneja `XYZZY`/`PLUGH`, no `Z'ZZZ`.
- **Acantilado**: `LOC_CLIFFACE` `UP` `[carry, RABBITFOOT]` → `LOC_CLIFFTOP`;
  sin pie de conejo → `LOC_FOOTSLIP` (forzada mortal).
- **Salto**: `LOC_WINDOW2` `JUMP` → `LOC_NECKBROKE` incondicional.

### Sistemas transversales necesarios en `src/core/`
- **Palabra mágica dinámica** (`Z'ZZZ`): ausente. No hay palabra fija documentable
  (es aleatoria por partida).
- **Muertes por localidades forzadas**: `interpreter.gd` maneja `LOC_FOOTSLIP`/
  `LOC_NECKBROKE` como muerte pendiente, sin la cadena completa `do_move()`→`croak()`.
- **Enanos/pirata/hacha**, **`pct`**, **`preprocess_command`**, **scoring completo**:
  mismos huecos.

---

## CH_08 — Repository & Volcano (`CH_REPOSITORY`, 13 members)

### Alcance espacial
`LOC_BARRENFRONT`, `LOC_BARRENROOM`, `LOC_BOULDERS2`, `LOC_BREATHTAKING`,
`LOC_CORRIDOR`, `LOC_FORK`, `LOC_LIMESTONE`, `LOC_NE`, `LOC_NECHASM`, `LOC_SW`,
`LOC_SWCHASM`, `LOC_WARMWALLS`, `LOC_WINDING`.

- Entrada: `LOC_LOWROOM` → `LOC_WINDING` (CH_BEDQUILT).
- Salida: `LOC_WINDING` `DOWN` → `LOC_LOWROOM`.
- El cruce del trol entre `LOC_NECHASM`↔`LOC_SWCHASM` es interno (special 3).

### Objetos y tesoros
- Tesoros: especias raras (`LOC_BOULDERS2`), cadena dorada (`LOC_BARRENROOM`,
  inmovilizable, "la cadena del oso").
- Escenografía: volcán/geiser (`LOC_BREATHTAKING`), sima (`CHASM`), trol (`TROLL`).
- **No existe mecánica de "depósito" en el original**: los tesoros puntúan al
  estar en `LOC_BUILDING` (`score.c:55-57`); el endgame (`blast`) ocurre en `LOC_NE`.

### Puzles y bloqueos lógicos
- **Puente del trol (special 3)**: con trol presente habla `TROLL_BLOCKS`; sin
  puente, `BRIDGE_GONE` o `JUMP` → `LOC_NOMAKE`. Resolución en `main.c:807-863`
  (`TROLL_PAIDONCE`, lado opuesto = `plac + fixd - loc`; si el jugador lleva al
  oso, el puente se derrumba y `croak()`).
- **Cadena**: `LOCK`/`CHAIN` en `LOC_BARRENROOM` (`actions.c:428-478`).
- **Salto al volcán**: `LOC_BREATHTAKING` `JUMP` → `LOC_GRUESOME`.

### Sistemas transversales necesarios en `src/core/`
- **Special travel 3**: pendiente explícito (`interpreter.gd:263`). Troll/Troll2/
  CHASM como objetos fijos de dos lugares + muerte por oso-puente no replicados.
- **Enanos**: `dwarfmove` puede activarse; varias salas tienen `NOARRR` pero
  `LOC_WINDING` no. Ausente.
- **Cierre de la cueva**: `closecheck()` (`main.c:935-990`) avanza el reloj en
  salas profundas salvo `LOC_Y2`; `interpreter.gd` solo tiene el flag `cave_closing`.
- **Hacha** (`throwit`), **scoring completo**: ausentes.

---

## CH_09 — Witt's End & Maze All-Different (`CH_WITT_DIFFERENT`, 18 members)

### Alcance espacial
`LOC_ANTEROOM`, `LOC_BADDIRECTION`, `LOC_DEADEND13`, `LOC_DIFFERENT1`–
`LOC_DIFFERENT11`, `LOC_LARGE`, `LOC_ROUGHHEWN`, `LOC_STOREROOM`, `LOC_WITTSEND`.

- Entradas: `LOC_COMPLEX`/`LOC_BEDQUILT` → `LOC_ANTEROOM` (CH_BEDQUILT);
  `LOC_LONGWEST` `nodwarves` → `LOC_DIFFERENT1` (CH_MAZE_ALIKE).
- Salidas: `LOC_ANTEROOM` `UP`→`LOC_COMPLEX` y `WEST`→`LOC_BEDQUILT`;
  `LOC_DIFFERENT1` `DOWN` → `LOC_LONGWEST`.

### Objetos y tesoros
- No tesoros: revista *Spelunker Today* (`LOC_ANTEROOM`, da 1 punto si se suelta
  en `LOC_WITTSEND`), máquina expendedora (`LOC_DEADEND13`), ogro (`LOC_LARGE`).
- Sin tesoros iniciales.

### Puzles y bloqueos lógicos
- **Salir de Witt's End**: todas las direcciones tienen `[pct,95]` `FUTILE_CRAWL`;
  la salida real es `EAST` (regla explícita, cae por fallback con 5%).
- **Ogro**: `LOC_LARGE` `NORTH` bloqueado con `[with, OGRE]`; se mata con `attack`
  (`actions.c:17,140-146`) y el fallback `NORTH` lleva a `LOC_STOREROOM`.
- **Puerta de la expendedora**: `LOC_DEADEND13` `SOUTH` `[not, VEND, VEND_BLOCKS]`
  → `LOC_ROUGHHEWN`; se conmuta atacando la máquina o insertando monedas.
- **Máquina expendedora**: `COINS` → `BATTERY` nueva (`actions.c:524-528`).

### Sistemas transversales necesarios en `src/core/`
- **Enanos/pirata/hacha**: activos; el ogro exige `attack`/`throwit`. Ausentes.
- **`nodwarves`**: `interpreter.gd:363` sin estado de enanos.
- **Máquina expendedora** (estados + cambio moneda/pila): ausente.
- **Punto de Witt's End** (revista) en scoring: ausente (`interpreter.gd:721`).

---

## CH_10 — Y2, Windows & Dusty Room (`CH_Y2_WINDOWS`, 9 members)

### Alcance espacial
`LOC_BROKEN`, `LOC_DUSTY`, `LOC_FOOF3`, `LOC_FOOF6`, `LOC_JUMBLE`,
`LOC_SMALLPIT`, `LOC_SMALLPITBRINK`, `LOC_WINDOW1`, `LOC_Y2`.

- Salidas desde `LOC_Y2`: `PLUGH` → `LOC_FOOF4` (CH_SURFACE), `SOUTH` →
  `LOC_FLOORHOLE` (CH_CENTRAL), `PLOVE` → `LOC_FOOF5` (CH_ORIENTAL_PLOVER;
  special 2 la sobreescribe con esmeralda).
- Otras salidas: `LOC_JUMBLE` `UP` → `LOC_MISTHALL` (CH_ENTRY); `LOC_BROKEN`
  `UP/HOLE` → `LOC_FLOORHOLE`; `LOC_DUSTY` `DOWN/BEDQU` → `LOC_COMPLEX`/`LOC_BEDQUILT`;
  `LOC_WINDOW1` `JUMP` → `LOC_NECKBROKE` (muerte).
- Entradas: `PLUGH` desde `LOC_BUILDING` → `LOC_FOOF3`; `LOC_MISTHALL` `Y2` →
  `LOC_JUMBLE`; `LOC_FOOF3`/`LOC_FOOF6` son llegadas forzadas a `LOC_Y2`.

### Objetos y tesoros
- `OBJ_27` (figura sombría/ventana) en `LOC_WINDOW1`. Sin tesoros.

### Puzles y bloqueos lógicos
- **Plover (special 2) en `LOC_Y2`**: `PLOVE` `[carry, EMERALD]` suelta la
  esmeralda en `LOC_Y2` y continúa con la regla `PLOVE` → `LOC_FOOF5`
  (`main.c:785-806`). `interpreter.gd:248-260` suelta la esmeralda pero no
  replica el "siguiente regla distinta".
- `PLUGH`/`PLOVE` son verbs de movimiento ordinarios; no pasan por `preprocess_command`.

### Sistemas transversales necesarios en `src/core/`
- **Enanos**: `LOC_Y2` es posición inicial de enano. Ausente.
- **Special 2 en `LOC_Y2`**: parcial (suelta esmeralda, no el re-recorrido).
- **`SAYS_PLUGH`** (easter egg, `main.c:553-554`): ausente.
- **Cierre de cueva**: pausado en `LOC_Y2` (`main.c:951`); `interpreter.gd` solo
  tiene el flag.

---

## CH_11 — Special & Transient States (`CH_SPECIAL`, 7 members)

### Alcance espacial
`LOC_DOME`, `LOC_FOOTSLIP`, `LOC_GRUESOME`, `LOC_NECKBROKE`, `LOC_NOMAKE`,
`LOC_NOWHERE`, `LOC_SNAKEBLOCK`. Todas son pseudo-salas de movimiento forzado o muerte.

- `LOC_DOME` → `LOC_MISTHALL`; `LOC_SNAKEBLOCK` → `LOC_KINGHALL`; las mortales
  (`LOC_NECKBROKE`, `LOC_NOMAKE`, `LOC_GRUESOME`, `LOC_FOOTSLIP`) → `LOC_NOWHERE`.

### Entradas (todas condicionales desde otros capítulos)
- `NUGGET` por `DOWN/PIT/STEPS` en `LOC_PITTOP` → `LOC_NECKBROKE`.
- `NUGGET` por `UPWAR/PIT/DOME` en `LOC_MISTHALL` → `LOC_DOME`.
- `JUMP` en `LOC_CLIFF` → `LOC_NOMAKE`; `FORWA/JUMP` sobre grieta sin puente →
  `LOC_NOMAKE`; `JUMP` en `LOC_SWCHASM` sin puente → `LOC_NOMAKE`; `JUMP` en
  `LOC_BREATHTAKING` → `LOC_GRUESOME`; `JUMP` en `LOC_WINDOW1` → `LOC_NECKBROKE`.
- `NORTH`/`SW` con serpiente en `LOC_KINGHALL` → `LOC_SNAKEBLOCK`.

### Objetos y tesoros
Ninguno. Es un sumidero de transiciones fatales/forzadas.

### Puzles y bloqueos lógicos
Ningún `cond`/`special` interno. El puzle es evitarlo: no cruzar el `NUGGET` por
pit/steps, no saltar, no pasar la serpiente.

### Sistemas transversales necesarios en `src/core/`
- **Movimiento forzado en cadena** (`playermove(HERE)` en `do_move()`): parcial;
  `interpreter.gd` soporta salas forzadas en la descripción pero sin la cadena
  completa `do_move()`→`dwarfmove()`→`croak()`.
- **`croak()` / reencarnación** y **"muerte durante el cierre es final"**
  (`main.c:502`) dependen del temporizador `closecheck`, ausente.
- **Scoring de endgame** (`blast`, `victory`/`defeat`/`splatter`, `score.c:83-96`):
  ausente.

---

## Oráculos de regresión del upstream

El repositorio de Open Adventure incluye una maquinaria de pruebas reproducibles
que puede servir de **oráculo de regresión** para los próximos cortes de motor:

- **Ubicación**: `codigo_fuente_open_adventure/tests/`.
- **Formato**: `.log` = log de juego (comandos capturados, con una línea `##`
  de resumen al inicio); `.chk` = salida esperada para ese log. Hay **108 `.chk`**
  y **107 `.log`**.
- **Determinismo por semilla**: los logs fijan la semilla con `seed <N>` (ej.
  `seed 1838473132`), lo que hace reproducible el `pct` aleatorio.
- **Ejecución**: `make check` (compara `.log` contra `.chk`), `make testlist`
  (líneas `##`), `make buildchecks` (regenera `.chk`), `make coverage`
  (genera reporte de cobertura). Los tests corren en orden alfabético (útil para
  save/resume).
- **Cobertura del dungeon**: `coverage_dungeon.py` consume el YAML y determina qué
  textos/acciones quedan presentes en los `.chk`; genera HTML (por defecto
  `coverage/adventure.yaml.html`).
- **Scripts auxiliares**: `decheck` y `compare` (shell POSIX) para reconciliar
  salidas.

### Cómo usarlos como oráculo
1. Los `.log` son secuencias de comandos jugadas (ej. `axebear.log` observa el hacha
   tras lanzarla al oso; `barehands.log` cubre combate sin armas; `birdsnakewake.log`
   el pájaro/serpiente). Cada uno ejerce un subsistema concreto.
2. Para un corte de motor, se puede portar la secuencia de comandos de un `.log`
   a la suite GDScript y comparar el **estado resultante** (location, estado de
   objetos, puntuación) contra el `.chk` correspondiente, usando la misma semilla
   para las reglas `pct`.
3. `make coverage` / `coverage_dungeon.py` indican qué acciones/mensajes del YAML
   aún no están cubiertos por ningún test — útil para priorizar huecos.

> Nota: los `.chk`/`.log` son evidencia histórica del upstream (BSD-2-Clause).
> No se modifican; solo se consultan como oráculo.

---

## Sistemas transversales (resumen consolidado)

Mecánicas globales del original **no implementadas** en `interpreter.gd`, con los
capítulos que las activan:

| Mecánica | Origen (C) | Activa en | Estado en `interpreter.gd` |
|---|---|---|---|
| Enanos (`dwarfmove`) | `main.c:312` | CH_02 (LOC_MISTHALL), CH_03 (LOC_KINGHALL), CH_04, CH_05 (LOC_COMPLEX), CH_08, CH_09, CH_10 (LOC_Y2) | Ausente |
| Pirata (`spotted_by_pirate`) | `main.c:231` | CH_03, CH_04 (stash), CH_05, CH_08, CH_09 | Ausente |
| Hacha / combate (`throwit`, `attack`, `atdwrf`) | `actions.c:17,1268`; `misc.c:715` | CH_02–CH_10 | Ausente |
| `pct` aleatorio | `PCT(N)` `advent.h:126`, `main.c:719` | CH_03, CH_04, CH_05, CH_09 | Parcial (RNG sembrado, no reproduce activación de enanos) |
| `nodwarves` | `main.c:388-393` | CH_04, CH_09 | Parcial (siempre-true, sin estado de enanos) |
| `preprocess_command` | `main.c:1135-1179` | CH_02 (grate), CH_03 (planta/puerta), CH_06 | Ausente |
| Special travel 3 (trol) | `main.c:807-863` | CH_08 (y CH_11 por puente) | Pendiente explícito (`interpreter.gd:263`) |
| Palabra mágica dinámica (`Z'ZZZ`) | `actions.c:1204`, `misc.c:756` | CH_07 | Ausente (solo `XYZZY`/`PLUGH`) |
| Cierre de la cueva (`closecheck`) | `main.c:935-990` | CH_08 (pausado en LOC_Y2) | Solo flag `cave_closing` |
| `croak` / reencarnación completa | `main.c:495-530` | CH_07, CH_11 | Parcial (muerte pendiente, sin cadena completa) |
| Scoring completo | `score.c:13-130` | todos | Parcial (subconjunto tesoro/supervivencia/redondeo) |
| Máquina expendedora | `actions.c:83-88,524-528` | CH_09 | Ausente |
| `SAYS_PLUGH` (easter egg) | `main.c:553-554` | CH_10 | Ausente |

### Incertidumbres declaradas (no verificadas)
- `game.chloc`/`game.chloc2` exactos del cofre/mensaje del pirata (solo inferidos
  de `actor_relevant_data`).
- Visibilidad de `PLANT2` cuando la habichuela crece (solo muestreado).
- Ubicación exacta de `OBJ_26` (estalactita) en `LOC_TOPSTALACTITE`.
- Reconocimiento completo de sinónimos de movimiento normalizados en `interpreter.gd`
  (ej. `BEDQU`, `ORIEN`, `PLOVE`).
- "Repository/Volcano deposit": no existe como mecánica de depósito en el original;
  los tesoros puntúan en `LOC_BUILDING` y el endgame (`blast`) ocurre en `LOC_NE`.
