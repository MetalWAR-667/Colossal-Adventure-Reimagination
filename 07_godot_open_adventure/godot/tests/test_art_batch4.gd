# CAR-ART-010: Batch 4 underground vector art (30 scenes across
# CH_WITT_DIFFERENT and CH_REPOSITORY) + 100% global standing-room coverage.
extends SceneTree

const View = preload("res://experiments/vector_playback/playback_view.gd")

const BATCH4_ROOMS := [
	"LOC_ANTEROOM", "LOC_WITTSEND",
	"LOC_DIFFERENT1", "LOC_DIFFERENT2", "LOC_DIFFERENT3", "LOC_DIFFERENT4",
	"LOC_DIFFERENT5", "LOC_DIFFERENT6", "LOC_DIFFERENT7", "LOC_DIFFERENT8",
	"LOC_DIFFERENT9", "LOC_DIFFERENT10", "LOC_DIFFERENT11",
	"LOC_DEADEND13", "LOC_ROUGHHEWN", "LOC_LARGE", "LOC_STOREROOM",
	"LOC_NE", "LOC_SW", "LOC_SWCHASM", "LOC_WINDING", "LOC_NECHASM",
	"LOC_CORRIDOR", "LOC_FORK", "LOC_WARMWALLS", "LOC_BREATHTAKING",
	"LOC_BOULDERS2", "LOC_LIMESTONE", "LOC_BARRENFRONT", "LOC_BARRENROOM",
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
	print("Running CAR-ART-010: Batch 4 underground vector art tests (30 scenes)")
	viewport = SubViewport.new()
	viewport.size = Vector2i(736, 400)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)

	# 1. Verify every Batch 4 scene compiles, fills 100%, and matches Python BFS hashes
	for room: String in BATCH4_ROOMS:
		var source := "res://data/vector_batch4/" + room.to_lower() + ".json"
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

	# 2. Verify 100% standing room coverage across CH_WITT_DIFFERENT & CH_REPOSITORY,
	#    and 100% global standing-room coverage across ALL 11 chapters.
	var world := WorldData.load_default()
	var illu := IllustrationView.new(world)
	var state := GameState.new()
	state.reset(world)
	var batch4_standing := 0
	var total_standing := 0
	for lid in world.structural_catalog.get_location_ids():
		var data: Dictionary = world.get_structural_location(lid)
		if bool(data.get("is_null", false)) or bool(data.get("is_forced", false)) or bool(data.get("is_transient", false)) or bool(data.get("is_lethal", false)):
			continue
		total_standing += 1
		var ch := String(data.get("chapter_id", ""))
		if ch in ["CH_WITT_DIFFERENT", "CH_REPOSITORY"]:
			batch4_standing += 1
		var vstate := illu.resolve_visual_state(lid, state)
		var resolved := illu.resolve_scene_id(lid, vstate)
		check(illu.progressive_sources.has(resolved), "100% standing room coverage: " + lid)
	check(batch4_standing == 30, "Batch 4 standing room count == 30 (got %d)" % batch4_standing)
	check(total_standing == 162, "Global standing room count == 162 (got %d)" % total_standing)

	print("test_art_batch4: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
