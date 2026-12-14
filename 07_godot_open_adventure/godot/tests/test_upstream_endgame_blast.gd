# CAR-CORE-009 / T4: upstream-oracle regression for the BLAST endgame.
#
# Replays the relevant span of codigo_fuente_open_adventure/tests/endgame428.log
# (seed 1838473132): once the cave has closed the player moves between LOC_NE
# and LOC_SW of the repository, carries the dynamite rod to the far end, and
# detonates it.  Assertions cover the three blast outcomes (splatter/defeat/
# victory), the REQUIRES_DYNAMITE gate, and the 428-point final score.
extends SceneTree

var checks := 0
var failures := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + label)


func _output_contains(output: Array[String], text: String) -> bool:
	for line in output:
		if String(line).contains(text):
			return true
	return false


func _closed_interpreter() -> Interpreter:
	var world := WorldData.load_default()
	var interpreter := Interpreter.new(world)
	interpreter.set_seed(1838473132)
	interpreter.state.closed = true
	return interpreter


func _full_win(interpreter: Interpreter) -> void:
	# Deposit all 20 treasures in the building and mark them found.
	for oid in interpreter.world.structural_catalog.get_object_ids():
		if interpreter._is_treasure(oid):
			interpreter.state.found_objects[oid] = true
			interpreter.state.object_place[oid] = "LOC_BUILDING"
	interpreter.state.dflag = 2
	interpreter.state.cave_closing = true
	interpreter.state.closed = true
	interpreter.state.bonus = interpreter.BONUS_VICTORY
	interpreter.state.object_place["MAGAZINE"] = "LOC_WITTSEND"
	interpreter.state.trnluz = 2
	interpreter.state.turn = 467


