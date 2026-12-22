# Title and welcome screen in the Field Notebook ("Cuaderno de Exploración") aesthetic.
class_name TitleView
extends Control

signal new_game_requested
signal load_game_requested
signal credits_requested
signal locale_toggle_requested
signal mute_toggle_requested
signal quit_requested

const ProgressiveView = preload("res://experiments/vector_playback/playback_view.gd")
const HERO_ART_PATH := "res://experiments/vector_playback/loc_start.json"

var card: PanelContainer
var atmosphere: TitleAtmosphereOverlay
var btn_new_game: Button
var btn_load_game: Button
var btn_locale: Button
var btn_credits: Button
var btn_audio: Button
var btn_quit: Button

var _title_label: Label
var _subtitle_label: Label
var _epigraph_label: Label
var _footer_label: Label
var _music_note_label: Label
var _hero_art: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()


func _make_menu_button(on_press: Callable, primary: bool = false) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0, 48)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.add_theme_font_size_override("font_size", 16 if primary else 15)
	if primary:
		btn.add_theme_stylebox_override(
			"normal", UiTheme.make_stylebox(Color("#323d35"), UiTheme.BORDER_ACCENT, 6, 1, 14, 8)
		)
		btn.add_theme_color_override("font_color", UiTheme.TEXT_GOLD)
	btn.pressed.connect(on_press)
	return btn


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = UiTheme.BG_OUTER
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var outer_margin := MarginContainer.new()
	outer_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		outer_margin.add_theme_constant_override(side, 16)
	add_child(outer_margin)

	card = PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override(
		"panel", UiTheme.make_stylebox(UiTheme.BG_PANEL, UiTheme.BORDER_SUBTLE, 10, 1, 24, 22)
	)
	outer_margin.add_child(card)

	var root_box := VBoxContainer.new()
	root_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_box.add_theme_constant_override("separation", 18)
	card.add_child(root_box)

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 28)
	columns.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_box.add_child(columns)

	# Left column: progressive vector showcase + welcome epigraph
	var left_col := VBoxContainer.new()
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_col.size_flags_stretch_ratio = 1.35
	left_col.add_theme_constant_override("separation", 12)
	columns.add_child(left_col)

	var art_frame := PanelContainer.new()
	art_frame.custom_minimum_size = Vector2(420, 240)
	art_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	art_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	art_frame.clip_contents = true
	art_frame.add_theme_stylebox_override(
		"panel", UiTheme.make_stylebox(UiTheme.BG_WELL, UiTheme.BORDER_SUBTLE, 8, 1, 8, 8)
	)
	left_col.add_child(art_frame)

	_hero_art = ProgressiveView.new()
	_hero_art.source_path = HERO_ART_PATH
	_hero_art.illustration_id = "LOC_START"
	_hero_art.autoplay_on_ready = true
	_hero_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art_frame.add_child(_hero_art)

	atmosphere = TitleAtmosphereOverlay.new()
	atmosphere.hero_art = _hero_art
	atmosphere.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art_frame.add_child(atmosphere)

	_epigraph_label = Label.new()
	_epigraph_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_epigraph_label.add_theme_font_size_override("font_size", 16)
	_epigraph_label.add_theme_color_override("font_color", UiTheme.TEXT_PRIMARY)
	left_col.add_child(_epigraph_label)

	# Right column: title + menu buttons
	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_col.size_flags_stretch_ratio = 0.85
	right_col.alignment = BoxContainer.ALIGNMENT_CENTER
	right_col.add_theme_constant_override("separation", 12)
	columns.add_child(right_col)

	_title_label = Label.new()
	_title_label.text = "La Cueva de la Lámpara de Latón"
	_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title_label.add_theme_font_size_override("font_size", 32)
	_title_label.add_theme_color_override("font_color", UiTheme.TEXT_GOLD)
	right_col.add_child(_title_label)

	_subtitle_label = Label.new()
	_subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_subtitle_label.add_theme_font_size_override("font_size", 15)
	_subtitle_label.add_theme_color_override("font_color", UiTheme.TEXT_MUTED)
	right_col.add_child(_subtitle_label)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 6)
	right_col.add_child(spacer)

	btn_new_game = _make_menu_button(func() -> void: new_game_requested.emit(), true)
	btn_load_game = _make_menu_button(func() -> void: load_game_requested.emit())
	btn_locale = _make_menu_button(func() -> void: locale_toggle_requested.emit())
	btn_credits = _make_menu_button(func() -> void: credits_requested.emit())
	btn_audio = _make_menu_button(func() -> void: mute_toggle_requested.emit())
	btn_quit = _make_menu_button(func() -> void: quit_requested.emit())
	btn_quit.visible = not OS.has_feature("web")

	for btn in [btn_new_game, btn_load_game, btn_locale, btn_credits, btn_audio, btn_quit]:
		right_col.add_child(btn)

	# Footer bar
	var footer_row := HBoxContainer.new()
	footer_row.add_theme_constant_override("separation", 12)
	root_box.add_child(footer_row)

	_footer_label = Label.new()
	_footer_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_footer_label.add_theme_font_size_override("font_size", 12)
	_footer_label.add_theme_color_override("font_color", UiTheme.TEXT_MUTED)
	footer_row.add_child(_footer_label)

	_music_note_label = Label.new()
	_music_note_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_music_note_label.add_theme_font_size_override("font_size", 12)
	_music_note_label.add_theme_color_override("font_color", UiTheme.TEXT_NOTE)
	footer_row.add_child(_music_note_label)


