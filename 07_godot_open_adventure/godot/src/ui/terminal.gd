# Terminal panel: the scrolling story text plus the command line with history.
class_name Terminal
extends VBoxContainer

signal command_entered(command: String)

const MAX_HISTORY := 100

var output: RichTextLabel
var input: LineEdit
var _font: SystemFont

var history: Array[String] = []
var _history_index: int = -1
var _history_draft: String = ""


func _ready() -> void:
	_font = SystemFont.new()
	_font.font_names = PackedStringArray(["Consolas", "Courier New", "DejaVu Sans Mono", "monospace"])

	add_theme_constant_override("separation", 8)

	output = RichTextLabel.new()
	output.bbcode_enabled = true
	output.selection_enabled = true
	output.scroll_following = true
	output.size_flags_vertical = Control.SIZE_EXPAND_FILL
	output.custom_minimum_size = Vector2(0, 120)
	output.add_theme_font_override("normal_font", _font)
	output.add_theme_font_override("bold_font", _font)
	output.add_theme_font_override("mono_font", _font)
	output.add_theme_font_size_override("normal_font_size", 16)
	output.add_theme_constant_override("line_separation", 4)
	output.add_theme_color_override("default_color", UiTheme.TEXT_PRIMARY)
	output.add_theme_stylebox_override("normal", UiTheme.make_stylebox(UiTheme.BG_WELL, UiTheme.BORDER_SUBTLE, 6, 1, 12, 10))
	add_child(output)

	input = LineEdit.new()
	input.placeholder_text = "Escribe una orden (AYUDA para más, ↑/↓ historial)"
	# Keep the edit session alive after Enter; focus alone is not enough to
	# make LineEdit accept the next command immediately.
	input.keep_editing_on_text_submit = true
	input.add_theme_font_override("font", _font)
	input.add_theme_font_size_override("font_size", 16)
	input.add_theme_stylebox_override("normal", UiTheme.make_stylebox(UiTheme.BG_WELL, UiTheme.BORDER_SUBTLE, 6, 1, 10, 7))
	input.add_theme_stylebox_override("focus", UiTheme.make_stylebox(UiTheme.BG_WELL, UiTheme.BORDER_ACCENT, 6, 1, 10, 7))
	input.text_submitted.connect(_on_text_submitted)
	input.gui_input.connect(_on_input_gui_input)
	add_child(input)


func _on_input_gui_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var key := event as InputEventKey
	if not key.pressed or key.echo:
		return
	if key.keycode == KEY_UP:
		navigate_history(-1)
		accept_event()
	elif key.keycode == KEY_DOWN:
		navigate_history(1)
		accept_event()


func navigate_history(delta: int) -> void:
	if history.is_empty():
		return
	if delta < 0:
		if _history_index == -1:
			_history_draft = input.text
			_history_index = history.size() - 1
		elif _history_index > 0:
			_history_index -= 1
		input.text = history[_history_index]
	elif delta > 0:
		if _history_index == -1:
			return
		if _history_index < history.size() - 1:
			_history_index += 1
			input.text = history[_history_index]
		else:
			_history_index = -1
			input.text = _history_draft
	input.caret_column = input.text.length()


func set_locale_ui(is_es: bool) -> void:
	if input == null:
		return
	input.placeholder_text = (
		"Escribe una orden (AYUDA para más, ↑/↓ historial)"
		if is_es
		else "Enter a command (HELP for more, ↑/↓ history)"
	)


func _on_text_submitted(text: String) -> void:
	var command := text.strip_edges()
	input.clear()
	_history_index = -1
	_history_draft = ""
	if command.is_empty():
		focus_input_deferred()
		return
	if history.is_empty() or history[history.size() - 1] != command:
		history.append(command)
		if history.size() > MAX_HISTORY:
			history.remove_at(0)
	command_entered.emit(command)
	# The signal handlers may update/reparent other controls before the
	# submission event finishes. Restore focus after that event has settled.
	focus_input_deferred()


func append_lines(lines: Array[String]) -> void:
	for line in lines:
		output.append_text("[color=#ece4d3]%s[/color]\n" % line)
	output.append_text("\n")


func append_echo(command: String) -> void:
	output.append_text("[color=#e0a458]> %s[/color]\n" % command)


func append_note(text: String) -> void:
	output.append_text("[color=#9ec4a3]%s[/color]\n" % text)


func focus_input() -> void:
	input.grab_focus()


func focus_input_deferred() -> void:
	input.call_deferred("grab_focus")
