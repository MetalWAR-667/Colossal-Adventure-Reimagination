# CAR-UI-002 â€” Splash vectorial Metal, Pantalla de TÃ­tulo/Bienvenida, CrÃ©ditos y Reserva Musical

**Fecha:** 2026-12-16
**Estado:** `CLOSED / PASS`
**AutorizaciÃ³n humana:** Solicitud expresa del propietario (`MetalWAR`) para aÃ±adir secuencia de entrada vectorial con lÃ¡mpara de latÃ³n y texto `Metal` / `proudly presents`, pantalla de tÃ­tulo y bienvenida (`Nueva partida`, `Cargar`, `Idioma`, `CrÃ©ditos`, `Sonido`, `Salir`), pantalla de crÃ©ditos con homenaje a Will Crowther y Don Woods y aviso MIT/Open Adventure, y espacio reservado para el tema musical de portada.

## Cambios realizados

1. **Arte vectorial determinista del Splash (`build_metal_splash.py`):**
   - Compiladas [metal_lamp_off.json](../../../07_godot_open_adventure/godot/data/vector_ui/metal_lamp_off.json) y [metal_lamp_lit.json](../../../07_godot_open_adventure/godot/data/vector_ui/metal_lamp_lit.json) en formato `CAR-ART-002-experimental-v1` (paleta Cuaderno `#1b211d` + latÃ³n `#e5c16c`/`#f3cf6d`) con validaciÃ³n `--check`.
2. **Reserva musical de portada (`audio_controller.gd` + `assets/audio/README.md`):**
   - AÃ±adidos `find_title_music_path()`, `has_custom_title_music()`, `play_title_music()` y `stop_title_music()` reutilizando `_ambient_player` (conservando el pool fijo de 3 nodos).
   - Detecta automÃ¡ticamente `res://assets/audio/title_theme.ogg` (`.wav` / `.mp3`); mientras no exista pista, permanece en silencio limpio.
3. **Flujo raÃ­z (`boot.tscn`, `boot_screen.gd`, `splash_view.gd`, `title_view.gd`, `credits_view.gd`, `main.gd`):**
   - Secuencia de `SplashView`: dibujo progresivo de la lÃ¡mpara apagada â†’ apariciÃ³n de `"Metal"` â†’ encendido de lÃ¡mpara + SFX `lamp_on` â†’ apariciÃ³n de `"proudly presents"` â†’ breve pausa â†’ entrada al menÃº (saltable con clic o tecla).
   - `TitleView` bilingÃ¼e (`ES`/`EN`) con ilustraciÃ³n de portada (`LOC_START`), `Nueva partida`, `Cargar partida` (habilitada solo si existe `user://adventure.save`), `Idioma`, `CrÃ©ditos y homenaje`, `Sonido` y `Salir` (oculta en Web).
   - `CreditsView` bilingÃ¼e con homenaje a **Will Crowther** y **Don Woods**, atribuciÃ³n a **Eric S. Raymond** / Open Adventure 2.5 (`BSD-2-Clause`), autorÃ­a de **Metal (MetalWAR)**, espacio reservado para el tema de portada, herramientas de asistencia (`AUTHORS.md`) y licencias (`MIT` + `BSD-2-Clause` / `CC-BY-4.0` / `MIT-0` / `SIL OFL 1.1`).
   - `main.gd` soporta `initial_locale`, `initial_muted`, `auto_resume_on_start` y botÃ³n rÃ¡pido `MenÃº` / `Menu` sin romper la ejecuciÃ³n directa de `main.tscn`.
   - `project.godot` actualizado a `"Colossal Adventure: Reimagination"` con escena inicial `res://scenes/boot.tscn`.

## VerificaciÃ³n

- `python 07_godot_open_adventure/tools/build_metal_splash.py --check`: `PASS` (`17` / `22` trazos, `7` / `11` regiones).
- `test_boot_title_credits.gd`: `41 checks, 0 failures`.
- `powershell -ExecutionPolicy Bypass -File 07_godot_open_adventure\tools\verify.ps1`: `ALL CHECKS PASSED`.
