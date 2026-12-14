# CAR-ART-006: Data-driven vector art manifest & generic state resolver tests.
extends SceneTree

var checks := 0
var failures := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + label)


func _initialize() -> void:
	print("Running CAR-ART-006: vector manifest & generic state resolver tests")

	# 1. Manifest structure and schema
	var manifest_text := FileAccess.get_file_as_string(IllustrationView.MANIFEST_PATH)
	check(not manifest_text.is_empty(), "vector_manifest.json readable")
	var parsed: Variant = JSON.parse_string(manifest_text)
	check(typeof(parsed) == TYPE_DICTIONARY, "vector_manifest.json is a JSON object")
	var manifest: Dictionary = parsed if typeof(parsed) == TYPE_DICTIONARY else {}
	check(int(manifest.get("schema_version", 0)) == 1, "schema_version == 1")

	var scenes: Dictionary = manifest.get("scenes", {})
	check(scenes.size() >= 37, "37+ progressive scenes in manifest")
	check(String(manifest.get("dark_scene", "")) == "PITCH_DARK", "dark_scene == PITCH_DARK")
	check(not scenes.has("LOC_GRATE"), "LOC_GRATE is bound by state, not static scene")
	var bindings: Dictionary = manifest.get("state_bindings", {})
	check(bindings.has("LOC_GRATE"), "LOC_GRATE present in state_bindings")

	# 2. Every manifest scene file exists, parses, and matches format + room identity
	for scene_id in scenes.keys():
		var path := String(scenes[scene_id])
		check(FileAccess.file_exists(path), "scene file exists: " + path)
		var scene_raw := FileAccess.get_file_as_string(path)
		var scene_parsed: Variant = JSON.parse_string(scene_raw)
		check(typeof(scene_parsed) == TYPE_DICTIONARY, "scene JSON valid: " + scene_id)
		if typeof(scene_parsed) == TYPE_DICTIONARY:
			var sdata: Dictionary = scene_parsed
			check(String(sdata.get("format", "")) == "CAR-ART-002-experimental-v1", "format matches for " + scene_id)
			check(String(sdata.get("room", "")) == String(scene_id), "room identity matches for " + scene_id)

	# 3. Runtime IllustrationView resolution from manifest
	var world := WorldData.load_default()
	var view := IllustrationView.new(world)
	check(view.resolve_scene_id("LOC_START") == "LOC_START", "LOC_START resolves directly")
	check(view.resolve_scene_id("LOC_FOREST1") == "LOC_FOREST", "LOC_FOREST1 resolves via prefix_aliases")
	check(view.resolve_scene_id("LOC_FOREST22") == "LOC_FOREST", "LOC_FOREST22 resolves via prefix_aliases")
	check(view.resolve_scene_id("LOC_GRATE", "GRATE_CLOSED") == "GRATE_CLOSED", "LOC_GRATE GRATE_CLOSED resolves")
	check(view.resolve_scene_id("LOC_GRATE", "GRATE_OPEN") == "GRATE_OPEN", "LOC_GRATE GRATE_OPEN resolves")

	var state := GameState.new()
	state.reset(world)
	check(view.resolve_visual_state("LOC_GRATE", state) == "GRATE_CLOSED", "resolve_visual_state LOC_GRATE initial")
	state.set_state("GRATE", "GRATE_OPEN")
	check(view.resolve_visual_state("LOC_GRATE", state) == "GRATE_OPEN", "resolve_visual_state LOC_GRATE updated")
	check(view.resolve_visual_state("LOC_START", state) == "", "resolve_visual_state unbound room is empty")
	check(view.resolve_visual_state("LOC_DEBRIS", state, true) == "PITCH_DARK", "resolve_visual_state dark room returns PITCH_DARK")
	check(view.resolve_scene_id("LOC_DEBRIS", "PITCH_DARK") == "PITCH_DARK", "resolve_scene_id PITCH_DARK returns PITCH_DARK")

	# 4. Data-driven extensibility (synthetic alias & state binding in memory)
	view.progressive_sources["LOC_ALIKE"] = "res://fake/loc_alike.json"
	view.scene_aliases["LOC_ALIKE7"] = "LOC_ALIKE"
	check(view.resolve_scene_id("LOC_ALIKE7") == "LOC_ALIKE", "exact scene_aliases resolution works")

	view.progressive_sources["FISSURE_BRIDGED"] = "res://fake/fissure_bridged.json"
	view.state_bindings["LOC_EASTBANK"] = {
		"object": "FISSURE",
		"variants": {"BRIDGED": "FISSURE_BRIDGED"},
	}
	state.set_state("FISSURE", "BRIDGED")
	var dyn_state := view.resolve_visual_state("LOC_EASTBANK", state)
	check(dyn_state == "BRIDGED", "synthetic state_binding reads FISSURE state")
	check(view.resolve_scene_id("LOC_EASTBANK", dyn_state) == "FISSURE_BRIDGED", "synthetic state_binding resolves scene")

	# 5. Legacy fallback when progressive variant is erased (CAR-ART-004 compatibility)
	view.progressive_sources.erase("GRATE_CLOSED")
	check(view.resolve_scene_id("LOC_GRATE", "GRATE_CLOSED") == "LOC_GRATE", "erased variant falls back to LOC_GRATE")

	print("CAR-ART-006: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)
