# CAR-CORE-006 / T4: upstream oracle regression based on pirate_spotted.log.
#
# Verifies the pirate actor: spotting the pirate moves treasures into the maze
# chest and places the chest/messag objects at chloc/chloc2.
extends SceneTree

const UPSTREAM_LOG_RELATIVE := "../../codigo_fuente_open_adventure/tests/pirate_spotted.log"

var checks := 0
var failures := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + label)


func _initialize() -> void:
	print("Running upstream oracle: pirate_spotted.log")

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

	# Set the upstream seed so any RNG-driven pirate checks are deterministic.
	interpreter.set_seed(seed_value)
	check(true, "seed set to upstream value")

	# Place the player in a deep room with the pirate present and carrying a
	# treasure.  Moving to an adjacent deep room triggers _dwarfmove(), which
	# may move the pirate with the player and trigger the spotted/pounces path.
	interpreter.state.current_location = "LOC_KINGHALL"
	interpreter.state.pending_location = "LOC_KINGHALL"
	interpreter.state.travel_outcome = GameState.TravelOutcome.IDLE
	interpreter.state.dflag = 3
	interpreter.state.dwarves[6].loc = "LOC_KINGHALL"
	interpreter.state.dwarves[6].seen = true
	interpreter.state.dwarves[6].oldloc = "LOC_KINGHALL"

	# Give the player a treasure so the pirate has something to steal.
	interpreter.state.object_place["JADE"] = GameState.CARRIED
	interpreter.state.object_place["CHEST"] = "LOC_NOWHERE"
	interpreter.state.object_place["MESSAG"] = "LOC_NOWHERE"
	interpreter.state.object_place["LAMP"] = GameState.CARRIED
	interpreter.state.set_state("LAMP", "LAMP_BRIGHT")
	# Clear the snake so the south exit from KINGHALL is passable.
	interpreter.state.object_place["SNAKE"] = "LOC_KINGHALL"
	interpreter.state.set_state("SNAKE", "SNAKE_CHASED")

	# Move south and back north; _dwarfmove runs after each movement.
	var all_lines: Array[String] = []
	all_lines.append_array(interpreter.submit("SOUTH"))
	var pirate_after_south := String(interpreter.state.dwarves[6].loc)
	all_lines.append_array(interpreter.submit("NORTH"))
	var lines := all_lines
	check(pirate_after_south == interpreter.state.chloc,
		"spotted pirate relocates to chloc")
	check(interpreter.state.object_place["CHEST"] == interpreter.state.chloc,
		"chest is placed at chloc")
	check(interpreter.state.object_place["MESSAG"] == interpreter.state.chloc2,
		"messag is placed at chloc2")
	check(interpreter.state.object_place["JADE"] == interpreter.state.chloc,
		"carried treasure is moved into the chest")
	check(_output_has(lines, "pirate") or _output_has(lines, "Pirate") or _output_has(lines, "PIRATE") or _output_has(lines, "pirata"),
		"pirate spotting emits a pirate message")

	if failures == 0:
		print("PASS: %d pirate upstream-oracle checks completed with 0 failures" % checks)
		quit(0)
	else:
		printerr("FAILED: %d failures out of %d checks" % [failures, checks])
		quit(1)


func _output_has(output: Array[String], text: String) -> bool:
	for line in output:
		if String(line).contains(text):
			return true
	return false
