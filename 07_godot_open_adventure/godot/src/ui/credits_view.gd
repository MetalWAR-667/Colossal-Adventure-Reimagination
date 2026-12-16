# Bilingual Credits, Tribute to Will Crowther & Don Woods, and License Notices view.
class_name CreditsView
extends Control

signal back_requested

var _header_label: Label
var _body_label: RichTextLabel
var _btn_back: Button
var _is_es: bool = true


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	set_locale(_is_es)


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = UiTheme.BG_OUTER
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(side, 24)
	add_child(margin)

	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(920, 560)
	card.add_theme_stylebox_override(
		"panel", UiTheme.make_stylebox(UiTheme.BG_PANEL, UiTheme.BORDER_SUBTLE, 10, 1, 24, 20)
	)
	center.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	card.add_child(vbox)

	_header_label = Label.new()
	_header_label.add_theme_font_size_override("font_size", 24)
	_header_label.add_theme_color_override("font_color", UiTheme.TEXT_GOLD)
	vbox.add_child(_header_label)

	_body_label = RichTextLabel.new()
	_body_label.bbcode_enabled = true
	_body_label.scroll_active = true
	_body_label.selection_enabled = true
	_body_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body_label.custom_minimum_size = Vector2(840, 420)
	_body_label.add_theme_font_size_override("normal_font_size", 14)
	_body_label.add_theme_font_size_override("bold_font_size", 15)
	vbox.add_child(_body_label)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_END
	vbox.add_child(btn_row)

	_btn_back = Button.new()
	_btn_back.custom_minimum_size = Vector2(180, 40)
	_btn_back.pressed.connect(func() -> void: back_requested.emit())
	btn_row.add_child(_btn_back)


func set_locale(is_es: bool) -> void:
	_is_es = is_es
	if _header_label == null:
		return
	if is_es:
		_header_label.text = "Créditos, homenaje y licencias"
		_btn_back.text = "Volver al menú"
		_body_label.text = _build_credits_bbcode_es()
	else:
		_header_label.text = "Credits, Tribute & Licenses"
		_btn_back.text = "Back to Menu"
		_body_label.text = _build_credits_bbcode_en()
	_body_label.scroll_to_line(0)


func get_credits_text() -> String:
	if _body_label == null:
		return ""
	return _body_label.get_parsed_text()


func focus_back_button() -> void:
	if _btn_back != null and is_inside_tree():
		_btn_back.call_deferred("grab_focus")


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo and ke.keycode == KEY_ESCAPE:
			back_requested.emit()
			get_viewport().set_input_as_handled()


func _build_credits_bbcode_es() -> String:
	return "\n".join([
		"[color=#e5c16c][b]HOMENAJE A LOS PIONEROS[/b][/color]",
		"Dedicado con profunda admiración a [b]Will Crowther[/b] (creador de [i]Adventure[/i], 1975–1976, inspirado en las cavernas de Mammoth Cave para sus hijas) y a [b]Don Woods[/b] (expansión de 1977 en el Stanford AI Lab que dio forma a los tesoros, la magia, el humor y la puntuación que inauguraron la ficción interactiva).",
		"Cincuenta años después, «Estás al final de una carretera, frente a un pequeño edificio de ladrillo…» sigue siendo la puerta a toda una forma de imaginar mundos.",
		"",
		"[color=#e5c16c][b]PRESERVACIÓN HISTÓRICA — OPEN ADVENTURE[/b][/color]",
		"Los datos del mundo (185 salas, 69 objetos, reglas de viaje, RNG, puntuación y textos originales en inglés) proceden de [b]Open Adventure 2.5[/b], mantenido por [b]Eric S. Raymond[/b] y sus contribuidores bajo licencia [b]BSD-2-Clause[/b].",
		"",
		"[color=#e5c16c][b]REIMAGINACIÓN Y DIRECCIÓN[/b][/color]",
		"[b]Metal (MetalWAR)[/b] — metalwar_coder@proton.me",
		"Dirección del proyecto, arquitectura en Godot 4.7, reimaginación literaria en español, dirección artística vectorial («Línea solar»), audio procedural y curación final.",
		"",
		"[color=#e5c16c][b]MÚSICA Y DISEÑO SONORO[/b][/color]",
		"• Tema principal de portada: [i][Espacio reservado — colaboración musical pendiente][/i]",
		"• Banda sonora procedural in-game por biomas y efectos armónicos: síntesis GDScript autocontenida.",
		"",
		"[color=#e5c16c][b]HERRAMIENTAS DE ASISTENCIA[/b][/color]",
		"El desarrollo asistido por IA y agentes operativos (Lumen, OpenCode / MiniMax M3.1 Flash, Gemini, OpenAI Codex) se documenta íntegramente en [b]AUTHORS.md[/b] para trazabilidad técnica; la autoría y decisiones editoriales corresponden a MetalWAR.",
		"",
		"[color=#e5c16c][b]LICENCIAS Y AVISOS LEGALES[/b][/color]",
		"• [b]Trabajo original[/b] (motor GDScript, interfaz, textos en español, arte vectorial y audio procedural): [b]MIT License[/b] — Copyright (c) 2026 MetalWAR.",
		"• [b]Open Adventure 2.5[/b] (YAML, reglas y textos en inglés): [b]BSD-2-Clause[/b] — conservado íntegro sin relicenciar.",
		"• Documentación histórica AsciiDoc de Eric S. Raymond: [b]CC-BY-4.0[/b]; utilidades tapdiffer/tapview: [b]MIT-0[/b]; GUT 9.7.1: [b]MIT[/b] (fuentes bajo [b]SIL OFL 1.1[/b]).",
	])


