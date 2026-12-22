# Presentation adapter: progressive pilot or unchanged legacy illustration.
class_name IllustrationView
extends Control

const ProgressiveView = preload("res://experiments/vector_playback/playback_view.gd")
const MANIFEST_PATH := "res://data/vector_manifest.json"
const DEFAULT_PLAYBACK_SPEED := 2.0
const DEFAULT_PREPARE_BUDGET := 16384
const PROGRESSIVE_SOURCES := {
	"LOC_START": "res://experiments/vector_playback/loc_start.json",
	"LOC_FOREST": "res://data/vector_ch01/loc_forest.json",
	"LOC_BUILDING": "res://data/vector_ch01/loc_building.json",
	"LOC_ROADEND": "res://data/vector_ch01/loc_roadend.json",
	"LOC_HILL": "res://data/vector_ch01/loc_hill.json",
	"LOC_VALLEY": "res://data/vector_ch01/loc_valley.json",
	"LOC_SLIT": "res://data/vector_ch01/loc_slit.json",
	"LOC_CLIFF": "res://data/vector_ch01/loc_cliff.json",
	"LOC_LEDGE": "res://data/vector_ch01/loc_ledge.json",
	"LOC_SEWER": "res://data/vector_ch01/loc_sewer.json",
	"GRATE_CLOSED": "res://data/vector_ch01/grate_closed.json",
	"GRATE_OPEN": "res://data/vector_ch01/grate_open.json",
}

var world: WorldData
var playback: Control
var playback_speed: float = DEFAULT_PLAYBACK_SPEED
var prepare_budget: int = DEFAULT_PREPARE_BUDGET
var progressive_sources: Dictionary = PROGRESSIVE_SOURCES.duplicate()
var dark_scene_id: String = ""
var scene_aliases: Dictionary = {}
var prefix_aliases: Array[Dictionary] = [{"prefix": "LOC_FOREST", "target": "LOC_FOREST"}]
var state_bindings: Dictionary = {
	"LOC_GRATE": {
		"object": "GRATE",
		"variants": {
			"GRATE_CLOSED": "GRATE_CLOSED",
			"GRATE_OPEN": "GRATE_OPEN",
		},
	},
}
var _playbacks: Dictionary = {}
var current_room := ""
var current_scene_id := ""
var presentation_kind := "legacy"
var _presented_rooms: Dictionary = {}
var _texture: ImageTexture
var _caption: String = ""


func _init(world_data: WorldData) -> void:
	world = world_data
	load_manifest(MANIFEST_PATH)
	custom_minimum_size = Vector2(320, 0)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func load_manifest(path: String = MANIFEST_PATH) -> bool:
	var text := FileAccess.get_file_as_string(path)
	if text.is_empty():
		return false
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	var data: Dictionary = parsed
	dark_scene_id = String(data.get("dark_scene", ""))
	var scenes_raw: Variant = data.get("scenes", {})
	if typeof(scenes_raw) == TYPE_DICTIONARY and not (scenes_raw as Dictionary).is_empty():
		progressive_sources.clear()
		for k in (scenes_raw as Dictionary).keys():
			progressive_sources[String(k)] = String(scenes_raw[k])
	var aliases_raw: Variant = data.get("aliases", {})
	if typeof(aliases_raw) == TYPE_DICTIONARY:
		scene_aliases.clear()
		for k in (aliases_raw as Dictionary).keys():
			scene_aliases[String(k)] = String(aliases_raw[k])
	var prefixes_raw: Variant = data.get("prefix_aliases", [])
	if typeof(prefixes_raw) == TYPE_ARRAY:
		prefix_aliases.clear()
		for item in (prefixes_raw as Array):
			if typeof(item) == TYPE_DICTIONARY:
				prefix_aliases.append(item)
	var bindings_raw: Variant = data.get("state_bindings", {})
	if typeof(bindings_raw) == TYPE_DICTIONARY:
		state_bindings.clear()
		for k in (bindings_raw as Dictionary).keys():
			if typeof(bindings_raw[k]) == TYPE_DICTIONARY:
				state_bindings[String(k)] = bindings_raw[k]
	return true


