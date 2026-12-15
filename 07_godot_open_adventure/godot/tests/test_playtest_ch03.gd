# CAR-QA-003: Spanish Playtester QA session for CH_03 (Hall of Mountain King, Twopit & Giant Room / CH_CENTRAL).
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
	print("Running CAR-QA-003: CH_03 Central Complex Spanish Playtest")
	world = WorldData.load_default()
	interp = Interpreter.new(world)
	interp.rng.set_seed(12345)
	illu = IllustrationView.new(world)
	audio = AudioController.new()
	root.add_child(audio)

	# 1. Hall of the Mountain King (LOC_KINGHALL) + Snake Puzzle
	interp.state.current_location = "LOC_KINGHALL"
	interp.state.pending_location = "LOC_KINGHALL"
	interp.state.object_place["LAMP"] = GameState.CARRIED
	interp.state.set_state("LAMP", "LAMP_BRIGHT")
	interp.state.object_place["CAGE"] = GameState.CARRIED
	interp.state.object_place["BIRD"] = GameState.CARRIED
	interp.state.set_state("BIRD", "BIRD_CAGED")
	interp.state.object_place["KEYS"] = GameState.CARRIED
	interp.state.dflag = 0

	step("MIRAR")
	var blocked_n := step("NORTE")
	check(interp.state.current_location == "LOC_KINGHALL", "snake blocks NORTE from LOC_KINGHALL")
	check(blocked_n.contains("serpiente"), "blocked message mentions snake in Spanish")

	var drop_bird := step("SOLTAR AL PAJARO")
	check(interp.state.state_of("SNAKE") == "SNAKE_CHASED", "SOLTAR AL PAJARO chases away snake")
	check(drop_bird.contains("serpiente") or drop_bird.contains("pajarillo") or drop_bird.contains("pájaro"), "snake chase message printed in Spanish")

	step("SUR")
	check(interp.state.current_location == "LOC_SOUTHSIDE", "SUR reaches LOC_SOUTHSIDE")
	step("COGER LAS JOYAS")
	check(interp.state.is_carried("OBJ_53"), "COGER LAS JOYAS picks up OBJ_53")
	step("NORTE")
	step("NORTE")
	check(interp.state.current_location == "LOC_FLOORHOLE", "NORTE reaches LOC_FLOORHOLE")
	step("SUR")
	step("OESTE")
	check(interp.state.current_location == "LOC_WESTSIDE", "OESTE reaches LOC_WESTSIDE")
	step("COGER LAS MONEDAS")
	check(interp.state.is_carried("COINS"), "COGER LAS MONEDAS picks up COINS")
	step("OESTE")
	check(interp.state.current_location == "LOC_CROSSOVER", "OESTE reaches LOC_CROSSOVER")

	# 2. Twopit (LOC_EASTEND / LOC_WESTEND / LOC_EASTPIT / LOC_WESTPIT) & Beanstalk (PLANT)
	interp.state.current_location = "LOC_EASTEND"
	interp.state.pending_location = "LOC_EASTEND"
	interp.state.object_place["BOTTLE"] = GameState.CARRIED
	interp.state.set_state("BOTTLE", "EMPTY_BOTTLE")
	step("BAJAR")
	check(interp.state.current_location == "LOC_EASTPIT", "BAJAR reaches LOC_EASTPIT")
	step("LLENAR LA BOTELLA")
	check(interp.state.state_of("BOTTLE") == "OIL_BOTTLE", "LLENAR LA BOTELLA fills bottle with oil in LOC_EASTPIT")
	step("SUBIR")
	step("OESTE")
	check(interp.state.current_location == "LOC_WESTEND", "OESTE crosses to LOC_WESTEND")
	step("BAJAR")
	check(interp.state.current_location == "LOC_WESTPIT", "BAJAR enters LOC_WESTPIT")
	check(illu.resolve_scene_id("LOC_WESTPIT", illu.resolve_visual_state("LOC_WESTPIT", interp.state)) == "LOC_WESTPIT", "PLANT_THIRSTY resolves LOC_WESTPIT")

	# Attempt climb while thirsty -> bounces via LOC_NOCLIMB
	step("TREPAR")
	check(interp.state.current_location == "LOC_WESTPIT", "thirsty plant cannot be climbed")

	# Oil does not grow plant
	var oil_plant := step("VACIAR BOTELLA")
	check(interp.state.state_of("PLANT") == "PLANT_THIRSTY", "oil does not grow plant")
	check(not oil_plant.is_empty(), "oil on plant prints Spanish response")

	# Water grows plant: THIRSTY -> BELLOWING -> GROWN
	interp.state.set_state("BOTTLE", "WATER_BOTTLE")
	step("VACIAR BOTELLA")
	check(interp.state.state_of("PLANT") == "PLANT_BELLOWING", "first water advances PLANT to PLANT_BELLOWING")
	check(illu.resolve_scene_id("LOC_WESTPIT", illu.resolve_visual_state("LOC_WESTPIT", interp.state)) == "LOC_WESTPIT_BELLOWING", "PLANT_BELLOWING resolves LOC_WESTPIT_BELLOWING")

	# Climb at PLANT_BELLOWING reaches LOC_WESTEND via LOC_PLANTTOP
	step("TREPAR")
	check(interp.state.current_location == "LOC_WESTEND", "TREPAR at PLANT_BELLOWING reaches LOC_WESTEND")
	step("BAJAR")

	interp.state.set_state("BOTTLE", "WATER_BOTTLE")
	step("VACIAR BOTELLA")
	check(interp.state.state_of("PLANT") == "PLANT_GROWN", "second water advances PLANT to PLANT_GROWN")
	check(illu.resolve_scene_id("LOC_WESTPIT", illu.resolve_visual_state("LOC_WESTPIT", interp.state)) == "LOC_WESTPIT_GROWN", "PLANT_GROWN resolves LOC_WESTPIT_GROWN")
	check(illu.resolve_scene_id("LOC_WESTEND", illu.resolve_visual_state("LOC_WESTEND", interp.state)) == "LOC_WESTEND_GROWN", "LOC_WESTEND resolves LOC_WESTEND_GROWN")
	check(illu.resolve_scene_id("LOC_EASTEND", illu.resolve_visual_state("LOC_EASTEND", interp.state)) == "LOC_EASTEND_GROWN", "LOC_EASTEND resolves LOC_EASTEND_GROWN")

	step("TREPAR")
	check(interp.state.current_location == "LOC_NARROW", "TREPAR at PLANT_GROWN reaches LOC_NARROW")

	# 3. Giant Room, Cave-In, Rusty Door, and Waterfall
	step("OESTE")
	check(interp.state.current_location == "LOC_GIANTROOM", "OESTE reaches LOC_GIANTROOM")
	step("COGER LOS HUEVOS")
	check(interp.state.is_carried("EGGS"), "COGER LOS HUEVOS picks up EGGS")
	step("ESTE")
	check(interp.state.current_location == "LOC_CAVEIN", "ESTE reaches LOC_CAVEIN")
	step("SUR")
	check(interp.state.current_location == "LOC_GIANTROOM", "SUR returns to LOC_GIANTROOM")

	step("NORTE")
	check(interp.state.current_location == "LOC_IMMENSE", "NORTE reaches LOC_IMMENSE")
	check(illu.resolve_scene_id("LOC_IMMENSE", illu.resolve_visual_state("LOC_IMMENSE", interp.state)) == "LOC_IMMENSE", "DOOR_RUSTED resolves LOC_IMMENSE")
	var rusty_out := step("NORTE")
	check(interp.state.current_location == "LOC_IMMENSE", "rusty door blocks NORTE")
	check(rusty_out.contains("oxidada") or rusty_out.contains("puerta"), "rusty door message in Spanish")

	interp.state.set_state("BOTTLE", "OIL_BOTTLE")
	step("VACIAR BOTELLA")
	check(interp.state.state_of("DOOR") == "DOOR_UNRUSTED", "oiling door sets DOOR_UNRUSTED")
	check(illu.resolve_scene_id("LOC_IMMENSE", illu.resolve_visual_state("LOC_IMMENSE", interp.state)) == "LOC_IMMENSE_OPEN", "DOOR_UNRUSTED resolves LOC_IMMENSE_OPEN")

	step("NORTE")
	check(interp.state.current_location == "LOC_WATERFALL", "NORTE enters LOC_WATERFALL")
	check(audio.classify_biome("LOC_WATERFALL", world) == "water", "LOC_WATERFALL biome is water")
	step("DEJAR LA JAULA")
	step("COGER EL TRIDENTE")
	check(interp.state.is_carried("TRIDENT"), "COGER EL TRIDENTE picks up TRIDENT")

	# 4. Verify 14/14 CH_CENTRAL standing room coverage
	var ch_central_standing := 0
	for lid in world.structural_catalog.get_location_ids():
		var ldata: Dictionary = world.get_structural_location(lid)
		if String(ldata.get("chapter_id", "")) != "CH_CENTRAL":
			continue
		if bool(ldata.get("is_null", false)) or bool(ldata.get("is_forced", false)) or bool(ldata.get("is_transient", false)) or bool(ldata.get("is_lethal", false)):
			continue
		ch_central_standing += 1
		var vs := illu.resolve_visual_state(lid, interp.state)
		var sc := illu.resolve_scene_id(lid, vs)
		check(illu.progressive_sources.has(sc), "CH_CENTRAL standing room covered: " + lid)
	check(ch_central_standing == 14, "CH_CENTRAL has 14 standing rooms (got %d)" % ch_central_standing)

	# 5. Spanish phrasing regression checks (CAR-QA-003-FIX)
	var p1 := Interpreter.new(world)
	p1.state.current_location = "LOC_WESTPIT"
	p1.state.pending_location = "LOC_WESTPIT"
	p1.state.object_place["BOTTLE"] = GameState.CARRIED
	p1.state.set_state("BOTTLE", "WATER_BOTTLE")
	p1.state.set_state("LAMP", "LAMP_BRIGHT")
	p1.state.object_place["LAMP"] = GameState.CARRIED
	p1.state.dflag = 0
	var regar_out := "\n".join(p1.submit("REGAR LA PLANTA"))
	check(p1.state.state_of("PLANT") == "PLANT_BELLOWING", "REGAR LA PLANTA grows plant to PLANT_BELLOWING")
	check(p1.state.state_of("BOTTLE") == "EMPTY_BOTTLE", "REGAR LA PLANTA empties carried bottle")
	check(not regar_out.contains("No puedes llenar"), "REGAR LA PLANTA does not return FILL_THAT")

	var regar_empty := "\n".join(p1.submit("REGAR LA PLANTA"))
	check(p1.state.state_of("PLANT") == "PLANT_BELLOWING", "REGAR LA PLANTA with empty bottle leaves plant unchanged")
	check(not regar_empty.contains("No puedes llenar"), "REGAR LA PLANTA with empty bottle returns empty-bottle message instead of FILL_THAT")

	p1.state.set_state("BOTTLE", "WATER_BOTTLE")
	p1.submit("ECHAR AGUA")
	check(p1.state.state_of("PLANT") == "PLANT_GROWN", "ECHAR AGUA grows plant to PLANT_GROWN")

	p1.submit("SUBIR PLANTA")
	check(p1.state.current_location == "LOC_NARROW", "SUBIR PLANTA climbs grown beanstalk to LOC_NARROW")
	p1.submit("BAJAR")
	check(p1.state.current_location == "LOC_WESTPIT", "BAJAR returns from LOC_NARROW to LOC_WESTPIT")
	p1.submit("ESCALAR LA PLANTA")
	check(p1.state.current_location == "LOC_NARROW", "ESCALAR LA PLANTA climbs grown beanstalk to LOC_NARROW")
	p1.submit("BAJAR")
	p1.submit("SUBIR")
	check(p1.state.current_location == "LOC_WESTEND", "bare SUBIR still exits LOC_WESTPIT UP to LOC_WESTEND")

	var p2 := Interpreter.new(world)
	p2.state.current_location = "LOC_IMMENSE"
	p2.state.pending_location = "LOC_IMMENSE"
	p2.state.object_place["BOTTLE"] = GameState.CARRIED
	p2.state.set_state("BOTTLE", "OIL_BOTTLE")
	p2.state.set_state("LAMP", "LAMP_BRIGHT")
	p2.state.object_place["LAMP"] = GameState.CARRIED
	p2.state.dflag = 0
	p2.submit("ACEITAR LA PUERTA")
	check(p2.state.state_of("DOOR") == "DOOR_UNRUSTED", "ACEITAR LA PUERTA oils door to DOOR_UNRUSTED")

	p2.state.set_state("DOOR", "DOOR_RUSTED")
	p2.state.set_state("BOTTLE", "OIL_BOTTLE")
	p2.submit("ENGRASAR LA PUERTA")
	check(p2.state.state_of("DOOR") == "DOOR_UNRUSTED", "ENGRASAR LA PUERTA oils door to DOOR_UNRUSTED")

	var p3 := Interpreter.new(world)
	p3.state.current_location = "LOC_KINGHALL"
	p3.state.pending_location = "LOC_KINGHALL"
	p3.state.object_place["CAGE"] = GameState.CARRIED
	p3.state.object_place["BIRD"] = GameState.CARRIED
	p3.state.set_state("BIRD", "BIRD_CAGED")
	p3.state.set_state("LAMP", "LAMP_BRIGHT")
	p3.state.object_place["LAMP"] = GameState.CARRIED
	p3.state.dflag = 0
	p3.submit("LIBERAR AL PAJARO")
	check(p3.state.state_of("SNAKE") == "SNAKE_CHASED", "LIBERAR AL PAJARO chases away snake")
	check(p3.state.state_of("BIRD") == "BIRD_UNCAGED", "LIBERAR AL PAJARO uncages bird")
	check(not p3.state.is_carried("BIRD"), "LIBERAR AL PAJARO drops bird in LOC_KINGHALL")

	illu.free()
	audio.free()
	print("test_playtest_ch03: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
