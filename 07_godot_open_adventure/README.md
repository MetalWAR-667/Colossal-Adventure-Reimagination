# 07 — Reconstrucción en Godot 4.7 (*La Cueva de la Lámpara de Latón* / *The Brass Lantern Cave*)

**Estado:** MAPA COMPLETO HABILITADO (185 salas, CH_01–CH_11), LOCALIZACIÓN `ES`/`EN` 100 % (`CAR-L10N-001`–`006`), ILUSTRACIÓN VECTORIAL COMPLETA (`CAR-ART-006`–`011`: 131 escenas, 162/162 salas estables y 13 variantes de estado), PORTADA A PANTALLA COMPLETA CON ATMÓSFERA REACTIVA A LA MÚSICA (`CAR-UI-002`–`004`), MÚSICA DE GRAZIA PIZZUTO `CC BY-NC-SA 4.0` Y PULIDO UX (`CAR-PROD-002`), EXPORTACIÓN WEB VERIFICADA EN ITCH.IO (`CAR-BUILD-001`), AUDIO PROCEDURAL (`CAR-AUDIO-001`–`002`), MODO *FRUSTRATION-RESPONSIVE* (`CAR-UX-002`) Y QA EN ESPAÑOL COMPLETO (`CAR-QA-001`–`009`: `0 P0 · 0 P1` abiertos) / VERIFICADO EN HEADLESS.
**Origen de los datos:** Open Adventure (Eric S. Raymond), BSD-2-Clause.
**Mapa de referencia:** `06_reconstruccion_drawio/output/Open_Adventure_World_V3.drawio`, página `01 — Surface World` (`CH_SURFACE`) y proyección estructural completa (`structural_world.json`).

Este corte reconstruye en Godot 4.7 el motor lógico completo de Open Adventure (capítulos CH_01–CH_11) con localización bilingüe completa `ES`/`EN`, presentación vectorial progresiva (Dirección C — *Línea solar*) para las 162 salas estables, interfaz de dos columnas y audio procedural por biomas, tomando como única autoridad de datos el YAML de Open Adventure y como referencia estructural el diagrama `.io` publicado en el repositorio.

## Qué contiene

```
07_godot_open_adventure/
├── README.md                     este documento
├── PROVENANCE.md                 licencias, procedencia y trazabilidad
├── reports/
│   └── RECONSTRUCTION_CH01.md    informe del corte (estado, pruebas, límites)
├── tools/
│   ├── oa_export_godot.py        exportador determinista YAML → JSON de Godot
│   ├── build_ch01_vector_art.py  generador vectorial CH_01
│   ├── build_grate_variants.py   generador de variantes GRATE
│   ├── build_art_batch1.py..4.py generadores vectoriales del subsuelo (Lotes 1–4)
│   ├── build_art_variants.py     generador de variantes de estado subterráneas
│   ├── build_metal_splash.py     generador vectorial del splash Metal (lámpara)
│   └── verify.ps1                verificación de un comando
└── godot/                        proyecto Godot 4.7
    ├── project.godot
    ├── export_presets.cfg        presets Windows Desktop y Web (single-threaded)
    ├── assets/audio/            música de Grazia Pizzuto (`Ruler of the Storm` y `Melody`, CC BY-NC-SA 4.0)
    ├── data/
    │   ├── chapter_01_surface.json  GENERADO — no editar a mano
    │   ├── structural_world.json    GENERADO — proyección estructural completa
    │   ├── l10n_es.json             texto en español CH_01 (reinterpretación)
    │   ├── l10n_es/                 catálogos modulares ES (salas, objetos, mensajes, pistas, parser)
    │   ├── vector_manifest.json     manifiesto de escenas, alias y state_bindings
    │   ├── vector_ui/               ilustraciones vectoriales del splash (`metal_lamp_off/lit`)
    │   ├── vector_ch01/             ilustraciones progresivas CH_01
    │   ├── vector_batch1..4/        ilustraciones progresivas CH_02–CH_11
    │   ├── vector_variants/         variantes de estado ambientales del subsuelo
    │   └── art_ch01.json            ilustraciones vectoriales legacy (LINE + FILL)
    ├── src/audio/               controlador de audio (música de menú/créditos + biomas + espectro)
    ├── src/core/                motor tipado (datos, parser, intérprete, frustration_responses)
    ├── src/render/              rasterizador de ilustraciones
    ├── src/ui/                  tema Cuaderno, splash Metal, título, atmósfera reactiva, créditos, terminal, mapa e ilustración
    ├── scenes/boot.tscn         escena raíz (Splash -> Título -> Créditos / Juego)
    ├── scenes/main.tscn
    ├── tests/                   suite headless (`run_tests.gd`, `test_ui_ux.gd`, `test_boot_title_credits.gd`, `test_audio.gd`, `test_playtest_ch01..08_11.gd`, etc.)
    └── tools/                   capturas de pantalla
```

## Cómo ejecutarlo

```powershell
# Ejecutar el juego
& "C:\ruta\Godot_v4.7.2-stable_win64.exe" --path 07_godot_open_adventure\godot

# Verificar todo (exportación, import, tests, ilustraciones)
powershell -ExecutionPolicy Bypass -File 07_godot_open_adventure\tools\verify.ps1

# Exportar build Web single-threaded (itch.io / navegador)
& "C:\ruta\Godot_v4.7.2-stable_win64_console.exe" --headless --path 07_godot_open_adventure\godot --export-release "Web" "export/index.html"
```

El binario usado en esta máquina es **Godot 4.7.2-stable**; el proyecto declara
`config/features=PackedStringArray("4.7", "GL Compatibility")`.

## Reglas de la reconstrucción

