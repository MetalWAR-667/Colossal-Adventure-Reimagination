# CAR-CORE-008 / T3: upstream-oracle regression for plant growth and the rusty door.
#
# Replays relevant spans of codigo_fuente_open_adventure/tests/water_plant2.log,
# oilplant.log and wittsend.log (seed 1838473132): watering the beanstalk cycles
# its growth states THIRSTY -> BELLOWING -> GROWN, oiling the beanstalk is
# refused, and pouring oil on the iron door unrusts it.  Assertions are on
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


func _fill_bottle(interpreter: Interpreter, state_name: String) -> void:
	interpreter.state.object_place["BOTTLE"] = GameState.CARRIED
	interpreter.state.set_state("BOTTLE", state_name)


func _initialize() -> void:
	print("Running upstream oracle: plant growth + rusty door (POUR)")

	var world := WorldData.load_default()
	var interpreter := Interpreter.new(world)
	interpreter.set_seed(1838473132)

	# ---- plant growth at LOC_WESTPIT ----
	interpreter.state.current_location = "LOC_WESTPIT"
	interpreter.state.pending_location = "LOC_WESTPIT"
	interpreter.state.object_place["LAMP"] = GameState.CARRIED
	interpreter.state.set_state("LAMP", "LAMP_BRIGHT")
	interpreter._ensure_structural_object("PLANT")
	interpreter.state.set_state("PLANT", "PLANT_THIRSTY")

	_fill_bottle(interpreter, "WATER_BOTTLE")
	var out := interpreter.submit("water plant")
	check(interpreter.state.state_of("PLANT") == "PLANT_BELLOWING",
		"watering the thirsty plant grows it to BELLOWING")
	check(interpreter.state.state_of("BOTTLE") == "EMPTY_BOTTLE",
		"watering empties the bottle")

	_fill_bottle(interpreter, "WATER_BOTTLE")
	out = interpreter.submit("water plant")
	check(interpreter.state.state_of("PLANT") == "PLANT_GROWN",
		"a second watering grows the plant to GROWN")

	# Oiling the plant is refused and leaves its state unchanged.
	_fill_bottle(interpreter, "OIL_BOTTLE")
	out = interpreter.submit("oil plant")
	check(interpreter.state.state_of("PLANT") == "PLANT_GROWN",
		"oiling the plant does not change its state")
	check(_output_contains(out, "Water") or _output_contains(out, "agua") or _output_contains(out, "oil"),
		"oiling the plant emits the shaking-leaves refusal")

	# ---- rusty door at LOC_IMMENSE ----
	interpreter = Interpreter.new(world)
	interpreter.set_seed(1838473132)
	interpreter.state.current_location = "LOC_IMMENSE"
	interpreter.state.pending_location = "LOC_IMMENSE"
	interpreter._ensure_structural_object("DOOR")
	interpreter.state.set_state("DOOR", "DOOR_RUSTED")

	# The rusty door blocks the northward exit.
	interpreter.submit("north")
	check(interpreter.state.current_location == "LOC_IMMENSE",
		"the rusty door blocks the northward exit")
	check(interpreter.state.travel_outcome == GameState.TravelOutcome.SPOKE,
		"the blocked door produces a spoken message")

	_fill_bottle(interpreter, "OIL_BOTTLE")
	out = interpreter.submit("oil door")
	check(interpreter.state.state_of("DOOR") == "DOOR_UNRUSTED",
		"pouring oil unrusts the iron door")

	# The unrusted door now lets the player pass north to LOC_WATERFALL.
	interpreter.state.set_state("LAMP", "LAMP_BRIGHT")
	interpreter.state.object_place["LAMP"] = GameState.CARRIED
	interpreter.submit("north")
	check(interpreter.state.current_location == "LOC_WATERFALL",
		"the unrusted door lets the player pass to LOC_WATERFALL")

	if failures == 0:
		print("PASS: %d plant/door upstream-oracle checks completed with 0 failures" % checks)
		quit(0)
	else:
		printerr("FAILED: %d failures out of %d checks" % [failures, checks])
		quit(1)
