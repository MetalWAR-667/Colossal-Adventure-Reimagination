# Main scene: builds the two-column Field Notebook layout and connects UI to the engine.
extends Control

signal return_to_menu_requested

var world: WorldData
var interpreter: Interpreter
var terminal: Terminal
var illustration: IllustrationView
var map_view: MapView
var audio: AudioController
var status_label: Label
var title_label: Label
var subtitle_label: Label

var initial_locale: String = "es"
var initial_muted: bool = false
var auto_resume_on_start: bool = false

var debug_mode: bool = false
var map_panel_visible: bool = false
var current_window_title: String = ""

var _normal_interface: MarginContainer
var _debug_interface: MarginContainer
var _workspace_split: HSplitContainer
var _normal_map_panel: PanelContainer
var _illustration_panel: PanelContainer
var _terminal_panel: PanelContainer
var _normal_terminal_host: VBoxContainer
var _normal_map_host: VBoxContainer
var _debug_terminal_host: VBoxContainer
var _debug_map_host: VBoxContainer
var _terminal_output_minimum: Vector2

var _hud_label: Label
var _quick_bar: HBoxContainer
var _btn_map: Button
var _btn_look: Button
var _btn_inv: Button
var _btn_save: Button
var _btn_load: Button
var _btn_skip: Button
var _btn_audio: Button
var _btn_lang: Button
var _btn_menu: Button


func _ready() -> void:
	world = WorldData.load_default()
	if initial_locale != "es":
		world.set_locale(initial_locale)
	interpreter = Interpreter.new(world)
	audio = AudioController.new()
	audio.muted = initial_muted
	add_child(audio)
	theme = UiTheme.build_theme()
	_build_layout()
	if initial_locale != "es":
		terminal.set_locale_ui(false)
		map_view.refresh_locale()
	if auto_resume_on_start:
		_start_resumed_game()
	else:
		_show_intro()
	terminal.focus_input_deferred()


func _make_quick_button(on_press: Callable) -> Button:
	var btn := Button.new()
	btn.focus_mode = Control.FOCUS_NONE
	btn.pressed.connect(on_press)
	return btn


