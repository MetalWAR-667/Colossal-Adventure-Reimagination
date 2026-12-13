# CAR-CORE-004 / T2: preprocess_command equivalence tests.
#
# Covers the historical special cases from main.c:preprocess_command without
# relying on the upstream full log.
extends SceneTree

var checks := 0
var failures := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + label)


func _initialize() -> void:
	print("Running preprocess_command equivalence tests...")

	_test_enter_water()
	_test_object_verb_reorder()
	_test_bare_grate()
	_test_water_oil_plant_door()

	if failures == 0:
		print("PASS: %d preprocess checks completed with 0 failures" % checks)
		quit(0)
	else:
		printerr("FAILED: %d failures out of %d checks" % [failures, checks])
		quit(1)


func _test_enter_water() -> void:
	var world := WorldData.load_default()
	var interpreter := Interpreter.new(world)

	# At a location with water (FLUID), "enter water" wets the player's feet.
	interpreter.state.current_location = "LOC_VALLEY"
	var output := interpreter.submit("enter water")
	check(_output_contains(output, world.message("FEET_WET")),
		"enter water at stream location says FEET_WET")
	check(interpreter.state.current_location == "LOC_VALLEY",
		"enter water does not move the player")

	# "enter stream" behaves the same way.
	output = interpreter.submit("enter stream")
	check(_output_contains(output, world.message("FEET_WET")),
		"enter stream at stream location says FEET_WET")

	# Away from water, the same phrasing asks "where?".
	var dry := Interpreter.new(world)
	dry.state.current_location = "LOC_HILL"
	output = dry.submit("enter water")
	check(_output_contains(output, world.message("WHERE_QUERY")),
		"enter water away from water says WHERE_QUERY")
	check(dry.state.current_location == "LOC_HILL",
		"enter water away from water does not move the player")


func _test_object_verb_reorder() -> void:
	var world := WorldData.load_default()

	# "grate open" (object + action) must be reordered to "open grate".
	var interpreter := Interpreter.new(world)
	interpreter.state.current_location = "LOC_GRATE"
	var output := interpreter.submit("grate open")
	check(_output_contains(output, world.message("NO_KEYS")),
		"grate open is reordered to open grate and needs keys")

	# "keys take" (object + action) must be reordered to "take keys".
	interpreter = Interpreter.new(world)
	interpreter.state.current_location = "LOC_BUILDING"
	output = interpreter.submit("keys take")
	check(interpreter.state.is_carried("KEYS"),
		"keys take is reordered to take keys")
	check(_output_contains(output, "Cogido"),
		"keys take reports the take message")


func _test_bare_grate() -> void:
	var world := WorldData.load_default()

	# Above ground, bare "grate" is the DEPRESSION motion.
	var interpreter := Interpreter.new(world)
	interpreter.submit("grate")
	check(interpreter.state.current_location == "LOC_GRATE",
		"bare grate from LOC_START moves to LOC_GRATE")

	# Below ground, bare "grate" is the ENTRANCE motion.
	interpreter = Interpreter.new(world)
	interpreter.state.current_location = "LOC_DEBRIS"
	interpreter.state.set_state("GRATE", "GRATE_OPEN")
	interpreter.submit("grate")
	check(interpreter.state.current_location == "LOC_BELOWGRATE",
		"bare grate from LOC_DEBRIS moves to LOC_BELOWGRATE")


func _test_water_oil_plant_door() -> void:
	var world := WorldData.load_default()

	# "water plant" without a plant present is not a recognised command.
	var interpreter := Interpreter.new(world)
	interpreter.state.current_location = "LOC_BIRDCHAMBER"
	var output := interpreter.submit("water plant")
	check(_output_contains(output, world.message("CANT_APPLY")),
		"water plant without plant present returns CANT_APPLY")

	# Put a plant in the bird chamber: the command becomes "pour water".
	interpreter.state.object_place["PLANT"] = "LOC_BIRDCHAMBER"
	output = interpreter.submit("water plant")
	check(not _output_contains(output, world.message("CANT_APPLY")),
		"water plant with plant present no longer returns CANT_APPLY")

	# Same for "oil plant".
	interpreter = Interpreter.new(world)
	interpreter.state.current_location = "LOC_BIRDCHAMBER"
	interpreter.state.object_place["PLANT"] = "LOC_BIRDCHAMBER"
	output = interpreter.submit("oil plant")
	check(not _output_contains(output, world.message("CANT_APPLY")),
		"oil plant with plant present no longer returns CANT_APPLY")

	# "water door" with a door present also becomes "pour water".
	interpreter = Interpreter.new(world)
	interpreter.state.current_location = "LOC_BUILDING"
	interpreter.state.object_place["DOOR"] = "LOC_BUILDING"
	output = interpreter.submit("water door")
	check(not _output_contains(output, world.message("CANT_APPLY")),
		"water door with door present no longer returns CANT_APPLY")


func _output_contains(output: Array[String], text: String) -> bool:
	if text.is_empty():
		return false
	for line in output:
		if String(line).contains(text):
			return true
	return false
