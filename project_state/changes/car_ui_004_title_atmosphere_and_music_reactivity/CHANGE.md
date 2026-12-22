# CAR-UI-004 — Atmósfera estacional, ciclo solar/lunar y reactividad musical en portada

**Fecha:** 2026-12-22
**Estado:** `CLOSED / PASS`
**Autorización humana:** Solicitud expresa del propietario (`MetalWAR`) para añadir clima por estaciones, ciclo continuo de día/atardecer/noche/amanecer con sol y luna, cero texto adicional y reactividad visual a la música en la ilustración del menú principal.

## Cambios realizados

1. **Muestreo de espectro en tiempo real ([audio_controller.gd](../../../07_godot_open_adventure/godot/src/audio/audio_controller.gd)):**
   - Añadido `AudioEffectSpectrumAnalyzer` en el bus Master (`_ensure_spectrum_analyzer()`) y `sample_music_bands()` (bandas graves `40–240 Hz` y agudas `1200–6000 Hz`), conservando el pool fijo de 3 nodos `AudioStreamPlayer`.
2. **Overlay atmosférico sin texto ([title_atmosphere_overlay.gd](../../../07_godot_open_adventure/godot/src/ui/title_atmosphere_overlay.gd)):**
   - Ciclo de `24 s` arrancando en `day_phase = 0.30` para mostrar movimiento solar y transición al atardecer en los primeros ~4–5 segundos, seguido de noche (luna creciente, estrellas y farol encendido en la puerta de la casita de ladrillo) y amanecer.
   - Rotación continua por las 4 estaciones (**Primavera**: pétalos claros; **Verano**: motas doradas de día y luciérnagas de noche; **Otoño**: hojas ocre/terracota; **Invierno**: nieve diagonal y neblina baja).
   - Reactividad musical: los graves pulsan los halos del sol/luna, el farol de la casita y la brisa; los agudos hacen titilar estrellas, rayos solares, luciérnagas y destellos del arroyo.
3. **Integración y pruebas:**
   - Conectado en [title_view.gd](../../../07_godot_open_adventure/godot/src/ui/title_view.gd) y [boot_screen.gd](../../../07_godot_open_adventure/godot/src/ui/boot_screen.gd).
   - Añadidas aserciones de ciclo temprano, rotación de 4 estaciones y reactividad musical en [test_boot_title_credits.gd](../../../07_godot_open_adventure/godot/tests/test_boot_title_credits.gd) (`66 checks, 0 failures`).

## Verificación

- `test_boot_title_credits.gd`: `66 checks, 0 failures`.
- `test_audio.gd`: `62 checks, 0 failures`.
- `test_ui_ux.gd`: `42 checks, 0 failures`.
- `powershell -ExecutionPolicy Bypass -File 07_godot_open_adventure\tools\verify.ps1`: `ALL CHECKS PASSED`.
