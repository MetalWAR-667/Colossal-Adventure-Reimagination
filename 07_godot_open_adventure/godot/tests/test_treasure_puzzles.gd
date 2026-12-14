# CAR-CORE-011: secondary treasure puzzles and remaining actions.c verbs.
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
	print("Running CAR-CORE-011 treasure puzzles and actions tests...")

	# --- 1. CLAM -> OYSTER + PEARL ----------------------------------------
	var e := _new_interp()
	e.state.object_place["LAMP"] = GameState.CARRIED
	e.state.set_state("LAMP", "LAMP_BRIGHT")
	e.state.current_location = "LOC_SHELLROOM"
	e.state.pending_location = "LOC_SHELLROOM"
	check(_joined(e.submit("open clam")).contains(e.world.message("CLAM_OPENER")),
		"opening clam without trident prints CLAM_OPENER")
	e.submit("take clam")
	check(_joined(e.submit("open clam")).contains(e.world.message("DROP_CLAM")),
		"opening carried clam prints DROP_CLAM")
	e.submit("drop clam")
	e._ensure_structural_object("TRIDENT")
	e.state.object_place["TRIDENT"] = GameState.CARRIED
	var pearl_out := _joined(e.submit("open clam"))
	check(pearl_out.contains(e.world.message("PEARL_FALLS")),
		"opening clam with trident prints PEARL_FALLS")
	check(e.state.object_place.get("CLAM", "") == "LOC_NOWHERE",
		"clam is destroyed after opening")
	check(e.state.object_place.get("OYSTER", "") == "LOC_SHELLROOM",
		"oyster replaces clam at LOC_SHELLROOM")
	check(e.state.object_place.get("PEARL", "") == "LOC_CULDESAC",
		"pearl drops at LOC_CULDESAC")

	# --- 2. CHAIN + BEAR --------------------------------------------------
	e = _new_interp()
	e.state.object_place["LAMP"] = GameState.CARRIED
	e.state.set_state("LAMP", "LAMP_BRIGHT")
	e.state.object_place["KEYS"] = GameState.CARRIED
	e.state.object_place["FOOD"] = GameState.CARRIED
	e.state.current_location = "LOC_BARRENROOM"
	e.state.pending_location = "LOC_BARRENROOM"
	check(_joined(e.submit("unlock chain")).contains(e.world.message("BEAR_BLOCKS")),
		"unlocking chain while bear is untamed prints BEAR_BLOCKS")
	e.submit("feed bear")
	check(e.state.state_of("BEAR") == "SITTING_BEAR",
		"feeding bear tames it to SITTING_BEAR")
	check(_joined(e.submit("take bear")).contains(e.world.message("BEAR_CHAINED")),
		"taking chained bear prints BEAR_CHAINED")
	check(_joined(e.submit("take chain")).contains(e.world.message("STILL_LOCKED")),
		"taking locked chain prints STILL_LOCKED")
	var unlock_chain := _joined(e.submit("unlock chain"))
	check(unlock_chain.contains(e.world.message("CHAIN_UNLOCKED")),
		"unlocking chain with keys prints CHAIN_UNLOCKED")
	check(e.state.state_of("CHAIN") == "CHAIN_HEAP" and e.state.state_of("BEAR") == "CONTENTED_BEAR",
		"unlocking chain frees CHAIN and sets BEAR to CONTENTED_BEAR")
	e.submit("take chain")
	e.submit("take bear")
	check(e.state.is_carried("CHAIN") and e.state.is_carried("BEAR"),
		"freed CHAIN and CONTENTED_BEAR can be carried")
	var lock_chain := _joined(e.submit("lock chain"))
	check(lock_chain.contains(e.world.message("CHAIN_LOCKED")) and not e.state.is_carried("CHAIN"),
		"locking chain at LOC_BARRENROOM fixes and drops CHAIN")

	# --- 3. URN + OIL + LIGHT + RUB -> AMBER + CAVITY ---------------------
	e = _new_interp()
	e.state.object_place["BOTTLE"] = GameState.CARRIED
	e.state.set_state("BOTTLE", "OIL_BOTTLE")
	e.state.current_location = "LOC_CLIFF"
	e.state.pending_location = "LOC_CLIFF"
	var fill_urn := _joined(e.submit("fill urn"))
	check(fill_urn.contains(e.world.message("OIL_URN")) and e.state.state_of("URN") == "URN_DARK" and e.state.state_of("BOTTLE") == "EMPTY_BOTTLE",
		"fill urn with oil sets URN_DARK and empties bottle")
	e.submit("light urn")
	check(e.state.state_of("URN") == "URN_LIT",
		"light urn sets URN_LIT")
	var rub_urn := _joined(e.submit("rub urn"))
	check(rub_urn.contains(e.world.message("URN_GENIES")),
		"rubbing lit urn prints URN_GENIES")
	check(e.state.object_place.get("URN", "") == "LOC_NOWHERE",
		"rubbing lit urn destroys URN")
	check(e.state.object_place.get("AMBER", "") == "LOC_CLIFF" and e.state.state_of("AMBER") == "AMBER_IN_ROCK",
		"rubbing lit urn places AMBER_IN_ROCK at LOC_CLIFF")
	check(e.state.object_place.get("CAVITY", "") == "LOC_CLIFF" and e.state.state_of("CAVITY") == "CAVITY_FULL",
		"rubbing lit urn places CAVITY_FULL at LOC_CLIFF")
	e.submit("take amber")
	check(e.state.is_carried("AMBER") and e.state.state_of("CAVITY") == "CAVITY_EMPTY",
		"taking AMBER empties CAVITY")

	# --- 4. EMERALD + CAVITY + RUG -> RUG_HOVER + FLY -> SAPPH -> RUBY ----
	e._ensure_structural_object("RUG")
	e.state.current_location = "LOC_SECRET4"
	e.state.pending_location = "LOC_SECRET4"
	check(_joined(e.submit("take rug")).contains(e.world.message("YOU_JOKING")),
		"RUG_DRAGON cannot be carried")
	e.state.current_location = "LOC_CLIFF"
	e.state.pending_location = "LOC_CLIFF"
	e.state.set_state("RUG", "RUG_FLOOR")
	e.state.object_place["RUG"] = "LOC_CLIFF"
	e._ensure_structural_object("EMERALD")
	e.state.object_place["EMERALD"] = GameState.CARRIED
	var rise_out := _joined(e.submit("drop emerald"))
	check(rise_out.contains(e.world.message("GEM_FITS")) and rise_out.contains(e.world.message("RUG_RISES")),
		"dropping EMERALD into CAVITY raises RUG")
	check(e.state.state_of("RUG") == "RUG_HOVER",
		"RUG enters RUG_HOVER state")
	var fly_to := _joined(e.submit("fly"))
	check(e.state.current_location == "LOC_LEDGE" and fly_to.contains(e.world.message("RUG_GOES")),
		"flying on hovering rug reaches LOC_LEDGE")
	e.submit("take sapphire")
	check(e.state.is_carried("SAPPH"),
		"SAPPH can be taken at LOC_LEDGE")
	var fly_back := _joined(e.submit("fly"))
	check(e.state.current_location == "LOC_CLIFF" and fly_back.contains(e.world.message("RUG_RETURNS")),
		"flying back returns to LOC_CLIFF")
	e.submit("take emerald")
	check(e.state.state_of("CAVITY") == "CAVITY_EMPTY",
		"taking EMERALD empties CAVITY again")
	e._ensure_structural_object("RUBY")
	e.state.object_place["RUBY"] = GameState.CARRIED
	var settle_out := _joined(e.submit("drop ruby"))
	check(settle_out.contains(e.world.message("RUG_SETTLES")) and e.state.state_of("RUG") == "RUG_FLOOR",
		"dropping RUBY settles RUG back to RUG_FLOOR")

	# --- 5. WAVE ROD + BIRD -> JADE ---------------------------------------
	e = _new_interp()
	var before_tally := e.state.tally
	e._ensure_structural_object("BIRD")
	e._ensure_structural_object("ROD")
	e.state.object_place["BIRD"] = "LOC_PITTOP"
	e.state.set_state("BIRD", "BIRD_UNCAGED")
	e.state.object_place["ROD"] = GameState.CARRIED
	e.state.current_location = "LOC_PITTOP"
	e.state.pending_location = "LOC_PITTOP"
	var jade_out := _joined(e.submit("wave rod"))
	check(jade_out.contains(e.world.message("NECKLACE_FLY")),
		"waving rod at free bird by steps prints NECKLACE_FLY")
	check(e.state.object_place.get("JADE", "") == "LOC_PITTOP" and e.state.tally == before_tally - 1,
		"JADE appears at LOC_PITTOP and decrements tally")

	# --- 6. VASE + PILLOW + BREAK + MIRROR + WAKE + READ OYSTER -----------
	e = _new_interp()
	e._ensure_structural_object("VASE")
	e._ensure_structural_object("PILLOW")
	e.state.object_place["VASE"] = GameState.CARRIED
	e.state.object_place["PILLOW"] = "LOC_BUILDING"
	e.state.current_location = "LOC_BUILDING"
	e.state.pending_location = "LOC_BUILDING"
	e.submit("drop vase")
	check(e.state.state_of("VASE") == "VASE_WHOLE",
		"dropping vase on pillow keeps VASE_WHOLE")
	e.submit("take vase")
	e.state.object_place["PILLOW"] = "LOC_SOFTROOM"
	e.submit("drop vase")
	check(e.state.state_of("VASE") == "VASE_DROPPED",
		"dropping vase without pillow shatters it to VASE_DROPPED")
	check(_joined(e.submit("take vase")).contains(e.world.message("YOU_JOKING")),
		"shattered vase cannot be taken")

	e._ensure_structural_object("MIRROR")
	e.state.current_location = "LOC_MIRRORCANYON"
	e.state.pending_location = "LOC_MIRRORCANYON"
	e.state.object_place["LAMP"] = GameState.CARRIED
	e.state.set_state("LAMP", "LAMP_BRIGHT")
	check(_joined(e.submit("break mirror")).contains(e.world.message("TOO_FAR")),
		"breaking mirror outside repository prints TOO_FAR")

	e._setup_repository()
	e.state.closed = true
	var wake_out := _joined(e.submit("wake dwarf"))
	check(wake_out.contains(e.world.message("PROD_DWARF")) and wake_out.contains(e.world.message("DWARVES_AWAKEN")) and e.state.finished,
		"waking dwarf in closed repository awakens dwarves and finishes game")

	e = _new_interp()
	e._setup_repository()
	e.state.closed = true
	var mirror_out := _joined(e.submit("break mirror"))
	check(e.state.state_of("MIRROR") == "MIRROR_BROKEN" and mirror_out.contains(e.world.message("DWARVES_AWAKEN")) and e.state.finished,
		"breaking mirror in closed repository awakens dwarves and finishes game")

	e = _new_interp()
	e._setup_repository()
	e.state.closed = true
	e.submit("take oyster")
	var clue_q := _joined(e.submit("read oyster"))
	check(e.state.clshnt_pending and clue_q.contains(e.world.message("CLUE_QUERY")),
		"reading oyster in closed repository asks CLUE_QUERY")
	var pre_clue_score := e._score()
	var clue_y := _joined(e.submit("yes"))
	check(not e.state.clshnt_pending and e.state.clshnt and clue_y.contains(e.world.message("WAYOUT_CLUE")),
		"accepting oyster clue sets clshnt and prints WAYOUT_CLUE")
	check(e._score() == pre_clue_score - 10,
		"accepting endgame clue deducts 10 points")

	if failures == 0:
		print("PASS: %d CAR-CORE-011 treasure puzzles checks completed with 0 failures" % checks)
		quit(0)
	else:
		printerr("FAILED: %d failures out of %d checks" % [failures, checks])
		quit(1)
