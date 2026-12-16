# Choreographed Metal + Brass Lamp vector splash sequence before the Title screen.
class_name SplashView
extends Control

signal finished

const ProgressiveView = preload("res://experiments/vector_playback/playback_view.gd")
const LAMP_OFF_PATH := "res://data/vector_ui/metal_lamp_off.json"
const LAMP_LIT_PATH := "res://data/vector_ui/metal_lamp_lit.json"

const PHASE_LAMP_DRAW := "lamp_draw"
const PHASE_TEXT := "text"
const PHASE_IGNITE := "ignite"
const PHASE_PRESENTS := "presents"
const PHASE_PAUSE := "pause"
const PHASE_DONE := "done"

const LAMP_DRAW_TIMEOUT := 2.1
const TEXT_DURATION := 0.55
const IGNITE_DURATION := 0.55
const PRESENTS_DURATION := 0.55
const PAUSE_DURATION := 1.30

var phase: String = PHASE_LAMP_DRAW
var audio: AudioController = null

var _elapsed: float = 0.0
var _emitted: bool = false
var _lamp_stage: Control
var _playback_off: Control
var _playback_lit: Control
var _metal_label: Label
var _presents_label: Label
var _hint_label: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = UiTheme.BG_OUTER
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 48)
	margin.add_theme_constant_override("margin_right", 48)
	margin.add_theme_constant_override("margin_top", 36)
	margin.add_theme_constant_override("margin_bottom", 52)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(margin)

	var stack := VBoxContainer.new()
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stack.add_theme_constant_override("separation", 14)
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(stack)

	_lamp_stage = Control.new()
	_lamp_stage.custom_minimum_size = Vector2(480, 260)
	_lamp_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lamp_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_lamp_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_child(_lamp_stage)

	_playback_off = ProgressiveView.new()
	_playback_off.source_path = LAMP_OFF_PATH
	_playback_off.illustration_id = "METAL_LAMP_OFF"
	_playback_off.autoplay_on_ready = true
	_playback_off.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_lamp_stage.add_child(_playback_off)

	_playback_lit = ProgressiveView.new()
	_playback_lit.source_path = LAMP_LIT_PATH
	_playback_lit.illustration_id = "METAL_LAMP_LIT"
	_playback_lit.autoplay_on_ready = false
	_playback_lit.visible = false
	_playback_lit.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_lamp_stage.add_child(_playback_lit)

	_metal_label = Label.new()
	_metal_label.text = "Metal"
	_metal_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_metal_label.add_theme_font_size_override("font_size", 64)
	_metal_label.add_theme_color_override("font_color", UiTheme.TEXT_GOLD)
	_metal_label.modulate.a = 0.0
	stack.add_child(_metal_label)

	_presents_label = Label.new()
	_presents_label.text = "proudly presents"
	_presents_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_presents_label.add_theme_font_size_override("font_size", 22)
	_presents_label.add_theme_color_override("font_color", UiTheme.TEXT_MUTED)
	_presents_label.modulate.a = 0.0
	stack.add_child(_presents_label)

	_hint_label = Label.new()
	_hint_label.text = "Pulsa una tecla o haz clic para omitir  ·  Press any key or click to skip"
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_label.add_theme_font_size_override("font_size", 12)
	_hint_label.add_theme_color_override("font_color", Color(0.66, 0.69, 0.64, 0.55))
	_hint_label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_hint_label.offset_top = -34
	_hint_label.offset_bottom = -12
	_hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hint_label)


func _process(delta: float) -> void:
	if phase == PHASE_DONE:
		return
	_step(delta)


func advance_for_test(delta: float) -> void:
	if phase == PHASE_DONE:
		return
	_step(delta)


func _step(delta: float) -> void:
	_elapsed += delta
	match phase:
		PHASE_LAMP_DRAW:
			var draw_done := false
			if _playback_off != null and _playback_off.model != null and _playback_off.model.complete:
				draw_done = true
			if draw_done or _elapsed >= LAMP_DRAW_TIMEOUT:
				phase = PHASE_TEXT
				_elapsed = 0.0
		PHASE_TEXT:
			var t := clampf(_elapsed / TEXT_DURATION, 0.0, 1.0)
			if _metal_label != null:
				_metal_label.modulate.a = t
			if _elapsed >= TEXT_DURATION:
				if _metal_label != null:
					_metal_label.modulate.a = 1.0
				_ignite_lamp()
				phase = PHASE_IGNITE
				_elapsed = 0.0
		PHASE_IGNITE:
			if _elapsed >= IGNITE_DURATION:
				phase = PHASE_PRESENTS
				_elapsed = 0.0
		PHASE_PRESENTS:
			var p := clampf(_elapsed / PRESENTS_DURATION, 0.0, 1.0)
			if _presents_label != null:
				_presents_label.modulate.a = p
			if _elapsed >= PRESENTS_DURATION:
				if _presents_label != null:
					_presents_label.modulate.a = 1.0
				phase = PHASE_PAUSE
				_elapsed = 0.0
		PHASE_PAUSE:
			if _elapsed >= PAUSE_DURATION:
				_finish_splash()


func _ignite_lamp() -> void:
	if _playback_off != null:
		_playback_off.visible = false
	if _playback_lit != null:
		_playback_lit.visible = true
		_playback_lit.show_room("METAL_LAMP_LIT")
		_playback_lit.skip()
	if audio != null:
		audio.play_sfx("lamp_on")


func _finish_splash() -> void:
	phase = PHASE_DONE
	if not _emitted:
		_emitted = true
		finished.emit()


func skip() -> void:
	if _metal_label != null:
		_metal_label.modulate.a = 1.0
	if _presents_label != null:
		_presents_label.modulate.a = 1.0
	if _playback_off != null:
		_playback_off.visible = false
	if _playback_lit != null:
		_playback_lit.visible = true
		_playback_lit.show_room("METAL_LAMP_LIT")
		_playback_lit.skip()
	_finish_splash()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			skip()
			accept_event()


func _unhandled_input(event: InputEvent) -> void:
	if not visible or phase == PHASE_DONE:
		return
	if event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo and ke.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_ESCAPE]:
			skip()
			get_viewport().set_input_as_handled()