func _build_layout() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.color = UiTheme.BG_OUTER
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	_normal_interface = MarginContainer.new()
	_normal_interface.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		_normal_interface.add_theme_constant_override(side, 14)
	add_child(_normal_interface)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	_normal_interface.add_child(root)

	# Header card: title, readable room subtitle, live HUD, and quick actions
	var header_panel := PanelContainer.new()
	header_panel.add_theme_stylebox_override(
		"panel", UiTheme.make_stylebox(UiTheme.BG_PANEL, UiTheme.BORDER_SUBTLE, 8, 1, 14, 10)
	)
	root.add_child(header_panel)

	var header_row := HBoxContainer.new()
	header_row.add_theme_constant_override("separation", 12)
	header_panel.add_child(header_row)

	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.add_theme_constant_override("separation", 2)
	header_row.add_child(title_box)

	title_label = Label.new()
	title_label.text = world.ui("title")
	title_label.add_theme_font_size_override("font_size", 18)
	title_label.add_theme_color_override("font_color", UiTheme.TEXT_GOLD)
	title_box.add_child(title_label)

	subtitle_label = Label.new()
	subtitle_label.text = world.ui("subtitle")
	subtitle_label.add_theme_font_size_override("font_size", 13)
	subtitle_label.add_theme_color_override("font_color", UiTheme.TEXT_MUTED)
	title_box.add_child(subtitle_label)

	var hud_box := VBoxContainer.new()
	hud_box.alignment = BoxContainer.ALIGNMENT_CENTER
	hud_box.add_theme_constant_override("separation", 6)
	header_row.add_child(hud_box)

	_hud_label = Label.new()
	_hud_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hud_label.add_theme_font_size_override("font_size", 13)
	_hud_label.add_theme_color_override("font_color", UiTheme.TEXT_PRIMARY)
	hud_box.add_child(_hud_label)

	_quick_bar = HBoxContainer.new()
	_quick_bar.alignment = BoxContainer.ALIGNMENT_END
	_quick_bar.add_theme_constant_override("separation", 6)
	hud_box.add_child(_quick_bar)

	_btn_map = _make_quick_button(toggle_map_panel)
	_btn_look = _make_quick_button(func() -> void: _on_command("MIRAR" if world.is_localized() else "LOOK"))
	_btn_inv = _make_quick_button(func() -> void: _on_command("INVENTARIO" if world.is_localized() else "INVENTORY"))
	_btn_save = _make_quick_button(func() -> void: _on_command("GUARDAR" if world.is_localized() else "SAVE"))
	_btn_load = _make_quick_button(func() -> void: _on_command("CARGAR" if world.is_localized() else "RESUME"))
	_btn_skip = _make_quick_button(func() -> void:
		illustration.complete_pending()
		terminal.focus_input_deferred()
	)
	_btn_audio = _make_quick_button(toggle_mute)
	_btn_lang = _make_quick_button(toggle_locale)
	_btn_menu = _make_quick_button(func() -> void: return_to_menu_requested.emit())
	for btn in [_btn_map, _btn_look, _btn_inv, _btn_save, _btn_load, _btn_skip, _btn_audio, _btn_lang, _btn_menu]:
		_quick_bar.add_child(btn)

	# Main two-column split: left map sidebar (~31%) + right illustration & terminal
	_workspace_split = HSplitContainer.new()
	_workspace_split.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_workspace_split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(_workspace_split)

	_normal_map_panel = PanelContainer.new()
	_normal_map_panel.custom_minimum_size = Vector2(280, 0)
	_normal_map_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_normal_map_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_normal_map_panel.size_flags_stretch_ratio = 0.45
	_normal_map_panel.add_theme_stylebox_override(
		"panel", UiTheme.make_stylebox(UiTheme.BG_PANEL, UiTheme.BORDER_SUBTLE, 8, 1, 10, 10)
	)
	_normal_map_panel.visible = map_panel_visible
	_workspace_split.add_child(_normal_map_panel)

	_normal_map_host = VBoxContainer.new()
	_normal_map_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_normal_map_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_normal_map_host.add_theme_constant_override("separation", 8)
	_normal_map_panel.add_child(_normal_map_host)

	map_view = MapView.new(world)
	map_view.exit_requested.connect(_on_command)
	map_view.custom_minimum_size = Vector2(260, 240)
	map_view._canvas.custom_minimum_size.y = 120
	_normal_map_host.add_child(map_view)

	var right_column := VBoxContainer.new()
	right_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_column.size_flags_stretch_ratio = 1.0
	right_column.add_theme_constant_override("separation", 10)
	_workspace_split.add_child(right_column)

	_illustration_panel = PanelContainer.new()
	_illustration_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_illustration_panel.add_theme_stylebox_override(
		"panel", UiTheme.make_stylebox(UiTheme.BG_PANEL, UiTheme.BORDER_SUBTLE, 8, 1, 8, 8)
	)
	right_column.add_child(_illustration_panel)

	illustration = IllustrationView.new(world)
	_illustration_panel.add_child(illustration)
	resized.connect(_resize_illustration)
	_resize_illustration()

	_terminal_panel = PanelContainer.new()
	_terminal_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_terminal_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_terminal_panel.add_theme_stylebox_override(
		"panel", UiTheme.make_stylebox(UiTheme.BG_PANEL, UiTheme.BORDER_SUBTLE, 8, 1, 10, 10)
	)
	right_column.add_child(_terminal_panel)

	_normal_terminal_host = VBoxContainer.new()
	_normal_terminal_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_normal_terminal_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_terminal_panel.add_child(_normal_terminal_host)

	terminal = Terminal.new()
	terminal.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	terminal.size_flags_vertical = Control.SIZE_EXPAND_FILL
	terminal.command_entered.connect(_on_command)
	_normal_terminal_host.add_child(terminal)
	terminal.output.custom_minimum_size = Vector2(0, 140)
	terminal.output.size_flags_stretch_ratio = 1.0
	_terminal_output_minimum = terminal.output.custom_minimum_size

	status_label = Label.new()
	status_label.add_theme_font_size_override("font_size", 12)
	status_label.add_theme_color_override("font_color", UiTheme.TEXT_MUTED)
	root.add_child(status_label)

	_update_quick_bar_labels()
	_build_debug_interface()


func _resize_illustration() -> void:
	# Stable responsive region, independent of partial stroke/fill bounds.
	if illustration != null:
		illustration.custom_minimum_size.y = clampf(size.y * 0.40, 200.0, 410.0)


func _build_debug_interface() -> void:
	_debug_interface = MarginContainer.new()
	_debug_interface.set_anchors_preset(Control.PRESET_FULL_RECT)
	_debug_interface.visible = false
	for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		_debug_interface.add_theme_constant_override(side, 14)
	add_child(_debug_interface)

	var panel := ColorRect.new()
	panel.color = UiTheme.BG_DEBUG
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_debug_interface.add_child(panel)

	var debug_root := VBoxContainer.new()
	debug_root.add_theme_constant_override("separation", 10)
	_debug_interface.add_child(debug_root)

	_debug_map_host = VBoxContainer.new()
	_debug_map_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	debug_root.add_child(_debug_map_host)

	_debug_terminal_host = VBoxContainer.new()
	_debug_terminal_host.custom_minimum_size = Vector2(0, 240)
	debug_root.add_child(_debug_terminal_host)