func _build_credits_bbcode_en() -> String:
	return "\n".join([
		"[color=#e5c16c][b]TRIBUTE TO THE PIONEERS[/b][/color]",
		"Dedicated with deep gratitude to [b]Will Crowther[/b] (creator of [i]Adventure[/i], 1975–1976, inspired by Mammoth Cave and written for his daughters) and [b]Don Woods[/b] (1977 Stanford AI Lab expansion that introduced the treasures, magic, wit, and scoring that defined interactive fiction).",
		"Half a century later, \"You are standing at the end of a road before a small brick building...\" remains the threshold to an entire art form.",
		"",
		"[color=#e5c16c][b]HISTORICAL PRESERVATION — OPEN ADVENTURE[/b][/color]",
		"Dungeon data (185 locations, 69 objects, travel rules, RNG, scoring, and original English prose) comes from [b]Open Adventure 2.5[/b], maintained by [b]Eric S. Raymond[/b] and contributors under the [b]BSD-2-Clause[/b] license.",
		"",
		"[color=#e5c16c][b]REIMAGINATION & DIRECTION[/b][/color]",
		"[b]Metal (MetalWAR)[/b] — metalwar_coder@proton.me",
		"Project direction, Godot 4.7 engine architecture, original Spanish literary reinterpretation, Solar Line vector art direction, procedural audio, and final curation.",
		"",
		"[color=#e5c16c][b]MUSIC & SOUND DESIGN[/b][/color]",
		"• Main Title Theme: [i][Reserved slot — musical collaboration pending][/i]",
		"• In-game biome soundtracks & harmonic SFX: self-contained procedural synthesis in GDScript.",
		"",
		"[color=#e5c16c][b]ASSISTANCE TOOLS[/b][/color]",
		"AI assistance and agent tooling (Lumen, OpenCode / MiniMax M3.1 Flash, Gemini, OpenAI Codex) are transparently recorded in [b]AUTHORS.md[/b] for technical traceability; human authorship and creative decisions belong to MetalWAR.",
		"",
		"[color=#e5c16c][b]LICENSES & LEGAL NOTICES[/b][/color]",
		"• [b]Original work[/b] (GDScript engine, UI, Spanish prose, vector art, procedural audio): [b]MIT License[/b] — Copyright (c) 2026 MetalWAR.",
		"• [b]Open Adventure 2.5[/b] (YAML, rules, and English prose): [b]BSD-2-Clause[/b] — preserved intact, never relicensed.",
		"• Eric S. Raymond's AsciiDoc docs: [b]CC-BY-4.0[/b]; tapdiffer/tapview: [b]MIT-0[/b]; GUT 9.7.1: [b]MIT[/b] (bundled fonts under [b]SIL OFL 1.1[/b]).",
	])