- **El YAML manda.** Las salas, las reglas de viaje, las condiciones, los
  objetos y los mensajes se exportan sin alterar su semántica. El movimiento
  reproduce `playermove()` de `codigo_fuente_open_adventure/main.c`: gana la
  primera regla cuyo verbo coincide y, si su condición falla, se salta a la
  siguiente regla con destino distinto (por eso «entrar en la reja» se
  convierte en «la reja está cerrada con llave»).
- **El parser conserva el vocabulario del original.** Las palabras se comparan
  por sus cinco primeras letras, igual que en la fuente (`DOWNS` = *downstream*,
  `INWAR` = *inwards*).
- **El diagrama aporta la forma, no las reglas.** Las posiciones de las salas
  del mapa en juego salen de la página `CH_SURFACE` del `.drawio`; las aristas
  se reconstruyen desde las reglas de viaje del YAML.
- **El texto en español es reinterpretación propia**, separado del archivo
  generado. No es la traducción de *La Aventura Original* ni de ninguna edición
  comercial: es una reescritura con la voz de `03_reinterpretation/CREATIVE_BIBLE.md`.
- **La puntuación reproduce el `score.c` completo**: tesoros (depositados,
  vistos y llevados), `dflag` por el encuentro con enanos, aviso y cierre de la
  cueva, bonificación de `BLAST` en el endgame, penalización por muertes y
  reencarnaciones, bonificación de la revista en Witt's End y descuento por
  pistas; las clases salen de los umbrales del YAML.

## Licencias

- El trabajo original de este proyecto: **MIT License** (`MIT`), obra de
  **MetalWAR** (<metalwar_coder@proton.me>), con ayuda de Minimax, Gemini y
  OpenCode (ver [`AUTHORS.md`](../AUTHORS.md)). Texto íntegro en el
  [`LICENSE`](../LICENSE) de la raíz y aviso de excepciones en
  [`NOTICE.md`](../NOTICE.md); el juego muestra los avisos legales con la
  orden `LICENSES`.
- Datos del dungeon y textos en inglés: Open Adventure, **BSD-2-Clause**
  (Eric S. Raymond). No se relicencian: conservan su licencia y su aviso.
- Música de portada y créditos (*Ruler of the Storm* y *Melody*): **Grazia
  Pizzuto** (<https://www.youtube.com/@GraziaPizzuto>), bajo licencia
  **CC BY-NC-SA 4.0** (<https://creativecommons.org/licenses/by-nc-sa/4.0/deed.en>);
  conserva íntegros sus términos y no queda relicenciada bajo MIT. Véase
  [`../THIRD_PARTY_NOTICES.md`](../THIRD_PARTY_NOTICES.md).
- Textos en español e ilustraciones: originales de este proyecto, MIT.
- Detalle en [PROVENANCE.md](PROVENANCE.md).

## Cobertura del mapa

El mapa completo (185 locations, capítulos CH_01–CH_11) está habilitado en
runtime. No quedan fronteras pendientes: todas las salas estructurales del YAML
son jugables.

## Bucle jugable del capítulo

1. `E` (o `ENTER`) — entrar en la casita.
2. `TAKE KEYS` — coger las llaves.
3. `OUT`, `DEPRESSION` — volver a la depresión de la reja.
4. `UNLOCK GRATE` — abrir la reja (el original solo la abre quien lleva las llaves).
5. `ENTER` — el paso al capítulo 02.

Además: la `LAMP` se puede encender y apagar, la `BOTTLE` se llena en el
arroyo y se vierte, y el zafiro de la cornisa (`LOC_LEDGE`) se puede llevar a
la casita para sumar puntos, aunque la cornisa todavía no tenga entrada desde
la superficie (el YAML no da ninguna regla de entrada: ver el informe).

## Limitaciones conocidas

- El mapa completo (185 salas, capítulos CH_01–CH_11), la lógica de juego
  completa (69 objetos reales, puzzles secundarios de tesoros, sistema de
  pistas, `novice`, cierre de cueva `closecheck`, endgame `BLAST` y `score.c`),
  la localización bilingüe `ES`/`EN` sincronizada en runtime (`CAR-L10N-006`),
  las 131 escenas vectoriales progresivas (`CAR-ART-006`–`011`), la interfaz
  «Cuaderno de Exploración» (`CAR-UI-001`–`004`), el pulido UX y música de
  Grazia Pizzuto (`CAR-PROD-002`), la exportación Web probada en itch.io
  (`CAR-BUILD-001`), el audio procedural por biomas (`CAR-AUDIO-001`–`002`),
  las respuestas ante frustración (`CAR-UX-002`) y los 9 playtests QA en
  español (`CAR-QA-001`–`009`: `0 P0 · 0 P1` abiertos) están habilitados y
  verificados en headless (incluyendo replay íntegro de `endgame428.log` con
  `428/430`). Sigue pendiente el *playtest* humano integral de cierre.
- `LOC_LEDGE` solo es accesible mediante `FLY` con la alfombra elevada (`RUG_HOVER`),
  igual que en la fuente original; no tiene regla de entrada convencional en el YAML.
- `LOC_SEWER` es un callejón sin salida en el YAML (su única regla es el
  retorno implícito); así se comporta.
- El guardado y la reanudación (`SAVE` / `RESUME`) son una **extensión de este
  proyecto**: el build histórico reconstruido declara `SAVERESUME_DISABLED`. La
  sesión se serializa completa (ubicación, inventario y estados de objetos,
  estado de enanos y pirata, turnos, muertes, puntuación, flags de cierre y
  pistas, y el estado del LCG) y persiste bajo `user://`, de modo que una sesión
  restaurada reproduce la misma secuencia aleatoria.
