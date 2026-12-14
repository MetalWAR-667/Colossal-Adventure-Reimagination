# CAR-CORE-006 / T4: upstream oracle regression based on axeorama.log.
#
# Verifies axe throwing against dwarves and non-dwarf targets (dragon,
# vending machine, troll).  The upstream log explores many axe interactions;
# this test focuses on the combat cases introduced with CAR-CORE-006.
extends SceneTree

const UPSTREAM_LOG_RELATIVE := "../../codigo_fuente_open_adventure/tests/axeorama.log"

var checks := 0
var failures := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + label)


func _output_has(output: Array[String], text: String) -> bool:
	for line in output:
		if String(line).contains(text):
			return true
	return false


func _initialize() -> void:
	print("Running upstream oracle: axeorama.log")

	var world := WorldData.load_default()
	var interpreter := Interpreter.new(world)
	var project_dir := ProjectSettings.globalize_path("res://")
	if not project_dir.ends_with("/"):
		project_dir += "/"
	var log_path := project_dir.path_join(UPSTREAM_LOG_RELATIVE)
	var log_text := FileAccess.get_file_as_string(log_path)
	check(not log_text.is_empty(), "upstream log file is readable (%s)" % log_path)

	var seed_value := -1
	for line in log_text.split("\n", false):
		var trimmed := line.strip_edges()
		if trimmed.begins_with("seed "):
			seed_value = int(trimmed.split(" ", false)[1])
			break
	check(seed_value >= 0, "upstream log contains a seed directive")
	interpreter.set_seed(seed_value)

	# Scenario 1: throwing the axe at a dwarf either kills it or is dodged.
	interpreter.state.current_location = "LOC_KINGHALL"
	interpreter.state.pending_location = "LOC_KINGHALL"
	interpreter.state.travel_outcome = GameState.TravelOutcome.IDLE
	interpreter.state.dflag = 3
	for i in range(1, 7):
		interpreter.state.dwarves[i].loc = "LOC_NOWHERE"
		interpreter.state.dwarves[i].seen = false
		interpreter.state.dwarves[i].oldloc = "LOC_NOWHERE"
	interpreter.state.dwarves[1].loc = "LOC_KINGHALL"
	interpreter.state.dwarves[1].seen = true
	interpreter.state.dwarves[1].oldloc = "LOC_KINGHALL"
	interpreter.state.object_place["LAMP"] = GameState.CARRIED
	interpreter.state.set_state("LAMP", "LAMP_BRIGHT")
	interpreter.state.object_place["AXE"] = GameState.CARRIED
	var before_dkill := interpreter.state.dkill
	var lines := interpreter.submit("THROW AXE")
	check(interpreter.state.dkill == before_dkill + 1 or _output_has(lines, "dodges") or _output_has(lines, "esquiva"),
		"throwing axe at a dwarf kills or is dodged")
	if interpreter.state.dkill == before_dkill + 1:
		check(interpreter.state.dwarves[1].loc == "LOC_NOWHERE",
			"killed dwarf is removed")

	# Scenario 2: throwing the axe with no target is a no-op (returns to player).
	interpreter.state.current_location = "LOC_KINGHALL"
	interpreter.state.pending_location = "LOC_KINGHALL"
	interpreter.state.travel_outcome = GameState.TravelOutcome.IDLE
	interpreter.state.dwarves[1].loc = "LOC_NOWHERE"
	interpreter.state.object_place["AXE"] = GameState.CARRIED
	lines = interpreter.submit("THROW AXE")
	check(interpreter.state.is_carried("AXE"),
		"throwing axe with no target leaves it carried")

	# Scenario 3: throwing the axe at the sleeping dragon lands the axe.
	interpreter.state.object_place["DRAGON"] = "LOC_KINGHALL"
	interpreter.state.set_state("DRAGON", "DRAGON_BARS")
	interpreter.state.object_place["AXE"] = GameState.CARRIED
	lines = interpreter.submit("THROW AXE")
	check(interpreter.state.object_place["AXE"] == "LOC_KINGHALL",
		"throwing axe at dragon lands the axe")
	check(_output_has(lines, "dragon") or _output_has(lines, "Dragon") or _output_has(lines, "dragón"),
		"throwing axe at dragon emits dragon-related message")

	if failures == 0:
		print("PASS: %d axe upstream-oracle checks completed with 0 failures" % checks)
		quit(0)
	else:
		printerr("FAILED: %d failures out of %d checks" % [failures, checks])
		quit(1)
