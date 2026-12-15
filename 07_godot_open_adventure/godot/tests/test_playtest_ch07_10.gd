# CAR-QA-007: Spanish Playtester QA session for CH_07 (CH_RESERVOIR) & CH_10 (CH_Y2_WINDOWS).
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
	print("CMD: %-22s -> LOC=%-17s SCENE=%-22s BIOME=%-7s | %s" % [cmd, loc, scene, biome, joined])
	return "\n".join(out)


func _run() -> void:
	print("Running CAR-QA-007: CH_07 Reservoir & CH_10 Y2/Windows Spanish Playtest")
	world = WorldData.load_default()
	interp = Interpreter.new(world)
	interp.rng.set_seed(12345)
	illu = IllustrationView.new(world)
	audio = AudioController.new()
	root.add_child(audio)

	# 1. CH_07 Mirror Canyon & Reservoir (Z'ZZZ)
	interp.state.current_location = "LOC_MIRRORCANYON"
	interp.state.pending_location = "LOC_MIRRORCANYON"
	interp.state.object_place["LAMP"] = GameState.CARRIED
	interp.state.set_state("LAMP", "LAMP_BRIGHT")
	interp.state.dflag = 0

	step("MIRAR")
	check(illu.resolve_scene_id("LOC_MIRRORCANYON", illu.resolve_visual_state("LOC_MIRRORCANYON", interp.state)) == "LOC_MIRRORCANYON", "MIRROR_UNBROKEN resolves LOC_MIRRORCANYON")
	interp.state.set_state("MIRROR", "MIRROR_BROKEN")
	check(illu.resolve_scene_id("LOC_MIRRORCANYON", illu.resolve_visual_state("LOC_MIRRORCANYON", interp.state)) == "LOC_MIRRORCANYON_BROKEN", "MIRROR_BROKEN resolves LOC_MIRRORCANYON_BROKEN")
	interp.state.set_state("MIRROR", "MIRROR_UNBROKEN")

	step("NORTE")
	check(interp.state.current_location == "LOC_RESERVOIR", "NORTE from LOC_MIRRORCANYON reaches LOC_RESERVOIR")
	check(audio.classify_biome("LOC_RESERVOIR", world) == "water", "LOC_RESERVOIR biome is water")
	check(illu.resolve_scene_id("LOC_RESERVOIR", illu.resolve_visual_state("LOC_RESERVOIR", interp.state)) == "LOC_RESERVOIR", "WATERS_UNPARTED resolves LOC_RESERVOIR")

	var blocked_res := step("NORTE")
	check(interp.state.current_location == "LOC_RESERVOIR", "NORTE blocked at unparted reservoir")
	check(not blocked_res.is_empty(), "unparted reservoir emits Spanish refusal")

	var part_out := step(interp.zzword)
	check(interp.state.state_of("RESER") == "WATERS_PARTED", "bare zzword parts reservoir waters")
	check(illu.resolve_scene_id("LOC_RESERVOIR", illu.resolve_visual_state("LOC_RESERVOIR", interp.state)) == "LOC_RESERVOIR_PARTED", "WATERS_PARTED resolves LOC_RESERVOIR_PARTED")
	check(not part_out.is_empty(), "parting waters emits Spanish description")

	step("NORTE")
	check(interp.state.current_location == "LOC_RESBOTTOM", "NORTE crosses parted reservoir to LOC_RESBOTTOM")
	step("NORTE")
	check(interp.state.current_location == "LOC_RESNORTH", "NORTE reaches LOC_RESNORTH")

	# Fatal zzword in LOC_RESBOTTOM
	var pf_res := Interpreter.new(world)
	pf_res.state.current_location = "LOC_RESBOTTOM"
	pf_res.state.pending_location = "LOC_RESBOTTOM"
	pf_res.state.object_place["LAMP"] = GameState.CARRIED
	pf_res.state.set_state("LAMP", "LAMP_BRIGHT")
	pf_res.submit(pf_res.zzword)
	check(pf_res.state.travel_outcome == GameState.TravelOutcome.DEATH_PENDING, "bare zzword in LOC_RESBOTTOM is fatal (DEATH_PENDING)")

	# 2. CH_07 Cliff Ascent (RABBITFOOT), LOC_REACHDEAD & LOC_WINDOW2
	step("NOROESTE")
	check(interp.state.current_location == "LOC_TREACHEROUS", "NOROESTE from LOC_RESNORTH reaches LOC_TREACHEROUS")
	step("SUBIR")
	check(interp.state.current_location == "LOC_STEEP", "SUBIR reaches LOC_STEEP")
	step("SUBIR")
	check(interp.state.current_location == "LOC_CLIFFBASE", "SUBIR reaches LOC_CLIFFBASE")
	step("TREPAR")
	check(interp.state.current_location == "LOC_CLIFFACE", "TREPAR reaches LOC_CLIFFACE")

	# Fatal climb without RABBITFOOT
	var pf_cliff := Interpreter.new(world)
	pf_cliff.state.current_location = "LOC_CLIFFACE"
	pf_cliff.state.pending_location = "LOC_CLIFFACE"
	pf_cliff.state.object_place["LAMP"] = GameState.CARRIED
	pf_cliff.state.set_state("LAMP", "LAMP_BRIGHT")
	pf_cliff.submit("SUBIR")
	check(pf_cliff.state.current_location == "LOC_FOOTSLIP", "SUBIR without RABBITFOOT slips to LOC_FOOTSLIP")
	check(pf_cliff.state.travel_outcome == GameState.TravelOutcome.DEATH_PENDING, "LOC_FOOTSLIP sets DEATH_PENDING")

	# Climb with RABBITFOOT
	interp.state.object_place["RABBITFOOT"] = GameState.CARRIED
	step("SUBIR")
	check(interp.state.current_location == "LOC_CLIFFLEDGE", "SUBIR with RABBITFOOT transits LOC_CLIFFTOP to LOC_CLIFFLEDGE")
	check(interp.visit_log.has("LOC_CLIFFTOP"), "LOC_CLIFFTOP visited in climb")
	step("NORESTE")
	check(interp.state.current_location == "LOC_REACHDEAD", "NORESTE reaches LOC_REACHDEAD")
	step("COGER EL EBANO")
	check(interp.state.is_carried("OBJ_69"), "COGER EL EBANO picks up OBJ_69")
	step("SUROESTE")
	check(interp.state.current_location == "LOC_CLIFFLEDGE", "SUROESTE returns to LOC_CLIFFLEDGE")
	step("BAJAR")
	check(interp.state.current_location == "LOC_CLIFFACE", "BAJAR returns to LOC_CLIFFACE")

	# LOC_WINDOW2
	interp.state.current_location = "LOC_WINDOW2"
	interp.state.pending_location = "LOC_WINDOW2"
	step("OESTE")
	check(interp.state.current_location == "LOC_THREEJUNCTION", "OESTE from LOC_WINDOW2 reaches LOC_THREEJUNCTION")

	var pf_win := Interpreter.new(world)
	pf_win.state.current_location = "LOC_WINDOW2"
	pf_win.state.pending_location = "LOC_WINDOW2"
	pf_win.state.object_place["LAMP"] = GameState.CARRIED
	pf_win.state.set_state("LAMP", "LAMP_BRIGHT")
	pf_win.submit("SALTAR")
	check(pf_win.state.current_location == "LOC_NECKBROKE", "SALTAR from LOC_WINDOW2 reaches LOC_NECKBROKE")
	check(pf_win.state.travel_outcome == GameState.TravelOutcome.DEATH_PENDING, "LOC_NECKBROKE sets DEATH_PENDING")

	# 3. CH_10 Y2, Jumble, Window1, Broken, Small Pit Brink, Small Pit & Dusty Room
	interp.state.current_location = "LOC_BUILDING"
	interp.state.pending_location = "LOC_BUILDING"
	step("PLUGH")
	check(interp.state.current_location == "LOC_Y2", "PLUGH from LOC_BUILDING transits LOC_FOOF3 to LOC_Y2")
	step("SUR")
	check(interp.state.current_location == "LOC_FLOORHOLE", "SUR from LOC_Y2 reaches LOC_FLOORHOLE")

	interp.state.current_location = "LOC_Y2"
	interp.state.pending_location = "LOC_Y2"
	step("ESTE")
	check(interp.state.current_location == "LOC_JUMBLE", "ESTE from LOC_Y2 reaches LOC_JUMBLE")
	step("ARRIBA")
	check(interp.state.current_location == "LOC_MISTHALL", "ARRIBA from LOC_JUMBLE reaches LOC_MISTHALL")
	step("Y2")
	check(interp.state.current_location == "LOC_JUMBLE", "Y2 from LOC_MISTHALL reaches LOC_JUMBLE")
	step("Y2")
	check(interp.state.current_location == "LOC_Y2", "Y2 from LOC_JUMBLE reaches LOC_Y2")

	step("OESTE")
	check(interp.state.current_location == "LOC_WINDOW1", "OESTE from LOC_Y2 reaches LOC_WINDOW1")
	step("ESTE")
	check(interp.state.current_location == "LOC_Y2", "ESTE returns to LOC_Y2")
	step("PLUGH")
	check(interp.state.current_location == "LOC_BUILDING", "PLUGH from LOC_Y2 transits LOC_FOOF4 to LOC_BUILDING")

	interp.state.current_location = "LOC_DUSTY"
	interp.state.pending_location = "LOC_DUSTY"
	step("ESTE")
	check(interp.state.current_location == "LOC_BROKEN", "ESTE from LOC_DUSTY reaches LOC_BROKEN")
	step("ESTE")
	check(interp.state.current_location == "LOC_SMALLPITBRINK", "ESTE from LOC_BROKEN reaches LOC_SMALLPITBRINK")
	step("BAJAR")
	check(interp.state.current_location == "LOC_SMALLPIT", "BAJAR from LOC_SMALLPITBRINK reaches LOC_SMALLPIT")
	var slit_out := step("BAJAR")
	check(interp.state.current_location == "LOC_SMALLPIT", "BAJAR in LOC_SMALLPIT blocked by DONT_FIT")
	check(not slit_out.is_empty(), "DONT_FIT emits Spanish refusal")
	step("SUBIR")
	check(interp.state.current_location == "LOC_SMALLPITBRINK", "SUBIR returns to LOC_SMALLPITBRINK")
	step("OESTE")
	check(interp.state.current_location == "LOC_BROKEN", "OESTE returns to LOC_BROKEN")
	step("OESTE")
	check(interp.state.current_location == "LOC_DUSTY", "OESTE returns to LOC_DUSTY")
	step("BAJAR")
	check(interp.state.current_location == "LOC_COMPLEX", "BAJAR from LOC_DUSTY reaches LOC_COMPLEX")

	# 4. Verify 11/11 CH_RESERVOIR & 7/7 CH_Y2_WINDOWS standing room visual coverage & audio biome
	var ch7_standing := 0
	var ch10_standing := 0
	for lid in world.structural_catalog.get_location_ids():
		var ldata: Dictionary = world.get_structural_location(lid)
		var ch_id := String(ldata.get("chapter_id", ""))
		if ch_id != "CH_RESERVOIR" and ch_id != "CH_Y2_WINDOWS":
			continue
		if bool(ldata.get("is_null", false)) or bool(ldata.get("is_forced", false)) or bool(ldata.get("is_transient", false)) or bool(ldata.get("is_lethal", false)):
			continue
		if ch_id == "CH_RESERVOIR":
			ch7_standing += 1
		else:
			ch10_standing += 1
		var vs := illu.resolve_visual_state(lid, interp.state)
		var sc := illu.resolve_scene_id(lid, vs)
		check(illu.progressive_sources.has(sc), "%s standing room covered: %s" % [ch_id, lid])
		check(audio.classify_biome(lid, world) in ["cavern", "water"], "%s biome valid: %s" % [ch_id, lid])
	check(ch7_standing == 11, "CH_RESERVOIR has 11 standing rooms (got %d)" % ch7_standing)
	check(ch10_standing == 7, "CH_Y2_WINDOWS has 7 standing rooms (got %d)" % ch10_standing)

	# 5. Observational Spanish phrasing probes
	var p := Interpreter.new(world)
	p.rng.set_seed(12345)
	p.state.object_place["LAMP"] = GameState.CARRIED
	p.state.set_state("LAMP", "LAMP_BRIGHT")
	p.state.dflag = 0

	p.state.current_location = "LOC_REACHDEAD"
	p.state.pending_location = "LOC_REACHDEAD"
	print("PROBE [coger_estatuilla] 'COGER LA ESTATUILLA' -> %s | obj69=%s" % [" | ".join(p.submit("COGER LA ESTATUILLA")).replace("\n", " "), str(p.state.is_carried("OBJ_69"))])

	p.state.current_location = "LOC_MIRRORCANYON"
	p.state.pending_location = "LOC_MIRRORCANYON"
	print("PROBE [embalse] 'EMBALSE' from LOC_MIRRORCANYON -> %s | loc=%s" % [" | ".join(p.submit("EMBALSE")).replace("\n", " "), p.state.current_location])
	p.state.current_location = "LOC_MIRRORCANYON"
	p.state.pending_location = "LOC_MIRRORCANYON"
	print("PROBE [romper_espejo] 'ROMPER EL ESPEJO' -> %s | mirror=%s" % [" | ".join(p.submit("ROMPER EL ESPEJO")).replace("\n", " "), p.state.state_of("MIRROR")])

	p.state.current_location = "LOC_RESERVOIR"
	p.state.pending_location = "LOC_RESERVOIR"
	print("PROBE [decir_zzword] 'DECIR %s' -> %s | reser=%s" % [p.zzword, " | ".join(p.submit("DECIR " + p.zzword)).replace("\n", " "), p.state.state_of("RESER")])
	p.state.set_state("RESER", "WATERS_UNPARTED")
	print("PROBE [di_zzword] 'DI %s' -> %s | reser=%s" % [p.zzword, " | ".join(p.submit("DI " + p.zzword)).replace("\n", " "), p.state.state_of("RESER")])
	p.state.set_state("RESER", "WATERS_UNPARTED")
	print("PROBE [pronunciar_zzword] 'PRONUNCIAR %s' -> %s | reser=%s" % [p.zzword, " | ".join(p.submit("PRONUNCIAR " + p.zzword)).replace("\n", " "), p.state.state_of("RESER")])
	p.state.set_state("RESER", "WATERS_UNPARTED")
	print("PROBE [bare_zzword] '%s' -> %s | reser=%s" % [p.zzword, " | ".join(p.submit(p.zzword)).replace("\n", " "), p.state.state_of("RESER")])

	p.state.set_state("RESER", "WATERS_PARTED")
	p.state.current_location = "LOC_RESERVOIR"
	p.state.pending_location = "LOC_RESERVOIR"
	print("PROBE [cruzar] 'CRUZAR' (parted) -> %s | loc=%s" % [" | ".join(p.submit("CRUZAR")).replace("\n", " "), p.state.current_location])

	p.state.current_location = "LOC_SMALLPIT"
	p.state.pending_location = "LOC_SMALLPIT"
	print("PROBE [ranura] 'RANURA' in LOC_SMALLPIT -> %s | loc=%s" % [" | ".join(p.submit("RANURA")).replace("\n", " "), p.state.current_location])

	var pr := Interpreter.new(world)
	pr.state.current_location = "LOC_CLIFFBASE"
	pr.state.pending_location = "LOC_CLIFFBASE"
	pr.state.object_place["LAMP"] = GameState.CARRIED
	pr.state.set_state("LAMP", "LAMP_BRIGHT")
	pr.state.object_place["RABBITFOOT"] = "LOC_CLIFFBASE"
	print("PROBE [coger_pata_conejo] 'COGER LA PATA DE CONEJO' -> %s | rf=%s" % [" | ".join(pr.submit("COGER LA PATA DE CONEJO")).replace("\n", " "), str(pr.state.is_carried("RABBITFOOT"))])
	pr.state.object_place["RABBITFOOT"] = "LOC_CLIFFBASE"
	print("PROBE [coger_pata] 'COGER LA PATA' -> %s | rf=%s" % [" | ".join(pr.submit("COGER LA PATA")).replace("\n", " "), str(pr.state.is_carried("RABBITFOOT"))])

	illu.free()
	audio.free()
	print("test_playtest_ch07_10: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
