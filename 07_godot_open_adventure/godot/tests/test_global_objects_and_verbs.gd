# CAR-CORE-010: global object presentation, inventory limit, and basic verbs.
extends SceneTree

var checks := 0
var failures := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + label)


func _joined(output: Array[String]) -> String:
	return "\n".join(output)


func _new_interp() -> Interpreter:
	var w := WorldData.load_default()
	var e := Interpreter.new(w)
	e.set_seed(1838473132)
	return e


func _initialize() -> void:
	print("Running CAR-CORE-010 global objects and basic verbs tests...")

	# --- 1. Global object presentation in _describe_current ---------------
	var e := _new_interp()
	e.state.current_location = "LOC_COBBLE"
	e.state.pending_location = "LOC_COBBLE"
	var cobble_desc := _joined(e.submit("look"))
	check(cobble_desc.contains(e.world.structural_object_description("CAGE", "")),
		"LOC_COBBLE describes the structural CAGE object")

	e.state.object_place["LAMP"] = GameState.CARRIED
	e.state.set_state("LAMP", "LAMP_BRIGHT")
	e.state.current_location = "LOC_NUGGET"
	e.state.pending_location = "LOC_NUGGET"
	var nugget_desc := _joined(e.submit("look"))
	check(nugget_desc.contains(e.world.structural_object_description("NUGGET", "")),
		"LOC_NUGGET with light describes NUGGET")

	e.state.current_location = "LOC_PITTOP"
	e.state.pending_location = "LOC_PITTOP"
	var steps_desc := _joined(e.submit("look"))
	check(steps_desc.contains(e.world.structural_object_description("STEPS", "STEPS_DOWN")),
		"LOC_PITTOP without NUGGET describes STEPS_DOWN")
	e.state.object_place["NUGGET"] = GameState.CARRIED
	var steps_hidden := _joined(e.submit("look"))
	check(not steps_hidden.contains(e.world.structural_object_description("STEPS", "STEPS_DOWN")),
		"LOC_PITTOP while carrying NUGGET hides STEPS")

	# Closed repository hides stashed objects but shows GRATE
	e._setup_repository()
	e.state.closed = true
	e.submit("sw")
	var sw_desc := _joined(e.submit("look"))
	check(sw_desc.contains("reja está cerrada"),
		"closed repository LOC_SW describes GRATE")
	check(not sw_desc.contains(e.world.structural_object_description("ROD2", "")),
		"closed repository hides stashed ROD2 until moved")

	# --- 2. INVENTORY with structural objects and BEAR --------------------
	e = _new_interp()
	e.state.object_place["CAGE"] = GameState.CARRIED
	e.state.object_place["NUGGET"] = GameState.CARRIED
	e.state.object_place["ROD"] = GameState.CARRIED
	e.state.object_place["BEAR"] = GameState.CARRIED
	var inv_out := _joined(e.submit("inventory"))
	check(inv_out.contains(e.world.structural_object_inventory_label("CAGE")) and inv_out.contains(e.world.structural_object_inventory_label("NUGGET")) and inv_out.contains(e.world.structural_object_inventory_label("ROD")),
		"inventory lists carried structural objects")
	check(inv_out.contains(e.world.message("TAME_BEAR")),
		"inventory reports TAME_BEAR when carrying BEAR")
	check(not inv_out.contains("  - BEAR"),
		"inventory does not list BEAR as a bullet item")

	# --- 3. INVLIMIT = 7 --------------------------------------------------
	e = _new_interp()
	var seven := ["KEYS", "LAMP", "FOOD", "BOTTLE", "CAGE", "ROD", "NUGGET"]
	for oid in seven:
		e._ensure_structural_object(oid)
		e.state.object_place[oid] = GameState.CARRIED
	e._ensure_structural_object("COINS")
	e.state.object_place["COINS"] = "LOC_BUILDING"
	e.state.current_location = "LOC_BUILDING"
	e.state.pending_location = "LOC_BUILDING"
	var over_limit := _joined(e.submit("take coins"))
	check(over_limit.contains(e.world.message("CARRY_LIMIT")),
		"taking an 8th object hits INVLIMIT and prints CARRY_LIMIT")
	check(not e.state.is_carried("COINS"),
		"8th object is not carried after hitting INVLIMIT")

	# --- 4. FILL (oil, full, no liquid, vase) -----------------------------
	e = _new_interp()
	e.state.object_place["BOTTLE"] = GameState.CARRIED
	e.state.set_state("BOTTLE", "EMPTY_BOTTLE")
	e.state.current_location = "LOC_EASTPIT"
	e.state.pending_location = "LOC_EASTPIT"
	e.submit("fill")
	check(e.state.state_of("BOTTLE") == "OIL_BOTTLE",
		"fill in oily LOC_EASTPIT fills bottle with oil")
	var full_out := _joined(e.submit("fill"))
	check(full_out.contains(e.world.message("BOTTLE_FULL")),
		"fill when bottle is full prints BOTTLE_FULL")
	e.state.set_state("BOTTLE", "EMPTY_BOTTLE")
	e.state.current_location = "LOC_GRATE"
	e.state.pending_location = "LOC_GRATE"
	var dry_out := _joined(e.submit("fill"))
	check(dry_out.contains(e.world.message("NO_LIQUID")),
		"fill at dry location prints NO_LIQUID")

	e._ensure_structural_object("VASE")
	e.state.object_place["VASE"] = GameState.CARRIED
	e.state.current_location = "LOC_BUILDING"
	e.state.pending_location = "LOC_BUILDING"
	var vase_out := _joined(e.submit("fill vase"))
	check(e.state.state_of("VASE") == "VASE_BROKEN" and not e.state.is_carried("VASE"),
		"fill vase at fluid location shatters and drops VASE")
	check(vase_out.contains(e.world.message("SHATTER_VASE")),
		"fill vase prints SHATTER_VASE")

	# --- 5. DRINK (bottle & stream) ---------------------------------------
	e = _new_interp()
	e.state.object_place["BOTTLE"] = GameState.CARRIED
	e.state.set_state("BOTTLE", "WATER_BOTTLE")
	e.submit("drink")
	check(e.state.state_of("BOTTLE") == "EMPTY_BOTTLE",
		"drinking empties WATER_BOTTLE")
	var stream_out := _joined(e.submit("drink"))
	check(stream_out.contains(e.world.message("DRINK_STREAM")),
		"drinking at stream with empty bottle prints DRINK_STREAM")

	# --- 6. EAT -----------------------------------------------------------
	e = _new_interp()
	e.state.object_place["FOOD"] = GameState.CARRIED
	var eat_food := _joined(e.submit("eat food"))
	check(eat_food.contains(e.world.message("THANKS_DELICIOUS")) and e.state.object_place["FOOD"] == "LOC_NOWHERE",
		"eating food consumes FOOD and prints THANKS_DELICIOUS")
	var eat_bird := _joined(e.submit("eat bird"))
	check(eat_bird.contains(e.world.message("LOST_APPETITE")),
		"eating bird prints LOST_APPETITE")

	# --- 7. FIND ----------------------------------------------------------
	e = _new_interp()
	e.state.object_place["LAMP"] = GameState.CARRIED
	check(_joined(e.submit("find lamp")).contains(e.world.message("ALREADY_CARRYING")),
		"find carried object prints ALREADY_CARRYING")
	e.state.current_location = "LOC_BUILDING"
	e.state.pending_location = "LOC_BUILDING"
	check(_joined(e.submit("find keys")).contains(e.world.message("YOU_HAVEIT")),
		"find object in room prints YOU_HAVEIT")
	check(_joined(e.submit("find nugget")).contains(e.world.action_message("FIND")),
		"find absent object prints fallback FIND message")
	e.state.closed = true
	check(_joined(e.submit("find keys")).contains(e.world.message("NEEDED_NEARBY")),
		"find while closed prints NEEDED_NEARBY")

	# --- 8. BRIEF and WASTE -----------------------------------------------
	e = _new_interp()
	var brief_out := _joined(e.submit("brief"))
	check(e.state.brief_mode and brief_out.contains(e.world.message("BRIEF_CONFIRM")),
		"brief sets brief_mode and prints BRIEF_CONFIRM")
	var before_energy := e.state.lamp_energy
	var waste_out := _joined(e.submit("waste 10"))
	check(e.state.lamp_energy == before_energy - 10,
		"waste 10 reduces lamp_energy by 10")
	check(waste_out.contains(str(e.state.lamp_energy)),
		"waste prints updated lamp limit")

	# --- 9. QUIT confirmation & quitgame score ----------------------------
	e = _new_interp()
	var q1 := _joined(e.submit("quit"))
	check(e.state.quit_pending and not e.state.finished and q1.contains(e.world.message("REALLY_QUIT")),
		"quit asks REALLY_QUIT before finishing")
	var qn := _joined(e.submit("n"))
	check(not e.state.quit_pending and not e.state.finished and qn.contains(e.world.message("OK_MAN")),
		"answering n cancels quit")
	e.submit("quit")
	var qy := _joined(e.submit("yes"))
	check(e.state.finished and e.state.session_phase == GameState.SessionPhase.FINISHED,
		"answering yes finishes the session")
	check(qy.contains("32") and qy.contains("430"),
		"quitgame scores 32 (without +4 endgame bonus)")

	if failures == 0:
		print("PASS: %d CAR-CORE-010 global objects/verbs checks completed with 0 failures" % checks)
		quit(0)
	else:
		printerr("FAILED: %d failures out of %d checks" % [failures, checks])
		quit(1)
