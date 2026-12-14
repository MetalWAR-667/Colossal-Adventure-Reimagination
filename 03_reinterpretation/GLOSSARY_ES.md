# Glosario canónico en español (`CAR-L10N-001`)

Este documento fija el glosario único y las convenciones editoriales para la
localización completa al español de **Colossal Adventure: Reimagination**
(`CH_01`–`CH_11`). Es una reinterpretación original bajo **GPL-3.0-or-later**
conforme a [CREATIVE_BIBLE.md](CREATIVE_BIBLE.md) y no copia ediciones
comerciales existentes.

---

## 1. Reglas editoriales y de voz

- **Voz:** segunda persona del singular en presente (*«Estás…», «Ves…», «Coges…»*).
- **Tono:** narrador descriptivo con humor contenido que **nunca oculta una pista** ni altera la topología o condiciones del original.
- **Coherencia:** el nombre usado en la descripción de sala, en el inventario y en las palabras del parser debe coincidir siempre.
- **Concordancia con `{object}` y `{noun}`:** en mensajes genéricos como `TAKEN` (`Cogido: {object}.`) o `DROPPED` (`Soltado: {object}.`), usar fórmulas neutras o coherentes con la etiqueta de inventario.
- **Laberintos clásicos:**
  - `CH_MAZE_ALIKE`: conservar la repetición deliberada (*pasajes retorcidos, todos iguales*).
  - `CH_WITT_DIFFERENT`: conservar las **10 variantes distintas** del texto (*todos diferentes*), pues constituyen una mecánica real de orientación.

---

## 2. Palabras mágicas clásicas

Se conservan intactas en su forma icónica original dentro del texto español y del parser:

- `XYZZY`
- `PLUGH`
- `PLOVER`
- `FEE FIE FOE FOO` (y `FUM`)
- `Z'ZZZ` (palabra dinámica generada por semilla por partida)

---

## 3. Reglas del parser bilingüe (5 letras, sin diacríticos)

El analizador compara las palabras por sus **5 primeras letras** tras normalizar
tildes y diéresis (`á→a`, `é→e`, `í→i`, `ó→o`, `ú/ü→u`, `ñ→n`, `ç→c`) y limpiar
`¡` y `¿`. El inglés tiene prioridad en caso de conflicto:

- **`NO` nunca se mapea a `NW`**: `NO` es la acción negativa (`ACTION: NO`); para el noroeste se usa `NOROE` (y `NW`).
- **`ENTRA` conserva el movimiento inglés `ENTRANCE`**: para entrar en general se usan `DENTR`, `ADENT`, `METER`, `METE` (`INSIDE`) e `INGRE`, `PASAR` (`ENTER`).
- Los comandos ingleses clásicos (`N`, `TAKE`, `LAMP`, `XYZZY`, etc.) siguen activos en paralelo en ambos idiomas (`ES` / `EN`).

---

## 4. Verbos principales de movimiento y acción en español

### Movimiento (`motions`)

