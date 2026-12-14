# CAR-CORE-008 / T3: BIRD_CAGED carry coupling (vcarry).
#
# Covers actions.c:vcarry for the bird and cage: carrying the free bird without
# the cage is refused, carrying it with the cage cages it and picks up the cage
# too, and dropping the cage releases the caged bird.  Assertions are on object
# places, states and message keys.
extends SceneTree

var checks := 0
var failures := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + label)


func _output_contains(output: Array[String], text: String) -> bool:
	if text.is_empty():
		return false
	for line in output:
		if String(line).contains(text):
			return true
	return false


func _initialize() -> void:
	print("Running upstream oracle: BIRD_CAGED carry coupling")

	var world := WorldData.load_default()
	var interpreter := Interpreter.new(world)

	# The bird is free in LOC_BIRDCHAMBER; the cage is not yet carried.
	interpreter.state.current_location = "LOC_BIRDCHAMBER"
	interpreter.state.pending_location = "LOC_BIRDCHAMBER"
	interpreter._ensure_structural_object("BIRD")
	interpreter.state.set_state("BIRD", "BIRD_UNCAGED")

	var out := interpreter.submit("take bird")
	check(not interpreter.state.is_carried("BIRD"),
		"the bird cannot be carried without the cage")
	check(_output_contains(out, "cannot carry") or _output_contains(out, "no puedes"),
		"taking the bird without the cage emits the cannot-carry message")

	# Carry the cage, then take the bird: it is caged and both are carried.
	interpreter.state.object_place["CAGE"] = GameState.CARRIED
	out = interpreter.submit("take bird")
	check(interpreter.state.is_carried("BIRD"), "the bird is now carried")
	check(interpreter.state.state_of("BIRD") == "BIRD_CAGED", "the bird is now caged")
	check(interpreter.state.is_carried("CAGE"), "the cage is carried along with the caged bird")

	# Dropping the cage also releases the caged bird.
	out = interpreter.submit("drop cage")
	check(not interpreter.state.is_carried("CAGE"), "the cage is dropped")
	check(not interpreter.state.is_carried("BIRD"), "dropping the cage releases the caged bird")
	check(interpreter.state.object_place["BIRD"] == "LOC_BIRDCHAMBER",
		"the released bird stays at the current location")

	if failures == 0:
		print("PASS: %d BIRD_CAGED carry-coupling checks completed with 0 failures" % checks)
		quit(0)
	else:
		printerr("FAILED: %d failures out of %d checks" % [failures, checks])
		quit(1)
