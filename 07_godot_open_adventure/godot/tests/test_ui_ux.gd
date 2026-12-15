# CAR-UI-001: Two-column Field Notebook UI/UX, history, collapsible map, and quick HUD tests.
extends SceneTree

var checks := 0
var failures := 0
var viewport: SubViewport
var main: Control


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


func _verify_two_column_geometry(label: String) -> void:
	var map_rect: Rect2 = main.map_view.get_global_rect()
	var illu_rect: Rect2 = main.illustration.get_global_rect()
	var text_rect: Rect2 = main.terminal.output.get_global_rect()
	var input_rect: Rect2 = main.terminal.input.get_global_rect()
	check(map_rect.end.x <= illu_rect.position.x + 1.0, label + ": map left of illustration")
	check(map_rect.end.x <= text_rect.position.x + 1.0, label + ": map left of narration")
	check(illu_rect.end.y <= text_rect.position.y + 1.0, label + ": narration below illustration")
	check(text_rect.end.y <= input_rect.position.y + 1.0, label + ": input below narration")
	check(input_rect.end.y <= viewport.size.y, label + ": input inside viewport")
	check(main.status_label.get_global_rect().end.y <= viewport.size.y, label + ": status inside viewport")


func _run() -> void:
	print("Running CAR-UI-001: Two-column Field Notebook UI/UX tests")
	viewport = SubViewport.new()
	viewport.size = Vector2i(1920, 1080)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)

	main = load("res://scenes/main.tscn").instantiate()
	viewport.add_child(main)
	await settle()

	# 1. Two-column geometry at 1920x1080 and 1280x720 + clean HUD text
	_verify_two_column_geometry("1920x1080")
	check(not main.subtitle_label.text.contains("LOC_"), "subtitle omits LOC_ prefix")
	check(not main.status_label.text.contains("LOC_"), "status omits LOC_ prefix")
	check(main.status_label.text.count("Turno") == 1, "status shows turn once")

	viewport.size = Vector2i(1280, 720)
	await settle()
	_verify_two_column_geometry("1280x720")

	# 2. Terminal command history (up/down + draft preservation + consecutive deduplication)
	main.terminal._on_text_submitted("MIRAR")
	main.terminal._on_text_submitted("MIRAR")
	main.terminal._on_text_submitted("INVENTARIO")
	check(main.terminal.history.size() == 2, "consecutive duplicate commands collapsed")
	main.terminal.input.text = "borrador"
	main.terminal.navigate_history(-1)
	check(main.terminal.input.text == "INVENTARIO", "history up recalls latest command")
	main.terminal.navigate_history(-1)
	check(main.terminal.input.text == "MIRAR", "history up recalls earlier command")
	main.terminal.navigate_history(1)
	check(main.terminal.input.text == "INVENTARIO", "history down moves forward")
	main.terminal.navigate_history(1)
	check(main.terminal.input.text == "borrador", "history down restores partial draft")

	# 3. Collapsible map panel + Tab debug preservation
	main.toggle_map_panel()
	await settle()
	check(not main.map_panel_visible and not main.map_view.is_visible_in_tree(), "toggle_map_panel hides left map sidebar")
	check(main.terminal.input.has_focus(), "hiding map keeps terminal input focused")

	var tab_event := InputEventKey.new()
	tab_event.keycode = KEY_TAB
	tab_event.pressed = true
	main._input(tab_event)
	await settle()
	check(main.debug_mode, "Tab enters debug mode while map was hidden")
	main._input(tab_event)
	await settle()
	check(not main.debug_mode and not main.map_panel_visible and not main.map_view.is_visible_in_tree(), "hidden map preference survives Tab round-trip")

	main.toggle_map_panel()
	await settle()
	check(main.map_panel_visible and main.map_view.is_visible_in_tree(), "toggle_map_panel restores left map sidebar")

	# 4. Locale switch (ES -> EN -> ES) without consuming a turn
	var turns_before: int = main.interpreter.state.turn
	main.toggle_locale()
	await settle()
	check(not main.world.is_localized(), "toggle_locale switches to EN")
	check(main.interpreter.state.turn == turns_before, "toggle_locale consumes zero turns")
	check(main._btn_lang.text == "ES", "language button flips to ES in English mode")
	main.toggle_locale()
	await settle()
	check(main.world.is_localized(), "toggle_locale switches back to ES")

	# 5. Quick bar button triggers command cleanly and keeps focus
	var turns_pre_btn: int = main.interpreter.state.turn
	main._btn_look.pressed.emit()
	await settle()
	check(main.interpreter.state.turn == turns_pre_btn + 1, "quick Look button submits command")
	check(main.terminal.input.has_focus(), "quick Look button preserves input focus")

	main.free()
	viewport.free()
	print("test_ui_ux: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
