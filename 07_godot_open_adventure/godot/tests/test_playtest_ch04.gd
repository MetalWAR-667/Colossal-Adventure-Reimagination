# CAR-QA-004: Spanish Playtester QA session for CH_04 (Maze All-Alike / CH_MAZE_ALIKE).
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
	print("Running CAR-QA-004: CH_04 Maze (All Alike) Spanish Playtest")
	world = WorldData.load_default()
	interp = Interpreter.new(world)
	interp.rng.set_seed(12345)
	illu = IllustrationView.new(world)
	audio = AudioController.new()
	root.add_child(audio)

	# 1. Hall of Mists West, forced bridge (LOC_PARALLEL2), Long Hall & Deadend7
	interp.state.current_location = "LOC_MISTWEST"
	interp.state.pending_location = "LOC_MISTWEST"
	interp.state.object_place["LAMP"] = GameState.CARRIED
	interp.state.set_state("LAMP", "LAMP_BRIGHT")
	interp.state.object_place["KEYS"] = GameState.CARRIED
	interp.state.object_place["FOOD"] = GameState.CARRIED
	interp.state.object_place["AXE"] = GameState.CARRIED
	interp.state.dflag = 0

	step("MIRAR")
	var bridge_out := step("NORTE")
	check(interp.state.current_location == "LOC_WESTBANK", "NORTE from LOC_MISTWEST transits LOC_PARALLEL2 to LOC_WESTBANK")
	check(not bridge_out.is_empty(), "bridge transit emits Spanish description")
	step("OESTE")
	check(interp.state.current_location == "LOC_MISTWEST", "OESTE from LOC_WESTBANK returns to LOC_MISTWEST")

	step("OESTE")
	check(interp.state.current_location == "LOC_LONGEAST", "OESTE from LOC_MISTWEST reaches LOC_LONGEAST")
	step("OESTE")
	check(interp.state.current_location == "LOC_LONGWEST", "OESTE from LOC_LONGEAST reaches LOC_LONGWEST")
	step("SUR")
	check(interp.state.current_location == "LOC_DIFFERENT1", "SUR from LOC_LONGWEST (nodwarves clear) reaches LOC_DIFFERENT1")

	interp.state.current_location = "LOC_LONGWEST"
	interp.state.pending_location = "LOC_LONGWEST"
	step("NORTE")
	check(interp.state.current_location == "LOC_CROSSOVER", "NORTE from LOC_LONGWEST reaches LOC_CROSSOVER")

	interp.state.current_location = "LOC_DEADEND7"
	interp.state.pending_location = "LOC_DEADEND7"
	step("SALIR")
	check(interp.state.current_location == "LOC_CROSSOVER", "SALIR from LOC_DEADEND7 reaches LOC_CROSSOVER")

	# 2. All-Alike Maze Traversal, NOBACK, Breadcrumb, Dead Ends & Pirate Chest
	interp.state.current_location = "LOC_MISTWEST"
	interp.state.pending_location = "LOC_MISTWEST"
	step("SUR")
	check(interp.state.current_location == "LOC_ALIKE1", "SUR from LOC_MISTWEST enters LOC_ALIKE1")

	var noback_volver := step("VOLVER")
	check(interp.state.current_location == "LOC_ALIKE1", "NOBACK: VOLVER keeps player in LOC_ALIKE1")
	check(not noback_volver.is_empty(), "NOBACK: VOLVER emits Spanish refusal")
	var noback_atras := step("ATRAS")
	check(interp.state.current_location == "LOC_ALIKE1", "NOBACK: ATRAS keeps player in LOC_ALIKE1")
	check(not noback_atras.is_empty(), "NOBACK: ATRAS emits Spanish refusal")

	# Breadcrumb drop
	step("DEJAR LA COMIDA")
	check(interp.state.object_place["FOOD"] == "LOC_ALIKE1", "DEJAR LA COMIDA drops FOOD in LOC_ALIKE1 as breadcrumb")
	var look_food := step("MIRAR")
	check(look_food.contains("comida") or look_food.contains("raciones") or look_food.contains("Comida"), "MIRAR shows dropped breadcrumb FOOD")

	# Traverse to LOC_MAZEEND3 and back, then to LOC_PITBRINK
	step("ESTE")
	check(interp.state.current_location == "LOC_ALIKE2", "ESTE reaches LOC_ALIKE2")
	step("SUR")
	check(interp.state.current_location == "LOC_ALIKE3", "SUR reaches LOC_ALIKE3")
	step("ABAJO")
	check(interp.state.current_location == "LOC_MAZEEND3", "ABAJO reaches LOC_MAZEEND3")
	step("SALIR")
	check(interp.state.current_location == "LOC_ALIKE3", "SALIR returns to LOC_ALIKE3")
	step("SUR")
	check(interp.state.current_location == "LOC_ALIKE6", "SUR reaches LOC_ALIKE6")
	step("SUR")
	check(interp.state.current_location == "LOC_ALIKE8", "SUR reaches LOC_ALIKE8")
	step("NORTE")
	check(interp.state.current_location == "LOC_ALIKE10", "NORTE reaches LOC_ALIKE10")
	step("ESTE")
	check(interp.state.current_location == "LOC_PITBRINK", "ESTE reaches LOC_PITBRINK")

	step("SUR")
	check(interp.state.current_location == "LOC_MAZEEND6", "SUR reaches LOC_MAZEEND6")
	step("SALIR")
	check(interp.state.current_location == "LOC_PITBRINK", "SALIR returns to LOC_PITBRINK")
	step("ESTE")
	check(interp.state.current_location == "LOC_ALIKE13", "ESTE reaches LOC_ALIKE13")
	step("NOROESTE")
	check(interp.state.current_location == "LOC_MAZEEND12", "NOROESTE reaches LOC_MAZEEND12 (pirate stash)")

	# Pirate chest at LOC_MAZEEND12
	interp.state.object_place["CHEST"] = "LOC_MAZEEND12"
	var chest_look := step("MIRAR")
	check(chest_look.contains("cofre") or chest_look.contains("tesoro") or chest_look.contains("Cofre"), "MIRAR in LOC_MAZEEND12 describes pirate chest in Spanish")
	step("COGER EL COFRE")
	check(interp.state.is_carried("CHEST"), "COGER EL COFRE picks up CHEST")

	step("SURESTE")
	check(interp.state.current_location == "LOC_ALIKE13", "SURESTE from LOC_MAZEEND12 returns to LOC_ALIKE13")
	step("NORTE")
	check(interp.state.current_location == "LOC_PITBRINK", "NORTE returns to LOC_PITBRINK")
	step("BAJAR")
	check(interp.state.current_location == "LOC_BIRDCHAMBER", "BAJAR from LOC_PITBRINK reaches LOC_BIRDCHAMBER")

	# 3. Pirate robbery & Dwarf combat in CH_MAZE_ALIKE
	var pir := Interpreter.new(world)
	pir.rng.set_seed(12345)
	pir.state.current_location = "LOC_ALIKE2"
	pir.state.pending_location = "LOC_ALIKE2"
	pir.state.object_place["LAMP"] = GameState.CARRIED
	pir.state.set_state("LAMP", "LAMP_BRIGHT")
	pir.state.object_place["JADE"] = GameState.CARRIED
	pir.state.object_place["CHEST"] = "LOC_NOWHERE"
	pir.state.object_place["MESSAG"] = "LOC_NOWHERE"
	pir.state.dflag = 3
	pir.state.dwarves[6].loc = "LOC_ALIKE2"
	pir.state.dwarves[6].seen = true
	pir.state.dwarves[6].oldloc = "LOC_ALIKE2"
	var pir_out := "\n".join(pir.submit("ESTE"))
	check(pir.state.object_place["CHEST"] == "LOC_MAZEEND12", "spotted pirate places CHEST at LOC_MAZEEND12")
	check(pir.state.object_place["JADE"] == "LOC_MAZEEND12", "spotted pirate steals carried treasure JADE to LOC_MAZEEND12")
	check(pir_out.to_lower().contains("pirata"), "pirate robbery emits Spanish message mentioning pirata")

	var dwf := Interpreter.new(world)
	dwf.rng.set_seed(12345)
	dwf.state.current_location = "LOC_ALIKE4"
	dwf.state.pending_location = "LOC_ALIKE4"
	dwf.state.object_place["LAMP"] = GameState.CARRIED
	dwf.state.set_state("LAMP", "LAMP_BRIGHT")
	dwf.state.object_place["AXE"] = GameState.CARRIED
	dwf.state.dflag = 3
	dwf.state.dwarves[1].loc = "LOC_ALIKE4"
	dwf.state.dwarves[1].seen = true
	dwf.state.dwarves[1].oldloc = "LOC_ALIKE4"
	var dwf_out := "\n".join(dwf.submit("LANZAR EL HACHA"))
	check(not dwf.state.is_carried("AXE"), "LANZAR EL HACHA throws AXE in LOC_ALIKE4")
	check(dwf_out.to_lower().contains("enano") or dwf_out.to_lower().contains("hacha"), "LANZAR EL HACHA emits Spanish dwarf/axe message")

	# 4. LOC_TOPSTALACTITE stochastic descent & exit to LOC_SECRET2
	var stal := Interpreter.new(world)
	stal.rng.set_seed(12345)
	stal.state.current_location = "LOC_TOPSTALACTITE"
	stal.state.pending_location = "LOC_TOPSTALACTITE"
	stal.state.object_place["LAMP"] = GameState.CARRIED
	stal.state.set_state("LAMP", "LAMP_BRIGHT")
	stal.state.dflag = 0
	stal.submit("BAJAR")
	check(stal.state.current_location in ["LOC_ALIKE6", "LOC_ALIKE9", "LOC_ALIKE4"], "BAJAR from LOC_TOPSTALACTITE descends to one of LOC_ALIKE6/9/4 (got %s)" % stal.state.current_location)

	stal.state.current_location = "LOC_TOPSTALACTITE"
	stal.state.pending_location = "LOC_TOPSTALACTITE"
	stal.submit("NORTE")
	check(stal.state.current_location == "LOC_SECRET2", "NORTE from LOC_TOPSTALACTITE reaches LOC_SECRET2")

	# 5. Darkness (PITCH_DARK) & 31/31 CH_MAZE_ALIKE visual + audio coverage
	interp.state.current_location = "LOC_ALIKE1"
	interp.state.pending_location = "LOC_ALIKE1"
	step("APAGAR LA LAMPARA")
	var dark_vs := illu.resolve_visual_state("LOC_ALIKE1", interp.state, interp._is_dark_here())
	check(illu.resolve_scene_id("LOC_ALIKE1", dark_vs) == "PITCH_DARK", "APAGAR LA LAMPARA in LOC_ALIKE1 resolves PITCH_DARK")

	var ch_maze_standing := 0
	for lid in world.structural_catalog.get_location_ids():
		var ldata: Dictionary = world.get_structural_location(lid)
		if String(ldata.get("chapter_id", "")) != "CH_MAZE_ALIKE":
			continue
		if bool(ldata.get("is_null", false)) or bool(ldata.get("is_forced", false)) or bool(ldata.get("is_transient", false)) or bool(ldata.get("is_lethal", false)):
			continue
		ch_maze_standing += 1
		var vs := illu.resolve_visual_state(lid, interp.state)
		var sc := illu.resolve_scene_id(lid, vs)
		check(illu.progressive_sources.has(sc), "CH_MAZE_ALIKE standing room covered: " + lid)
		check(audio.classify_biome(lid, world) == "cavern", "CH_MAZE_ALIKE room biome is cavern: " + lid)
	check(ch_maze_standing == 31, "CH_MAZE_ALIKE has 31 standing rooms (got %d)" % ch_maze_standing)

	# 6. Observational Spanish phrasing probes
	var p := Interpreter.new(world)
	p.rng.set_seed(12345)
	p.state.object_place["LAMP"] = GameState.CARRIED
	p.state.set_state("LAMP", "LAMP_BRIGHT")
	p.state.dflag = 0

	p.state.current_location = "LOC_ALIKE13"
	p.state.pending_location = "LOC_ALIKE13"
	print("PROBE [no_abbr] 'NO' from LOC_ALIKE13 -> %s | loc=%s" % [" | ".join(p.submit("NO")).replace("\n", " "), p.state.current_location])

	p.state.current_location = "LOC_MAZEEND12"
	p.state.pending_location = "LOC_MAZEEND12"
	print("PROBE [se_abbr] 'SE' from LOC_MAZEEND12 -> %s | loc=%s" % [" | ".join(p.submit("SE")).replace("\n", " "), p.state.current_location])

	p.state.current_location = "LOC_MAZEEND12"
	p.state.pending_location = "LOC_MAZEEND12"
	p.state.object_place["CHEST"] = "LOC_MAZEEND12"
	print("PROBE [coger_baul] 'COGER EL BAUL' -> %s | carried=%s" % [" | ".join(p.submit("COGER EL BAUL")).replace("\n", " "), str(p.state.is_carried("CHEST"))])

	p.state.object_place["CHEST"] = "LOC_MAZEEND12"
	print("PROBE [coger_tesoro] 'COGER EL TESORO' -> %s | carried=%s" % [" | ".join(p.submit("COGER EL TESORO")).replace("\n", " "), str(p.state.is_carried("CHEST"))])

	p.state.object_place["CHEST"] = "LOC_MAZEEND12"
	print("PROBE [abrir_cofre] 'ABRIR EL COFRE' -> %s" % [" | ".join(p.submit("ABRIR EL COFRE")).replace("\n", " ")])
	print("PROBE [mirar_cofre] 'MIRAR EL COFRE' -> %s" % [" | ".join(p.submit("MIRAR EL COFRE")).replace("\n", " ")])

	p.state.current_location = "LOC_ALIKE1"
	p.state.pending_location = "LOC_ALIKE1"
	print("PROBE [retroceder] 'RETROCEDER' -> %s" % [" | ".join(p.submit("RETROCEDER")).replace("\n", " ")])
	print("PROBE [regresar] 'REGRESAR' -> %s" % [" | ".join(p.submit("REGRESAR")).replace("\n", " ")])

	var pd := Interpreter.new(world)
	pd.rng.set_seed(12345)
	pd.state.current_location = "LOC_ALIKE4"
	pd.state.pending_location = "LOC_ALIKE4"
	pd.state.object_place["LAMP"] = GameState.CARRIED
	pd.state.set_state("LAMP", "LAMP_BRIGHT")
	pd.state.object_place["AXE"] = GameState.CARRIED
	pd.state.dflag = 3
	pd.state.dwarves[1].loc = "LOC_ALIKE4"
	pd.state.dwarves[1].seen = true
	pd.state.dwarves[1].oldloc = "LOC_ALIKE4"
	var tirar_combat := "\n".join(pd.submit("TIRAR EL HACHA"))
	check(not pd.state.is_carried("AXE"), "TIRAR EL HACHA throws AXE when dwarf is present")
	check(not tirar_combat.contains("Soltado:"), "TIRAR EL HACHA against dwarf does not drop axe passively")
	check(tirar_combat.to_lower().contains("enano") or tirar_combat.to_lower().contains("hacha"), "TIRAR EL HACHA against dwarf emits combat message")

	var pd_peace := Interpreter.new(world)
	pd_peace.rng.set_seed(12345)
	pd_peace.state.current_location = "LOC_ALIKE1"
	pd_peace.state.pending_location = "LOC_ALIKE1"
	pd_peace.state.object_place["LAMP"] = GameState.CARRIED
	pd_peace.state.set_state("LAMP", "LAMP_BRIGHT")
	pd_peace.state.object_place["AXE"] = GameState.CARRIED
	pd_peace.state.dflag = 0
	var tirar_drop := "\n".join(pd_peace.submit("TIRAR EL HACHA"))
	check(not pd_peace.state.is_carried("AXE"), "TIRAR EL HACHA without enemies releases AXE")
	check(pd_peace.state.object_place["AXE"] == "LOC_ALIKE1", "TIRAR EL HACHA without enemies leaves AXE in room")
	check(tirar_drop.contains("Soltado:"), "TIRAR EL HACHA without enemies preserves DROP behavior")

	pd.state.object_place["AXE"] = GameState.CARRIED
	print("PROBE [atacar_enano] 'ATACAR AL ENANO' -> %s" % [" | ".join(pd.submit("ATACAR AL ENANO")).replace("\n", " ")])

	var ps := Interpreter.new(world)
	ps.rng.set_seed(12345)
	ps.state.current_location = "LOC_TOPSTALACTITE"
	ps.state.pending_location = "LOC_TOPSTALACTITE"
	ps.state.object_place["LAMP"] = GameState.CARRIED
	ps.state.set_state("LAMP", "LAMP_BRIGHT")
	ps.state.dflag = 0
	print("PROBE [bajar_estalactita] 'BAJAR LA ESTALACTITA' -> %s | loc=%s" % [" | ".join(ps.submit("BAJAR LA ESTALACTITA")).replace("\n", " "), ps.state.current_location])

	illu.free()
	audio.free()
	print("test_playtest_ch04: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
