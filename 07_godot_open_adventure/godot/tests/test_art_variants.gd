# CAR-ART-011: Environmental state-variant vector art (13 scenes across
# FISSURE, DOOR, PLANT, RESER, MIRROR, CHASM, and VEND) + live binding checks.
extends SceneTree

const View = preload("res://experiments/vector_playback/playback_view.gd")

const VARIANT_SCENES := [
	"LOC_EASTBANK_BRIDGED",
	"LOC_WESTBANK_BRIDGED",
	"LOC_IMMENSE_OPEN",
	"LOC_WESTPIT_BELLOWING",
	"LOC_WESTPIT_GROWN",
	"LOC_WESTEND_GROWN",
	"LOC_EASTEND_GROWN",
	"LOC_RESERVOIR_PARTED",
	"LOC_MIRRORCANYON_BROKEN",
	"LOC_NE_BROKEN",
	"LOC_SWCHASM_BRIDGED",
	"LOC_NECHASM_BRIDGED",
	"LOC_DEADEND13_UNBLOCKED",
]

var checks := 0
var failures := 0
var viewport: SubViewport


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + label)


func digest(bytes: PackedByteArray) -> String:
	var hash := HashingContext.new()
	hash.start(HashingContext.HASH_SHA256)
	hash.update(bytes)
	return hash.finish().hex_encode()


func prepared(view: Control) -> void:
	var deadline := Time.get_ticks_msec() + 15000
	while not view.model.prepared and view.model.error.is_empty() and Time.get_ticks_msec() < deadline:
		await process_frame
	check(view.model.prepared and view.model.error.is_empty(), "prepared " + view.illustration_id + ": " + view.model.error)


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	print("Running CAR-ART-011: state-variant vector art tests (13 scenes)")
	viewport = SubViewport.new()
	viewport.size = Vector2i(736, 400)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)

	# 1. Verify every variant scene compiles, fills 100%, and matches Python BFS hashes
	for scene_id: String in VARIANT_SCENES:
		var source := "res://data/vector_variants/" + scene_id.to_lower() + ".json"
		var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(source))
		check(String(data.get("room", "")) == scene_id and String(data.get("format", "")) == "CAR-ART-002-experimental-v1", "identity/format " + scene_id)
		var view := View.new()
		view.source_path = source
		view.illustration_id = scene_id
		view.size = Vector2(736, 400)
		viewport.add_child(view)
		await prepared(view)
		if view.model.prepared:
			check(view.model.grid == Vector2i(736, 400) and is_equal_approx(view.model.duration, 3.5), "grid/duration " + scene_id)
			check(not view.model.owners.has(-1), "complete background " + scene_id)
			for i in view.model.regions.size():
				var order: PackedInt32Array = view.model.regions[i].order
				var sorted := order.duplicate()
				sorted.sort()
				check(order.size() == int(data.regions[i].raster_area), "%s region %d area" % [scene_id, i])
				check(digest(sorted.to_byte_array()) == String(data.regions[i].mask_sha256), "%s region %d hash" % [scene_id, i])
				check(order[0] == int(data.regions[i].seed[1]) * 736 + int(data.regions[i].seed[0]), "%s region %d seed" % [scene_id, i])
		view.queue_free()

	# 2. Verify live IllustrationView state resolution on a fresh GameState
	var world := WorldData.load_default()
	var illu := IllustrationView.new(world)
	var state := GameState.new()
	state.reset(world)

	var initial_expected := {
		"LOC_EASTBANK": "LOC_EASTBANK",
		"LOC_WESTBANK": "LOC_WESTBANK",
		"LOC_IMMENSE": "LOC_IMMENSE",
		"LOC_WESTPIT": "LOC_WESTPIT",
		"LOC_WESTEND": "LOC_WESTEND",
		"LOC_EASTEND": "LOC_EASTEND",
		"LOC_RESERVOIR": "LOC_RESERVOIR",
		"LOC_MIRRORCANYON": "LOC_MIRRORCANYON",
		"LOC_NE": "LOC_NE",
		"LOC_SWCHASM": "LOC_SWCHASM_BRIDGED",
		"LOC_NECHASM": "LOC_NECHASM_BRIDGED",
		"LOC_DEADEND13": "LOC_DEADEND13",
	}
	for loc_id: String in initial_expected.keys():
		var vstate := illu.resolve_visual_state(loc_id, state)
		var resolved := illu.resolve_scene_id(loc_id, vstate)
		check(resolved == String(initial_expected[loc_id]), "initial %s -> %s (got %s)" % [loc_id, initial_expected[loc_id], resolved])
		check(illu.resolve_visual_state(loc_id, state, true) == "PITCH_DARK", "dark override on " + loc_id)

	var transitions := [
		["LOC_EASTBANK", "FISSURE", "BRIDGED", "LOC_EASTBANK_BRIDGED"],
		["LOC_WESTBANK", "FISSURE", "BRIDGED", "LOC_WESTBANK_BRIDGED"],
		["LOC_IMMENSE", "DOOR", "DOOR_UNRUSTED", "LOC_IMMENSE_OPEN"],
		["LOC_WESTPIT", "PLANT", "PLANT_BELLOWING", "LOC_WESTPIT_BELLOWING"],
		["LOC_WESTEND", "PLANT", "PLANT_BELLOWING", "LOC_WESTEND"],
		["LOC_EASTEND", "PLANT", "PLANT_BELLOWING", "LOC_EASTEND"],
		["LOC_WESTPIT", "PLANT", "PLANT_GROWN", "LOC_WESTPIT_GROWN"],
		["LOC_WESTEND", "PLANT", "PLANT_GROWN", "LOC_WESTEND_GROWN"],
		["LOC_EASTEND", "PLANT", "PLANT_GROWN", "LOC_EASTEND_GROWN"],
		["LOC_RESERVOIR", "RESER", "WATERS_PARTED", "LOC_RESERVOIR_PARTED"],
		["LOC_MIRRORCANYON", "MIRROR", "MIRROR_BROKEN", "LOC_MIRRORCANYON_BROKEN"],
		["LOC_NE", "MIRROR", "MIRROR_BROKEN", "LOC_NE_BROKEN"],
		["LOC_SWCHASM", "CHASM", "BRIDGE_WRECKED", "LOC_SWCHASM"],
		["LOC_NECHASM", "CHASM", "BRIDGE_WRECKED", "LOC_NECHASM"],
		["LOC_DEADEND13", "VEND", "VEND_UNBLOCKS", "LOC_DEADEND13_UNBLOCKED"],
	]
	for t in transitions:
		var loc_id: String = t[0]
		var obj_id: String = t[1]
		var obj_state: String = t[2]
		var expected_scene: String = t[3]
		state.set_state(obj_id, obj_state)
		var vstate := illu.resolve_visual_state(loc_id, state)
		var resolved := illu.resolve_scene_id(loc_id, vstate)
		check(resolved == expected_scene, "%s (%s=%s) -> %s (got %s)" % [loc_id, obj_id, obj_state, expected_scene, resolved])

	print("test_art_variants: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
