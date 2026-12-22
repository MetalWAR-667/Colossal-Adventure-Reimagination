# Colossal Adventure: Reimagination — *La Cueva de la Lámpara de Latón*

Proyecto de investigación de **RPG Archaeology** dedicado a reconstruir, estudiar y reinterpretar *Colossal Cave Adventure* a partir de Open Adventure, manteniendo separadas la fuente histórica, las transformaciones reproducibles y el juego ejecutable (**La Cueva de la Lámpara de Latón** / **The Brass Lantern Cave**).

**Estado:** el mapa lógico y la lógica de juego completos de Open Adventure (185 salas, capítulos CH_01–CH_11, los 69 objetos reales, puzzles secundarios de tesoros, sistema de pistas, `novice`, cierre de cueva, endgame `BLAST`, puntuación completa de `score.c` y `SAVE`/`RESUME`), la localización bilingüe completa `ES`/`EN` (`CAR-L10N-001`–`CAR-L10N-006`: 185/185 salas, 69/69 objetos, 211/211 mensajes, 57/57 acciones, 10/10 pistas, 3/3 obituarios, 4/4 umbrales, parser bilingüe y sincronización de idioma en runtime), la ilustración vectorial progresiva completa (`CAR-ART-006`–`CAR-ART-011`: 131 escenas en `vector_manifest.json`, 162/162 salas estables en CH_01–CH_11, escena común de oscuridad `PITCH_DARK` y 13 ubicaciones con variantes de estado), la interfaz de dos columnas «Cuaderno de Exploración» (`CAR-UI-001`, mapa oculto por defecto y trazado optimizado ~1,75 s en `CAR-PROD-002`), las pantallas iniciales a pantalla completa (`CAR-UI-002`–`004`: splash vectorial de lámpara de latón de Metal, menú de bienvenida con ciclo solar/lunar, 4 estaciones y reactividad musical, y créditos con homenaje a Will Crowther y Don Woods), la música de portada (*Ruler of the Storm*) y créditos (*Melody*) de **Grazia Pizzuto** (`CC BY-NC-SA 4.0`, `CAR-PROD-002`), el audio procedural in-game (`CAR-AUDIO-001`–`002`), el modo *frustration-responsive* bilingüe (`CAR-UX-002`), la campaña completa de Playtest QA en español sobre los 11 capítulos (`CAR-QA-001`–`CAR-QA-009`: `0 P0 · 0 P1` abiertos, [PLAYTEST_INDEX.md](project_state/reports/PLAYTEST_INDEX.md)) y la exportación Web single-threaded probada en itch.io (`CAR-BUILD-001`) están implementados y verificados en Godot 4.7.2 headless (incluyendo replay íntegro de `endgame428.log` con `428/430`). Queda pendiente únicamente el *playtest* humano integral de cierre.

## Objetivos y límites

- Estudiar el mapa, el parser y las reglas de viaje con evidencia trazable.
- Mantener el YAML de Open Adventure como autoridad de los datos históricos.
- Construir una reinterpretación propia sin alterar silenciosamente las reglas de la fuente.
- Usar comandos escritos como canal principal de interacción.
- Comparar el trabajo asistido por IA mediante un protocolo reproducible.

Este repositorio mantiene trazabilidad por cortes cerrados; el juego completo está reconstruido, sonorizado y validado en headless sobre los 11 capítulos (`CAR-QA-001`–`CAR-QA-009`), mientras quedan pendientes el *playtest* humano interactivo y el empaquetado de distribución. Las discrepancias o ausencias de la fuente se documentan, no se rellenan por intuición.

## Estado del experimento

