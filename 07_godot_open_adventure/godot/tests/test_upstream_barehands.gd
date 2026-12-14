# CAR-CORE-008 / T3: upstream-oracle regression for the bare-hands dragon kill.
#
# Replays the relevant span of codigo_fuente_open_adventure/tests/barehands.log
# (seed 1635997320): attack the dragon, decline, then accept to kill it with
# bare hands and release the rug into LOC_SECRET5.  Assertions are on locations,
# object states and message keys, not exact English prose.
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
	print("Running upstream oracle: barehands.log (dragon)")

	var world := WorldData.load_default()
	var interpreter := Interpreter.new(world)
	interpreter.set_seed(1635997320)

	# Place the player in the secret canyon where the dragon bars the way.
	interpreter.state.current_location = "LOC_SECRET4"
	interpreter.state.pending_location = "LOC_SECRET4"
	interpreter.state.travel_outcome = GameState.TravelOutcome.IDLE

	var out := interpreter.submit("kill dragon")
	check(interpreter.state.attack_pending == "DRAGON",
		"attacking the caged dragon asks for bare-hands confirmation")
	check(_output_contains(out, "bare hands") or _output_contains(out, "manos"),
		"bare-hands query is emitted")

	# Declining leaves the dragon alive and the player in place.
	out = interpreter.submit("n")
	check(interpreter.state.attack_pending == "", "declining clears the pending confirmation")
	check(interpreter.state.current_location == "LOC_SECRET4", "declining keeps the player at LOC_SECRET4")
	check(interpreter.state.state_of("DRAGON") == "DRAGON_BARS", "declining leaves the dragon alive")
	check(_output_contains(out, "nasty") or _output_contains(out, "dragon") or _output_contains(out, "dragón"),
		"declining emits the nasty-dragon message")

	# Accepting kills the dragon and releases the rug into LOC_SECRET5.
	interpreter.submit("kill dragon")
	out = interpreter.submit("y")
	check(interpreter.state.current_location == "LOC_SECRET5",
		"accepting moves the player to LOC_SECRET5")
	check(interpreter.state.state_of("DRAGON") == "DRAGON_DEAD", "dragon is dead")
	check(interpreter.state.state_of("RUG") == "RUG_FLOOR", "rug is released to the floor")
	check(interpreter.state.object_place["DRAGON"] == "LOC_SECRET5", "dragon body moved to LOC_SECRET5")
	check(interpreter.state.object_place["RUG"] == "LOC_SECRET5", "rug moved to LOC_SECRET5")
	check(interpreter.state.object_place["BLOOD"] == "LOC_SECRET5", "dragon blood spilled at LOC_SECRET5")

	# Attacking the dead dragon reports it is already dead.
	out = interpreter.submit("kill dragon")
	check(_output_contains(out, "already dead") or _output_contains(out, "muerto") or _output_contains(out, "muerta"),
		"dead dragon reports it is already dead")

	if failures == 0:
		print("PASS: %d barehands upstream-oracle checks completed with 0 failures" % checks)
		quit(0)
	else:
		printerr("FAILED: %d failures out of %d checks" % [failures, checks])
		quit(1)
