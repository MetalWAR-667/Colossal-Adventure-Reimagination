# CAR-CORE-008 / T3: upstream-oracle regression for the crystal-bridge fissure.
#
# Replays the relevant span of codigo_fuente_open_adventure/tests/barehands.log
# (seed 1635997320): waving the rod at LOC_EASTBANK toggles the crystal bridge
# over the fissure, enabling the crossing to LOC_WESTBANK and disabling it when
# waved again.  Assertions are on locations and object states.
extends SceneTree

var checks := 0
var failures := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + label)


func _initialize() -> void:
	print("Running upstream oracle: barehands.log (wave rod / crystal bridge)")

	var world := WorldData.load_default()
	var interpreter := Interpreter.new(world)
	interpreter.set_seed(1635997320)

	interpreter.state.current_location = "LOC_EASTBANK"
	interpreter.state.pending_location = "LOC_EASTBANK"
	interpreter.state.travel_outcome = GameState.TravelOutcome.IDLE
	interpreter.state.object_place["ROD"] = GameState.CARRIED
	interpreter.state.object_place["LAMP"] = GameState.CARRIED
	interpreter.state.set_state("LAMP", "LAMP_BRIGHT")
	interpreter.state.set_state("FISSURE", "UNBRIDGED")

	# Without the bridge, crossing the fissure is refused.
	interpreter.submit("cross")
	check(interpreter.state.current_location == "LOC_EASTBANK",
		"crossing without the bridge stays on the east bank")

	# Waving the rod bridges the fissure.
	var out := interpreter.submit("wave rod")
	check(interpreter.state.state_of("FISSURE") == "BRIDGED",
		"waving the rod bridges the fissure")

	# With the bridge, crossing reaches LOC_WESTBANK.
	interpreter.submit("cross")
	check(interpreter.state.current_location == "LOC_WESTBANK",
		"the crystal bridge lets the player cross to LOC_WESTBANK")

	# Waving again on the far bank unbridges the fissure.
	out = interpreter.submit("wave rod")
	check(interpreter.state.state_of("FISSURE") == "UNBRIDGED",
		"waving the rod again unbridges the fissure")

	if failures == 0:
		print("PASS: %d fissure upstream-oracle checks completed with 0 failures" % checks)
		quit(0)
	else:
		printerr("FAILED: %d failures out of %d checks" % [failures, checks])
		quit(1)