- Reconstrucción cartográfica determinista del mundo de Open Adventure en diagrams.net.
- Exportador reproducible de YAML a los datos JSON consumidos por Godot.
- Aplicación independiente en Godot 4.7 con parser, estado e intérprete únicos, mapa completo de 185 salas habilitado en runtime (CH_01–CH_11), enanos/pirata con PRNG LCG bit-exacto, cierre de cueva (`closecheck`), endgame `BLAST`, `score.c` completo y extensión `SAVE`/`RESUME`.
- Overlay de depuración `IF-GODOT-DEBUG-01`: `Tab` alterna juego y grafo conservando el parser operativo, la cámara y la última transición observada.
- Dirección artística CAR V1: **C — Línea solar**, con ilustraciones vectoriales originales. La reproducción dibuja contornos `LINE` progresivamente y revela los rellenos `FILL` de forma espacial, en aproximadamente 3,5 segundos a velocidad 1×.
- Once escenas visuales de CH_01 están integradas y aceptadas: `LOC_START`, nueve ilustraciones producidas en CAR-ART-004 y `LOC_GRATE`, que cuenta con las variantes `GRATE_CLOSED` / `GRATE_OPEN`. No equivalen a once localizaciones jugables; varias salas comparten ilustración, como `LOC_FOREST`.
- En `LOC_GRATE` y en las 12 ubicaciones subterráneas con estado ambiental (`FISSURE`, `DOOR`, `PLANT`, `RESER`, `MIRROR`, `CHASM`, `VEND`), la variante visual se selecciona mediante `vector_manifest.json` leyendo `GameState` (con respaldo a `initial_state` estructural y anulación común `PITCH_DARK` cuando el jugador está sin luz); no añade reglas de viaje ni un estado paralelo.
- Localización modular en español (`CAR-L10N-001`–`CAR-L10N-006`): catálogos JSON separados en `07_godot_open_adventure/godot/data/l10n_es/`, parser bilingüe `ES`/`EN` y sincronización completa de idioma en runtime (`IDIOMA` / `LANG` y menú).
- Cobertura vectorial progresiva del subsuelo (`CAR-ART-006`–`CAR-ART-011`): contrato en [UNDERGROUND_VECTOR_ART_CONTRACT.md](03_reinterpretation/UNDERGROUND_VECTOR_ART_CONTRACT.md), manifiesto [vector_manifest.json](07_godot_open_adventure/godot/data/vector_manifest.json) con 131 escenas compiladas que cubren las 162 salas estables de los 11 capítulos (`LOC_DIFFERENT1..11` con 11 composiciones únicas), `PITCH_DARK` y 13 variantes de estado.
- Interfaz «Cuaderno de Exploración», portada viva y audio (`CAR-UI-001`–`004`, `CAR-PROD-002`, `CAR-AUDIO-001`–`002`, `CAR-UX-002`): secuencia de entrada vectorial a pantalla completa con lámpara de latón de **Metal**, menú de bienvenida bilingüe (`La Cueva de la Lámpara de Latón` / `The Brass Lantern Cave`) con ciclo solar/lunar, rotación de 4 estaciones y reactividad musical en tiempo real sobre `LOC_START`, créditos con homenaje a Will Crowther y Don Woods, música de portada (*Ruler of the Storm*) y créditos (*Melody*) de **Grazia Pizzuto** (`CC BY-NC-SA 4.0`), retorno limpio al menú con `ABANDONAR`, mapa oculto por defecto y trazado vectorial optimizado (~`1,75 s`), 4 bandas melódicas por bioma (`surface`, `cavern`, `water`, `volcano`), 9 SFX armónicos con toggle `Mute`/`Sonido` y respuestas humorísticas bilingües ante frustración del jugador. `Tab` abre el modo de depuración con el grafo y sin ilustración; el terminal continúa disponible.
- Validación QA focal en español (`CAR-QA-001`–`CAR-QA-009` + 8 cortes de corrección): cobertura sistemática capítulo a capítulo (`CH_01`–`CH_11`) con `0 P0 · 0 P1` abiertos (incluidos 2 bloqueos `P0` resueltos en `Special 2` `PLOVER`+`EMERALD` y `TROLL` multi-localidad). La aceptación técnica automatizada no sustituye al *playtest* humano interactivo previo al lanzamiento.

### Arte, interfaz y limitaciones actuales

La dirección **C — Línea solar** busca una presentación luminosa y legible que conserve el espíritu vectorial clásico con herramientas actuales. El trazado `LINE` muestra el avance de los contornos; `FILL` revela progresivamente las regiones. La duración observada ronda los 3,5 segundos; los tiempos de preparación previos al dibujo son adicionales.

