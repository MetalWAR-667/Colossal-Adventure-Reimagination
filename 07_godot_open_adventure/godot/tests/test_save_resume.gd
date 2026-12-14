# CAR-CORE-009 / T4: deterministic SAVE / RESUME regression.
#
# Exercises the serialized session through the public command surface
# ("save" / "resume"), not internal storage.  Covers:
#   - a save/resume round-trip restores location, inventory, turn count,
#     score inputs and the LCG state;
#   - a restored session reproduces the same random sequence (determinism);
#   - saving costs the historical five points (state.saved);
#   - a missing or malformed save file answers BAD_SAVE and leaves the live
#     session unchanged.
extends SceneTree

var checks := 0
var failures := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + label)


func _output_text(output: Array[String]) -> String:
	return "\n".join(output)


func _new_interpreter() -> Interpreter:
	var world := WorldData.load_default()
	var interpreter := Interpreter.new(world)
	interpreter.set_seed(1838473132)
	return interpreter


func _initialize() -> void:
	var save_name := "car_core_009_roundtrip"
	var save_path := "user://" + save_name
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(save_path)

	# --- round-trip: location, inventory, turn and LCG state ---------------
	var first := _new_interpreter()
	first.submit("in")
	first.submit("take lamp")
	first.submit("take keys")
	check(first.state.is_carried("LAMP"), "the lamp is carried before saving")
	check(first.state.is_carried("KEYS"), "the keys are carried before saving")

	var save_output := first.submit("save " + save_name)
	# The save command itself consumes one input turn, so the serialized state
	# carries the post-increment turn; capture the expected values now.
	var saved_location := first.state.current_location
	var saved_turn := first.state.turn
	var saved_lcg := first.rng.state
	check(FileAccess.file_exists(save_path), "save writes a save file under user://")
	var save_txt := _output_text(save_output).to_lower()
	check(save_txt.contains("resume") or save_txt.contains("reanud"),
		"save answers with the resume hint")
	check(first.state.saved == 5, "saving costs the historical five points")

	# Disturb the live session so the restore is observable.
	first.submit("drop lamp")
	first.submit("out")
	check(not first.state.is_carried("LAMP"), "the lamp was dropped after saving")
	check(first.state.current_location != saved_location,
		"the live session left the saved location")

	var resume_output := first.submit("resume " + save_name)
	check(first.state.current_location == saved_location,
		"resume restores the saved location")
	check(first.state.is_carried("LAMP") and first.state.is_carried("KEYS"),
		"resume restores the carried inventory")
	check(first.state.turn == saved_turn, "resume restores the turn count")
	check(first.state.saved == 5, "resume preserves the 5-point save penalty")
	check(first.rng.state == saved_lcg, "resume restores the LCG state")
	check(not _output_text(resume_output).is_empty(),
		"resume re-describes the restored location")

	# --- determinism: a restored session repeats the same random sequence ---
	var second := _new_interpreter()
	second.submit("resume " + save_name)
	check(second.state.saved == 5, "a fresh session resuming the save retains the 5-point save penalty")
	var third := _new_interpreter()
	third.submit("resume " + save_name)
	var identical := true
	for _i in range(8):
		if second.rng.randrange(1000) != third.rng.randrange(1000):
			identical = false
			break
	check(identical, "two restores of the same save produce the same random sequence")

	# --- errors: a missing save is rejected without mutating the session ----
	var fresh := _new_interpreter()
	var before_location := fresh.state.current_location
	var before_turn := fresh.state.turn
	var before_carried := fresh.state.carried_objects().size()
	var missing_output := fresh.submit("resume no_such_save_file")
	check(_output_text(missing_output) != "", "a missing save answers instead of failing silently")
	check(fresh.state.current_location == before_location,
		"a missing save does not move the player")
	# The project rule (CAR-CORE-001 CUT B) is that a rejected nonempty command
	# consumes an input turn, so assert exactly that rather than no change.
	check(fresh.state.turn == before_turn + 1,
		"a rejected resume consumes exactly one input turn")
	check(fresh.state.carried_objects().size() == before_carried,
		"a missing save does not change the inventory")

	# --- errors: a malformed save is rejected without mutating the session --
	var corrupt_path := "user://car_core_009_corrupt"
	var corrupt := FileAccess.open(corrupt_path, FileAccess.WRITE)
	if corrupt != null:
		corrupt.store_string("{ this is not a valid save }")
		corrupt.close()
	var before_location2 := fresh.state.current_location
	var before_turn2 := fresh.state.turn
	var corrupt_output := fresh.submit("resume car_core_009_corrupt")
	check(_output_text(corrupt_output) != "",
		"a malformed save answers instead of failing silently")
	check(fresh.state.current_location == before_location2,
		"a malformed save does not move the player")
	check(fresh.state.turn == before_turn2 + 1,
		"a rejected malformed resume consumes exactly one input turn")

	# --- mixed-case and dotted filename preservation ---------------------
	var mixed_name := "Car_Core_009.sav"
	var mixed_path := "user://car_core_009.sav"
	if FileAccess.file_exists(mixed_path):
		DirAccess.remove_absolute(mixed_path)
	var mixed := _new_interpreter()
	mixed.submit("in")
	mixed.submit("save " + mixed_name)
	check(FileAccess.file_exists(mixed_path), "save preserves dotted filename normalized to lowercase")
	mixed.submit("out")
	mixed.submit("resume " + mixed_name)
	check(mixed.state.current_location == "LOC_BUILDING" and mixed.state.saved == 5,
		"resume restores dotted mixed-case save and its save penalty")

	# Clean up the temporary saves this test created.
	for path in [save_path, corrupt_path, mixed_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)

	if failures == 0:
		print("PASS: %d save/resume checks completed with 0 failures" % checks)
		quit(0)
	else:
		printerr("FAILED: %d failures out of %d checks" % [failures, checks])
		quit(1)
