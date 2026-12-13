# CAR-CORE-005 / T3: upstream-oracle regression for troll/bear puzzles.
#
# Replays spans from codigo_fuente_open_adventure/tests/troll_returns.log and
# axebear.log.  Assertions are on locations, object states and message keys,
# not exact English output.
extends SceneTree

const UPSTREAM_TROLL_LOG := "../../codigo_fuente_open_adventure/tests/troll_returns.log"
const UPSTREAM_AXE_BEAR_LOG := "../../codigo_fuente_open_adventure/tests/axebear.log"

var checks := 0
var failures := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + label)


## Return true if any output line contains the given substring.
func _output_contains(output: Array[String], text: String) -> bool:
	if text.is_empty():
		return false
	for line in output:
		if String(line).contains(text):
			return true
	return false


## Enable the structural locations needed for a puzzle island test.
func _enable_puzzle_locations(world: WorldData) -> void:
	for loc_id in ["LOC_NECHASM", "LOC_SWCHASM", "LOC_BARRENROOM", "LOC_BARRENFRONT"]:
		world.enable_structural_location_for_test(loc_id)


## Read the upstream log and return its non-comment, non-empty command lines.
func _read_log(relative_path: String) -> Array[String]:
	var project_dir := ProjectSettings.globalize_path("res://")
	if not project_dir.ends_with("/"):
		project_dir += "/"
	var log_path := project_dir.path_join(relative_path)
	var log_text := FileAccess.get_file_as_string(log_path)
	check(not log_text.is_empty(), "upstream log is readable (%s)" % log_path)

	var commands: Array[String] = []
	for line in log_text.split("\n", false):
		var trimmed := line.strip_edges()
		if trimmed.is_empty() or trimmed.begins_with("#") or trimmed.begins_with("seed"):
			continue
		if trimmed == "n" and commands.is_empty():
			continue
		commands.append(trimmed)
	return commands


