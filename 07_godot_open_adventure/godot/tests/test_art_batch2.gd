# CAR-ART-008: Batch 2 underground vector art (22 scenes + 26 aliases for CH_MAZE_ALIKE & CH_BEDQUILT).
extends SceneTree

const View = preload("res://experiments/vector_playback/playback_view.gd")

const BATCH2_ROOMS := [
	"LOC_MISTWEST", "LOC_ALIKE1", "LOC_MAZEEND1", "LOC_PITBRINK",
	"LOC_LONGEAST", "LOC_LONGWEST", "LOC_TOPSTALACTITE",
	"LOC_COMPLEX", "LOC_BEDQUILT", "LOC_SWISSCHEESE", "LOC_SLAB",
	"LOC_SECRET1", "LOC_SECRET2", "LOC_THREEJUNCTION", "LOC_LOWROOM",
	"LOC_DEADCRAWL", "LOC_SECRET3", "LOC_WIDEPLACE", "LOC_TIGHTPLACE",
	"LOC_TALL", "LOC_BOULDERS1", "LOC_SECRET4",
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
	print("Running CAR-ART-008: Batch 2 underground vector art tests (22 scenes + 26 aliases)")
	viewport = SubViewport.new()
	viewport.size = Vector2i(736, 400)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)

	for room: String in BATCH2_ROOMS:
		var source := "res://data/vector_batch2/" + room.to_lower() + ".json"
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

	var world := WorldData.load_default()
	var illu := IllustrationView.new(world)
	var standing_count := 0
	for lid in world.structural_catalog.get_location_ids():
		var data: Dictionary = world.get_structural_location(lid)
		var ch := String(data.get("chapter_id", ""))
		if ch not in ["CH_MAZE_ALIKE", "CH_BEDQUILT"]:
			continue
		if bool(data.get("is_null", false)) or bool(data.get("is_forced", false)) or bool(data.get("is_transient", false)) or bool(data.get("is_lethal", false)):
			continue
		standing_count += 1
		var resolved := illu.resolve_scene_id(lid, "")
		check(illu.progressive_sources.has(resolved), "Batch 2 covers standing room " + lid)
	check(standing_count == 48, "48 standing rooms in CH_MAZE_ALIKE + CH_BEDQUILT")
	check(illu.resolve_scene_id("LOC_ALIKE14", "") == "LOC_ALIKE1", "LOC_ALIKE14 aliases to LOC_ALIKE1")
	check(illu.resolve_scene_id("LOC_DEADEND7", "") == "LOC_MAZEEND1", "LOC_DEADEND7 aliases to LOC_MAZEEND1")
	check(illu.resolve_scene_id("LOC_SECRET6", "") == "LOC_SECRET4", "LOC_SECRET6 aliases to LOC_SECRET4")

	print("CAR-ART-008: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)
