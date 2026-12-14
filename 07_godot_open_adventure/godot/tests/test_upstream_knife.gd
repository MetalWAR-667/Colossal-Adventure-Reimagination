# CAR-CORE-006 / T4: upstream oracle regression based on knife.log.
#
# Verifies that a thrown dwarf knife on the ground (knfloc) vanishes when the
# player tries to take it, and that the KNIVES_VANISH message can be issued
# repeatedly as knives are thrown and re-encountered.
extends SceneTree

const UPSTREAM_LOG_RELATIVE := "../../codigo_fuente_open_adventure/tests/knife.log"

var checks := 0
var failures := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + label)


func _initialize() -> void:
	print("Running upstream oracle: knife.log")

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

	# Place the player in a deep room with a thrown knife on the ground.
	interpreter.state.current_location = "LOC_KINGHALL"
	interpreter.state.pending_location = "LOC_KINGHALL"
	interpreter.state.travel_outcome = GameState.TravelOutcome.IDLE
	interpreter.state.object_place["LAMP"] = GameState.CARRIED
	interpreter.state.set_state("LAMP", "LAMP_BRIGHT")
	interpreter.state.knfloc = "LOC_KINGHALL"

	# First "take knife": the knife is here but vanishes instead of being picked up.
	var lines := interpreter.submit("TAKE KNIFE")
	check(_output_has(lines, "vanish") or _output_has(lines, "Vanish") or _output_has(lines, "desvanecen"),
		"taking a thrown knife issues KNIVES_VANISH")
	check(interpreter.state.knfloc == "LOC_NOWHERE",
		"knfloc resets after the knife vanishes")
	check(not interpreter.state.is_carried("KNIFE"),
		"knife is not carried after vanishing")

	# Move away and back; a second knife thrown in the same room can vanish again.
	interpreter.state.object_place["SNAKE"] = "LOC_KINGHALL"
	interpreter.state.set_state("SNAKE", "SNAKE_CHASED")
	interpreter.submit("SOUTH")
	interpreter.submit("NORTH")
	interpreter.state.knfloc = "LOC_KINGHALL"
	lines = interpreter.submit("TAKE KNIFE")
	check(_output_has(lines, "vanish") or _output_has(lines, "Vanish") or _output_has(lines, "desvanecen"),
		"second take knife also issues KNIVES_VANISH")

	if failures == 0:
		print("PASS: %d knife upstream-oracle checks completed with 0 failures" % checks)
		quit(0)
	else:
		printerr("FAILED: %d failures out of %d checks" % [failures, checks])
		quit(1)


func _output_has(output: Array[String], text: String) -> bool:
	for line in output:
		if String(line).contains(text):
			return true
	return false