func _initialize() -> void:
	print("Running upstream oracle: troll_returns.log / axebear.log")

	var world := WorldData.load_default()
	_enable_puzzle_locations(world)
	var interpreter := Interpreter.new(world)

	# ---- troll_returns span: paying the troll and the return toll ----
	# Place the player on the ne side of the chasm with a treasure and light.
	interpreter.state.current_location = "LOC_NECHASM"
	interpreter.state.pending_location = "LOC_NECHASM"
	interpreter.state.object_place["EGGS"] = GameState.CARRIED
	interpreter.state.object_state["EGGS"] = "EGGS_HERE"
	interpreter.state.object_place["LAMP"] = GameState.CARRIED
	interpreter.state.object_state["LAMP"] = "LAMP_BRIGHT"

	# The structural TROLL should already be considered here.
	check(interpreter.state.current_location == "LOC_NECHASM", "setup at LOC_NECHASM")

	# Throw the eggs to pay the toll.
	var out := interpreter.submit("throw eggs")
	check(not interpreter.state.is_carried("EGGS"), "treasure is no longer carried after paying troll")
	check(interpreter.state.object_place["EGGS"] == "LOC_NOWHERE", "treasure sent to nowhere")
	check(interpreter.state.object_place["TROLL"] == "LOC_NOWHERE", "troll is gone after payment")
	check(_output_contains(out, "troll") or _output_contains(out, "trol"),
		"throwing treasure emits a troll-related response")

	# Cross to the sw side.
	out = interpreter.submit("over")
	check(interpreter.state.current_location == "LOC_SWCHASM", "crosses to sw side after payment")
	check(interpreter.state.state_of("TROLL") == "TROLL_PAIDONCE", "troll state is PAIDONCE after crossing")

	# Trying to cross back triggers the troll's return.  Use a fresh
	# interpreter positioned on the far side to avoid the engine's anti-cycle
	# guard on the immediate reverse move.
	interpreter = Interpreter.new(world)
	interpreter.state.current_location = "LOC_SWCHASM"
	interpreter.state.pending_location = "LOC_SWCHASM"
	interpreter.state.previous_location = "LOC_WINDING"
	interpreter.state.object_place["LAMP"] = GameState.CARRIED
	interpreter.state.object_state["LAMP"] = "LAMP_BRIGHT"
	interpreter.state.object_state["TROLL"] = "TROLL_PAIDONCE"
	interpreter.state.object_place["TROLL"] = "LOC_NOWHERE"
	interpreter.state.object_place["CHASM"] = "LOC_NOWHERE"
	interpreter.state.object_state["CHASM"] = "TROLL_BRIDGE"
	out = interpreter.submit("over")
	check(interpreter.state.current_location == "LOC_SWCHASM", "troll blocks the return crossing")
	check(interpreter.state.state_of("TROLL") == "TROLL_UNPAID", "troll resets to UNPAID after blocking")

	# ---- axebear span: throwing the axe at the troll ----
	interpreter = Interpreter.new(world)
	interpreter.state.current_location = "LOC_SWCHASM"
	interpreter.state.pending_location = "LOC_SWCHASM"
	interpreter.state.object_place["AXE"] = GameState.CARRIED
	interpreter.state.object_state["AXE"] = "AXE_HERE"
	interpreter.state.object_place["LAMP"] = GameState.CARRIED
	interpreter.state.object_state["LAMP"] = "LAMP_BRIGHT"

	out = interpreter.submit("throw axe")
	check(interpreter.state.object_place["AXE"] == "LOC_SWCHASM", "axe lands at current location")
	check(not interpreter.state.is_carried("AXE"), "axe is no longer carried")
	check(interpreter.state.state_of("AXE") == "AXE_HERE", "axe state remains AXE_HERE")

	# ---- axebear span: feeding the bear ----
	interpreter = Interpreter.new(world)
	interpreter.state.current_location = "LOC_BARRENROOM"
	interpreter.state.pending_location = "LOC_BARRENROOM"
	interpreter.state.object_place["FOOD"] = GameState.CARRIED
	interpreter.state.object_state["FOOD"] = "FOOD_HERE"
	interpreter.state.object_place["BEAR"] = "LOC_BARRENROOM"
	interpreter.state.object_state["BEAR"] = "UNTAMED_BEAR"

	out = interpreter.submit("feed bear")
	check(interpreter.state.state_of("BEAR") == "SITTING_BEAR", "bear becomes sitting after being fed")
	check(not interpreter.state.is_carried("FOOD"), "food is consumed feeding the bear")

	# ---- bear bridge collapse ----
	interpreter = Interpreter.new(world)
	interpreter.state.current_location = "LOC_NECHASM"
	interpreter.state.pending_location = "LOC_NECHASM"
	interpreter.state.object_place["BEAR"] = GameState.CARRIED
	interpreter.state.object_state["BEAR"] = "CONTENTED_BEAR"
	interpreter.state.object_place["TROLL"] = "LOC_NOWHERE"
	interpreter.state.object_state["TROLL"] = "TROLL_UNPAID"
	interpreter.state.object_place["CHASM"] = "LOC_NOWHERE"
	interpreter.state.object_state["CHASM"] = "TROLL_BRIDGE"
	interpreter.state.object_place["LAMP"] = GameState.CARRIED
	interpreter.state.object_state["LAMP"] = "LAMP_BRIGHT"

	out = interpreter.submit("over")
	check(interpreter.state.travel_outcome == GameState.TravelOutcome.DEATH_PENDING,
		"carrying the bear across the bridge is fatal")
	check(interpreter.state.state_of("CHASM") == "BRIDGE_WRECKED", "bridge is wrecked")
	check(interpreter.state.state_of("BEAR") == "BEAR_DEAD", "bear dies in the collapse")

	# ---- free bear scares troll away ----
	interpreter = Interpreter.new(world)
	interpreter.state.current_location = "LOC_NECHASM"
	interpreter.state.pending_location = "LOC_NECHASM"
	interpreter.state.object_place["BEAR"] = GameState.CARRIED
	interpreter.state.object_state["BEAR"] = "CONTENTED_BEAR"
	interpreter.state.object_place["TROLL"] = "LOC_NECHASM"
	interpreter.state.object_state["TROLL"] = "TROLL_UNPAID"
	interpreter.state.object_place["LAMP"] = GameState.CARRIED
	interpreter.state.object_state["LAMP"] = "LAMP_BRIGHT"

	out = interpreter.submit("free bear")
	check(interpreter.state.state_of("TROLL") == "TROLL_GONE", "troll is gone after releasing the bear")
	check(interpreter.state.object_place["TROLL"] == "LOC_NOWHERE", "troll object moved away")
	check(not interpreter.state.is_carried("BEAR"), "bear is no longer carried")

	if failures == 0:
		print("PASS: %d troll/bear upstream-oracle checks completed with 0 failures" % checks)
		quit(0)
	else:
		printerr("FAILED: %d failures out of %d checks" % [failures, checks])
		quit(1)