func _initialize() -> void:
	print("Running upstream oracle: endgame428.log (BLAST endgame)")

	# --- REQUIRES_DYNAMITE gate -------------------------------------------
	var e := _closed_interpreter()
	e.state.closed = false
	e.state.current_location = "LOC_NE"
	e.state.pending_location = "LOC_NE"
	var out := e.submit("blast")
	check(_output_contains(out, e.world.message("REQUIRES_DYNAMITE")),
		"blasting before the cave closes demands dynamite")

	# --- splatter: the rod is here with the player -----------------------
	e = _closed_interpreter()
	e._put_object("ROD2", "LOC_SW", "STATE_FOUND")
	e.state.current_location = "LOC_SW"
	e.state.pending_location = "LOC_SW"
	out = e.submit("blast")
	check(e.state.bonus == e.BONUS_SPLATTER, "detonating the rod here splatters")
	check(_output_contains(out, e.world.message("SPLATTER_MESSAGE")),
		"the splatter outcome is reported")
	check(e.state.finished, "a splatter ends the game")

	# --- defeat: the rod is at LOC_SW but the player is at LOC_NE ---------
	e = _closed_interpreter()
	e._put_object("ROD2", "LOC_SW", "STATE_FOUND")
	e.state.current_location = "LOC_NE"
	e.state.pending_location = "LOC_NE"
	out = e.submit("blast")
	check(e.state.bonus == e.BONUS_DEFEAT, "detonating from the ne end is defeat")
	check(_output_contains(out, e.world.message("DEFEAT_MESSAGE")),
		"the defeat outcome is reported")

	# --- victory: the rod is at LOC_NE but the player is at LOC_SW --------
	e = _closed_interpreter()
	e._put_object("ROD2", "LOC_NE", "STATE_FOUND")
	e.state.current_location = "LOC_SW"
	e.state.pending_location = "LOC_SW"
	out = e.submit("blast")
	check(e.state.bonus == e.BONUS_VICTORY, "detonating from the sw end is victory")
	check(_output_contains(out, e.world.message("VICTORY_MESSAGE")),
		"the victory outcome is reported")

	# --- the 428-point walkthrough score ----------------------------------
	e = _closed_interpreter()
	_full_win(e)
	var detail := e._score_detail("endgame")
	check(int(detail["points"]) == 428, "the full victory scores 428 points")
	check(int(detail["max_points"]) == 430, "the maximum possible score is 430")

	# --- VASE_BROKEN in building does not score full deposit bonus --------
	var vase_broken := _closed_interpreter()
	vase_broken._ensure_structural_object("VASE")
	vase_broken._mark_found("VASE")
	vase_broken.state.object_place["VASE"] = "LOC_BUILDING"
	vase_broken.state.set_state("VASE", "VASE_BROKEN")
	var broken_score := vase_broken._score()
	vase_broken.state.set_state("VASE", "VASE_RESTING")
	check(vase_broken._score() == broken_score + 14,
		"VASE_BROKEN in building does not earn the k-2 deposit bonus")

	# --- closecheck -> panic -> repository -> playable endgame428 flow ----
	var flow := Interpreter.new(WorldData.load_default())
	flow.world.set_locale("en")
	flow.set_seed(1838473132)
	flow.state.tally = 0
	flow.state.clock1 = 1
	flow.state.current_location = "LOC_PLOVER"
	flow.state.pending_location = "LOC_PLOVER"
	var close_warn := flow.submit("look")
	check(flow.state.cave_closing, "closecheck triggers cave_closing when clock1 reaches 0")
	check(_output_contains(close_warn, flow.world.message("CAVE_CLOSING")),
		"closecheck prints CAVE_CLOSING warning")
	check(flow.state.state_of("GRATE") == "GRATE_CLOSED",
		"cave closing locks the steel grate")
	check(flow.state.state_of("FISSURE") == "UNBRIDGED",
		"cave closing drops the crystal bridge")
	check(flow.state.dwarves[1]["loc"] == "LOC_NOWHERE",
		"cave closing removes dwarves")

	# Panic guards during cave_closing
	flow.state.object_place["KEYS"] = GameState.CARRIED
	flow.state.current_location = "LOC_BELOWGRATE"
	flow.state.pending_location = "LOC_BELOWGRATE"
	var panic_grate := flow.submit("unlock grate")
	check(flow.state.panic and flow.state.clock2 == GameState.PANICTIME,
		"unlocking grate during closing triggers panic and sets clock2 to PANICTIME")
	check(_output_contains(panic_grate, flow.world.message("EXIT_CLOSED")),
		"unlocking grate during closing reports EXIT_CLOSED")
	check(flow.state.state_of("GRATE") == "GRATE_CLOSED",
		"grate stays closed during closing")

	flow.state.current_location = "LOC_GRATE"
	flow.state.pending_location = "LOC_GRATE"
	var panic_out := flow.submit("n")
	check(_output_contains(panic_out, flow.world.message("EXIT_CLOSED")),
		"moving outside during closing reports EXIT_CLOSED")
	check(flow.state.current_location == "LOC_GRATE",
		"moving outside during closing is blocked")

	flow.state.current_location = "LOC_EASTBANK"
	flow.state.pending_location = "LOC_EASTBANK"
	flow.state.object_place["ROD"] = GameState.CARRIED
	flow.submit("wave rod")
	check(flow.state.state_of("FISSURE") == "UNBRIDGED",
		"waving rod during closing cannot bridge the fissure")

	# Exhaust clock2 to enter repository
	flow.state.clock2 = 1
	var repo_out := flow.submit("look")
	check(flow.state.closed and flow.state.current_location == "LOC_NE",
		"clock2 reaching 0 closes cave and moves player to LOC_NE")
	check(_output_contains(repo_out, flow.world.message("CAVE_CLOSED")),
		"definitive closure prints CAVE_CLOSED")
	check(flow.state.object_place.get("ROD", "") == "LOC_NE" and flow.state.object_place.get("ROD2", "") == "LOC_SW",
		"repository places ROD at LOC_NE and ROD2 at LOC_SW")

	# Real command sequence from endgame428.log without _put_object shortcuts
	flow.submit("sw")
	check(flow.state.current_location == "LOC_SW", "sw moves to LOC_SW")
	flow.submit("take rod")
	check(flow.state.is_carried("ROD2") and not flow.state.is_carried("ROD"),
		"take rod at LOC_SW picks up ROD2 (dynamite) rather than ROD")
	flow.submit("ne")
	check(flow.state.current_location == "LOC_NE", "ne moves back to LOC_NE")
	flow.submit("drop rod")
	check(flow.state.object_place.get("ROD2", "") == "LOC_NE" and not flow.state.is_carried("ROD2"),
		"drop rod at LOC_NE drops ROD2")
	flow.submit("sw")
	var blast_out := flow.submit("blast")
	check(flow.state.bonus == flow.BONUS_VICTORY and flow.state.finished,
		"blast from LOC_SW with ROD2 at LOC_NE wins the game")
	check(_output_contains(blast_out, flow.world.message("VICTORY_MESSAGE")),
		"real endgame flow prints VICTORY_MESSAGE")
	check(_output_contains(blast_out, "out of a possible"),
		"real endgame flow prints TOTAL_SCORE summary")

	# --- turn thresholds --------------------------------------------------
	var th := Interpreter.new(WorldData.load_default())
	th.world.set_locale("en")
	th.state.turn = 350
	var th_out := th.submit("look")
	check(th.state.trnluz == 2 and _output_contains(th_out, "350 turns"),
		"exceeding 350 turns applies trnluz penalty and message")

	# --- discovery in _describe_current + bigwords ------------------------
	var bw := Interpreter.new(WorldData.load_default())
	var initial_tally := bw.state.tally
	bw.state.object_place["LAMP"] = GameState.CARRIED
	bw.state.set_state("LAMP", "LAMP_BRIGHT")
	bw.state.current_location = "LOC_GIANTROOM"
	bw.state.pending_location = "LOC_GIANTROOM"
	bw.submit("look")
	check(bw.state.seenbigwords and bw.state.tally == initial_tally - 1,
		"describing Giant Room with light marks EGGS found and sets seenbigwords")
	bw.submit("fee")
	bw.submit("look")
	var after_look := bw.submit("fie")
	check(_output_contains(after_look, bw.world.message("NOTHING_HAPPENS")),
		"interleaving another command resets bigword state before FIE")
	bw.submit("fee")
	var broken_seq := bw.submit("foe")
	check(_output_contains(broken_seq, bw.world.message("START_OVER")),
		"wrong consecutive bigword warns START_OVER when seenbigwords is set")
	bw.state.object_place["EGGS"] = "LOC_BUILDING"
	bw.submit("fee")
	bw.submit("fie")
	bw.submit("foe")
	bw.submit("foo")
	check(bw.state.object_place.get("EGGS", "") == "LOC_GIANTROOM",
		"consecutive FEE FIE FOE FOO returns EGGS to LOC_GIANTROOM")

	if failures == 0:
		print("PASS: %d endgame428 upstream-oracle checks completed with 0 failures" % checks)
		quit(0)
	else:
		printerr("FAILED: %d failures out of %d checks" % [failures, checks])
		quit(1)
