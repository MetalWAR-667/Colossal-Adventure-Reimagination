# CAR-QA-001: Spanish Playtester QA session for CH_01 (Surface World / CH_SURFACE).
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
	print("CMD: %-18s -> LOC=%-12s SCENE=%-12s BIOME=%-7s | %s" % [cmd, loc, scene, biome, joined])
	return "\n".join(out)


func probe(label: String, cmd: String) -> void:
	var probe_world := WorldData.load_default()
	var probe_interp := Interpreter.new(probe_world)
	probe_interp.submit("DENTRO") # Move to LOC_BUILDING or test from start
	var test_interp := Interpreter.new(probe_world)
	if label.contains("reja"):
		test_interp.submit("DENTRO")
		test_interp.submit("COGER LLAVES")
		test_interp.submit("SALIR")
		test_interp.submit("SUR")
		test_interp.submit("SUR")
		test_interp.submit("SUR")
	var out := test_interp.submit(cmd)
	var joined := " | ".join(out).replace("\n", " ")
	print("PROBE [%s] '%s' -> LOC=%s | %s" % [label, cmd, test_interp.state.current_location, joined])


func _run() -> void:
	print("Running CAR-QA-001: CH_01 Surface World Spanish Playtest")
	world = WorldData.load_default()
	interp = Interpreter.new(world)
	illu = IllustrationView.new(world)
	audio = AudioController.new()
	root.add_child(audio)

	check(world.is_localized(), "starts in Spanish locale")
	check(interp.state.current_location == "LOC_START", "starts at LOC_START")
	check(illu.resolve_scene_id("LOC_START", illu.resolve_visual_state("LOC_START", interp.state)) == "LOC_START", "LOC_START scene resolves")
	check(audio.classify_biome("LOC_START", world) == "surface", "LOC_START biome is surface")

	# 1. Start & orientation in Spanish
	var s := step("MIRAR")
	check(s.contains("carretera") or s.contains("ladrillo"), "MIRAR describes LOC_START in Spanish")
	s = step("AYUDA")
	check(s.contains("Órdenes") or s.contains("sinónimos"), "AYUDA prints Spanish help")
	s = step("INVENTARIO")
	check(s.contains("No llevas nada"), "INVENTARIO reports empty pack in Spanish")
	s = step("PUNTOS")
	check(s.contains("Puntuación"), "PUNTOS prints Spanish score line")
	s = step("LICENCIAS")
	check(s.contains("MIT") and s.contains("BSD-2-Clause"), "LICENCIAS prints license notice")

	# 2. Enter building, take objects with Spanish synonyms, interact with bottle & lamp
	s = step("DENTRO")
	check(interp.state.current_location == "LOC_BUILDING", "DENTRO enters LOC_BUILDING")
	check(illu.resolve_scene_id("LOC_BUILDING", "") == "LOC_BUILDING", "LOC_BUILDING illustration resolves")
	s = step("COGER LLAVES")
	check(interp.state.is_carried("KEYS"), "COGER LLAVES picks up KEYS")
	s = step("TOMAR LAMPARA")
	check(interp.state.is_carried("LAMP"), "TOMAR LAMPARA picks up LAMP")
	s = step("AGARRAR COMIDA")
	check(interp.state.is_carried("FOOD"), "AGARRAR COMIDA picks up FOOD")
	s = step("RECOGER BOTELLA")
	check(interp.state.is_carried("BOTTLE"), "RECOGER BOTELLA picks up BOTTLE")
	s = step("BEBER AGUA")
	check(interp.state.state_of("BOTTLE") == "EMPTY_BOTTLE", "BEBER AGUA empties bottle")
	s = step("LLENAR BOTELLA")
	check(interp.state.state_of("BOTTLE") == "WATER_BOTTLE", "LLENAR BOTELLA refills bottle in building stream")
	s = step("VACIAR AGUA")
	check(interp.state.state_of("BOTTLE") == "EMPTY_BOTTLE", "VACIAR AGUA pours water")
	s = step("LLENAR BOTELLA")
	s = step("ENCENDER LAMPARA")
	check(interp.state.state_of("LAMP") == "LAMP_BRIGHT", "ENCENDER LAMPARA lights lamp")
	s = step("APAGAR LAMPARA")
	check(interp.state.state_of("LAMP") == "LAMP_DARK", "APAGAR LAMPARA turns lamp off")
	s = step("INV")
	check(s.contains("Llevas:"), "INV lists carried inventory in Spanish")

	# 3. Surface exploration: Hill, Road End, Forest, Valley, Slit, Sewer, Cliff
	step("SALIR")
	check(interp.state.current_location == "LOC_START", "SALIR returns to LOC_START")
	step("OESTE")
	check(interp.state.current_location == "LOC_HILL", "OESTE reaches LOC_HILL")
	check(illu.resolve_scene_id("LOC_HILL", "") == "LOC_HILL", "LOC_HILL illustration resolves")
	step("OESTE")
	check(interp.state.current_location == "LOC_ROADEND", "OESTE reaches LOC_ROADEND")
	check(illu.resolve_scene_id("LOC_ROADEND", "") == "LOC_ROADEND", "LOC_ROADEND illustration resolves")
	step("ESTE")
	step("ESTE")
	check(interp.state.current_location == "LOC_START", "ESTE twice returns to LOC_START")

	step("BOSQUE")
	check(interp.state.current_location.begins_with("LOC_FOREST"), "BOSQUE enters forest cell (%s)" % interp.state.current_location)
	var forest_scene := illu.resolve_scene_id(interp.state.current_location, "")
	check(forest_scene == "LOC_FOREST", "LOC_FOREST* resolves alias LOC_FOREST (got %s)" % forest_scene)

	# Return to LOC_START via deterministic path or fresh travel from valley/start
	var interp_nav := interp
	interp_nav.submit("SALIR") # try out/west if needed
	# Reset to clean walk down Valley -> Slit -> Grate -> Cliff
	interp = Interpreter.new(world)
	step("DENTRO")
	step("COGER LLAVES")
	step("SALIR")
	step("SUR")
	check(interp.state.current_location == "LOC_VALLEY", "SUR reaches LOC_VALLEY")
	check(audio.classify_biome("LOC_VALLEY", world) == "water", "LOC_VALLEY biome is water")
	check(illu.resolve_scene_id("LOC_VALLEY", "") == "LOC_VALLEY", "LOC_VALLEY illustration resolves")

	step("SUR")
	check(interp.state.current_location == "LOC_SLIT", "SUR reaches LOC_SLIT")
	check(audio.classify_biome("LOC_SLIT", world) == "water", "LOC_SLIT biome is water")
	check(illu.resolve_scene_id("LOC_SLIT", "") == "LOC_SLIT", "LOC_SLIT illustration resolves")

	# Sewer dead-end rule (forced LOC_SEWER returns to LOC_SLIT)
	step("ARROYO")
	check(interp.state.current_location == "LOC_SLIT", "ARROYO at LOC_SLIT passes through forced LOC_SEWER back to LOC_SLIT")

	# 4. Grate edge cases: drop keys at LOC_SLIT -> locked at LOC_GRATE -> fetch keys -> unlock -> enter -> lock
	step("DEJAR LLAVES")
	step("SUR")
	check(interp.state.current_location == "LOC_GRATE", "SUR reaches LOC_GRATE")
	check(illu.resolve_scene_id("LOC_GRATE", illu.resolve_visual_state("LOC_GRATE", interp.state)) == "GRATE_CLOSED", "LOC_GRATE starts GRATE_CLOSED")
	s = step("ABRIR REJA")
	check(interp.state.state_of("GRATE") == "GRATE_CLOSED", "cannot unlock grate without keys")
	s = step("BAJAR")
	check(interp.state.current_location == "LOC_GRATE", "locked grate blocks BAJAR")
	step("NORTE")
	check(interp.state.current_location == "LOC_SLIT", "NORTE returns to LOC_SLIT")
	step("COGER LLAVES")
	step("SUR")
	check(interp.state.current_location == "LOC_GRATE", "SUR returns to LOC_GRATE")
	s = step("ABRIR REJA")
	check(interp.state.state_of("GRATE") == "GRATE_OPEN", "ABRIR REJA opens grate with keys")
	check(illu.resolve_scene_id("LOC_GRATE", illu.resolve_visual_state("LOC_GRATE", interp.state)) == "GRATE_OPEN", "LOC_GRATE visual updates to GRATE_OPEN")
	s = step("BAJAR")
	check(interp.state.current_location == "LOC_BELOWGRATE", "BAJAR enters LOC_BELOWGRATE")
	step("SUBIR")
	check(interp.state.current_location == "LOC_GRATE", "SUBIR returns to LOC_GRATE")
	step("CERRAR REJA")
	check(interp.state.state_of("GRATE") == "GRATE_CLOSED", "CERRAR REJA locks grate")
	check(illu.resolve_scene_id("LOC_GRATE", illu.resolve_visual_state("LOC_GRATE", interp.state)) == "GRATE_CLOSED", "LOC_GRATE visual returns to GRATE_CLOSED")
	step("ABRIR REJA")

	# 5. Save / Resume + Frustration + 31/31 CH_SURFACE coverage check
	s = step("GUARDAR")
	check(not s.is_empty(), "GUARDAR responds cleanly")
	s = step("¡imbécil!")
	check(s.contains("sartén"), "frustration Easter egg active in CH_01")

	var standing_surface := 0
	for lid in world.structural_catalog.get_location_ids():
		var ldata: Dictionary = world.get_structural_location(lid)
		if String(ldata.get("chapter_id", "")) != "CH_SURFACE":
			continue
		if bool(ldata.get("is_null", false)) or bool(ldata.get("is_forced", false)) or bool(ldata.get("is_transient", false)) or bool(ldata.get("is_lethal", false)):
			continue
		standing_surface += 1
		var vs := illu.resolve_visual_state(lid, interp.state)
		var sc := illu.resolve_scene_id(lid, vs)
		check(illu.progressive_sources.has(sc), "CH_SURFACE standing room covered: " + lid)
	check(standing_surface == 31, "CH_SURFACE has 31 standing rooms (got %d)" % standing_surface)
	check(illu.resolve_scene_id("LOC_CLIFF", "") == "LOC_CLIFF", "LOC_CLIFF scene resolves")
	check(illu.resolve_scene_id("LOC_LEDGE", "") == "LOC_LEDGE", "LOC_LEDGE scene resolves")
	check(illu.resolve_scene_id("LOC_SEWER", "") == "LOC_SEWER", "LOC_SEWER scene resolves")

	# 6. Resolved P1 Spanish parser ergonomics (QA-01-01, QA-01-02, QA-01-03)
	var fix_interp := Interpreter.new(world)
	fix_interp.submit("ENTRAR")
	check(fix_interp.state.current_location == "LOC_BUILDING", "QA-01-02: ENTRAR from LOC_START enters LOC_BUILDING")
	fix_interp.submit("SALIR")
	fix_interp.submit("ENTRAR CASA")
	check(fix_interp.state.current_location == "LOC_BUILDING", "QA-01-02: ENTRAR CASA enters LOC_BUILDING")
	fix_interp.submit("SALIR")
	fix_interp.submit("ENTRAR A LA CASA")
	check(fix_interp.state.current_location == "LOC_BUILDING", "QA-01-02/03: ENTRAR A LA CASA enters LOC_BUILDING")

	fix_interp.submit("COGER LAS LLAVES")
	check(fix_interp.state.is_carried("KEYS"), "QA-01-03: COGER LAS LLAVES picks up KEYS")
	fix_interp.submit("COGER LA BOTELLA")
	check(fix_interp.state.is_carried("BOTTLE"), "QA-01-03: COGER LA BOTELLA picks up BOTTLE")
	var pour_full := fix_interp.submit("VACIAR BOTELLA")
	check(fix_interp.state.state_of("BOTTLE") == "EMPTY_BOTTLE", "QA-01-01: VACIAR BOTELLA empties water bottle")
	check(not "\n".join(pour_full).contains("llenar"), "QA-01-01: VACIAR BOTELLA never prints 'llenar' error")
	var pour_empty := fix_interp.submit("VACIAR BOTELLA")
	check(not "\n".join(pour_empty).contains("llenar"), "QA-01-01: VACIAR BOTELLA on empty bottle returns natural pour message")

	fix_interp.submit("SALIR")
	fix_interp.submit("SUR")
	fix_interp.submit("SUR")
	fix_interp.submit("SUR")
	fix_interp.submit("ABRIR LA REJA")
	check(fix_interp.state.state_of("GRATE") == "GRATE_OPEN", "QA-01-03: ABRIR LA REJA unlocks GRATE")

	var too_many := fix_interp.submit("COGER LLAVES LAMPARA BOTELLA")
	check("\n".join(too_many) == world.message("TWO_WORDS"), "QA-01-03: >2 non-article words still return TWO_WORDS")

	probe("examine_synonym", "EXAMINAR")
	probe("exit_pleonasm", "SALIR AFUERA")

	illu.free()
	audio.free()
	print("test_playtest_ch01: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
