# CAR-UI-002: Metal lamp splash, Title/Welcome screen, Credits tribute, and Title music slot tests.
extends SceneTree

const SAVE_PATH := "user://adventure.save"

var checks := 0
var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + label)


func settle() -> void:
	for _i in 4:
		await process_frame


func _run() -> void:
	print("Running CAR-UI-002: Metal splash, Title/Welcome, Credits, and Title music tests")

	# Backup any existing save file
	var had_existing_save := FileAccess.file_exists(SAVE_PATH)
	var existing_save_text := ""
	if had_existing_save:
		existing_save_text = FileAccess.get_file_as_string(SAVE_PATH)
		DirAccess.remove_absolute(SAVE_PATH)

	var viewport := SubViewport.new()
	viewport.size = Vector2i(1280, 720)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)

	# 1. Choreographed Splash sequence on standalone SplashView
	var splash := SplashView.new()
	var splash_audio := AudioController.new()
	viewport.add_child(splash_audio)
	splash.audio = splash_audio
	viewport.add_child(splash)
	await settle()

	check(splash.phase == SplashView.PHASE_LAMP_DRAW, "splash starts in lamp_draw phase")
	check(splash._metal_label.text == "Metal", "splash has exact 'Metal' label")
	check(splash._presents_label.text == "proudly presents", "splash has exact 'proudly presents' label")
	check(splash._metal_label.modulate.a == 0.0, "Metal label starts hidden")
	check(splash._presents_label.modulate.a == 0.0, "proudly presents label starts hidden")

	splash.advance_for_test(SplashView.LAMP_DRAW_TIMEOUT + 0.05)
	check(splash.phase == SplashView.PHASE_TEXT, "splash transitions to text phase")
	splash.advance_for_test(SplashView.TEXT_DURATION + 0.05)
	check(splash.phase == SplashView.PHASE_IGNITE, "splash transitions to ignite phase")
	check(splash_audio.last_sfx == "lamp_on", "lamp ignition triggers lamp_on SFX")
	check(splash._playback_lit.visible and not splash._playback_off.visible, "ignite swaps off lamp for lit lamp")
	splash.advance_for_test(SplashView.IGNITE_DURATION + 0.05)
	check(splash.phase == SplashView.PHASE_PRESENTS, "splash transitions to presents phase")
	splash.advance_for_test(SplashView.PRESENTS_DURATION + 0.05)
	check(splash.phase == SplashView.PHASE_PAUSE and is_equal_approx(splash._presents_label.modulate.a, 1.0), "presents reaches full visibility before pause")
	splash.advance_for_test(SplashView.PAUSE_DURATION + 0.05)
	check(splash.phase == SplashView.PHASE_DONE, "splash finishes after pause")

	splash.free()
	splash_audio.free()
	await settle()

	# 2. Full BootScreen flow: instant skip -> Title -> Credits -> Locale -> Game -> Menu -> Load
	var boot: Control = load("res://scenes/boot.tscn").instantiate()
	viewport.add_child(boot)
	await settle()

	check(boot.state == BootScreen.STATE_SPLASH and boot.splash_view.visible, "boot starts in splash state")
	check(boot.audio != null and boot.audio.get_child_count() == 3, "boot audio keeps 3-player pool")
	check(boot.audio.has_custom_title_music(), "Grazia Pizzuto Ruler of the Storm title track is present")
	check(boot.audio.has_custom_credits_music(), "Grazia Pizzuto Melody credits track is present")
	var splash_rect: Rect2 = boot.splash_view._lamp_stage.get_global_rect()
	check(splash_rect.size.x >= viewport.size.x - 120 and splash_rect.size.y >= viewport.size.y * 0.55, "splash lamp stage expands to fill viewport at 1280x720")

	boot.splash_view.skip()
	await settle()
	check(boot.state == BootScreen.STATE_TITLE and boot.title_view.visible, "skipping splash enters title screen")
	var title_rect_720: Rect2 = boot.title_view.card.get_global_rect()
	check(title_rect_720.size.x >= viewport.size.x - 48 and title_rect_720.size.y >= viewport.size.y - 48, "title card fills 1280x720 viewport")
	viewport.size = Vector2i(1920, 1080)
	await settle()
	var title_rect_1080: Rect2 = boot.title_view.card.get_global_rect()
	check(title_rect_1080.size.x >= viewport.size.x - 48 and title_rect_1080.size.y >= viewport.size.y - 48, "title card fills 1920x1080 viewport")
	viewport.size = Vector2i(1280, 720)
	await settle()
	check(boot.audio.current_biome == "title", "title screen sets audio biome to title")
	check(boot.current_window_title == "La Cueva de la Lámpara de Latón", "ES window title set to La Cueva de la Lámpara de Latón")
	check(boot.title_view._title_label.text == "La Cueva de la Lámpara de Latón", "ES TitleView shows definitive title")
	check(boot.title_view._music_note_label.text.contains("Tema de portada: Ruler of the Storm — Grazia Pizzuto"), "ES TitleView displays Grazia Pizzuto title theme")
	check(boot.title_view.btn_load_game.disabled, "Load Game is disabled when no save exists")
	check(boot.title_view.btn_new_game.text == "Nueva partida", "Title defaults to Spanish")

	# Atmosphere overlay: early sunset transition, 4-season rotation, and music reactivity
	var atmo: TitleAtmosphereOverlay = boot.title_view.atmosphere
	check(atmo != null and atmo.get_season_name() == "spring", "TitleAtmosphereOverlay starts in spring")
	atmo.advance_for_test(4.5)
	check(atmo.get_time_of_day() == "sunset", "TitleAtmosphereOverlay reaches sunset within first ~4.5s")
	atmo.advance_for_test(5.0)
	check(atmo.get_time_of_day() == "night", "TitleAtmosphereOverlay transitions into night")
	atmo.advance_for_test(16.0)
	check(atmo.get_season_name() == "summer", "Completing day/night cycle advances to summer")
	atmo.advance_for_test(TitleAtmosphereOverlay.DAY_CYCLE_SECONDS)
	check(atmo.get_season_name() == "autumn", "Next cycle advances to autumn")
	atmo.advance_for_test(TitleAtmosphereOverlay.DAY_CYCLE_SECONDS)
	check(atmo.get_season_name() == "winter", "Next cycle advances to winter")
	atmo.set_music_energy_for_test(0.85, 0.70)
	atmo.advance_for_test(0.25)
	check(atmo.music_low > 0.4 and atmo.music_high > 0.3, "Atmosphere envelope responds smoothly to music energy")
	atmo.clear_music_energy_override()
	var bands: Vector2 = boot.audio.sample_music_bands()
	check(bands.x >= 0.0 and bands.y >= 0.0, "sample_music_bands returns valid Vector2 in headless")

	# Toggle language ES -> EN -> ES and check Credits tribute in both languages
	boot.title_view.btn_locale.pressed.emit()
	await settle()
	check(boot.locale_code == "en" and boot.title_view.btn_new_game.text == "New Game", "Title translates to English")
	check(boot.current_window_title == "The Brass Lantern Cave", "EN window title set to The Brass Lantern Cave")
	check(boot.title_view._title_label.text == "The Brass Lantern Cave", "EN TitleView shows definitive title")
	check(boot.title_view._music_note_label.text.contains("Title theme: Ruler of the Storm — Grazia Pizzuto"), "EN TitleView displays Grazia Pizzuto title theme")

	boot.title_view.btn_credits.pressed.emit()
	await settle()
	check(boot.state == BootScreen.STATE_CREDITS and boot.credits_view.visible, "Credits button opens CreditsView")
	check(boot.audio.current_biome == "credits", "CreditsView switches audio to Melody credits track")
	var credits_rect_720: Rect2 = boot.credits_view.card.get_global_rect()
	check(credits_rect_720.size.x >= viewport.size.x - 48 and credits_rect_720.size.y >= viewport.size.y - 48, "credits card fills 1280x720 viewport")
	viewport.size = Vector2i(1920, 1080)
	await settle()
	var credits_rect_1080: Rect2 = boot.credits_view.card.get_global_rect()
	check(credits_rect_1080.size.x >= viewport.size.x - 48 and credits_rect_1080.size.y >= viewport.size.y - 48, "credits card fills 1920x1080 viewport")
	viewport.size = Vector2i(1280, 720)
	await settle()
	var en_credits: String = boot.credits_view.get_credits_text()
	check(en_credits.contains("Will Crowther") and en_credits.contains("Don Woods"), "EN credits pay tribute to Will Crowther and Don Woods")
	check(en_credits.contains("Eric S. Raymond") and en_credits.contains("BSD-2-Clause"), "EN credits attribute Open Adventure BSD-2-Clause")
	check(en_credits.contains("MIT License") and en_credits.contains("Metal"), "EN credits state MIT License and Metal")
	check(en_credits.contains("Grazia Pizzuto") and en_credits.contains("Ruler of the Storm") and en_credits.contains("Melody"), "EN credits credit Grazia Pizzuto and both tracks")
	check(en_credits.contains("CC BY-NC-SA 4.0") and en_credits.contains("https://www.youtube.com/@GraziaPizzuto"), "EN credits state CC BY-NC-SA 4.0 and YouTube channel")

	boot.credits_view.back_requested.emit()
	await settle()
	check(boot.state == BootScreen.STATE_TITLE and boot.title_view.visible, "Credits back returns to Title")
	check(boot.audio.current_biome == "title", "Returning from Credits restores title music")

	boot.title_view.btn_locale.pressed.emit()
	await settle()
	check(boot.locale_code == "es", "Title toggles back to Spanish")
	boot.open_credits()
	await settle()
	var es_credits: String = boot.credits_view.get_credits_text()
	check(es_credits.contains("Will Crowther") and es_credits.contains("Don Woods"), "ES credits pay tribute to Will Crowther and Don Woods")
	check(es_credits.contains("Grazia Pizzuto") and es_credits.contains("CC BY-NC-SA 4.0") and es_credits.contains("https://www.youtube.com/@GraziaPizzuto"), "ES credits credit Grazia Pizzuto with CC BY-NC-SA 4.0 and YouTube channel")
	boot.enter_title()
	await settle()

	# Mute toggle sync + New Game launch + Save + Return to Menu + Load Game
	boot.title_view.btn_audio.pressed.emit()
	await settle()
	check(boot.muted and boot.audio.muted, "Title mute button mutes audio")

	boot.title_view.btn_new_game.pressed.emit()
	await settle()
	check(boot.state == BootScreen.STATE_GAME and boot.game_instance != null, "New Game launches main game")
	check(boot.game_instance.audio.muted, "New Game inherits muted state from Title")
	check(boot.game_instance.world.is_localized(), "New Game inherits Spanish locale from Title")

	# Move into LOC_BUILDING and save
	boot.game_instance._on_command("E")
	boot.game_instance._on_command("GUARDAR")
	await settle()
	check(boot.game_instance.interpreter.state.current_location == "LOC_BUILDING", "Player moved to LOC_BUILDING")
	check(FileAccess.file_exists(SAVE_PATH), "GUARDAR created user://adventure.save")

	# Return to menu via quick bar Menu button
	boot.game_instance._btn_menu.pressed.emit()
	await settle()
	check(boot.state == BootScreen.STATE_TITLE and boot.game_instance == null, "Menu button returns to Title and frees game")
	check(not boot.title_view.btn_load_game.disabled, "Load Game enables automatically when save exists")

	# Unmute, switch to EN, and load saved game
	boot.title_view.btn_audio.pressed.emit()
	boot.title_view.btn_locale.pressed.emit()
	await settle()
	boot.title_view.btn_load_game.pressed.emit()
	await settle()
	check(boot.state == BootScreen.STATE_GAME and boot.game_instance != null, "Load Game launches saved game")
	check(boot.game_instance.interpreter.state.current_location == "LOC_BUILDING", "Load Game resumes at LOC_BUILDING")
	check(not boot.game_instance.world.is_localized(), "Load Game respects EN locale")
	check(not boot.game_instance.audio.muted, "Load Game respects unmuted state")

	# Confirming QUIT / ABANDONAR returns cleanly to Main Menu and restores title music
	boot.game_instance._on_command("QUIT")
	boot.game_instance._on_command("YES")
	await settle()
	check(boot.state == BootScreen.STATE_TITLE and boot.game_instance == null, "Confirming QUIT/ABANDONAR returns to Main Menu")
	check(boot.audio.current_biome == "title", "ABANDONAR/QUIT reactivates title music")

	boot.free()
	viewport.free()

	# Restore pre-existing save state cleanly
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
	if had_existing_save:
		var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
		if f != null:
			f.store_string(existing_save_text)
			f.close()

	print("test_boot_title_credits: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
