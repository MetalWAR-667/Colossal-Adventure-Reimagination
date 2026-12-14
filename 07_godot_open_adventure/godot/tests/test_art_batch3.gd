# CAR-ART-009: Batch 3 underground vector art (29 scenes across
# CH_Y2_WINDOWS, CH_ORIENTAL_PLOVER, and CH_RESERVOIR).
extends SceneTree

const View = preload("res://experiments/vector_playback/playback_view.gd")

const BATCH3_ROOMS := [
	"LOC_Y2", "LOC_JUMBLE", "LOC_WINDOW1", "LOC_BROKEN", "LOC_SMALLPITBRINK",
	"LOC_SMALLPIT", "LOC_DUSTY",
	"LOC_INCLINE", "LOC_SOFTROOM", "LOC_ORIENTAL", "LOC_MISTY", "LOC_ALCOVE",
	"LOC_PLOVER", "LOC_DARKROOM", "LOC_ARCHED", "LOC_SHELLROOM", "LOC_SLOPING1",
	"LOC_CULDESAC",
	"LOC_MIRRORCANYON", "LOC_WINDOW2", "LOC_RESERVOIR", "LOC_RESBOTTOM",
	"LOC_RESNORTH", "LOC_TREACHEROUS", "LOC_STEEP", "LOC_CLIFFBASE",
	"LOC_CLIFFACE", "LOC_CLIFFLEDGE", "LOC_REACHDEAD",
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
	print("Running CAR-ART-009: Batch 3 underground vector art tests (29 scenes)")
	viewport = SubViewport.new()
	viewport.size = Vector2i(736, 400)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)

	# 1. Verify every Batch 3 scene compiles, fills 100%, and matches Python BFS hashes
	for room: String in BATCH3_ROOMS:
		var source := "res://data/vector_batch3/" + room.to_lower() + ".json"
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

	# 2. Verify 100% standing room coverage across CH_Y2_WINDOWS, CH_ORIENTAL_PLOVER, CH_RESERVOIR
	var world := WorldData.load_default()
	var illu := IllustrationView.new(world)
	var standing_count := 0
	for lid in world.structural_catalog.get_location_ids():
		var data: Dictionary = world.get_structural_location(lid)
		var ch := String(data.get("chapter_id", ""))
		if ch not in ["CH_Y2_WINDOWS", "CH_ORIENTAL_PLOVER", "CH_RESERVOIR"]:
			continue
		if bool(data.get("is_null", false)) or bool(data.get("is_forced", false)) or bool(data.get("is_transient", false)) or bool(data.get("is_lethal", false)):
			continue
		standing_count += 1
		var resolved := illu.resolve_scene_id(lid, "")
		check(illu.progressive_sources.has(resolved), "Batch 3 covers standing room " + lid)
	check(standing_count == 29, "Batch 3 standing room count == 29 (got %d)" % standing_count)

	print("test_art_batch3: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
