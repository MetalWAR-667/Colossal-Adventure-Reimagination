# Reserved Title Music Slot (`CAR-UI-002`)

This directory reserves the audio slot for the **Main Title & Credits theme**.

## How to add the title track (zero code changes)

1. Place your composed music file in this directory using one of the supported names (checked in this order):
   - `title_theme.ogg` *(recommended: Ogg Vorbis, 44.1 kHz stereo, seamless loop)*
   - `title_theme.wav`
   - `title_theme.mp3`
2. Open the project once in Godot (or run `--headless --import`) so Godot imports the audio resource.
3. `AudioController.play_title_music()` will automatically detect, loop, and play the track on the Title and Credits screens, respecting the global Mute toggle.

While no `title_theme.*` file is present, the title screen stays cleanly silent (`has_custom_title_music() == false`) so no placeholder music interferes with the musician's collaboration.