func refresh_state(is_es: bool, is_muted: bool, has_save: bool, has_title_music: bool) -> void:
	if btn_new_game == null:
		return
	if is_es:
		_title_label.text = "La Cueva de la Lámpara de Latón"
		_subtitle_label.text = "Reconstrucción completa en Godot 4.7 · Capítulos 01–11"
		_epigraph_label.text = (
			"Al final de una carretera, ante un pequeño edificio de ladrillo, "
			+ "comienza la caverna que dio origen a la aventura interactiva."
		)
		btn_new_game.text = "Nueva partida"
		btn_load_game.text = "Cargar partida"
		btn_load_game.tooltip_text = (
			"Reanuda la última partida guardada en user://adventure.save"
			if has_save
			else "No se encontró ninguna partida guardada (usa GUARDAR en el juego)"
		)
		btn_locale.text = "Idioma: Español"
		btn_credits.text = "Créditos y homenaje"
		btn_audio.text = "Sonido: Silenciado" if is_muted else "Sonido: Activado"
		btn_quit.text = "Salir"
		_footer_label.text = "Metal · Licencia MIT (obra original) · Open Adventure 2.5 (BSD-2-Clause)"
		_music_note_label.text = (
			"♪ Tema de portada: Ruler of the Storm — Grazia Pizzuto"
			if has_title_music
			else "♪ Tema de portada: espacio reservado"
		)
	else:
		_title_label.text = "The Brass Lantern Cave"
		_subtitle_label.text = "Complete Godot 4.7 Reconstruction · Chapters 01–11"
		_epigraph_label.text = (
			"At the end of a road, before a small brick building, "
			+ "begins the cavern that gave birth to interactive fiction."
		)
		btn_new_game.text = "New Game"
		btn_load_game.text = "Load Game"
		btn_load_game.tooltip_text = (
			"Resume your saved adventure from user://adventure.save"
			if has_save
			else "No saved game found (use SAVE in-game)"
		)
		btn_locale.text = "Language: English"
		btn_credits.text = "Credits & Tribute"
		btn_audio.text = "Audio: Muted" if is_muted else "Audio: On"
		btn_quit.text = "Quit"
		_footer_label.text = "Metal · MIT License (original work) · Open Adventure 2.5 (BSD-2-Clause)"
		_music_note_label.text = (
			"♪ Title theme: Ruler of the Storm — Grazia Pizzuto"
			if has_title_music
			else "♪ Title music: slot reserved"
		)
	btn_load_game.disabled = not has_save


func set_audio_controller(ctrl: AudioController) -> void:
	if atmosphere != null:
		atmosphere.audio = ctrl


func focus_primary_button() -> void:
	if btn_new_game != null and is_inside_tree():
		btn_new_game.call_deferred("grab_focus")
