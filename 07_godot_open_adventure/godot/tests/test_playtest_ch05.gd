# CAR-QA-005: Spanish Playtester QA session for CH_05 (Bedquilt & Secret Canyons / CH_BEDQUILT).
extends SceneTree

var checks := 0
var failures := 0

var world: WorldData
var interp: Interpreter
var illu: IllustrationView
var audio: AudioController


func _initialize() -> void:
	call_deferred("_run")


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + label)


func step(cmd: String) -> String:
	var out := interp.submit(cmd)
	var loc := interp.state.current_location
	var loc_obj := world.location(loc)
	var is_dark := interp._is_dark_here() and not (loc_obj != null and loc_obj.is_forced())
	var vstate := illu.resolve_visual_state(loc, interp.state, is_dark)
	var scene := illu.resolve_scene_id(loc, vstate)
	var biome := audio.classify_biome(loc, world)
	var joined := " | ".join(out).replace("\n", " ")
	if joined.length() > 180:
		joined = joined.substr(0, 177) + "..."
	print("CMD: %-22s -> LOC=%-17s SCENE=%-17s BIOME=%-7s | %s" % [cmd, loc, scene, biome, joined])
	return "\n".join(out)


func _run() -> void:
	print("Running CAR-QA-005: CH_05 Bedquilt & Secret Canyons Spanish Playtest")
	world = WorldData.load_default()
	interp = Interpreter.new(world)
	interp.rng.set_seed(12345)
	illu = IllustrationView.new(world)
	audio = AudioController.new()
	root.add_child(audio)

	# 1. Complex Junction, Bedquilt, Swiss Cheese, Slab & Secret Canyons
	interp.state.current_location = "LOC_COMPLEX"
	interp.state.pending_location = "LOC_COMPLEX"
	interp.state.object_place["LAMP"] = GameState.CARRIED
	interp.state.set_state("LAMP", "LAMP_BRIGHT")
	interp.state.object_place["AXE"] = GameState.CARRIED
	interp.state.object_place["BOTTLE"] = GameState.CARRIED
	interp.state.set_state("BOTTLE", "EMPTY_BOTTLE")
	interp.state.object_place["FOOD"] = GameState.CARRIED
	interp.state.dflag = 0

	step("MIRAR")
	step("ARRIBA")
	check(interp.state.current_location == "LOC_DUSTY", "ARRIBA from LOC_COMPLEX reaches LOC_DUSTY")
	interp.state.current_location = "LOC_COMPLEX"
	interp.state.pending_location = "LOC_COMPLEX"
	step("NORTE")
	check(interp.state.current_location == "LOC_SHELLROOM", "NORTE from LOC_COMPLEX reaches LOC_SHELLROOM")
	interp.state.current_location = "LOC_COMPLEX"
	interp.state.pending_location = "LOC_COMPLEX"
	step("ESTE")
	check(interp.state.current_location == "LOC_ANTEROOM", "ESTE from LOC_COMPLEX reaches LOC_ANTEROOM")

	interp.state.current_location = "LOC_COMPLEX"
	interp.state.pending_location = "LOC_COMPLEX"
	step("OESTE")
	check(interp.state.current_location == "LOC_BEDQUILT", "OESTE from LOC_COMPLEX reaches LOC_BEDQUILT")
	step("OESTE")
	check(interp.state.current_location == "LOC_SWISSCHEESE", "OESTE from LOC_BEDQUILT reaches LOC_SWISSCHEESE")
	step("NORESTE")
	check(interp.state.current_location == "LOC_BEDQUILT", "NORESTE from LOC_SWISSCHEESE returns to LOC_BEDQUILT")

	step("OESTE")
	step("OESTE")
	check(interp.state.current_location == "LOC_EASTEND", "OESTE from LOC_SWISSCHEESE reaches LOC_EASTEND")
	interp.state.current_location = "LOC_SWISSCHEESE"
	interp.state.pending_location = "LOC_SWISSCHEESE"
	step("ESTE")
	check(interp.state.current_location == "LOC_SOFTROOM", "ESTE from LOC_SWISSCHEESE reaches LOC_SOFTROOM")

	interp.state.current_location = "LOC_SWISSCHEESE"
	interp.state.pending_location = "LOC_SWISSCHEESE"
	step("CANON")
	check(interp.state.current_location == "LOC_TALL", "CANON from LOC_SWISSCHEESE reaches LOC_TALL")
	step("OESTE")
	check(interp.state.current_location == "LOC_BOULDERS1", "OESTE from LOC_TALL reaches LOC_BOULDERS1")
	step("SUR")
	check(interp.state.current_location == "LOC_TALL", "SUR returns to LOC_TALL")
	step("ESTE")
	check(interp.state.current_location == "LOC_WIDEPLACE", "ESTE reaches LOC_WIDEPLACE")
	step("SUR")
	check(interp.state.current_location == "LOC_TIGHTPLACE", "SUR reaches LOC_TIGHTPLACE")
	step("NORTE")
	check(interp.state.current_location == "LOC_WIDEPLACE", "NORTE returns to LOC_WIDEPLACE")

	# Slab Room & Secret1
	interp.state.current_location = "LOC_BEDQUILT"
	interp.state.pending_location = "LOC_BEDQUILT"
	step("LOSA")
	check(interp.state.current_location == "LOC_SLAB", "LOSA from LOC_BEDQUILT reaches LOC_SLAB")
	step("SUR")
	check(interp.state.current_location == "LOC_WESTEND", "SUR from LOC_SLAB reaches LOC_WESTEND")
	interp.state.current_location = "LOC_SLAB"
	interp.state.pending_location = "LOC_SLAB"
	step("SUBIR")
	check(interp.state.current_location == "LOC_SECRET1", "SUBIR from LOC_SLAB reaches LOC_SECRET1")

	# Low Room & Deadcrawl
	interp.state.current_location = "LOC_LOWROOM"
	interp.state.pending_location = "LOC_LOWROOM"
	step("NORTE")
	check(interp.state.current_location == "LOC_DEADCRAWL", "NORTE from LOC_LOWROOM reaches LOC_DEADCRAWL")
	step("SALIR")
	check(interp.state.current_location == "LOC_LOWROOM", "SALIR returns to LOC_LOWROOM")
	step("COLCHA")
	check(interp.state.current_location == "LOC_BEDQUILT", "COLCHA from LOC_LOWROOM reaches LOC_BEDQUILT")
	interp.state.current_location = "LOC_LOWROOM"
	interp.state.pending_location = "LOC_LOWROOM"
	step("SUROESTE")
	check(interp.state.current_location == "LOC_WINDING", "SUROESTE from LOC_LOWROOM reaches LOC_WINDING")
	interp.state.current_location = "LOC_LOWROOM"
	interp.state.pending_location = "LOC_LOWROOM"
	step("SURESTE")
	check(interp.state.current_location == "LOC_ORIENTAL", "SURESTE from LOC_LOWROOM reaches LOC_ORIENTAL")

	# Three-Way Junction & Secret2
	interp.state.current_location = "LOC_THREEJUNCTION"
	interp.state.pending_location = "LOC_THREEJUNCTION"
	step("SUR")
	check(interp.state.current_location == "LOC_SECRET2", "SUR from LOC_THREEJUNCTION reaches LOC_SECRET2")
	step("SUR")
	check(interp.state.current_location == "LOC_TOPSTALACTITE", "SUR from LOC_SECRET2 reaches LOC_TOPSTALACTITE")
	interp.state.current_location = "LOC_THREEJUNCTION"
	interp.state.pending_location = "LOC_THREEJUNCTION"
	step("NORTE")
	check(interp.state.current_location == "LOC_WINDOW2", "NORTE from LOC_THREEJUNCTION reaches LOC_WINDOW2")
	interp.state.current_location = "LOC_THREEJUNCTION"
	interp.state.pending_location = "LOC_THREEJUNCTION"
	step("SE")
	check(interp.state.current_location == "LOC_BEDQUILT", "SE from LOC_THREEJUNCTION reaches LOC_BEDQUILT")

	# Secret3 (east side of dragon canyon)
	interp.state.current_location = "LOC_SECRET3"
	interp.state.pending_location = "LOC_SECRET3"
	step("ESTE")
	check(interp.state.current_location == "LOC_KINGHALL", "ESTE from LOC_SECRET3 reaches LOC_KINGHALL")
	interp.state.current_location = "LOC_SECRET3"
	interp.state.pending_location = "LOC_SECRET3"
	step("BAJAR")
	check(interp.state.current_location == "LOC_WIDEPLACE", "BAJAR from LOC_SECRET3 reaches LOC_WIDEPLACE")
	interp.state.current_location = "LOC_SECRET3"
	interp.state.pending_location = "LOC_SECRET3"
	step("OESTE")
	check(interp.state.current_location == "LOC_SECRET6", "OESTE from LOC_SECRET3 while dragon alive reaches LOC_SECRET6")
	var dragon_n := step("NORTE")
	check(interp.state.current_location == "LOC_SECRET6", "NORTE in LOC_SECRET6 blocked by dragon")
	check(dragon_n.to_lower().contains("dragón") or dragon_n.to_lower().contains("dragon"), "NASTY_DRAGON message emitted in Spanish")

	# 2. Dragon & Persian Rug Puzzle (LOC_SECRET1 -> LOC_SECRET4 -> LOC_SECRET5)
	interp.state.current_location = "LOC_SECRET1"
	interp.state.pending_location = "LOC_SECRET1"
	step("SUR")
	check(interp.state.current_location == "LOC_SECRET4", "SUR from LOC_SECRET1 while dragon alive reaches LOC_SECRET4")
	var block_e := step("ESTE")
	check(interp.state.current_location == "LOC_SECRET4", "ESTE in LOC_SECRET4 blocked by dragon")
	check(block_e.to_lower().contains("dragón") or block_e.to_lower().contains("dragon"), "blocked dragon message in Spanish")

	step("COGER LA ALFOMBRA")
	check(not interp.state.is_carried("RUG"), "cannot take RUG while dragon is alive")

	var axe_dragon := step("TIRAR EL HACHA")
	check(not interp.state.is_carried("AXE"), "TIRAR EL HACHA throws AXE at dragon (CAR-QA-004-FIX)")
	check(not axe_dragon.contains("Soltado:"), "TIRAR EL HACHA at dragon does not passively drop axe")
	step("COGER EL HACHA")
	check(interp.state.is_carried("AXE"), "COGER EL HACHA recovers axe")

	var ask_kill := step("MATAR AL DRAGON")
	check(interp.state.attack_pending == "DRAGON", "MATAR AL DRAGON asks bare-hands confirmation")
	check(ask_kill.to_lower().contains("manos"), "bare-hands prompt emitted in Spanish")

	step("NO")
	check(interp.state.attack_pending == "", "NO clears attack_pending")
	check(interp.state.state_of("DRAGON") == "DRAGON_BARS", "NO leaves dragon alive")

	step("MATAR AL DRAGON")
	step("SI")
	check(interp.state.current_location == "LOC_SECRET5", "SI completes dragon kill and moves to LOC_SECRET5")
	check(interp.state.state_of("DRAGON") == "DRAGON_DEAD", "DRAGON is DRAGON_DEAD")
	check(interp.state.state_of("RUG") == "RUG_FLOOR", "RUG is RUG_FLOOR")
	check(interp.state.object_place["BLOOD"] == "LOC_SECRET5", "BLOOD spilled in LOC_SECRET5")

	step("COGER LA ALFOMBRA")
	check(interp.state.is_carried("RUG"), "COGER LA ALFOMBRA picks up RUG")
	var dead_msg := step("MATAR AL DRAGON")
	check(dead_msg.to_lower().contains("muerto") or dead_msg.to_lower().contains("muerta"), "attacking dead dragon says already dead")

	# Unblocked canyon transit via LOC_SECRET5
	step("NORTE")
	check(interp.state.current_location == "LOC_SECRET1", "NORTE from LOC_SECRET5 reaches LOC_SECRET1")
	step("SUR")
	check(interp.state.current_location == "LOC_SECRET5", "SUR from LOC_SECRET1 with dead dragon reaches LOC_SECRET5")
	step("ESTE")
	check(interp.state.current_location == "LOC_SECRET3", "ESTE from LOC_SECRET5 reaches LOC_SECRET3")
	step("OESTE")
	check(interp.state.current_location == "LOC_SECRET5", "OESTE from LOC_SECRET3 with dead dragon reaches LOC_SECRET5")

	# 3. Verify 17/17 CH_BEDQUILT standing room visual coverage & audio biome
	var ch_bedquilt_standing := 0
	for lid in world.structural_catalog.get_location_ids():
		var ldata: Dictionary = world.get_structural_location(lid)
		if String(ldata.get("chapter_id", "")) != "CH_BEDQUILT":
			continue
		if bool(ldata.get("is_null", false)) or bool(ldata.get("is_forced", false)) or bool(ldata.get("is_transient", false)) or bool(ldata.get("is_lethal", false)):
			continue
		ch_bedquilt_standing += 1
		var vs := illu.resolve_visual_state(lid, interp.state)
		var sc := illu.resolve_scene_id(lid, vs)
		check(illu.progressive_sources.has(sc), "CH_BEDQUILT standing room covered: " + lid)
		check(audio.classify_biome(lid, world) == "cavern", "CH_BEDQUILT room biome is cavern: " + lid)
	check(ch_bedquilt_standing == 17, "CH_BEDQUILT has 17 standing rooms (got %d)" % ch_bedquilt_standing)

	# 4. Observational Spanish phrasing probes
	var pd := Interpreter.new(world)
	pd.rng.set_seed(12345)
	pd.state.object_place["LAMP"] = GameState.CARRIED
	pd.state.set_state("LAMP", "LAMP_BRIGHT")
	pd.state.object_place["BOTTLE"] = GameState.CARRIED
	pd.state.set_state("BOTTLE", "EMPTY_BOTTLE")
	pd.state.dflag = 0

	pd.state.current_location = "LOC_SECRET4"
	pd.state.pending_location = "LOC_SECRET4"
	print("PROBE [golpear_dragon] 'GOLPEAR AL DRAGON' -> %s | pending=%s" % [" | ".join(pd.submit("GOLPEAR AL DRAGON")).replace("\n", " "), pd.state.attack_pending])
	pd.state.attack_pending = ""
	print("PROBE [atacar_dragon] 'ATACAR AL DRAGON' -> %s | pending=%s" % [" | ".join(pd.submit("ATACAR AL DRAGON")).replace("\n", " "), pd.state.attack_pending])
	print("PROBE [si_acentuado] 'SÍ' on attack_pending -> %s | dragon=%s" % [" | ".join(pd.submit("SÍ")).replace("\n", " "), pd.state.state_of("DRAGON")])

	var pd2 := Interpreter.new(world)
	pd2.state.current_location = "LOC_SECRET4"
	pd2.state.pending_location = "LOC_SECRET4"
	pd2.state.object_place["LAMP"] = GameState.CARRIED
	pd2.state.set_state("LAMP", "LAMP_BRIGHT")
	pd2.submit("MATAR AL DRAGON")
	print("PROBE [s_single] 'S' on attack_pending -> %s | dragon=%s" % [" | ".join(pd2.submit("S")).replace("\n", " "), pd2.state.state_of("DRAGON")])

	pd.state.current_location = "LOC_SECRET5"
	pd.state.pending_location = "LOC_SECRET5"
	print("PROBE [beber_sangre] 'BEBER LA SANGRE' -> %s" % [" | ".join(pd.submit("BEBER LA SANGRE")).replace("\n", " ")])
	print("PROBE [llenar_sangre] 'LLENAR LA BOTELLA' -> %s | bottle=%s" % [" | ".join(pd.submit("LLENAR LA BOTELLA")).replace("\n", " "), pd.state.state_of("BOTTLE")])
	print("PROBE [alimentar_dragon] 'ALIMENTAR AL DRAGON' -> %s" % [" | ".join(pd.submit("ALIMENTAR AL DRAGON")).replace("\n", " ")])

	pd.state.object_place["RUG"] = "LOC_SECRET5"
	pd.state.set_state("RUG", "RUG_FLOOR")
	print("PROBE [coger_tapete] 'COGER EL TAPETE' -> %s | rug=%s" % [" | ".join(pd.submit("COGER EL TAPETE")).replace("\n", " "), str(pd.state.is_carried("RUG"))])

	pd.state.current_location = "LOC_SWISSCHEESE"
	pd.state.pending_location = "LOC_SWISSCHEESE"
	print("PROBE [canon_tilde] 'CAÑON' from LOC_SWISSCHEESE -> %s | loc=%s" % [" | ".join(pd.submit("CAÑON")).replace("\n", " "), pd.state.current_location])
	pd.state.current_location = "LOC_SWISSCHEESE"
	pd.state.pending_location = "LOC_SWISSCHEESE"
	print("PROBE [oriental] 'ORIENTAL' from LOC_SWISSCHEESE -> %s | loc=%s" % [" | ".join(pd.submit("ORIENTAL")).replace("\n", " "), pd.state.current_location])
	pd.state.current_location = "LOC_COMPLEX"
	pd.state.pending_location = "LOC_COMPLEX"
	print("PROBE [edredon] 'EDREDON' from LOC_COMPLEX -> %s | loc=%s" % [" | ".join(pd.submit("EDREDON")).replace("\n", " "), pd.state.current_location])
	pd.state.current_location = "LOC_KINGHALL"
	pd.state.pending_location = "LOC_KINGHALL"
	print("PROBE [secreto] 'SECRETO' from LOC_KINGHALL -> %s | loc=%s" % [" | ".join(pd.submit("SECRETO")).replace("\n", " "), pd.state.current_location])

	illu.free()
	audio.free()
	print("test_playtest_ch05: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
