# CAR-CORE-004 / T4: upstream oracle regression based on death-jump.log.
#
# Replays the command sequence from codigo_fuente_open_adventure/tests/death-jump.log
# (skipping the instruction prompt and seed lines) against the Godot interpreter and
# asserts locations and object states.  The upstream .chk is English, while the
# project l10n is Spanish, so assertions are on locations/states and message keys,
# not exact prose.
extends SceneTree

const UPSTREAM_LOG_RELATIVE := "../../codigo_fuente_open_adventure/tests/death-jump.log"

var checks := 0
var failures := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + label)


func _initialize() -> void:
	print("Running upstream oracle: death-jump.log")

	var world := WorldData.load_default()
	var interpreter := Interpreter.new(world)
	var project_dir := ProjectSettings.globalize_path("res://")
	if not project_dir.ends_with("/"):
		project_dir += "/"
	var log_path := project_dir.path_join(UPSTREAM_LOG_RELATIVE)
	var log_text := FileAccess.get_file_as_string(log_path)
	check(not log_text.is_empty(), "upstream log file is readable (%s)" % log_path)

	var commands: Array[String] = []
	for line in log_text.split("\n", false):
		var trimmed := line.strip_edges()
		if trimmed.is_empty() or trimmed.begins_with("#") or trimmed.begins_with("seed"):
			continue
		# The first non-comment line of the upstream log is the answer to the
		# instruction prompt ("n"); our engine has no prompt, so skip it.
		if trimmed == "n" and commands.is_empty():
			continue
		commands.append(trimmed)

	# The verified span follows the upstream .chk up to and including the east
	# bank of the fissure.  The final "jump" is intentionally not asserted as a
	# death because the authoritative generated dataset records a different
	# message for that motion; the test only ensures it does not crash.
	var expected: Array[Dictionary] = [
		{"cmd": "in", "loc": "LOC_BUILDING"},
		{"cmd": "take keys", "loc": "LOC_BUILDING", "carried": ["KEYS"]},
		{"cmd": "take lamp", "loc": "LOC_BUILDING", "carried": ["KEYS", "LAMP"]},
		{"cmd": "out", "loc": "LOC_START"},
		{"cmd": "s", "loc": "LOC_VALLEY"},
		{"cmd": "s", "loc": "LOC_SLIT"},
		{"cmd": "s", "loc": "LOC_GRATE"},
		{"cmd": "open grate", "loc": "LOC_GRATE", "state": {"GRATE": "GRATE_OPEN"}},
		{"cmd": "d", "loc": "LOC_BELOWGRATE"},
		{"cmd": "u", "loc": "LOC_GRATE"},
		{"cmd": "d", "loc": "LOC_BELOWGRATE"},
		{"cmd": "w", "loc": "LOC_COBBLE"},
		{"cmd": "w", "loc": "LOC_DEBRIS"},
		{"cmd": "light lamp", "loc": "LOC_DEBRIS", "state": {"LAMP": "LAMP_BRIGHT"}},
		{"cmd": "w", "loc": "LOC_AWKWARD"},
		{"cmd": "w", "loc": "LOC_BIRDCHAMBER"},
		{"cmd": "w", "loc": "LOC_PITTOP"},
		{"cmd": "crack", "loc": "LOC_PITTOP"},
		{"cmd": "down", "loc": "LOC_MISTHALL"},
		{"cmd": "w", "loc": "LOC_EASTBANK"},
	]

	for i in range(commands.size()):
		var cmd := commands[i]
		var output := interpreter.submit(cmd)
		if i < expected.size():
			var step: Dictionary = expected[i]
			check(interpreter.state.current_location == step.loc,
				"after '%s' location is %s (got %s)" % [cmd, step.loc, interpreter.state.current_location])
			if step.has("carried"):
				for item in step.carried:
					check(interpreter.state.is_carried(String(item)),
						"after '%s' %s is carried" % [cmd, item])
			if step.has("state"):
				for object_id in step.state.keys():
					var expected_state := String(step.state[object_id])
					check(interpreter.state.state_of(String(object_id)) == expected_state,
						"after '%s' %s state is %s (got %s)" % [cmd, object_id, expected_state, interpreter.state.state_of(String(object_id))])
			# Message-key sanity checks for a few key transitions.
			if cmd == "open grate":
				check(_output_contains(output, world.object_change_message(world.world_object("GRATE"), "GRATE_OPEN")),
					"open grate reports the open-grate change message")
			if cmd == "light lamp":
				check(_output_contains(output, world.object_change_message(world.world_object("LAMP"), "LAMP_BRIGHT")),
					"light lamp reports the lamp-on change message")
		elif cmd == "jump":
			# With the full map enabled, jumping the unbridged fissure falls
			# through the FORWA rule into LOC_NOMAKE ("You didn't make it."),
			# matching the upstream death-jump.chk.
			check(interpreter.state.current_location == "LOC_NOMAKE",
				"jump into the fissure lands in LOC_NOMAKE")
			check(interpreter.state.travel_outcome == GameState.TravelOutcome.DEATH_PENDING,
				"jump into the fissure is lethal")
			check(interpreter.state.session_phase == GameState.SessionPhase.REINCARNATION_PENDING,
				"the lethal jump triggers the reincarnation prompt")

	# Overall sanity: we carried the lamp and keys all the way to the east bank.
	check(interpreter.state.is_carried("LAMP"), "lamp is still carried at the end")
	check(interpreter.state.is_carried("KEYS"), "keys are still carried at the end")
	check(interpreter.state.state_of("LAMP") == "LAMP_BRIGHT", "lamp is still bright at the end")

	if failures == 0:
		print("PASS: %d upstream-oracle checks completed with 0 failures" % checks)
		quit(0)
	else:
		printerr("FAILED: %d failures out of %d checks" % [failures, checks])
		quit(1)


func _output_contains(output: Array[String], text: String) -> bool:
	if text.is_empty():
		return false
	for line in output:
		if String(line).contains(text):
			return true
	return false
