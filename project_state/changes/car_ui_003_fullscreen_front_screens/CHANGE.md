# CAR-UI-003 — Pantallas iniciales a pantalla completa (Splash, Título y Créditos)

**Fecha:** 2026-12-16
**Estado:** `CLOSED / PASS`
**Autorización humana:** Solicitud expresa del propietario (`MetalWAR`) para que las vistas de intro (`SplashView`), menú de título (`TitleView`) y créditos (`CreditsView`) ocupen toda la pantalla de forma responsiva.

## Cambios realizados

1. **Anclaje completo (`set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)`):**
   - Aplicado en [boot_screen.gd](../../../07_godot_open_adventure/godot/src/ui/boot_screen.gd), [splash_view.gd](../../../07_godot_open_adventure/godot/src/ui/splash_view.gd), [title_view.gd](../../../07_godot_open_adventure/godot/src/ui/title_view.gd) y [credits_view.gd](../../../07_godot_open_adventure/godot/src/ui/credits_view.gd) para garantizar expansión real al 100 % del viewport.
2. **Eliminación de cajas centradas fijas:**
   - `SplashView`: el escenario vectorial de la lámpara (`_lamp_stage`) se expande al ancho y alto disponibles conservando la proporción `736:400`.
   - `TitleView` y `CreditsView`: eliminados `CenterContainer` y mínimos rígidos (`960x520` / `920x560`); las tarjetas llenan el viewport completo con margen uniforme (`16 px`) y tipografía escalada.
3. **Regresión geométrica (`test_boot_title_credits.gd`):**
   - Verificadas dimensiones a pantalla completa tanto en `1280x720` como en `1920x1080` (`46 checks, 0 failures`).

## Verificación

- `test_boot_title_credits.gd`: `46 checks, 0 failures`.
- `powershell -ExecutionPolicy Bypass -File 07_godot_open_adventure\tools\verify.ps1`: `ALL CHECKS PASSED`.