La [galería de CH_01](project_state/changes/car_art_004_ch01_vector_illustration_production/gallery.html) reúne las nueve ilustraciones del lote CAR-ART-004. La [galería de las variantes de la reja](project_state/changes/car_art_005_state_aware_illustration_selection_i/gallery.html) muestra `GRATE_CLOSED` y `GRATE_OPEN`. Los informes de localización, arte, UI, audio y QA están registrados en [CAR-L10N-001](project_state/changes/car_l10n_001_modular_infrastructure/CHANGE.md), [CAR-L10N-005](project_state/changes/car_l10n_005_rooms_ch06_ch11_and_closure/CHANGE.md), [CAR-L10N-006](project_state/changes/car_l10n_006_runtime_locale_sync/CHANGE.md), [CAR-ART-006](project_state/changes/car_art_006_vector_manifest_and_underground_contract/CHANGE.md), [CAR-ART-011](project_state/changes/car_art_011_state_variants/CHANGE.md), [CAR-UI-001](project_state/changes/car_ui_001_two_column_field_notebook_ui/CHANGE.md), [CAR-AUDIO-001](project_state/changes/car_audio_001_procedural_audio_controller/CHANGE.md), [CAR-AUDIO-002](project_state/changes/car_audio_002_melodic_biome_soundtracks/CHANGE.md), [CAR-UX-002](project_state/changes/car_ux_002_frustration_responsive_parser/CHANGE.md) y [PLAYTEST_INDEX.md](project_state/reports/PLAYTEST_INDEX.md).

El grafo principal permanece integrado en la columna izquierda («Cuaderno de Exploración»). Quedan pendientes el *playtest* humano interactivo y el empaquetado de distribución (Web/itch.io). `GRATE_OPEN` está aceptada provisionalmente y queda pendiente de pulido artístico final. La preparación medida de las variantes de GRATE es de 4,189–4,243 s en el equipo de captura; es un coste anterior al dibujo y no una garantía para otros equipos.

## Estructura

| Ruta | Contenido |
| --- | --- |
| `00_candidates/` | Selección histórica y criterios de candidatura |
| `01_sources/` | Registro de fuentes y derechos |
| `02_archaeology/` | Análisis de salas, parser, objetos y progresión |
| `03_reinterpretation/` | Biblia creativa y registro de assets |
| `04_agent_experiment/` | Protocolo del experimento asistido |
| `05_evaluation/` | Rúbrica de evaluación humana y técnica |
| `06_reconstruccion_drawio/` | YAML, herramientas, diagramas, informes y previsualizaciones |
| `07_godot_open_adventure/` | Juego Godot, exportador, pruebas, informes y procedencia |
| `08_Design_notes/` | Registro de fricciones de diseño observadas en el juego y la decisión asociada |
| `codigo_fuente_open_adventure/` | Fuente histórica de Open Adventure; inventario BSD-2-Clause, CC-BY-4.0 y MIT-0 en `NOTICE.md` |
| `contracts/` | Contratos documentales de roles y verificación utilizados por MetalLabs |
| `docs/` | Evidencia histórica de extracción y reconciliación de contratos |
| `project_state/` | Estado actual del proyecto, registro de cortes cerrados e informes por cambio |
| `tools/` | Finalizador de cortes locales y sus verificaciones (`finalize_cut.ps1`) |

## Requisitos

- Godot 4.7.2 estable.
- Python 3.
- PyYAML 6.x (`python -m pip install PyYAML`).
- PowerShell para el verificador integral en Windows.

El juego no requiere Python para ejecutarse. PyYAML solo es necesario para
regenerar o verificar los datos derivados de Open Adventure.

Herramientas de desarrollo auditadas para este baseline:

- GDToolkit 4.5.0 (`gdlint` y `gdformat`), instalación local opcional mediante
  `python -m pip install gdtoolkit==4.5.0`; no se redistribuye en el repositorio.
- GUT 9.7.1 en `07_godot_open_adventure/godot/addons/gut/`, dependencia de
  pruebas vendorizada bajo MIT y activada como plugin del editor. Está
  disponible para pruebas futuras, pero no ejecuta ni sustituye la suite actual
  del proyecto.
- Los ejecutables locales de Godot 4.7.2 y la distribución local de ripgrep
  15.2.0 bajo `tools/` están excluidos mediante rutas específicas en
  `.gitignore`; cada colaborador debe obtenerlos de sus fuentes oficiales.

El diagnóstico de estilo se ejecuta, sin aplicar cambios, desde
`07_godot_open_adventure/godot/` con `gdlint src` y `gdformat --check src`.

## Ejecutar el juego

Desde la raíz del repositorio:

```powershell
& "C:\ruta\Godot_v4.7.2-stable_win64.exe" --path 07_godot_open_adventure\godot
```

En el juego, escribe comandos en el terminal. `Tab` abre o cierra el grafo de depuración sin abandonar el parser.

## Verificación reproducible

```powershell
# Exportación determinista YAML → JSON
python 07_godot_open_adventure/tools/oa_export_godot.py --check

# Exportación, importación Godot, tests headless y hoja de escenas
powershell -ExecutionPolicy Bypass -File 07_godot_open_adventure/tools/verify.ps1
```

