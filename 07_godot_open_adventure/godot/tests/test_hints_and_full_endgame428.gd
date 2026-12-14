# CAR-CORE-012: hint system (checkhints), novice instructions, and full
# end-to-end replay of codigo_fuente_open_adventure/tests/endgame428.log.
extends SceneTree

const UPSTREAM_LOG_RELATIVE := "../../codigo_fuente_open_adventure/tests/endgame428.log"

var checks := 0
var failures := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + label)


func _joined(output: Array[String]) -> String:
	return "\n".join(output)


func _initialize() -> void:
	print("Running CAR-CORE-012 hints, novice, and full endgame428.log replay...")

	var world := WorldData.load_default()
	world.set_locale("en")

	# --- Part A: checkhints (CAVE hint 0) and novice ----------------------
	var h := Interpreter.new(world)
	var pre_hint_score := h._score()
	var pre_hint_energy := h.state.lamp_energy
	h.submit("s")
	h.submit("s")
	h.submit("s") # arrives at LOC_GRATE (hint_lc[0] = 0)
	h.submit("look") # hint_lc[0] = 1
	h.submit("look") # hint_lc[0] = 2
	h.submit("look") # hint_lc[0] = 3
	var trigger := _joined(h.submit("look")) # hint_lc[0] = 4 -> triggers CAVE hint
	check(h.state.hint_pending == 0 and h.state.hint_stage == 1,
		"4 arrivals at locked LOC_GRATE without keys trigger CAVE hint")
	check(trigger.contains("Are you trying to get into the cave?"),
		"CAVE hint asks its source question")
	var cost_out := _joined(h.submit("yes"))
	check(h.state.hint_stage == 2 and cost_out.contains("cost you 2 points"),
		"answering yes reports HINT_COST (2 points) and WANT_HINT")
	var hint_out := _joined(h.submit("yes"))
	check(h.state.hint_pending == -1 and bool(h.state.hints_used.get(0, false)),
		"accepting hint marks hints_used[0] = true")
	check(hint_out.contains("grate is very solid"),
		"accepting hint prints the hint text")
	check(h._score() == pre_hint_score - 2,
		"accepting CAVE hint deducts 2 points from score")
	check(h.state.lamp_energy > pre_hint_energy,
		"accepting hint extends lamp_energy by WARNTIME * penalty")

	var nov := Interpreter.new(world)
	var base_nov_score := nov._score()
	nov.apply_instructions_answer("yes")
	check(nov.state.novice and nov.state.lamp_energy == 1000,
		"answering yes to instructions sets novice = true and lamp_energy = 1000")
	check(nov._score() == base_nov_score - 5,
		"novice flag deducts 5 points from score")

	# --- Part B: Full end-to-end replay of endgame428.log -----------------
	var e := Interpreter.new(world)
	var project_dir := ProjectSettings.globalize_path("res://")
	if not project_dir.ends_with("/"):
		project_dir += "/"
	var log_path := project_dir.path_join(UPSTREAM_LOG_RELATIVE)
	var log_text := FileAccess.get_file_as_string(log_path)
	check(not log_text.is_empty(), "endgame428.log is readable")

	var commands: Array[String] = []
	for line in log_text.split("\n", false):
		var trimmed := line.strip_edges()
		if trimmed.is_empty() or trimmed.begins_with("#"):
			continue
		if trimmed == "n" and commands.is_empty():
			continue
		commands.append(trimmed)

	check(commands.size() == 469,
		"endgame428.log contains 469 gameplay commands (got %d)" % commands.size())

	var last_output: Array[String] = []
	for i in range(commands.size()):
		var cmd := commands[i]
		last_output = e.submit(cmd)
		if i == 0:
			check(e.zzword == "H'CFL",
				"seed 1838473132 generates zzword H'CFL (got %s)" % e.zzword)

	var final_text := _joined(last_output)
	check(e.state.cave_closing and e.state.closed,
		"full replay naturally triggers cave_closing and closed repository")
	check(e.state.finished and e.state.bonus == e.BONUS_VICTORY,
		"full replay finishes with BONUS_VICTORY")
	check(final_text.contains(e.world.message("VICTORY_MESSAGE")),
		"final blast output contains VICTORY_MESSAGE")
	check(final_text.contains("You scored 428 out of a possible 430"),
		"final blast output reports 428 out of a possible 430")
	var detail := e._score_detail("endgame")
	check(int(detail["points"]) == 428 and int(detail["max_points"]) == 430,
		"full replay score_detail is 428/430 (got %d/%d)" % [int(detail["points"]), int(detail["max_points"])])

	if failures == 0:
		print("PASS: %d CAR-CORE-012 hints & full endgame428 checks completed with 0 failures" % checks)
		quit(0)
	else:
		printerr("FAILED: %d failures out of %d checks" % [failures, checks])
		quit(1)
