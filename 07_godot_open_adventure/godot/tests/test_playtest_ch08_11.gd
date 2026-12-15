# CAR-QA-009: Spanish Playtester QA session for CH_08 (CH_REPOSITORY) & CH_11 (CH_SPECIAL).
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
	print("Running CAR-QA-009: CH_08 Repository/Volcano & CH_11 Special Spanish Playtest")
	world = WorldData.load_default()
	interp = Interpreter.new(world)
	interp.rng.set_seed(12345)
	illu = IllustrationView.new(world)
	audio = AudioController.new()
	root.add_child(audio)

	# 1. Winding Corridor & Troll Bridge (Special 3)
	interp.state.current_location = "LOC_WINDING"
	interp.state.pending_location = "LOC_WINDING"
	interp.state.object_place["LAMP"] = GameState.CARRIED
	interp.state.set_state("LAMP", "LAMP_BRIGHT")
	interp.state.object_place["KEYS"] = GameState.CARRIED
	interp.state.object_place["FOOD"] = GameState.CARRIED
	interp.state.object_place["NUGGET"] = GameState.CARRIED
	interp.state.dflag = 0

	step("MIRAR")
	step("BAJAR")
	check(interp.state.current_location == "LOC_LOWROOM", "BAJAR from LOC_WINDING reaches LOC_LOWROOM")
	interp.state.current_location = "LOC_WINDING"
	interp.state.pending_location = "LOC_WINDING"
	step("SUBIR")
	check(interp.state.current_location == "LOC_SWCHASM", "SUBIR from LOC_WINDING reaches LOC_SWCHASM")
	check(illu.resolve_scene_id("LOC_SWCHASM", illu.resolve_visual_state("LOC_SWCHASM", interp.state)) == "LOC_SWCHASM_BRIDGED", "TROLL_BRIDGE resolves LOC_SWCHASM_BRIDGED")

	# Regression checks (CAR-QA-009-FIX): unpaid multi-location TROLL blocks crossing on both sides
	var troll_block_sw := step("NORESTE")
	check(interp.state.current_location == "LOC_SWCHASM", "unpaid troll blocks NORESTE at LOC_SWCHASM")
	check(troll_block_sw.to_lower().contains("trol"), "TROLL_BLOCKS at LOC_SWCHASM emits Spanish troll message")

	var pt_ne := Interpreter.new(world)
	pt_ne.state.current_location = "LOC_NECHASM"
	pt_ne.state.pending_location = "LOC_NECHASM"
	pt_ne.state.object_place["LAMP"] = GameState.CARRIED
	pt_ne.state.set_state("LAMP", "LAMP_BRIGHT")
	var troll_block_ne := "\n".join(pt_ne.submit("SUROESTE"))
	check(pt_ne.state.current_location == "LOC_NECHASM", "unpaid troll blocks SUROESTE at LOC_NECHASM")
	check(troll_block_ne.to_lower().contains("trol"), "TROLL_BLOCKS at LOC_NECHASM emits Spanish troll message")

	step("LANZAR EL ORO")
	check(not interp.state.is_carried("NUGGET"), "LANZAR EL ORO pays the troll")
	check(String(interp.state.object_place.get("TROLL", "")) == "LOC_NOWHERE", "troll steps aside after payment")

	step("NORESTE")
	check(interp.state.current_location == "LOC_NECHASM", "NORESTE crosses Special 3 to LOC_NECHASM")
	check(illu.resolve_scene_id("LOC_NECHASM", illu.resolve_visual_state("LOC_NECHASM", interp.state)) == "LOC_NECHASM_BRIDGED", "TROLL_BRIDGE resolves LOC_NECHASM_BRIDGED")

	# Isolated bridge collapse with BEAR + NOMAKE jump
	var pb := Interpreter.new(world)
	pb.state.current_location = "LOC_NECHASM"
	pb.state.pending_location = "LOC_NECHASM"
	pb.state.object_place["LAMP"] = GameState.CARRIED
	pb.state.set_state("LAMP", "LAMP_BRIGHT")
	pb.state.object_place["BEAR"] = GameState.CARRIED
	pb.state.object_place["TROLL"] = "LOC_NOWHERE"
	pb.state.set_state("TROLL", "TROLL_GONE")
	pb.submit("SUROESTE")
	check(pb.state.state_of("CHASM") == "BRIDGE_WRECKED", "crossing with BEAR wrecks chasm bridge")
	check(pb.state.travel_outcome == GameState.TravelOutcome.DEATH_PENDING, "bridge collapse triggers DEATH_PENDING")
	check(illu.resolve_scene_id("LOC_SWCHASM", illu.resolve_visual_state("LOC_SWCHASM", pb.state)) == "LOC_SWCHASM", "BRIDGE_WRECKED resolves LOC_SWCHASM")

	var pn := Interpreter.new(world)
	pn.state.current_location = "LOC_SWCHASM"
	pn.state.pending_location = "LOC_SWCHASM"
	pn.state.object_place["LAMP"] = GameState.CARRIED
	pn.state.set_state("LAMP", "LAMP_BRIGHT")
	pn.state.object_place["TROLL"] = "LOC_NOWHERE"
	pn.state.set_state("CHASM", "BRIDGE_WRECKED")
	pn.submit("SALTAR")
	check(pn.state.current_location == "LOC_NOMAKE", "SALTAR over wrecked chasm reaches LOC_NOMAKE")
	check(pn.state.travel_outcome == GameState.TravelOutcome.DEATH_PENDING, "LOC_NOMAKE sets DEATH_PENDING")

	# 2. Corridor, Fork, Warm Walls, Volcano, Boulders2 & Bear/Chain
	step("NORESTE")
	check(interp.state.current_location == "LOC_CORRIDOR", "NORESTE reaches LOC_CORRIDOR")
	step("ESTE")
	check(interp.state.current_location == "LOC_FORK", "ESTE reaches LOC_FORK")
	step("NORESTE")
	check(interp.state.current_location == "LOC_WARMWALLS", "NORESTE reaches LOC_WARMWALLS")
	step("NORTE")
	check(interp.state.current_location == "LOC_BREATHTAKING", "NORTE reaches LOC_BREATHTAKING (volcano)")
	check(audio.classify_biome("LOC_BREATHTAKING", world) == "volcano", "LOC_BREATHTAKING biome is volcano")

	var pv := Interpreter.new(world)
	pv.state.current_location = "LOC_BREATHTAKING"
	pv.state.pending_location = "LOC_BREATHTAKING"
	pv.state.object_place["LAMP"] = GameState.CARRIED
	pv.state.set_state("LAMP", "LAMP_BRIGHT")
	pv.submit("SALTAR")
	check(pv.state.current_location == "LOC_GRUESOME", "SALTAR into volcano reaches LOC_GRUESOME")
	check(pv.state.travel_outcome == GameState.TravelOutcome.DEATH_PENDING, "LOC_GRUESOME sets DEATH_PENDING")

	step("SUR")
	check(interp.state.current_location == "LOC_WARMWALLS", "SUR returns to LOC_WARMWALLS")
	step("ESTE")
	check(interp.state.current_location == "LOC_BOULDERS2", "ESTE reaches LOC_BOULDERS2")
	step("COGER LAS ESPECIAS")
	check(interp.state.is_carried("OBJ_63"), "COGER LAS ESPECIAS picks up OBJ_63")
	step("OESTE")
	step("SUR")
	check(interp.state.current_location == "LOC_FORK", "returns to LOC_FORK")

	step("SURESTE")
	check(interp.state.current_location == "LOC_LIMESTONE", "SURESTE reaches LOC_LIMESTONE")
	step("SUR")
	check(interp.state.current_location == "LOC_BARRENFRONT", "SUR reaches LOC_BARRENFRONT")
	step("ESTE")
	check(interp.state.current_location == "LOC_BARRENROOM", "ESTE reaches LOC_BARRENROOM")

	step("COGER LA CADENA")
	check(not interp.state.is_carried("CHAIN"), "cannot take CHAIN while bear is untamed")
	step("ALIMENTAR AL OSO")
	check(interp.state.state_of("BEAR") == "SITTING_BEAR", "ALIMENTAR AL OSO tames BEAR")
	step("ABRIR LA CADENA")
	check(interp.state.state_of("CHAIN") == "CHAIN_HEAP", "ABRIR LA CADENA unlocks CHAIN")
	step("COGER LA CADENA")
	check(interp.state.is_carried("CHAIN"), "COGER LA CADENA picks up CHAIN")
	step("COGER AL OSO")
	check(interp.state.is_carried("BEAR"), "COGER AL OSO picks up BEAR")

	step("OESTE")
	check(interp.state.current_location == "LOC_BARRENFRONT", "OESTE returns to LOC_BARRENFRONT")
	step("BIFURCACION")
	check(interp.state.current_location == "LOC_FORK", "BIFURCACION returns to LOC_FORK")
	step("OESTE")
	step("OESTE")
	check(interp.state.current_location == "LOC_NECHASM", "OESTE returns to LOC_NECHASM")

	# Troll returns in CHASM; bear scares him off
	interp.state.object_place.erase("TROLL")
	interp.state.object_place.erase("TROLL2")
	interp.state.set_state("TROLL", "TROLL_UNPAID")
	step("SOLTAR AL OSO")
	check(interp.state.state_of("TROLL") == "TROLL_GONE", "SOLTAR AL OSO scares off troll (TROLL_GONE)")
	step("SUROESTE")
	check(interp.state.current_location == "LOC_SWCHASM", "SUROESTE crosses safely back to LOC_SWCHASM")

	# 3. Endgame Repository (LOC_NE, LOC_SW), Mirror, Oyster Clue & DETONAR
	var pe := Interpreter.new(world)
	pe.world.set_locale("es")
	pe.set_seed(1838473132)
	pe.state.closed = true
	pe.state.current_location = "LOC_NE"
	pe.state.pending_location = "LOC_NE"
	pe._put_object("ROD2", "LOC_NE", "STATE_FOUND")
	pe._ensure_structural_object("OYSTER")
	pe.state.object_place["OYSTER"] = GameState.CARRIED
	# Mirror break test in closed cave (isolated since breaking mirror terminates endgame)
	var pm := Interpreter.new(world)
	pm.world.set_locale("es")
	pm.state.closed = true
	pm.state.current_location = "LOC_NE"
	pm.state.pending_location = "LOC_NE"
	pm._put_object("MIRROR", "LOC_NE", "MIRROR_UNBROKEN")
	check(illu.resolve_scene_id("LOC_NE", illu.resolve_visual_state("LOC_NE", pm.state)) == "LOC_NE", "MIRROR_UNBROKEN resolves LOC_NE")
	pm.submit("ROMPER EL ESPEJO")
	check(pm.state.state_of("MIRROR") == "MIRROR_BROKEN", "ROMPER EL ESPEJO breaks mirror")
	check(illu.resolve_scene_id("LOC_NE", illu.resolve_visual_state("LOC_NE", pm.state)) == "LOC_NE_BROKEN", "MIRROR_BROKEN resolves LOC_NE_BROKEN")

	pe.submit("LEER LA OSTRA")
	check(pe.state.clshnt_pending, "LEER LA OSTRA in closed cave prompts CLUE_QUERY")
	var clue_out := "\n".join(pe.submit("SI"))
	check(pe.state.clshnt, "SI accepts oyster clue")
	check(not clue_out.is_empty(), "WAYOUT_CLUE emitted in Spanish")

	pe.submit("SUROESTE")
	check(pe.state.current_location == "LOC_SW", "SUROESTE from LOC_NE reaches LOC_SW")
	var sw_down := "\n".join(pe.submit("BAJAR"))
	check(pe.state.current_location == "LOC_SW", "BAJAR from LOC_SW stays at grate")
	check(not sw_down.is_empty(), "GRATE_NOWAY emitted in Spanish")

	var vic_out := "\n".join(pe.submit("DETONAR"))
	check(pe.state.bonus == pe.BONUS_VICTORY, "DETONAR from LOC_SW with ROD2 at LOC_NE yields BONUS_VICTORY")
	check(pe.state.finished, "victory ends game")
	check(not vic_out.is_empty(), "VICTORY_MESSAGE emitted in Spanish")

	# Splatter & defeat & before-close gate
	var pg := Interpreter.new(world)
	pg.state.closed = false
	pg.state.current_location = "LOC_NE"
	pg.state.pending_location = "LOC_NE"
	var gate_out := "\n".join(pg.submit("DETONAR"))
	check(not pg.state.finished, "DETONAR before cave closes does not finish game")
	check(not gate_out.is_empty(), "REQUIRES_DYNAMITE emitted in Spanish")

	var ps := Interpreter.new(world)
	ps.state.closed = true
	ps._put_object("ROD2", "LOC_SW", "STATE_FOUND")
	ps.state.current_location = "LOC_SW"
	ps.state.pending_location = "LOC_SW"
	ps.submit("DETONAR")
	check(ps.state.bonus == ps.BONUS_SPLATTER, "DETONAR next to ROD2 yields BONUS_SPLATTER")

	var pdf := Interpreter.new(world)
	pdf.state.closed = true
	pdf._put_object("ROD2", "LOC_SW", "STATE_FOUND")
	pdf.state.current_location = "LOC_NE"
	pdf.state.pending_location = "LOC_NE"
	pdf.submit("DETONAR")
	check(pdf.state.bonus == pdf.BONUS_DEFEAT, "DETONAR from LOC_NE with ROD2 at LOC_SW yields BONUS_DEFEAT")

	# 4. Verify 13/13 CH_REPOSITORY & 7 CH_SPECIAL
	var ch8_standing := 0
	var ch11_total := 0
	var ch11_standing := 0
	for lid in world.structural_catalog.get_location_ids():
		var ldata: Dictionary = world.get_structural_location(lid)
		var ch_id := String(ldata.get("chapter_id", ""))
		var is_non_standing := bool(ldata.get("is_null", false)) or bool(ldata.get("is_forced", false)) or bool(ldata.get("is_transient", false)) or bool(ldata.get("is_lethal", false))
		if ch_id == "CH_REPOSITORY" and not is_non_standing:
			ch8_standing += 1
			var vs := illu.resolve_visual_state(lid, interp.state)
			var sc := illu.resolve_scene_id(lid, vs)
			check(illu.progressive_sources.has(sc), "CH_REPOSITORY standing room covered: " + lid)
			check(audio.classify_biome(lid, world) in ["cavern", "volcano", "water"], "CH_REPOSITORY biome valid: " + lid)
		elif ch_id == "CH_SPECIAL":
			ch11_total += 1
			if not is_non_standing:
				ch11_standing += 1
	check(ch8_standing == 13, "CH_REPOSITORY has 13 standing rooms (got %d)" % ch8_standing)
	check(ch11_total == 7, "CH_SPECIAL has 7 total rooms (got %d)" % ch11_total)
	check(ch11_standing == 0, "CH_SPECIAL has 0 standing rooms (got %d)" % ch11_standing)

	# 5. Observational Spanish phrasing probes
	var pr := Interpreter.new(world)
	pr.state.object_place["LAMP"] = GameState.CARRIED
	pr.state.set_state("LAMP", "LAMP_BRIGHT")
	pr.state.object_place["FOOD"] = GameState.CARRIED
	pr.state.object_place["KEYS"] = GameState.CARRIED
	pr.state.dflag = 0

	pr.state.current_location = "LOC_BARRENROOM"
	pr.state.pending_location = "LOC_BARRENROOM"
	print("PROBE [dar_comida] 'DAR LA COMIDA' -> %s | bear=%s" % [" | ".join(pr.submit("DAR LA COMIDA")).replace("\n", " "), pr.state.state_of("BEAR")])
	pr.state.set_state("BEAR", "UNTAMED_BEAR")
	print("PROBE [domar_oso] 'DOMAR AL OSO' -> %s | bear=%s" % [" | ".join(pr.submit("DOMAR AL OSO")).replace("\n", " "), pr.state.state_of("BEAR")])
	pr.state.set_state("BEAR", "TAMED_BEAR")
	print("PROBE [desbloquear_cadena] 'DESBLOQUEAR LA CADENA' -> %s | chain=%s" % [" | ".join(pr.submit("DESBLOQUEAR LA CADENA")).replace("\n", " "), pr.state.state_of("CHAIN")])

	pr.state.current_location = "LOC_FORK"
	pr.state.pending_location = "LOC_FORK"
	print("PROBE [vista] 'VISTA' from LOC_FORK -> %s | loc=%s" % [" | ".join(pr.submit("VISTA")).replace("\n", " "), pr.state.current_location])

	pr.state.current_location = "LOC_SWCHASM"
	pr.state.pending_location = "LOC_SWCHASM"
	pr.state.object_place["NUGGET"] = GameState.CARRIED
	print("PROBE [dar_oro] 'DAR EL ORO' -> %s | troll=%s" % [" | ".join(pr.submit("DAR EL ORO")).replace("\n", " "), String(pr.state.object_place.get("TROLL", ""))])

	var pb2 := Interpreter.new(world)
	pb2.state.closed = true
	pb2._put_object("ROD2", "LOC_NE", "STATE_FOUND")
	pb2.state.current_location = "LOC_SW"
	pb2.state.pending_location = "LOC_SW"
	print("PROBE [dinamitar] 'DINAMITAR' -> %s | bonus=%d" % [" | ".join(pb2.submit("DINAMITAR")).replace("\n", " "), pb2.state.bonus])

	illu.free()
	audio.free()
	print("test_playtest_ch08_11: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