func resolve_visual_state(location_id: String, state: GameState, is_dark: bool = false) -> String:
	if is_dark and not dark_scene_id.is_empty() and progressive_sources.has(dark_scene_id):
		return dark_scene_id
	if state == null or not state_bindings.has(location_id):
		return ""
	var binding: Dictionary = state_bindings[location_id]
	var obj_id := String(binding.get("object", ""))
	if obj_id.is_empty():
		return ""
	var obj_state := state.state_of(obj_id)
	if obj_state.is_empty() and world != null:
		var odata: Dictionary = world.get_structural_object(obj_id)
		var raw_init: Variant = odata.get("initial_state")
		if raw_init != null:
			obj_state = String(raw_init)
	return obj_state


func resolve_scene_id(location_id: String, visual_state: String = "") -> String:
	if not dark_scene_id.is_empty() and visual_state == dark_scene_id and progressive_sources.has(dark_scene_id):
		return dark_scene_id
	if state_bindings.has(location_id) and not visual_state.is_empty():
		var binding: Dictionary = state_bindings[location_id]
		var variants: Variant = binding.get("variants", {})
		if typeof(variants) == TYPE_DICTIONARY and (variants as Dictionary).has(visual_state):
			var candidate := String(variants[visual_state])
			if progressive_sources.has(candidate):
				return candidate
	if scene_aliases.has(location_id):
		var target := String(scene_aliases[location_id])
		if progressive_sources.has(target):
			return target
	for entry in prefix_aliases:
		var pref := String(entry.get("prefix", ""))
		var target := String(entry.get("target", ""))
		if not pref.is_empty() and location_id.begins_with(pref) and progressive_sources.has(target):
			return target
	return location_id


func show_room(location_id: String, visual_state: String = "") -> void:
	var scene_id := resolve_scene_id(location_id, visual_state)
	if location_id == current_room and scene_id == current_scene_id:
		return
	current_room = location_id
	current_scene_id = scene_id
	_caption = location_id.replace("LOC_", "")
	if playback != null:
		playback.show_room("")
		playback.hide()
	if progressive_sources.has(scene_id):
		presentation_kind = "progressive"
		_texture = null
		if not _playbacks.has(scene_id):
			playback = ProgressiveView.new()
			playback.source_path = progressive_sources[scene_id]
			playback.illustration_id = scene_id
			playback.autoplay_on_ready = false
			playback.playback_speed = playback_speed
			playback.prepare_budget = prepare_budget
			playback.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			add_child(playback)
			_playbacks[scene_id] = playback
		playback = _playbacks[scene_id]
		playback.show()
		playback.show_room(scene_id)
		if _presented_rooms.has(scene_id):
			playback.skip()
		_presented_rooms[scene_id] = true
		queue_redraw()
		return
	presentation_kind = "legacy"
	if not world.art.has("scenes"):
		return
	var scenes: Dictionary = world.art["scenes"]
	if location_id.begins_with("LOC_FOREST") and scenes.has("LOC_FOREST"):
		scene_id = "LOC_FOREST"
	if not scenes.has(scene_id):
		_texture = null
		queue_redraw()
		return

	var meta: Dictionary = world.art.get("meta", {})
	var palette: Dictionary = meta.get("palette", {})
	var illustration := RoomIllustration.from_dict(scenes[scene_id], palette)
	_texture = illustration.render()
	queue_redraw()


func complete_pending() -> void:
	if playback != null and presentation_kind == "progressive":
		playback.skip()


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	draw_rect(rect, Color(0.04, 0.05, 0.08))
	if presentation_kind == "progressive":
		return
	if _texture == null:
		draw_string(
			ThemeDB.fallback_font,
			Vector2(12, 24),
			"(sin ilustración para esta sala)",
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			12,
			Color(0.6, 0.6, 0.6)
		)
		return
	var texture_size := _texture.get_size()
	var scale := minf(rect.size.x / texture_size.x, rect.size.y / texture_size.y)
	var draw_size := texture_size * scale
	var origin := (rect.size - draw_size) * 0.5
	draw_texture_rect(_texture, Rect2(origin, draw_size), false, Color(1, 1, 1, 1))
	draw_string(
		ThemeDB.fallback_font,
		Vector2(8, 16),
		_caption,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
	 11,
		Color(0.8, 0.82, 0.86)
	)