func _show_intro() -> void:
	terminal.append_note(world.chapter_title)
	terminal.append_note(world.chapter_description)
	terminal.append_lines([world.ui("welcome")])
	var description := world.describe(interpreter.state.current_location)
	if not description.is_empty():
		terminal.append_lines([description])
	audio.sync_biome(interpreter.state.current_location, world)
	_refresh_status()


func _start_resumed_game() -> void:
	var resume_cmd := "CARGAR" if world.is_localized() else "RESUME"
	var lines := interpreter.submit(resume_cmd)
	var bad_save := world.message("BAD_SAVE")
	if lines.is_empty() or (lines.size() == 1 and lines[0] == bad_save):
		_show_intro()
		return
	var loaded_note := "Partida cargada." if world.is_localized() else "Saved game loaded."
	terminal.append_note(loaded_note)
	terminal.append_lines(lines)
	audio.sync_biome(interpreter.state.current_location, world)
	_refresh_status()


func _on_command(command: String) -> void:
	terminal.append_echo(command)
	var locale_before := world.get_locale()
	var audio_before := audio.capture_snapshot(interpreter.state, world)
	var quit_was_pending := interpreter.state.quit_pending
	var was_finished := interpreter.state.finished
	audio.play_sfx("command")
	var location_before := interpreter.state.current_location
	var lines := interpreter.submit(command)
	var location_after := interpreter.state.current_location
	if location_after != location_before:
		map_view.set_observed_transition(location_before, location_after, command)
	if not lines.is_empty():
		terminal.append_lines(lines)
	if world.get_locale() != locale_before:
		terminal.set_locale_ui(world.is_localized())
		map_view.refresh_locale()
		_update_quick_bar_labels()
	_refresh_status()
	audio.observe_turn(audio_before, interpreter.state, world)
	if quit_was_pending and not was_finished and interpreter.state.finished:
		audio.stop_ambient()
		return_to_menu_requested.emit()
		return
	terminal.focus_input_deferred()


func _input(event: InputEvent) -> void:
	if event is not InputEventKey:
		return
	var key_event := event as InputEventKey
	if key_event.keycode != KEY_TAB or not key_event.pressed or key_event.echo:
		return
	_toggle_debug_mode()
	get_viewport().set_input_as_handled()


func _toggle_debug_mode() -> void:
	debug_mode = not debug_mode
	_normal_map_panel.visible = not debug_mode and map_panel_visible
	if debug_mode:
		illustration.complete_pending()
		map_view.reparent(_debug_map_host, false)
		terminal.reparent(_debug_terminal_host, false)
		terminal.output.custom_minimum_size = Vector2(0, 180)
		terminal.output.size_flags_stretch_ratio = 1.0
		map_view.set_navigation_enabled(false)
		map_view.custom_minimum_size = Vector2(320, 320)
		map_view._canvas.custom_minimum_size.y = 180
		_normal_interface.visible = false
		_debug_interface.visible = true
	else:
		_debug_interface.visible = false
		map_view.reparent(_normal_map_host, false)
		terminal.reparent(_normal_terminal_host, false)
		terminal.output.custom_minimum_size = _terminal_output_minimum
		terminal.output.size_flags_stretch_ratio = 1.0
		map_view.set_navigation_enabled(true)
		map_view.custom_minimum_size = Vector2(260, 240)
		map_view._canvas.custom_minimum_size.y = 120
		_normal_interface.visible = true
		_normal_map_panel.visible = map_panel_visible
	terminal.focus_input_deferred()


func toggle_map_panel() -> void:
	map_panel_visible = not map_panel_visible
	if not debug_mode:
		_normal_map_panel.visible = map_panel_visible
	_update_quick_bar_labels()
	terminal.focus_input_deferred()


func _describe_current_room_preview() -> Array[String]:
	var lines: Array[String] = []
	var location_id := interpreter.state.current_location
	var loc := world.location(location_id)
	var dark := interpreter._is_dark_here() and not (loc != null and loc.is_forced())
	if dark:
		var dark_msg := world.message("PITCH_DARK")
		if not dark_msg.is_empty():
			lines.append(dark_msg)
		return lines
	var desc := world.describe(location_id)
	if not desc.is_empty():
		lines.append(desc)
	var listed: Dictionary = {}
	for object_id in interpreter.state.objects_here():
		var obj := world.world_object(object_id)
		if obj == null:
			continue
		listed[object_id] = true
		var obj_desc := world.object_description_for_state(obj, interpreter.state.state_of(object_id))
		if not obj_desc.is_empty():
			lines.append(obj_desc)
	if world.structural_catalog != null:
		for oid in world.structural_catalog.get_object_ids():
			if oid == "NO_OBJECT" or listed.has(oid):
				continue
			if interpreter.state.is_carried(oid):
				continue
			if String(interpreter.state.object_place.get(oid, "")) == location_id:
				var sdesc := world.structural_object_description(oid, interpreter.state.state_of(oid))
				if not sdesc.is_empty():
					lines.append(sdesc)
	return lines