El verificador necesita localizar Godot 4.7.2. Consulta [el README del corte](07_godot_open_adventure/README.md) y su [informe técnico](07_godot_open_adventure/reports/RECONSTRUCTION_CH01.md) para conocer la cobertura y las limitaciones.

Resultados comunicados en los cortes verificados; no representan una suma de
pruebas independientes y algunas aserciones se repiten entre modos y suites:

| Scope / Alcance | Resultado registrado |
| --- | ---: |
| Baseline público histórico | 400 comprobaciones |
| Suite principal del juego (`run_tests.gd`) | 1.523 comprobaciones |
| Suites especializadas y oráculos upstream (motor/arte) | 38 suites adicionales registradas en `verify.ps1` |
| Localización `ES`/`EN` (`test_l10n_infrastructure.gd`, `CAR-L10N-001`–`005` + `CAR-QA-*`) | 2.445 comprobaciones |
| UI/UX y sincronización de idioma (`test_ui_ux.gd`, `CAR-UI-001` / `CAR-L10N-006` / `CAR-PROD-002`) | 42 comprobaciones |
| Splash Metal, Título, Créditos, atmósfera y música (`test_boot_title_credits.gd`, `CAR-UI-002`–`004`, `CAR-PROD-002`) | 66 comprobaciones |
| Audio procedural y biomas (`test_audio.gd`, `CAR-AUDIO-001`–`002`) | 62 comprobaciones |
| Modo *frustration-responsive* (`test_frustration_responses.gd`, `CAR-UX-002`) | 13 comprobaciones |
| Campaña QA en español CH_01–CH_11 (`test_playtest_ch01.gd`–`ch08_11.gd`, `CAR-QA-001`–`009`) | 736 comprobaciones (9 suites) |
| Prototipo `LOC_START` | 66 comprobaciones |
| Integración/fallback (`test_runtime_illustration.gd`, `CAR-ART-003` / `CAR-PROD-002`) | 65 comprobaciones |
| Lote artístico CAR-ART-004 | 455 headless y 582 gráficas |
| Variantes GRATE CAR-ART-005 | 150 headless y 180 gráficas |
| Manifiesto vectorial y resolución de estado (`test_vector_manifest.gd`, `CAR-ART-006`) | 545 comprobaciones |
| Lote subsuelo 1 (`test_art_batch1.gd`, `CAR-ART-007`) | 682 comprobaciones |
| Lote subsuelo 2 (`test_art_batch2.gd`, `CAR-ART-008`) | 551 comprobaciones |
| Lote subsuelo 3 (`test_art_batch3.gd`, `CAR-ART-009`) | 881 comprobaciones |
| Lote subsuelo 4 + cobertura 162/162 (`test_art_batch4.gd`, `CAR-ART-010`) | 1.097 comprobaciones |
| Variantes de estado subterráneas (`test_art_variants.gd`, `CAR-ART-011`) | 460 comprobaciones |

Las aceptaciones humanas de las ilustraciones corresponden a sus cortes
artísticos. La revisión integral de la experiencia gráfica y de juego completo
sigue pendiente; las comprobaciones automatizadas no la sustituyen.

## Autoría, licencias y procedencia

- [Autoría humana y asistencia](AUTHORS.md)
- [Licencia del trabajo original](LICENSE): MIT License (`MIT`)
- [Avisos de terceros y música](THIRD_PARTY_NOTICES.md): **Grazia Pizzuto** (*Ruler of the Storm* y *Melody*, `CC BY-NC-SA 4.0`)
- [Avisos y excepciones completos](NOTICE.md)
- [Procedencia del proyecto Godot](07_godot_open_adventure/PROVENANCE.md)
- `codigo_fuente_open_adventure/COPYING`: BSD-2-Clause para los archivos que así lo declaran; las excepciones CC-BY-4.0 y MIT-0 se enumeran en `NOTICE.md`

El material histórico sin autorización de redistribución, las herramientas
locales y los ejecutables externos no forman parte de este repositorio público.
GUT es la excepción documentada: una dependencia de desarrollo redistribuible
que conserva en su propio directorio los avisos MIT y SIL OFL aplicables.

## Steamworks

**Estado: PENDING / NOT INTEGRATED.** Una posible integración futura deberá ser
opcional: el juego debe seguir funcionando sin Steam, sin DRM y sin servicios
externos. Este baseline no incluye SDK, plugin ni puente de Steamworks. El hecho
de que un puente sea abierto no demuestra por sí solo que su combinación y
distribución sean jurídicamente compatibles; esa evaluación queda pendiente.
