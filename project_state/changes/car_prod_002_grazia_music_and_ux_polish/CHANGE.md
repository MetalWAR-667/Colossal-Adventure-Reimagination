# CAR-PROD-002 — Pulido final, música de Grazia Pizzuto (CC BY-NC-SA 4.0) y ajustes UX/UI

**Fecha:** 2026-12-22
**Estado:** `CLOSED / PASS`
**Autorización humana:** Solicitud expresa del propietario (`MetalWAR`) para el corte de pulido final y la integración musical de Grazia Pizzuto.

## Cambios realizados

1. **Retorno al Menú Principal con `ABANDONAR` ([main.gd](../../../07_godot_open_adventure/godot/src/ui/main.gd)):**
   - Al confirmar `ABANDONAR` / `QUIT` en la terminal, el juego detiene el audio de partida (`audio.stop_ambient()`) y emite `return_to_menu_requested`, devolviendo limpiamente al Menú Principal y reactivando el tema de portada.
2. **Optimización del trazado vectorial ([illustration_view.gd](../../../07_godot_open_adventure/godot/src/ui/illustration_view.gd), [playback_view.gd](../../../07_godot_open_adventure/godot/experiments/vector_playback/playback_view.gd)):**
   - Configurados `DEFAULT_PLAYBACK_SPEED := 2.0` y `DEFAULT_PREPARE_BUDGET := 16384` en `IllustrationView` (~1,75 s de trazado en juego manteniendo la animación línea a línea, el determinismo y `model.duration == 3.5` intacto para las suites de arte).
3. **Mapa oculto por defecto ([main.gd](../../../07_godot_open_adventure/godot/src/ui/main.gd)):**
   - `map_panel_visible` arranca en `false` y `_normal_map_panel.visible` respeta ese estado al construir la interfaz; el jugador puede mostrarlo/ocultarlo desde el botón `Mapa`.
4. **Música y créditos de Grazia Pizzuto (`CC BY-NC-SA 4.0`):**
   - [audio_controller.gd](../../../07_godot_open_adventure/godot/src/audio/audio_controller.gd) reproduce *Ruler of the Storm* en portada/menú y *Melody* en créditos con transición suave vía `Tween` y respeto al botón de silencio, manteniendo el pool fijo de 3 nodos `AudioStreamPlayer`.
   - [title_view.gd](../../../07_godot_open_adventure/godot/src/ui/title_view.gd) muestra *Tema de portada: Ruler of the Storm — Grazia Pizzuto* (`ES`) / *Title theme: Ruler of the Storm — Grazia Pizzuto* (`EN`).
   - [credits_view.gd](../../../07_godot_open_adventure/godot/src/ui/credits_view.gd) añade la colaboración con enlace al canal (`https://www.youtube.com/@GraziaPizzuto`) debajo de Metal y acredita ambas piezas bajo `CC BY-NC-SA 4.0`.
5. **Título definitivo y avisos legales:**
   - Ventana y título principal en `ES` (`La Cueva de la Lámpara de Latón`) y `EN` (`The Brass Lantern Cave`) en [project.godot](../../../07_godot_open_adventure/godot/project.godot), [ui.json](../../../07_godot_open_adventure/godot/data/l10n_es/ui.json), [ui_en.json](../../../07_godot_open_adventure/godot/data/ui_en.json), [boot_screen.gd](../../../07_godot_open_adventure/godot/src/ui/boot_screen.gd) y [main.gd](../../../07_godot_open_adventure/godot/src/ui/main.gd).
   - Creado [THIRD_PARTY_NOTICES.md](../../../THIRD_PARTY_NOTICES.md) y actualizado [NOTICE.md](../../../NOTICE.md).

## Verificación

- `test_boot_title_credits.gd`, `test_ui_ux.gd`, `test_audio.gd`, `test_runtime_illustration.gd`: `0 failures`.
- `powershell -ExecutionPolicy Bypass -File 07_godot_open_adventure\tools\verify.ps1`: `ALL CHECKS PASSED`.