func toggle_locale() -> void:
	world.set_locale("en" if world.is_localized() else "es")
	var is_es := world.is_localized()
	terminal.set_locale_ui(is_es)
	map_view.refresh_locale()
	_update_quick_bar_labels()
	_refresh_status()
	var note := world.ui("locale_set_es" if is_es else "locale_set_en")
	if note.is_empty():
		note = "Idioma cambiado a español." if is_es else "Language switched to English."
	terminal.append_note(note)
	var preview := _describe_current_room_preview()
	if not preview.is_empty():
		terminal.append_lines(preview)
	terminal.focus_input_deferred()


func toggle_mute() -> void:
	audio.toggle_mute()
	_update_quick_bar_labels()
	terminal.focus_input_deferred()


func _update_quick_bar_labels() -> void:
	if _btn_map == null:
		return
	var is_es := world.is_localized()
	_btn_map.text = ("Ocultar mapa" if map_panel_visible else "Mapa") if is_es else ("Hide map" if map_panel_visible else "Map")
	_btn_look.text = "Mirar" if is_es else "Look"
	_btn_inv.text = "Inv"
	_btn_save.text = "Guardar" if is_es else "Save"
	_btn_load.text = "Cargar" if is_es else "Load"
	_btn_skip.text = "Omitir" if is_es else "Skip"
	if audio != null:
		_btn_audio.text = ("Silenciado" if audio.muted else "Sonido") if is_es else ("Muted" if audio.muted else "Audio")
		_btn_audio.tooltip_text = ("Activar sonido" if audio.muted else "Silenciar sonido") if is_es else ("Unmute audio" if audio.muted else "Mute audio")
	_btn_lang.text = "EN" if is_es else "ES"
	_btn_lang.tooltip_text = "Switch language to English" if is_es else "Cambiar idioma a español"
	if _btn_menu != null:
		_btn_menu.text = "Menú" if is_es else "Menu"
		_btn_menu.tooltip_text = "Volver al menú principal" if is_es else "Return to main menu"


func _readable_room_name(location_id: String) -> String:
	var short_desc := world.describe_short(location_id).strip_edges()
	if short_desc.ends_with("."):
		short_desc = short_desc.substr(0, short_desc.length() - 1).strip_edges()
	if not short_desc.is_empty():
		return short_desc
	return location_id.replace("LOC_", "").replace("_", " ").capitalize()


func _lamp_status_label() -> String:
	var is_es := world.is_localized()
	if interpreter.state.state_of("LAMP") == "LAMP_BRIGHT":
		return "Encendida" if is_es else "Lit"
	return "Apagada" if is_es else "Off"


func _sync_window_title() -> void:
	var wt := world.ui("title")
	if wt.is_empty():
		wt = "La Cueva de la Lámpara de Latón" if world.is_localized() else "The Brass Lantern Cave"
	current_window_title = wt
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_title(wt)


func _refresh_status() -> void:
	var location_id := interpreter.state.current_location
	var room_name := _readable_room_name(location_id)
	var score := interpreter._score("scoregame")
	var is_es := world.is_localized()

	title_label.text = world.ui("title")
	_sync_window_title()
	var chapter_label := world.chapter_title if is_es else "Open Adventure (Chapters 01–11)"
	subtitle_label.text = "%s  ·  %s" % [room_name, chapter_label]
	_hud_label.text = (
		"Puntos: %d/430  ·  Turno: %d  ·  Lámpara: %s" % [score, interpreter.state.turn, _lamp_status_label()]
		if is_es
		else "Score: %d/430  ·  Turn: %d  ·  Lamp: %s" % [score, interpreter.state.turn, _lamp_status_label()]
	)
	status_label.text = (
		"%s  ·  %d/430 pts  ·  Turno %d  ·  Tab: Depuración" % [room_name, score, interpreter.state.turn]
		if is_es
		else "%s  ·  %d/430 pts  ·  Turn %d  ·  Tab: Debug" % [room_name, score, interpreter.state.turn]
	)
	var loc := world.location(location_id)
	var is_dark := interpreter._is_dark_here() and not (loc != null and loc.is_forced())
	var visual_state := illustration.resolve_visual_state(location_id, interpreter.state, is_dark)
	illustration.show_room(location_id, visual_state)
	if debug_mode:
		illustration.complete_pending()
	map_view.set_location(location_id, interpreter.state.visited, interpreter.state)
