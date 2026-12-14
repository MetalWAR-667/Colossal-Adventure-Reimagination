# CAR-ART-007: Batch 1 underground vector art (24 CH_ENTRY/CH_CENTRAL rooms + PITCH_DARK).
extends SceneTree

const View = preload("res://experiments/vector_playback/playback_view.gd")

const BATCH1_ROOMS := [
	"PITCH_DARK",
	"LOC_BELOWGRATE", "LOC_COBBLE", "LOC_DEBRIS", "LOC_AWKWARD", "LOC_BIRDCHAMBER",
	"LOC_PITTOP", "LOC_MISTHALL", "LOC_EASTBANK", "LOC_WESTBANK", "LOC_NUGGET",
	"LOC_KINGHALL", "LOC_WESTEND", "LOC_EASTEND", "LOC_EASTPIT", "LOC_WESTPIT",
	"LOC_FLOORHOLE", "LOC_SOUTHSIDE", "LOC_WESTSIDE", "LOC_CROSSOVER", "LOC_NARROW",
	"LOC_GIANTROOM", "LOC_CAVEIN", "LOC_IMMENSE", "LOC_WATERFALL",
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
	print("Running CAR-ART-007: Batch 1 underground vector art tests (25 scenes)")
	viewport = SubViewport.new()
	viewport.size = Vector2i(736, 400)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)

	# 1. Verify every Batch 1 scene compiles, fills 100%, and matches Python BFS hashes
	for room: String in BATCH1_ROOMS:
		var source := "res://data/vector_batch1/" + room.to_lower() + ".json"
		var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(source))
		check(String(data.get("room", "")) == room and String(data.get("format", "")) == "CAR-ART-002-experimental-v1", "identity/format " + room)
		var view := View.new()
		view.source_path = source
		view.illustration_id = room
		view.size = Vector2(736, 400)
		viewport.add_child(view)
		await prepared(view)
		if view.model.prepared:
			check(view.model.grid == Vector2i(736, 400) and is_equal_approx(view.model.duration, 3.5), "grid/duration " + room)
			check(not view.model.owners.has(-1), "complete background " + room)
			for i in view.model.regions.size():
				var order: PackedInt32Array = view.model.regions[i].order
				var sorted := order.duplicate()
				sorted.sort()
				check(order.size() == int(data.regions[i].raster_area), "%s region %d area" % [room, i])
				check(digest(sorted.to_byte_array()) == String(data.regions[i].mask_sha256), "%s region %d hash" % [room, i])
				check(order[0] == int(data.regions[i].seed[1]) * 736 + int(data.regions[i].seed[0]), "%s region %d seed" % [room, i])
		view.queue_free()

	# 2. Verify 100% standing room coverage in CH_ENTRY and CH_CENTRAL + live PITCH_DARK toggle
	var world := WorldData.load_default()
	var interp := Interpreter.new(world)
	var illu := IllustrationView.new(world)
	for lid in world.structural_catalog.get_location_ids():
		var data: Dictionary = world.get_structural_location(lid)
		var ch := String(data.get("chapter_id", ""))
		if ch not in ["CH_ENTRY", "CH_CENTRAL"]:
			continue
		if bool(data.get("is_null", false)) or bool(data.get("is_forced", false)) or bool(data.get("is_transient", false)) or bool(data.get("is_lethal", false)):
			continue
		var resolved := illu.resolve_scene_id(lid, "")
		check(illu.progressive_sources.has(resolved), "Batch 1 covers standing room " + lid)

	interp.state.current_location = "LOC_DEBRIS"
	interp.state.pending_location = "LOC_DEBRIS"
	interp.state.object_place["LAMP"] = GameState.CARRIED
	interp.state.set_state("LAMP", "LAMP_DARK")
	var dark_state := illu.resolve_visual_state("LOC_DEBRIS", interp.state, interp._is_dark_here())
	check(illu.resolve_scene_id("LOC_DEBRIS", dark_state) == "PITCH_DARK", "LOC_DEBRIS dark resolves PITCH_DARK")

	interp.submit("ENCENDER LÁMPARA")
	var lit_state := illu.resolve_visual_state("LOC_DEBRIS", interp.state, interp._is_dark_here())
	check(illu.resolve_scene_id("LOC_DEBRIS", lit_state) == "LOC_DEBRIS", "LOC_DEBRIS lit resolves LOC_DEBRIS")

	interp.submit("APAGAR LÁMPARA")
	var dark_again := illu.resolve_visual_state("LOC_DEBRIS", interp.state, interp._is_dark_here())
	check(illu.resolve_scene_id("LOC_DEBRIS", dark_again) == "PITCH_DARK", "LOC_DEBRIS extinguished resolves PITCH_DARK")

	print("CAR-ART-007: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)
