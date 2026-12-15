# CAR-QA-006: Spanish Playtester QA session for CH_06 (Oriental & Plover / CH_ORIENTAL_PLOVER).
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
	print("Running CAR-QA-006: CH_06 Oriental Room & Plover Passage Spanish Playtest")
	world = WorldData.load_default()
	interp = Interpreter.new(world)
	interp.rng.set_seed(12345)
	illu = IllustrationView.new(world)
	audio = AudioController.new()
	root.add_child(audio)

	# 1. Soft Room, Oriental Room, Ming Vase & Velvet Pillow, Incline
	interp.state.current_location = "LOC_SOFTROOM"
	interp.state.pending_location = "LOC_SOFTROOM"
	interp.state.object_place["LAMP"] = GameState.CARRIED
	interp.state.set_state("LAMP", "LAMP_BRIGHT")
	interp.state.dflag = 0

	step("MIRAR")
	step("COGER LA ALMOHADA")
	check(interp.state.is_carried("PILLOW"), "COGER LA ALMOHADA picks up PILLOW")
	step("OESTE")
	check(interp.state.current_location == "LOC_SWISSCHEESE", "OESTE from LOC_SOFTROOM reaches LOC_SWISSCHEESE")
	step("ORIENTAL")
	check(interp.state.current_location == "LOC_ORIENTAL", "ORIENTAL from LOC_SWISSCHEESE reaches LOC_ORIENTAL")

	step("COGER EL JARRON")
	check(interp.state.is_carried("VASE"), "COGER EL JARRON picks up VASE")
	step("DEJAR LA ALMOHADA")
	check(interp.state.object_place["PILLOW"] == "LOC_ORIENTAL", "DEJAR LA ALMOHADA drops PILLOW in LOC_ORIENTAL")
	step("DEJAR EL JARRON")
	check(interp.state.state_of("VASE") == "VASE_WHOLE", "DEJAR EL JARRON onto PILLOW keeps VASE_WHOLE")
	step("COGER EL JARRON")
	check(interp.state.is_carried("VASE"), "COGER EL JARRON picks up VASE again")

	interp.state.current_location = "LOC_INCLINE"
	interp.state.pending_location = "LOC_INCLINE"
	step("NORTE")
	check(interp.state.current_location == "LOC_WATERFALL", "NORTE from LOC_INCLINE reaches LOC_WATERFALL")
	interp.state.current_location = "LOC_INCLINE"
	interp.state.pending_location = "LOC_INCLINE"
	step("BAJAR")
	check(interp.state.current_location == "LOC_LOWROOM", "BAJAR from LOC_INCLINE reaches LOC_LOWROOM")

	# 2. Misty Cavern, Alcove, Plover Room & Dark Room (Special 1 & Special 2)
	interp.state.current_location = "LOC_ORIENTAL"
	interp.state.pending_location = "LOC_ORIENTAL"
	step("NORTE")
	check(interp.state.current_location == "LOC_MISTY", "NORTE from LOC_ORIENTAL reaches LOC_MISTY")
	step("OESTE")
	check(interp.state.current_location == "LOC_ALCOVE", "OESTE from LOC_MISTY reaches LOC_ALCOVE")

	var bulk_out := step("ESTE")
	check(interp.state.current_location == "LOC_ALCOVE", "Special 1: carrying LAMP + VASE blocks ESTE in LOC_ALCOVE")
	check(not bulk_out.is_empty(), "Special 1 emits Spanish MUST_DROP refusal")

	step("DEJAR LA LAMPARA")
	step("DEJAR EL JARRON")
	step("ESTE")
	check(interp.state.current_location == "LOC_PLOVER", "ESTE with empty hands passes Special 1 to LOC_PLOVER")
	step("COGER LA ESMERALDA")
	check(interp.state.is_carried("EMERALD"), "COGER LA ESMERALDA picks up EMERALD")

	step("OESTE")
	check(interp.state.current_location == "LOC_ALCOVE", "carrying only EMERALD passes Special 1 back to LOC_ALCOVE")
	step("ESTE")
	check(interp.state.current_location == "LOC_PLOVER", "carrying only EMERALD returns to LOC_PLOVER")

	# Special 2 regression checks (CAR-QA-006-FIX): PLOVER while carrying EMERALD
	var sp2_out := step("PLOVER")
	check(interp.state.current_location == "LOC_Y2", "Special 2: PLOVER while carrying EMERALD teleports to LOC_Y2")
	check(String(interp.state.object_place.get("EMERALD", "")) == "LOC_PLOVER", "Special 2 drops EMERALD in LOC_PLOVER")
	check(interp.state.travel_outcome == GameState.TravelOutcome.ARRIVED, "Special 2 completes with ARRIVED (no DEPENDENCY_PENDING)")
	check(not sp2_out.is_empty(), "Special 2 emits Spanish transit output")

	# Reverse Special 2 from LOC_Y2 while carrying EMERALD
	interp.state.object_place["EMERALD"] = GameState.CARRIED
	step("PLOVER")
	check(interp.state.current_location == "LOC_PLOVER", "Special 2 reverse: PLOVER from LOC_Y2 with EMERALD teleports to LOC_PLOVER")
	check(String(interp.state.object_place.get("EMERALD", "")) == "LOC_Y2", "Special 2 reverse drops EMERALD at LOC_Y2")
	check(interp.state.travel_outcome == GameState.TravelOutcome.ARRIVED, "Special 2 reverse arrives cleanly")
	interp.state.object_place["EMERALD"] = "LOC_PLOVER"

	# Dark Room
	interp.state.object_place["LAMP"] = GameState.CARRIED
	interp.state.set_state("LAMP", "LAMP_BRIGHT")
	step("NORESTE")
	check(interp.state.current_location == "LOC_DARKROOM", "NORESTE from LOC_PLOVER reaches LOC_DARKROOM")
	var tablet_out := step("LEER LA TABLILLA")
	check(not tablet_out.is_empty(), "LEER LA TABLILLA emits Spanish tablet inscription")
	step("COGER LA PIRAMIDE")
	check(interp.state.is_carried("PYRAMID"), "COGER LA PIRAMIDE picks up PYRAMID")
	step("SUR")
	check(interp.state.current_location == "LOC_PLOVER", "SUR from LOC_DARKROOM returns to LOC_PLOVER")

	# 3. Shell Room, Arched Hall, Giant Clam -> Oyster & Pearl
	interp.state.current_location = "LOC_SHELLROOM"
	interp.state.pending_location = "LOC_SHELLROOM"
	interp.state.object_place["LAMP"] = GameState.CARRIED
	interp.state.set_state("LAMP", "LAMP_BRIGHT")
	interp.state.object_place["TRIDENT"] = GameState.CARRIED

	step("ARRIBA")
	check(interp.state.current_location == "LOC_ARCHED", "ARRIBA from LOC_SHELLROOM reaches LOC_ARCHED")
	step("BAJAR")
	check(interp.state.current_location == "LOC_SHELLROOM", "BAJAR from LOC_ARCHED returns to LOC_SHELLROOM")

	step("COGER LA ALMEJA")
	check(interp.state.is_carried("CLAM"), "COGER LA ALMEJA picks up CLAM")
	var clam_block := step("SUR")
	check(interp.state.current_location == "LOC_SHELLROOM", "carrying CLAM blocks SUR in LOC_SHELLROOM")
	check(not clam_block.is_empty(), "CLAM_BLOCKER emits Spanish refusal")

	step("DEJAR LA ALMEJA")
	var open_clam := step("ABRIR LA ALMEJA")
	check(String(interp.state.object_place.get("OYSTER", "")) == "LOC_SHELLROOM", "ABRIR LA ALMEJA with TRIDENT transforms CLAM into OYSTER")
	check(String(interp.state.object_place.get("PEARL", "")) == "LOC_CULDESAC", "ABRIR LA ALMEJA places PEARL in LOC_CULDESAC")
	check(not open_clam.is_empty(), "ABRIR LA ALMEJA emits Spanish description")

	step("BAJAR")
	check(interp.state.current_location == "LOC_SLOPING1", "BAJAR from LOC_SHELLROOM reaches LOC_SLOPING1")
	step("BAJAR")
	check(interp.state.current_location == "LOC_CULDESAC", "BAJAR from LOC_SLOPING1 reaches LOC_CULDESAC")
	step("COGER LA PERLA")
	check(interp.state.is_carried("PEARL"), "COGER LA PERLA picks up PEARL")
	step("ARRIBA")
	check(interp.state.current_location == "LOC_SLOPING1", "ARRIBA returns to LOC_SLOPING1")
	step("ARRIBA")
	check(interp.state.current_location == "LOC_SHELLROOM", "ARRIBA returns to LOC_SHELLROOM")
	step("SUR")
	check(interp.state.current_location == "LOC_COMPLEX", "SUR from LOC_SHELLROOM without clam/oyster reaches LOC_COMPLEX")

	# 4. Verify 11/11 CH_ORIENTAL_PLOVER standing room visual coverage & audio biome
	var ch6_standing := 0
	for lid in world.structural_catalog.get_location_ids():
		var ldata: Dictionary = world.get_structural_location(lid)
		if String(ldata.get("chapter_id", "")) != "CH_ORIENTAL_PLOVER":
			continue
		if bool(ldata.get("is_null", false)) or bool(ldata.get("is_forced", false)) or bool(ldata.get("is_transient", false)) or bool(ldata.get("is_lethal", false)):
			continue
		ch6_standing += 1
		var vs := illu.resolve_visual_state(lid, interp.state)
		var sc := illu.resolve_scene_id(lid, vs)
		check(illu.progressive_sources.has(sc), "CH_ORIENTAL_PLOVER standing room covered: " + lid)
		check(audio.classify_biome(lid, world) in ["cavern", "water"], "CH_ORIENTAL_PLOVER biome valid: " + lid)
	check(ch6_standing == 11, "CH_ORIENTAL_PLOVER has 11 standing rooms (got %d)" % ch6_standing)

	# 5. Observational Spanish phrasing probes
	var p := Interpreter.new(world)
	p.rng.set_seed(12345)
	p.state.object_place["LAMP"] = GameState.CARRIED
	p.state.set_state("LAMP", "LAMP_BRIGHT")
	p.state.dflag = 0

	p.state.current_location = "LOC_ORIENTAL"
	p.state.pending_location = "LOC_ORIENTAL"
	print("PROBE [coger_vasija] 'COGER LA VASIJA' -> %s | vase=%s" % [" | ".join(p.submit("COGER LA VASIJA")).replace("\n", " "), str(p.state.is_carried("VASE"))])
	print("PROBE [dejar_jarron_sin_almohada] 'DEJAR EL JARRON' -> %s | state=%s" % [" | ".join(p.submit("DEJAR EL JARRON")).replace("\n", " "), p.state.state_of("VASE")])

	p.state.current_location = "LOC_SOFTROOM"
	p.state.pending_location = "LOC_SOFTROOM"
	print("PROBE [coger_cojin] 'COGER EL COJIN' -> %s | pillow=%s" % [" | ".join(p.submit("COGER EL COJIN")).replace("\n", " "), str(p.state.is_carried("PILLOW"))])

	p.state.current_location = "LOC_PLOVER"
	p.state.pending_location = "LOC_PLOVER"
	print("PROBE [oscuro] 'OSCURO' from LOC_PLOVER -> %s | loc=%s" % [" | ".join(p.submit("OSCURO")).replace("\n", " "), p.state.current_location])

	p.state.current_location = "LOC_CULDESAC"
	p.state.pending_location = "LOC_CULDESAC"
	print("PROBE [conchas] 'CONCHAS' from LOC_CULDESAC -> %s | loc=%s" % [" | ".join(p.submit("CONCHAS")).replace("\n", " "), p.state.current_location])

	var pc := Interpreter.new(world)
	pc.rng.set_seed(12345)
	pc.state.current_location = "LOC_SHELLROOM"
	pc.state.pending_location = "LOC_SHELLROOM"
	pc.state.object_place["LAMP"] = GameState.CARRIED
	pc.state.set_state("LAMP", "LAMP_BRIGHT")
	pc.state.dflag = 0
	print("PROBE [abrir_sin_tridente] 'ABRIR LA ALMEJA' (no trident) -> %s" % [" | ".join(pc.submit("ABRIR LA ALMEJA")).replace("\n", " ")])
	pc.state.object_place["TRIDENT"] = GameState.CARRIED
	print("PROBE [romper_almeja] 'ROMPER LA ALMEJA' -> %s | oyster=%s" % [" | ".join(pc.submit("ROMPER LA ALMEJA")).replace("\n", " "), String(pc.state.object_place.get("OYSTER", ""))])
	pc.submit("ABRIR LA ALMEJA")
	print("PROBE [leer_ostra] 'LEER LA OSTRA' -> %s" % [" | ".join(pc.submit("LEER LA OSTRA")).replace("\n", " ")])

	var pa := Interpreter.new(world)
	pa.state.current_location = "LOC_ALCOVE"
	pa.state.pending_location = "LOC_ALCOVE"
	pa.state.dflag = 0
	print("PROBE [entrar_pasadizo] 'ENTRAR EN EL PASADIZO' -> %s | loc=%s" % [" | ".join(pa.submit("ENTRAR EN EL PASADIZO")).replace("\n", " "), pa.state.current_location])

	illu.free()
	audio.free()
	print("test_playtest_ch06: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