| Destino canónico | Palabras en español | Stems (5 letras) |
|---|---|---|
| `NORTH` | `norte` | `NORTE` |
| `SOUTH` | `sur` | `SUR` |
| `EAST` | `este` | `ESTE` |
| `WEST` | `oeste`, `o` | `OESTE`, `O` |
| `NE` | `noreste` | `NORES` |
| `NW` | `noroeste` | `NOROE` |
| `SE` | `sureste`, `sudeste` | `SURES`, `SUDES` |
| `SW` | `suroeste`, `sudoeste` | `SUROE`, `SUDOE` |
| `UP` | `arriba`, `subir`, `sube`, `ascender`, `asciende` | `ARRIB`, `SUBIR`, `SUBE`, `ASCEN` (EN) |
| `DOWN` | `abajo`, `bajar`, `baja`, `descender`, `desciende` | `ABAJO`, `BAJAR`, `BAJA`, `DESCE` (EN) |
| `INSIDE` | `dentro`, `adentro`, `meter`, `mete`, `meterse` | `DENTR`, `ADENT`, `METER`, `METE` |
| `OUTSIDE` | `fuera`, `afuera`, `salir`, `sal` | `FUERA`, `AFUER`, `SALIR`, `SAL` |
| `ENTER` | `ingresar`, `ingresa`, `pasar` | `INGRE`, `PASAR` |
| `BACK` | `volver`, `vuelve`, `atras`, `regresar`, `retroceder` | `VOLVE`, `VUELV`, `ATRAS`, `REGRE`, `RETRO` |
| `LOOK` | `mirar`, `mira`, `observar`, `observa`, `examinar`, `examina`, `ver`, `m` | `MIRAR`, `MIRA`, `OBSER`, `EXAMI` (EN), `VER`, `M` |
| `CRAWL` | `gatear`, `gatea`, `arrastrar` | `GATEA`, `ARRAS` |
| `CROSS` | `cruzar`, `cruza` | `CRUZA` |
| `FORWARD` | `adelante`, `avanzar`, `avanza`, `seguir`, `sigue` | `ADELA`, `AVANZ`, `SEGUI`, `SIGUE` |
| `LEFT` | `izquierda`, `izq` | `IZQUI`, `IZQ` |
| `RIGHT` | `derecha`, `der` | `DEREC`, `DER` |
| `CAVE` | `cueva` | `CUEVA` |
| `CAVERN` | `caverna` | `CAVER` (EN) |
| `STREAM` | `arroyo`, `riachuelo` | `ARROY`, `RIACH` |
| `RESERVOIR` | `embalse`, `deposito` | `EMBAL`, `DEPOS` |
| `ORIENTAL` | `oriental` | `ORIEN` (EN) |
| `SHELLROOM` | `concha` | `CONCH` |
| `BEDQUILT` | `colcha`, `edredon` | `COLCH`, `EDRED` |
| `DEPRESSION` | `depresion`, `hondonada` | `DEPRE` (EN), `HONDO` |
| `OFFICE` | `oficina` | `OFICI` |
| Hitos (`MOT_*`) | `casa`, `edificio`, `colina`, `loma`, `camino`, `valle`, `vaguada`, `bosque`, `escalera`, `barranco`, `bifurcacion`, `lecho`, `adoquines`, `superficie`, `oscuro`, `pasadizo`, `tunel`, `bajo`, `cañon`, `gigante`, `vista`, `pozo`, `sima`, `grieta`, `hendidura`, `peldaño`, `cupula`, `salon`, `sala`, `saltar`, `salta`, `escombros`, `agujero`, `hoyo`, `pared`, `muro`, `roto`, `trepar`, `trepa`, `suelo`, `piso`, `cuarto`, `habitacion`, `ranura`, `losa`, `secreto` | Ver `parser_es.json` |

### Acciones (`actions`)

| Acción | Palabras en español | Stems (5 letras) |
|---|---|---|
| `CARRY` | `coger`, `coge`, `tomar`, `toma`, `agarrar`, `agarra`, `llevar`, `lleva`, `recoger`, `recoge` | `COGER`, `COGE`, `TOMAR`, `TOMA`, `AGARR`, `LLEVA`, `RECOG` |
| `DROP` | `soltar`, `suelta`, `dejar`, `deja`, `tirar`, `tira` | `SOLTA`, `SUELT`, `DEJAR`, `DEJA`, `TIRAR`, `TIRA` |
| `UNLOCK` | `abrir`, `abre`, `desbloquear`, `destrabar` | `ABRIR`, `ABRE`, `DESBL`, `DESTR` |
| `LOCK` | `cerrar`, `cierra`, `bloquear`, `trabar` | `CERRA`, `CIERR`, `BLOQU`, `TRABA` |
| `LIGHT` | `encender`, `enciende`, `prender`, `prende`, `iluminar` | `ENCEN`, `PREND`, `ILUMI` |
| `EXTINGUISH` | `apagar`, `apaga`, `extinguir` | `APAGA`, `EXTIN` (EN) |
| `DRINK` | `beber`, `bebe`, `tomarse` | `BEBER`, `BEBE` |
| `EAT` | `comer`, `come`, `comerse` | `COMER`, `COME` |
| `FILL` | `llenar`, `llena`, `rellenar` | `LLENA`, `RELLE` |
| `POUR` | `verter`, `vierte`, `vaciar`, `vacia`, `regar`, `riega`, `echar`, `echa` | `VERTE`, `VIERT`, `VACIA`, `REGAR`, `RIEGA`, `ECHAR`, `ECHA` |
| `ATTACK` | `atacar`, `ataca`, `matar`, `mata`, `golpear`, `golpea`, `luchar` | `ATACA`, `MATAR`, `MATA`, `GOLPE`, `LUCHA` |
| `THROW` | `lanzar`, `lanza`, `arrojar`, `arroja` | `LANZA`, `ARROJ` |
| `FEED` | `alimentar`, `alimenta`, `dar` | `ALIME`, `DAR` |
| `WAKE` | `despertar`, `despierta` | `DESPE` |
| `LISTEN` | `escuchar`, `escucha`, `oir`, `oye` | `ESCUC`, `OIR`, `OYE` |
| `RUB` | `frotar`, `frota`, `limpiar` | `FROTA`, `LIMPI` |
| `WAVE` | `agitar`, `agita`, `ondear`, `blandir` | `AGITA`, `ONDEA`, `BLAND` |
| `BREAK` | `romper`, `rompe`, `quebrar` | `ROMPE`, `QUEBR` |
| `FLY` | `volar`, `vuela` | `VOLAR`, `VUELA` |
| `BLAST` | `detonar`, `dinamitar` | `DETON`, `DINAM` |
| `READ` | `leer`, `lee` | `LEER`, `LEE` |
| `SAY` | `decir`, `di`, `pronunciar`, `hablar` | `DECIR`, `DI`, `PRONU`, `HABLA` |
| `DIG` | `cavar`, `cava`, `excavar` | `CAVAR`, `CAVA`, `EXCAV` |
| `SWIM` | `nadar`, `nada` | `NADAR`, `NADA` |
| `TAME` | `domar`, `doma`, `amansar` | `DOMAR`, `DOMA`, `AMANS` |
| `FIND` | `buscar`, `busca`, `encontrar` | `BUSCA`, `ENCON` |
| `HELP` | `ayuda`, `ayudar`, `socorro` | `AYUDA`, `SOCOR` |
| `INFO` | `informacion`, `instrucciones` | `INFOR` (EN), `INSTR` |
| `INVENTORY` | `inventario`, `inv` | `INVEN` (EN), `INV` |
| `SCORE` | `puntuacion`, `puntos`, `marcador` | `PUNTU`, `PUNTO`, `MARCA` |
| `QUIT` | `abandonar`, `terminar`, `fin` | `ABAND`, `TERMI`, `FIN` |
| `SAVE` | `guardar`, `grabar` | `GUARD`, `GRABA` |
| `RESUME` | `cargar`, `reanudar`, `restaurar` | `CARGA`, `REANU`, `RESTA` |
| `BRIEF` | `breve`, `corto` | `BREVE`, `CORTO` |
| `NEWS` | `noticias`, `novedades` | `NOTIC`, `NOVED` |
| `YES` | `si` | `SI` |
| `STOP` | `parar`, `detener`, `alto` | `PARAR`, `DETEN`, `ALTO` |
| `THANKYOU` | `gracias` | `GRACI` |
| `WIZARD` | `mago`, `hechicero` | `MAGO`, `HECHI` |
| `TREE` | `arbol`, `arboles` | `ARBOL` |
| `MIST` | `niebla`, `bruma` | `NIEBL`, `BRUMA` |
| `LOST` | `perdido` | `PERDI` |
| `GO` | `ir`, `ve`, `andar`, `anda` | `IR`, `VE`, `ANDAR`, `ANDA` |

