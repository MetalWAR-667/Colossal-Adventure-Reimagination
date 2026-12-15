# Style A — "Cuaderno de Exploración" palette and Theme factory for Godot UI.
class_name UiTheme
extends RefCounted

const BG_OUTER := Color("#1b211d")
const BG_PANEL := Color("#232a25")
const BG_WELL := Color("#181e1a")
const BG_DEBUG := Color("#131815")

const BORDER_SUBTLE := Color("#3e4841")
const BORDER_ACCENT := Color("#c89b54")

const TEXT_PRIMARY := Color("#ece4d3")
const TEXT_MUTED := Color("#a8b0a3")
const TEXT_ECHO := Color("#e0a458")
const TEXT_NOTE := Color("#9ec4a3")
const TEXT_GOLD := Color("#e5c16c")

const BTN_BG := Color("#2b332d")
const BTN_HOVER := Color("#37423a")
const BTN_PRESSED := Color("#1f2621")
const BTN_DISABLED := Color("#202622")


static func make_stylebox(
	bg: Color,
	border: Color,
	radius: int = 8,
	border_w: int = 1,
	pad_h: int = 10,
	pad_v: int = 8
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	return sb


static func build_theme() -> Theme:
	var t := Theme.new()

	t.set_stylebox("panel", "PanelContainer", make_stylebox(BG_PANEL, BORDER_SUBTLE, 8, 1, 10, 10))

	t.set_stylebox("normal", "Button", make_stylebox(BTN_BG, BORDER_SUBTLE, 6, 1, 10, 5))
	t.set_stylebox("hover", "Button", make_stylebox(BTN_HOVER, BORDER_ACCENT, 6, 1, 10, 5))
	t.set_stylebox("pressed", "Button", make_stylebox(BTN_PRESSED, BORDER_ACCENT, 6, 1, 10, 5))
	t.set_stylebox("disabled", "Button", make_stylebox(BTN_DISABLED, BORDER_SUBTLE, 6, 1, 10, 5))
	t.set_stylebox("focus", "Button", make_stylebox(BTN_HOVER, BORDER_ACCENT, 6, 1, 10, 5))
	t.set_color("font_color", "Button", TEXT_PRIMARY)
	t.set_color("font_hover_color", "Button", TEXT_GOLD)
	t.set_color("font_pressed_color", "Button", TEXT_GOLD)
	t.set_color("font_focus_color", "Button", TEXT_GOLD)
	t.set_color("font_disabled_color", "Button", TEXT_MUTED)
	t.set_font_size("font_size", "Button", 13)

	t.set_stylebox("normal", "LineEdit", make_stylebox(BG_WELL, BORDER_SUBTLE, 6, 1, 10, 7))
	t.set_stylebox("focus", "LineEdit", make_stylebox(BG_WELL, BORDER_ACCENT, 6, 1, 10, 7))
	t.set_color("font_color", "LineEdit", TEXT_PRIMARY)
	t.set_color("font_placeholder_color", "LineEdit", TEXT_MUTED)
	t.set_color("caret_color", "LineEdit", TEXT_GOLD)
	t.set_color("selection_color", "LineEdit", Color(0.78, 0.61, 0.33, 0.35))

	t.set_stylebox("normal", "RichTextLabel", make_stylebox(BG_WELL, BORDER_SUBTLE, 6, 1, 12, 10))
	t.set_color("default_color", "RichTextLabel", TEXT_PRIMARY)
	t.set_color("selection_color", "RichTextLabel", Color(0.78, 0.61, 0.33, 0.32))

	t.set_color("font_color", "Label", TEXT_PRIMARY)
	t.set_constant("separation", "HSplitContainer", 10)
	t.set_constant("autohide", "HSplitContainer", 0)

	var grabber := make_stylebox(BORDER_SUBTLE, BORDER_SUBTLE, 4, 0, 2, 2)
	var grabber_hi := make_stylebox(BORDER_ACCENT, BORDER_ACCENT, 4, 0, 2, 2)
	var scroll_bg := make_stylebox(BG_WELL, BG_WELL, 4, 0, 2, 2)
	t.set_stylebox("grabber", "VScrollBar", grabber)
	t.set_stylebox("grabber_highlight", "VScrollBar", grabber_hi)
	t.set_stylebox("grabber_pressed", "VScrollBar", grabber_hi)
	t.set_stylebox("scroll", "VScrollBar", scroll_bg)

	return t
