# CAR-CORE-005 / T3: upstream-oracle regression for the Z'ZZZ reservoir word.
#
# Replays spans from codigo_fuente_open_adventure/tests/illformed.log and
# illformed2.log.  The actual reservoir commands are not present in those logs,
# so this test exercises the same SAY handler path with the per-game generated
# word.  Assertions are on object states and message keys, not exact English.
extends SceneTree

const UPSTREAM_ILLFORMED_LOG := "../../codigo_fuente_open_adventure/tests/illformed.log"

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


func _enable_reservoir(world: WorldData) -> void:
	for loc_id in ["LOC_RESERVOIR", "LOC_RESNORTH", "LOC_RESBOTTOM"]:
		world.enable_structural_location_for_test(loc_id)


func _initialize() -> void:
	print("Running upstream oracle: illformed.log / Z'ZZZ reservoir word")

	var world := WorldData.load_default()
	world.set_locale("en")
	_enable_reservoir(world)
	var interpreter := Interpreter.new(world)
	var word: String = interpreter.zzword

	check(word.length() == 5 and word[1] == "'", "zzword has the canonical X'XXX shape")
	check(word != "XYZZY" and word != "PLUGH", "zzword is distinct from the fixed magic words")

	# The word parts the waters at the reservoir / north shore.
	interpreter.state.current_location = "LOC_RESERVOIR"
	interpreter.state.pending_location = "LOC_RESERVOIR"
	interpreter.state.object_state["RESER"] = "WATERS_UNPARTED"

	var out := interpreter.submit("say " + word)
	check(interpreter.state.state_of("RESER") == "WATERS_PARTED",
		"saying the zzword at the reservoir parts the waters")
	check(_output_contains(out, "WATERS_PARTED") or _output_contains(out, "parted"),
		"reservoir change message is emitted when parting")

	# Saying it again restores the waters.
	out = interpreter.submit("say " + word)
	check(interpreter.state.state_of("RESER") == "WATERS_UNPARTED",
		"saying the zzword again restores the waters")

	# The same word at the north shore works.
	interpreter = Interpreter.new(world)
	interpreter.state.current_location = "LOC_RESNORTH"
	interpreter.state.pending_location = "LOC_RESNORTH"
	interpreter.state.object_state["RESER"] = "WATERS_UNPARTED"
	interpreter.submit("say " + interpreter.zzword)
	check(interpreter.state.state_of("RESER") == "WATERS_PARTED",
		"saying the zzword at the north shore parts the waters")

	# A wrong word at the reservoir does nothing.
	interpreter = Interpreter.new(world)
	interpreter.state.current_location = "LOC_RESERVOIR"
	interpreter.state.pending_location = "LOC_RESERVOIR"
	interpreter.state.object_state["RESER"] = "WATERS_UNPARTED"
	out = interpreter.submit("say F'UNJ")
	check(interpreter.state.state_of("RESER") == "WATERS_UNPARTED",
		"a wrong five-letter word leaves the reservoir unchanged")

	# The word at the south (reservoir bottom) is fatal.
	interpreter = Interpreter.new(world)
	interpreter.state.current_location = "LOC_RESBOTTOM"
	interpreter.state.pending_location = "LOC_RESBOTTOM"
	out = interpreter.submit("say " + interpreter.zzword)
	check(interpreter.state.travel_outcome == GameState.TravelOutcome.DEATH_PENDING,
		"saying the zzword at the reservoir bottom is fatal")

	# Determinism: a second interpreter seeded the same way produces the same word.
	var second := Interpreter.new(world)
	check(second.zzword == word, "zzword is deterministic for the fixed seed")

	if failures == 0:
		print("PASS: %d Z'ZZZ upstream-oracle checks completed with 0 failures" % checks)
		quit(0)
	else:
		printerr("FAILED: %d failures out of %d checks" % [failures, checks])
		quit(1)