Interfaz propia (no de Open Adventure):
- `LICENCIAS` / `ACERCA` (`LICEN` / `ACERC` / `ABOUT`)
- `MAPA` (`MAPA` / `MAP`)
- `IDIOMA [ES|EN]` (`IDIOM` / `LANGU` / `LANG`)

---

## 5. Catálogo canónico de los 69 objetos reales

| ID | Nombre canónico en español (`inventory`) | Palabras en español para el parser |
|---|---|---|
| `KEYS` | Un manojo de llaves | `llaves`, `llave`, `manojo` |
| `LAMP` | Lámpara de latón | `lampara`, `linterna`, `farol` |
| `GRATE` | *reja | `reja`, `verja` |
| `CAGE` | Jaula de mimbre | `jaula`, `mimbre` |
| `ROD` | Vara negra | `vara`, `bastoncillo` |
| `ROD2` | Vara negra | `vara`, `bastoncillo` |
| `STEPS` | *escalones | `escalones`, `escalon`, `gradas` |
| `BIRD` | Pajarillo enjaulado | `pajaro`, `pajarillo`, `ave` |
| `DOOR` | *puerta oxidada | `puerta` |
| `PILLOW` | Almohada de terciopelo | `almohada`, `cojin`, `terciopelo` |
| `SNAKE` | *serpiente | `serpiente`, `culebra`, `vibora` |
| `FISSURE` | *fisura | `fisura` |
| `OBJ_13` | *tablilla de piedra | `tablilla`, `losa_escrita` |
| `CLAM` | Almeja gigante >¡GRUÑIDO!< | `almeja` |
| `OYSTER` | Ostra gigante >¡GEMIDO!< | `ostra` |
| `MAGAZINE` | «Spelunker Today» | `revista`, `ejemplar`, `numero` |
| `DWARF` | *enano | `enano`, `enanos` |
| `KNIFE` | *cuchillo | `cuchillo`, `cuchillos`, `daga` |
| `FOOD` | Comida sabrosa | `comida`, `raciones`, `racion`, `viveres` |
| `BOTTLE` | Botella pequeña | `botella`, `frasco` |
| `WATER` | Agua en la botella | `agua`, `h2o` |
| `OIL` | Aceite en la botella | `aceite` |
| `MIRROR` | *espejo | `espejo` |
| `PLANT` | *planta | `planta`, `judias`, `habichuelas` |
| `PLANT2` | *planta falsa | `planta` |
| `OBJ_26` | *estalactita | `estalactita` |
| `OBJ_27` | *figura sombría o ventana | `figura`, `sombra`, `ventana` |
| `AXE` | Hacha del enano | `hacha` |
| `OBJ_29` | *pinturas rupestres | `dibujos`, `pinturas`, `grabados` |
| `OBJ_30` | *pirata/genio | `pirata`, `genio`, `djin` |
| `DRAGON` | *dragón | `dragon` |
| `CHASM` | *abismo | `abismo`, `precipicio` |
| `TROLL` | *trol | `trol` |
| `TROLL2` | *trol falso | `trol` |
| `BEAR` | *oso | `oso` |
| `MESSAG` | *mensaje en el segundo laberinto | `mensaje` |
| `VOLCANO` | *volcán o géiser | `volcan`, `geiser` |
| `VEND` | *máquina expendedora | `maquina`, `expendedora` |
| `BATTERY` | Pilas | `pilas`, `pila`, `baterias`, `bateria` |
| `OBJ_40` | *alfombra, musgo o cortinas | `musgo`, `cortinas`, `tapiz` |
| `OGRE` | *ogro | `ogro` |
| `URN` | *urna | `urna` |
| `CAVITY` | *cavidad | `cavidad`, `hueco` |
| `BLOOD` | *sangre | `sangre` |
| `RESER` | *embalse | `represa` |
| `RABBITFOOT` | Apéndice leporino | `apendice`, `pata`, `conejo` |
| `OBJ_47` | *barro | `barro`, `lodo` |
| `OBJ_48` | *nota | `nota`, `papel` |
| `SIGN` | *letrero | `letrero`, `cartel` |
| `NUGGET` | Gran pepita de oro | `oro`, `pepita` |
| `OBJ_51` | Varios diamantes | `diamantes`, `diamante` |
| `OBJ_52` | Lingotes de plata | `plata`, `lingotes`, `lingote` |
| `OBJ_53` | Joyas preciosas | `joyas`, `joya`, `alhajas` |
| `COINS` | Monedas raras | `monedas`, `moneda` |
| `CHEST` | Cofre del tesoro | `cofre`, `baul`, `tesoro` |
| `EGGS` | Huevos de oro | `huevos`, `huevo`, `nido` |
| `TRIDENT` | Tridente con joyas | `tridente` |
| `VASE` | Jarrón Ming | `jarron`, `vasija`, `tiestos`, `ceramica` |
| `EMERALD` | Esmeralda del tamaño de un huevo | `esmeralda` |
| `PYRAMID` | Pirámide de platino | `piramide`, `platino` |
| `PEARL` | Perla reluciente | `perla` |
| `RUG` | Alfombra persa | `alfombra`, `persa`, `tapete` |
| `OBJ_63` | Especias exóticas | `especias`, `especia` |
| `CHAIN` | Cadena de oro | `cadena` |
| `RUBY` | Rubí gigante | `rubi` |
| `JADE` | Collar de jade | `jade`, `collar` |
| `AMBER` | Gema de ámbar | `ambar`, `gema` |
| `SAPPH` | Zafiro estrella | `zafiro` |
| `OBJ_69` | Estatuilla de ébano | `ebano`, `estatuilla`, `figura_ebano` |

---

## 6. Regiones canónicas (`CH_01`–`CH_11`)

| Capítulo | Nombre canónico en español | Salas |
|---|---|---:|
| `CH_01` | El Mundo de la Superficie | 34 |
| `CH_ENTRY` | Bajo la Reja y Sala de los Pájaros | 12 |
| `CH_CENTRAL` | Sala de las Nieblas y Cavernas Centrales | 18 |
| `CH_MAZE_ALIKE` | Laberinto de Pasajes Iguales | 33 |
| `CH_BEDQUILT` | Bedquilt y Sala del Queso Suizo | 17 |
| `CH_ORIENTAL_PLOVER` | Sala Oriental, Alcoba y Sala Plover | 12 |
| `CH_RESERVOIR` | Espejo del Cañón, Embalse y Cascada | 12 |
| `CH_REPOSITORY` | El Repositario Final | 13 |
| `CH_WITT_DIFFERENT` | Fin de Witt y Laberinto de Pasajes Diferentes | 18 |
| `CH_Y2_WINDOWS` | Sala Y2 y Ventanas sobre el Pozo | 9 |
| `CH_SPECIAL` | Cámaras Especiales y Tránsitos | 7 |
