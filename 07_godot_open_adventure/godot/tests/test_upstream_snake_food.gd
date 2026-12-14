# CAR-CORE-007 / T3: first full upstream .log replay through bird and snake.
#
# Replays codigo_fuente_open_adventure/tests/snake_food.log (seed 1951269982),
# which walks CH_01-CH_04 and ends with the snake devouring the carried bird.
# The upstream executable starts by asking for instructions, so the first "n"
# is an answer rather than a movement; this reconstruction starts the player
# directly at LOC_START, therefore the instruction prompt is skipped.
extends SceneTree

const UPSTREAM_LOG_RELATIVE := "../../codigo_fuente_open_adventure/tests/snake_food.log"

var checks := 0
var failures := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + label)


func _initialize() -> void:
	print("Running upstream oracle: snake_food.log")

	var world := WorldData.load_default()
	var interpreter := Interpreter.new(world)
	var project_dir := ProjectSettings.globalize_path("res://")
	if not project_dir.ends_with("/"):
		project_dir += "/"
	var log_path := project_dir.path_join(UPSTREAM_LOG_RELATIVE)
	var log_text := FileAccess.get_file_as_string(log_path)
	check(not log_text.is_empty(), "upstream log file is readable (%s)" % log_path)

	var seed_value := -1
	var commands: Array[String] = []
	for line in log_text.split("\n", false):
		var trimmed := line.strip_edges()
		if trimmed.is_empty() or trimmed.begins_with("#"):
			continue
		if trimmed.begins_with("seed "):
			seed_value = int(trimmed.split(" ", false)[1])
			continue
		commands.append(trimmed)

	check(seed_value >= 0, "upstream log contains a seed directive")
	interpreter.set_seed(seed_value)

	# Skip the instruction-answer "n"; the reconstruction has no instructions prompt.
	var skip_first_n := commands.size() > 0 and commands[0] == "n"
	var start_index := 1 if skip_first_n else 0
	check(skip_first_n, "first command is the instruction-decline 'n'")

	# Replay the full command sequence and spot-check key locations against the .chk.
	var feed_snake_output: Array[String] = []
	var last_output: Array[String] = []
	var expected_locations := {
		"in": "LOC_BUILDING",
		"out": "LOC_START",
		"down": "LOC_VALLEY",
		"open": "LOC_GRATE",
		"west": "LOC_COBBLE",
	}
	var seen_commands := {}
	for i in range(start_index, commands.size()):
		var cmd := commands[i]
		last_output = interpreter.submit(cmd)
		if not seen_commands.has(cmd) and expected_locations.has(cmd):
			check(interpreter.state.current_location == expected_locations[cmd],
				"after '%s' location is %s (got %s)" % [cmd, expected_locations[cmd], interpreter.state.current_location])
			seen_commands[cmd] = true
		if cmd == "feed snake":
			feed_snake_output = last_output

	# Final state assertions against snake_food.chk.
	check(interpreter.state.current_location == "LOC_KINGHALL",
		"final location is LOC_KINGHALL")
	check(interpreter.state.state_of("SNAKE") == "SNAKE_BLOCKS",
		"snake state remains SNAKE_BLOCKS after feed snake")
	check(interpreter.state.is_here("SNAKE"),
		"snake is still present in LOC_KINGHALL after feed snake")
	check(not interpreter.state.is_carried("BIRD"),
		"bird is no longer carried after feed snake")
	check(interpreter.state.is_carried("KEYS") and interpreter.state.is_carried("LAMP") and interpreter.state.is_carried("CAGE"),
		"keys, lamp and cage remain carried at the end")
	check(_output_has(feed_snake_output, "devoured") or _output_has(feed_snake_output, "devorado") or _output_has(feed_snake_output, "devorar"),
		"feed snake emits the bird-devoured message")

	var expected_final_inventory := ["CAGE", "KEYS", "LAMP"]
	var carried := interpreter.state.carried_objects()
	for item in expected_final_inventory:
		check(item in carried, "%s is carried at the end" % item)

	if failures == 0:
		print("PASS: %d snake_food upstream-oracle checks completed with 0 failures" % checks)
		quit(0)
	else:
		printerr("FAILED: %d failures out of %d checks" % [failures, checks])
		quit(1)


func _output_has(output: Array[String], text: String) -> bool:
	for line in output:
		if String(line).contains(text):
			return true
	return false
