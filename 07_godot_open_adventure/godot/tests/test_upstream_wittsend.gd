# CAR-CORE-008 / T3: upstream-oracle regression for the Witt's End magazine bonus.
#
# Replays the relevant span of codigo_fuente_open_adventure/tests/wittsend.log
# (seed 1635997320): take the magazine at LOC_ANTEROOM, carry it to
# LOC_WITTSEND and leave it there, which scores one bonus point (score.c).
# Assertions are on locations, carried state and the score delta.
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
	print("Running upstream oracle: wittsend.log (magazine bonus)")

	var world := WorldData.load_default()
	var interpreter := Interpreter.new(world)
	interpreter.set_seed(1635997320)

	# The magazine is initially at LOC_ANTEROOM and scores nothing.
	check(interpreter.state.object_place.get("MAGAZINE", "") != "LOC_WITTSEND",
		"the magazine is not at Witt's End before the journey")

	# Take the magazine at LOC_ANTEROOM with a lit lamp.
	interpreter.state.current_location = "LOC_ANTEROOM"
	interpreter.state.pending_location = "LOC_ANTEROOM"
	interpreter.state.object_place["LAMP"] = GameState.CARRIED
	interpreter.state.set_state("LAMP", "LAMP_BRIGHT")
	var out := interpreter.submit("take magazine")
	check(interpreter.state.is_carried("MAGAZINE"), "the magazine can be taken at LOC_ANTEROOM")

	# Carry it east into LOC_WITTSEND and drop it there.
	interpreter.submit("east")
	check(interpreter.state.current_location == "LOC_WITTSEND",
		"east from LOC_ANTEROOM reaches LOC_WITTSEND")
	out = interpreter.submit("drop magazine")
	check(interpreter.state.object_place["MAGAZINE"] == "LOC_WITTSEND",
		"dropping the magazine leaves it at LOC_WITTSEND")
	check(not interpreter.state.is_carried("MAGAZINE"), "the magazine is no longer carried")

	# The magazine at Witt's End is worth one bonus point (score.c).  The move
	# east into Witt's End also activates the dwarves (dflag -> 25 points), so
	# isolate the magazine delta from the full score.
	var with_magazine := interpreter._score()
	interpreter.state.object_place["MAGAZINE"] = "LOC_NOWHERE"
	check(with_magazine == interpreter._score() + 1,
		"leaving the magazine at Witt's End scores one bonus point")

	if failures == 0:
		print("PASS: %d wittsend upstream-oracle checks completed with 0 failures" % checks)
		quit(0)
	else:
		printerr("FAILED: %d failures out of %d checks" % [failures, checks])
		quit(1)
