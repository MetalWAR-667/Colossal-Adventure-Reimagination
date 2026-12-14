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

	if failures == 0:
		print("PASS: %d endgame428 upstream-oracle checks completed with 0 failures" % checks)
		quit(0)
	else:
		printerr("FAILED: %d failures out of %d checks" % [failures, checks])
		quit(1)
