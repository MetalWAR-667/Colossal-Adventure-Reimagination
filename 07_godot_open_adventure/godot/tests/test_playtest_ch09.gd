# CAR-QA-008: Spanish Playtester QA session for CH_09 (Witt's End & Maze All-Different / CH_WITT_DIFFERENT).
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
	print("CMD: %-22s -> LOC=%-17s SCENE=%-24s BIOME=%-7s | %s" % [cmd, loc, scene, biome, joined])
	return "\n".join(out)


func _run() -> void:
	print("Running CAR-QA-008: CH_09 Witt's End & Maze All-Different Spanish Playtest")
	world = WorldData.load_default()
	interp = Interpreter.new(world)
	interp.rng.set_seed(12345)
	illu = IllustrationView.new(world)
	audio = AudioController.new()
	root.add_child(audio)

	# 1. Anteroom, Spelunker Today Magazine & Witt's End
	interp.state.current_location = "LOC_ANTEROOM"
	interp.state.pending_location = "LOC_ANTEROOM"
	interp.state.object_place["LAMP"] = GameState.CARRIED
	interp.state.set_state("LAMP", "LAMP_BRIGHT")
	interp.state.dflag = 0

	step("MIRAR")
	step("ARRIBA")
	check(interp.state.current_location == "LOC_COMPLEX", "ARRIBA from LOC_ANTEROOM reaches LOC_COMPLEX")
	interp.state.current_location = "LOC_ANTEROOM"
	interp.state.pending_location = "LOC_ANTEROOM"
	step("OESTE")
	check(interp.state.current_location == "LOC_BEDQUILT", "OESTE from LOC_ANTEROOM reaches LOC_BEDQUILT")
	interp.state.current_location = "LOC_ANTEROOM"
	interp.state.pending_location = "LOC_ANTEROOM"

	var read_mag := step("LEER LA REVISTA")
	check(not read_mag.is_empty(), "LEER LA REVISTA emits Spanish magazine message")
	step("COGER LA REVISTA")
	check(interp.state.is_carried("MAGAZINE"), "COGER LA REVISTA picks up MAGAZINE")

	step("ESTE")
	check(interp.state.current_location == "LOC_WITTSEND", "ESTE from LOC_ANTEROOM reaches LOC_WITTSEND")
	step("DEJAR LA REVISTA")
	check(String(interp.state.object_place.get("MAGAZINE", "")) == "LOC_WITTSEND", "DEJAR LA REVISTA drops MAGAZINE in LOC_WITTSEND")

	var with_mag := interp._score()
	interp.state.object_place["MAGAZINE"] = "LOC_NOWHERE"
	check(with_mag == interp._score() + 1, "MAGAZINE in LOC_WITTSEND scores +1 bonus point")
	interp.state.object_place["MAGAZINE"] = "LOC_WITTSEND"

	var west_block := step("OESTE")
	check(interp.state.current_location == "LOC_WITTSEND", "OESTE from LOC_WITTSEND is blocked")
	check(not west_block.is_empty(), "WAY_BLOCKED emits Spanish refusal")

	var escaped := false
	var saw_futile := false
	for _i in range(200):
		var out_e := "\n".join(interp.submit("ESTE"))
		if interp.state.current_location == "LOC_ANTEROOM":
			escaped = true
			break
		if not out_e.is_empty():
			saw_futile = true
	check(escaped, "ESTE from LOC_WITTSEND eventually escapes to LOC_ANTEROOM")
	check(saw_futile, "FUTILE_CRAWL emitted in Spanish while stuck in LOC_WITTSEND")

	# 2. All-Different Maze & Vending Machine (LOC_DEADEND13)
	interp.state.current_location = "LOC_DIFFERENT1"
	interp.state.pending_location = "LOC_DIFFERENT1"
	step("BAJAR")
	check(interp.state.current_location == "LOC_LONGWEST", "BAJAR from LOC_DIFFERENT1 reaches LOC_LONGWEST")

	interp.state.current_location = "LOC_DIFFERENT1"
	interp.state.pending_location = "LOC_DIFFERENT1"
	step("SUR")
	check(interp.state.current_location == "LOC_DIFFERENT3", "SUR from LOC_DIFFERENT1 reaches LOC_DIFFERENT3")
	step("ESTE")
	check(interp.state.current_location == "LOC_DIFFERENT2", "ESTE from LOC_DIFFERENT3 reaches LOC_DIFFERENT2")
	step("SUR")
	check(interp.state.current_location == "LOC_DEADEND13", "SUR from LOC_DIFFERENT2 reaches LOC_DEADEND13")

	check(illu.resolve_scene_id("LOC_DEADEND13", illu.resolve_visual_state("LOC_DEADEND13", interp.state)) == "LOC_DEADEND13", "VEND_BLOCKS resolves LOC_DEADEND13")
	var bad_dir := step("SUR")
	check(interp.state.current_location == "LOC_DEADEND13", "SUR at blocked vending machine bounces via LOC_BADDIRECTION to LOC_DEADEND13")
	check(not bad_dir.is_empty(), "LOC_BADDIRECTION emits Spanish description")

	interp.state.object_place["COINS"] = GameState.CARRIED
	step("DEJAR LAS MONEDAS")
	check(not interp.state.is_carried("COINS"), "DEJAR LAS MONEDAS consumes COINS at vending machine")
	check(String(interp.state.object_place.get("BATTERY", "")) == "LOC_DEADEND13", "BATTERY dispensed in LOC_DEADEND13")
	check(interp.state.state_of("BATTERY") == "FRESH_BATTERIES", "BATTERY is FRESH_BATTERIES")

	interp.state.lamp_energy = 5
	step("COGER LAS PILAS")
	check(interp.state.is_carried("BATTERY"), "COGER LAS PILAS picks up BATTERY")
	check(interp.state.lamp_energy > 5, "taking FRESH_BATTERIES recharges lamp_energy")
	check(interp.state.state_of("BATTERY") == "DEAD_BATTERIES", "BATTERY drained to DEAD_BATTERIES")

	step("ATACAR LA MAQUINA")
	check(interp.state.state_of("VEND") == "VEND_UNBLOCKS", "ATACAR LA MAQUINA swings vending machine open")
	check(illu.resolve_scene_id("LOC_DEADEND13", illu.resolve_visual_state("LOC_DEADEND13", interp.state)) == "LOC_DEADEND13_UNBLOCKED", "VEND_UNBLOCKS resolves LOC_DEADEND13_UNBLOCKED")

	step("SUR")
	check(interp.state.current_location == "LOC_ROUGHHEWN", "SUR passes open vending machine to LOC_ROUGHHEWN")
	step("SUR")
	check(interp.state.current_location == "LOC_LARGE", "SUR from LOC_ROUGHHEWN reaches LOC_LARGE")

	# 3. Ogre (LOC_LARGE) & Storeroom (LOC_STOREROOM)
	var ogre_block := step("NORTE")
	check(interp.state.current_location == "LOC_LARGE", "NORTE in LOC_LARGE blocked by OGRE")
	check(not ogre_block.is_empty(), "OGRE_SNARL emitted in Spanish")

	interp.state.object_place["AXE"] = GameState.CARRIED
	var axe_ogre := step("TIRAR EL HACHA")
	check(not interp.state.is_carried("AXE"), "TIRAR EL HACHA throws AXE at OGRE (CAR-QA-004-FIX)")
	check(not axe_ogre.contains("Soltado:"), "TIRAR EL HACHA at OGRE does not passively drop axe")
	step("COGER EL HACHA")

	step("ATACAR AL OGRO")
	check(String(interp.state.object_place.get("OGRE", "")) == "LOC_LARGE", "ATACAR AL OGRO without dwarves leaves OGRE in LOC_LARGE")

	interp.state.dflag = 3
	interp.state.dwarves[1].loc = "LOC_LARGE"
	interp.state.dwarves[1].seen = true
	interp.state.dwarves[1].oldloc = "LOC_LARGE"
	var panic_out := step("ATACAR AL OGRO")
	check(String(interp.state.object_place.get("OGRE", "")) == "LOC_NOWHERE", "ATACAR AL OGRO with dwarf present drives off OGRE")
	check(not panic_out.is_empty(), "OGRE_PANIC emitted in Spanish")

	step("NORTE")
	check(interp.state.current_location == "LOC_STOREROOM", "NORTE from LOC_LARGE reaches LOC_STOREROOM")
	step("MIRAR")
	step("SALIR")
	check(interp.state.current_location == "LOC_LARGE", "SALIR returns to LOC_LARGE")
	step("OESTE")
	check(interp.state.current_location == "LOC_ROUGHHEWN", "OESTE returns to LOC_ROUGHHEWN")
	step("NORTE")
	check(interp.state.current_location == "LOC_DEADEND13", "NORTE returns to LOC_DEADEND13")
	step("SALIR")
	check(interp.state.current_location == "LOC_DIFFERENT2", "SALIR returns to LOC_DIFFERENT2")

	# 4. Verify 17/17 CH_WITT_DIFFERENT standing room visual coverage & audio biome
	var ch9_standing := 0
	for lid in world.structural_catalog.get_location_ids():
		var ldata: Dictionary = world.get_structural_location(lid)
		if String(ldata.get("chapter_id", "")) != "CH_WITT_DIFFERENT":
			continue
		if bool(ldata.get("is_null", false)) or bool(ldata.get("is_forced", false)) or bool(ldata.get("is_transient", false)) or bool(ldata.get("is_lethal", false)):
			continue
		ch9_standing += 1
		var vs := illu.resolve_visual_state(lid, interp.state)
		var sc := illu.resolve_scene_id(lid, vs)
		check(illu.progressive_sources.has(sc), "CH_WITT_DIFFERENT standing room covered: " + lid)
		check(audio.classify_biome(lid, world) == "cavern", "CH_WITT_DIFFERENT room biome is cavern: " + lid)
	check(ch9_standing == 17, "CH_WITT_DIFFERENT has 17 standing rooms (got %d)" % ch9_standing)

	# 5. Observational Spanish phrasing probes
	var pv := Interpreter.new(world)
	pv.rng.set_seed(12345)
	pv.state.current_location = "LOC_DEADEND13"
	pv.state.pending_location = "LOC_DEADEND13"
	pv.state.object_place["LAMP"] = GameState.CARRIED
	pv.state.set_state("LAMP", "LAMP_BRIGHT")
	pv.state.dflag = 0

	pv.state.object_place["COINS"] = GameState.CARRIED
	print("PROBE [meter_monedas] 'METER LAS MONEDAS' -> %s | battery=%s" % [" | ".join(pv.submit("METER LAS MONEDAS")).replace("\n", " "), String(pv.state.object_place.get("BATTERY", ""))])
	pv.state.object_place["COINS"] = GameState.CARRIED
	print("PROBE [echar_monedas] 'ECHAR LAS MONEDAS' -> %s | battery=%s" % [" | ".join(pv.submit("ECHAR LAS MONEDAS")).replace("\n", " "), String(pv.state.object_place.get("BATTERY", ""))])
	pv.state.object_place["COINS"] = GameState.CARRIED
	print("PROBE [insertar_monedas] 'INSERTAR LAS MONEDAS' -> %s | battery=%s" % [" | ".join(pv.submit("INSERTAR LAS MONEDAS")).replace("\n", " "), String(pv.state.object_place.get("BATTERY", ""))])

	print("PROBE [leer_maquina] 'LEER LA MAQUINA' -> %s" % [" | ".join(pv.submit("LEER LA MAQUINA")).replace("\n", " ")])
	print("PROBE [golpear_maquina] 'GOLPEAR LA MAQUINA' -> %s | vend=%s" % [" | ".join(pv.submit("GOLPEAR LA MAQUINA")).replace("\n", " "), pv.state.state_of("VEND")])
	pv.state.set_state("VEND", "VEND_BLOCKS")
	print("PROBE [romper_maquina] 'ROMPER LA MAQUINA' -> %s | vend=%s" % [" | ".join(pv.submit("ROMPER LA MAQUINA")).replace("\n", " "), pv.state.state_of("VEND")])
	print("PROBE [empuja_maquina] 'EMPUJAR LA MAQUINA' -> %s | vend=%s" % [" | ".join(pv.submit("EMPUJAR LA MAQUINA")).replace("\n", " "), pv.state.state_of("VEND")])

	pv.state.object_place["BATTERY"] = "LOC_DEADEND13"
	pv.state.set_state("BATTERY", "FRESH_BATTERIES")
	print("PROBE [coger_baterias] 'COGER LAS BATERIAS' -> %s | bat=%s" % [" | ".join(pv.submit("COGER LAS BATERIAS")).replace("\n", " "), str(pv.state.is_carried("BATTERY"))])

	pv.state.current_location = "LOC_DIFFERENT1"
	pv.state.pending_location = "LOC_DIFFERENT1"
	print("PROBE [volver_different] 'VOLVER' -> %s" % [" | ".join(pv.submit("VOLVER")).replace("\n", " ")])

	pv.state.current_location = "LOC_LARGE"
	pv.state.pending_location = "LOC_LARGE"
	print("PROBE [alimentar_ogro] 'ALIMENTAR AL OGRO' -> %s" % [" | ".join(pv.submit("ALIMENTAR AL OGRO")).replace("\n", " ")])

	illu.free()
	audio.free()
	print("test_playtest_ch09: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
