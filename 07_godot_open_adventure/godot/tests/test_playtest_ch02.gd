# CAR-QA-002: Spanish Playtester QA session for CH_02 (Cave Entry / CH_ENTRY).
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
	print("CMD: %-20s -> LOC=%-15s SCENE=%-20s BIOME=%-7s | %s" % [cmd, loc, scene, biome, joined])
	return "\n".join(out)


func _run() -> void:
	print("Running CAR-QA-002: CH_02 Cave Entry Spanish Playtest")
	world = WorldData.load_default()
	interp = Interpreter.new(world)
	illu = IllustrationView.new(world)
	audio = AudioController.new()
	root.add_child(audio)

	# 1. Enter CH_02 from surface in Spanish
	step("ENTRAR")
	step("COGER LAS LLAVES")
	step("TOMAR LA LAMPARA")
	step("SALIR")
	step("SUR")
	step("SUR")
	step("SUR")
	step("ABRIR LA REJA")
	step("BAJAR")
	check(interp.state.current_location == "LOC_BELOWGRATE", "enters LOC_BELOWGRATE")
	check(audio.classify_biome("LOC_BELOWGRATE", world) == "cavern", "LOC_BELOWGRATE biome is cavern")

	# 2. Cobble + Cage + Debris in Darkness (PITCH_DARK) + Lamp + Rod
	step("GATEAR")
	check(interp.state.current_location == "LOC_COBBLE", "GATEAR reaches LOC_COBBLE")
	check(illu.resolve_scene_id("LOC_COBBLE", "") == "LOC_COBBLE", "LOC_COBBLE scene resolves")
	step("COGER LA JAULA")
	check(interp.state.is_carried("CAGE"), "COGER LA JAULA picks up CAGE")

	var dark_out := step("OESTE")
	check(interp.state.current_location == "LOC_DEBRIS", "OESTE reaches LOC_DEBRIS")
	check(interp._is_dark_here(), "LOC_DEBRIS is dark with lamp off")
	check(illu.resolve_visual_state("LOC_DEBRIS", interp.state, interp._is_dark_here()) == "PITCH_DARK", "LOC_DEBRIS resolves PITCH_DARK when unlit")
	check(dark_out.contains("boca de lobo") or dark_out.contains("oscur"), "darkness message printed in Spanish")

	var lit_out := step("ENCENDER LA LAMPARA")
	check(interp.state.state_of("LAMP") == "LAMP_BRIGHT", "ENCENDER LA LAMPARA lights lamp")
	check(illu.resolve_visual_state("LOC_DEBRIS", interp.state, interp._is_dark_here()) == "", "LOC_DEBRIS clears PITCH_DARK when lit")
	check(illu.resolve_scene_id("LOC_DEBRIS", "") == "LOC_DEBRIS", "LOC_DEBRIS scene resolves")
	check(lit_out.contains("escombros") or lit_out.contains("vara") or lit_out.contains("lámpara"), "lighting lamp re-describes LOC_DEBRIS in Spanish")

	step("COGER LA VARA")
	check(interp.state.is_carried("ROD"), "COGER LA VARA picks up ROD")

	# 3. XYZZY round-trip (LOC_DEBRIS <-> LOC_BUILDING)
	step("XYZZY")
	check(interp.state.current_location == "LOC_BUILDING", "XYZZY teleports from LOC_DEBRIS to LOC_BUILDING")
	step("XYZZY")
	check(interp.state.current_location == "LOC_DEBRIS", "XYZZY returns from LOC_BUILDING to LOC_DEBRIS")

	# 4. Awkward Canyon + Bird Chamber + Bird/Rod puzzle
	step("SUBIR")
	check(interp.state.current_location == "LOC_AWKWARD", "SUBIR reaches LOC_AWKWARD")
	step("OESTE")
	check(interp.state.current_location == "LOC_BIRDCHAMBER", "OESTE reaches LOC_BIRDCHAMBER")
	step("COGER EL PAJARO")
	check(not interp.state.is_carried("BIRD"), "bird evades while ROD is carried")
	step("DEJAR LA VARA")
	step("COGER EL PAJARO")
	check(interp.state.is_carried("BIRD") and interp.state.state_of("BIRD") == "BIRD_CAGED", "COGER EL PAJARO cages bird once ROD is dropped")
	step("COGER LA VARA")

	# 5. Pit Top + Crack + Hall of Mists + Nugget + Dome weight trap
	step("OESTE")
	check(interp.state.current_location == "LOC_PITTOP", "OESTE reaches LOC_PITTOP")
	var crack_out := step("OESTE")
	check(interp.state.current_location == "LOC_PITTOP" and not crack_out.is_empty(), "LOC_CRACK bounces safely back to LOC_PITTOP")
	step("BAJAR")
	check(interp.state.current_location == "LOC_MISTHALL", "BAJAR reaches LOC_MISTHALL")
	check(audio.classify_biome("LOC_MISTHALL", world) == "cavern", "LOC_MISTHALL biome is cavern")

	step("SUR")
	check(interp.state.current_location == "LOC_NUGGET", "SUR reaches LOC_NUGGET")
	step("COGER EL ORO")
	check(interp.state.is_carried("NUGGET"), "COGER EL ORO picks up NUGGET")
	step("NORTE")
	check(interp.state.current_location == "LOC_MISTHALL", "NORTE returns to LOC_MISTHALL")

	var dome_out := step("SUBIR")
	check(interp.state.current_location == "LOC_MISTHALL", "LOC_DOME blocks climbing up while carrying NUGGET")
	check(not dome_out.is_empty(), "LOC_DOME prints Spanish refusal")
	step("DEJAR EL ORO")
	step("SUBIR")
	check(interp.state.current_location == "LOC_PITTOP", "SUBIR succeeds once NUGGET is dropped")
	step("BAJAR")
	step("COGER EL ORO")

	# 6. Crystal Bridge (FISSURE) + East Bank / West Bank + Diamonds
	step("OESTE")
	check(interp.state.current_location == "LOC_EASTBANK", "OESTE reaches LOC_EASTBANK")
	check(audio.classify_biome("LOC_EASTBANK", world) == "water", "LOC_EASTBANK biome is water")
	check(illu.resolve_scene_id("LOC_EASTBANK", illu.resolve_visual_state("LOC_EASTBANK", interp.state)) == "LOC_EASTBANK", "LOC_EASTBANK starts unbridged")

	step("CRUZAR")
	check(interp.state.current_location == "LOC_EASTBANK", "unbridged fissure blocks CRUZAR")
	step("AGITAR LA VARA")
	check(interp.state.state_of("FISSURE") == "BRIDGED", "AGITAR LA VARA bridges fissure")
	check(illu.resolve_scene_id("LOC_EASTBANK", illu.resolve_visual_state("LOC_EASTBANK", interp.state)) == "LOC_EASTBANK_BRIDGED", "LOC_EASTBANK visual updates to LOC_EASTBANK_BRIDGED")

	step("CRUZAR")
	check(interp.state.current_location == "LOC_WESTBANK", "CRUZAR crosses to LOC_WESTBANK")
	check(audio.classify_biome("LOC_WESTBANK", world) == "water", "LOC_WESTBANK biome is water")
	check(illu.resolve_scene_id("LOC_WESTBANK", illu.resolve_visual_state("LOC_WESTBANK", interp.state)) == "LOC_WESTBANK_BRIDGED", "LOC_WESTBANK shows LOC_WESTBANK_BRIDGED")

	var diam_out := step("COGER LOS DIAMANTES")
	check(interp.state.is_carried("OBJ_51") and diam_out.contains("diamantes"), "COGER LOS DIAMANTES picks up DIAMONDS (OBJ_51)")
	step("CRUZAR")
	check(interp.state.current_location == "LOC_EASTBANK", "CRUZAR returns to LOC_EASTBANK")
	step("AGITAR LA VARA")
	check(interp.state.state_of("FISSURE") == "UNBRIDGED", "second AGITAR LA VARA unbridges fissure")
	check(illu.resolve_scene_id("LOC_EASTBANK", illu.resolve_visual_state("LOC_EASTBANK", interp.state)) == "LOC_EASTBANK", "LOC_EASTBANK visual returns to unbridged")

	# 7. Verify 10/10 CH_ENTRY standing room coverage
	var ch_entry_standing := 0
	for lid in world.structural_catalog.get_location_ids():
		var ldata: Dictionary = world.get_structural_location(lid)
		if String(ldata.get("chapter_id", "")) != "CH_ENTRY":
			continue
		if bool(ldata.get("is_null", false)) or bool(ldata.get("is_forced", false)) or bool(ldata.get("is_transient", false)) or bool(ldata.get("is_lethal", false)):
			continue
		ch_entry_standing += 1
		var vs := illu.resolve_visual_state(lid, interp.state)
		var sc := illu.resolve_scene_id(lid, vs)
		check(illu.progressive_sources.has(sc), "CH_ENTRY standing room covered: " + lid)
	check(ch_entry_standing == 10, "CH_ENTRY has 10 standing rooms (got %d)" % ch_entry_standing)

	# 8. Resolved P1 Spanish parser ergonomics (QA-02-01: ENJAULAR/ATRAPAR PAJARO)
	var p_bird := Interpreter.new(world)
	p_bird.state.current_location = "LOC_BIRDCHAMBER"
	p_bird.state.object_place["CAGE"] = GameState.CARRIED
	p_bird.state.object_place["BIRD"] = "LOC_BIRDCHAMBER"
	p_bird.submit("ENJAULAR AL PAJARO")
	check(p_bird.state.is_carried("BIRD") and p_bird.state.state_of("BIRD") == "BIRD_CAGED", "QA-02-01: ENJAULAR AL PAJARO cages bird")

	var p_bird2 := Interpreter.new(world)
	p_bird2.state.current_location = "LOC_BIRDCHAMBER"
	p_bird2.state.object_place["CAGE"] = GameState.CARRIED
	p_bird2.state.object_place["BIRD"] = "LOC_BIRDCHAMBER"
	p_bird2.submit("ATRAPAR AL PAJARO")
	check(p_bird2.state.is_carried("BIRD") and p_bird2.state.state_of("BIRD") == "BIRD_CAGED", "QA-02-01: ATRAPAR AL PAJARO cages bird")

	var p_gold := Interpreter.new(world)
	p_gold.state.current_location = "LOC_NUGGET"
	print("PROBE [coger_pepita] 'COGER PEPITA' -> %s | carried=%s" % [" | ".join(p_gold.submit("COGER PEPITA")).replace("\n", " "), str(p_gold.state.is_carried("NUGGET"))])

	var p_wave := Interpreter.new(world)
	p_wave.state.current_location = "LOC_EASTBANK"
	p_wave.state.object_place["ROD"] = GameState.CARRIED
	print("PROBE [blandir_vara] 'BLANDIR VARA' -> %s | fissure=%s" % [" | ".join(p_wave.submit("BLANDIR VARA")).replace("\n", " "), p_wave.state.state_of("FISSURE")])
	print("PROBE [cruzar_puente] 'CRUZAR PUENTE' -> %s | loc=%s" % [" | ".join(p_wave.submit("CRUZAR PUENTE")).replace("\n", " "), p_wave.state.current_location])
	print("PROBE [cruzar_grieta] 'CRUZAR GRIETA' -> %s | loc=%s" % [" | ".join(p_wave.submit("CRUZAR GRIETA")).replace("\n", " "), p_wave.state.current_location])

	illu.free()
	audio.free()
	print("test_playtest_ch02: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
