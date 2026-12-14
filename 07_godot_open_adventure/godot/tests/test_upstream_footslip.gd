# CAR-CORE-008 / T3: upstream-oracle regression for the rabbit-foot cliff ascent.
#
# Replays the relevant span of codigo_fuente_open_adventure/tests/footslip.log
# (seed 1838473132): climbing LOC_CLIFFACE without the rabbit foot slips to
# LOC_FOOTSLIP (lethal), carrying the rabbit foot reaches LOC_CLIFFTOP.
# Assertions are on locations, travel outcomes and carried state.
extends SceneTree

var checks := 0
var failures := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + label)


func _place_at(interpreter: Interpreter, location_id: String) -> void:
	interpreter.state.current_location = location_id
	interpreter.state.pending_location = location_id
	interpreter.state.travel_outcome = GameState.TravelOutcome.IDLE
	# A lit lamp keeps the deep, dark cliff from interfering with the move.
	interpreter.state.object_place["LAMP"] = GameState.CARRIED
	interpreter.state.set_state("LAMP", "LAMP_BRIGHT")


func _initialize() -> void:
	print("Running upstream oracle: footslip.log (rabbit foot)")

	var world := WorldData.load_default()

	# Without the rabbit foot, climbing the cliff slips to LOC_FOOTSLIP (lethal).
	var interpreter := Interpreter.new(world)
	interpreter.set_seed(1838473132)
	_place_at(interpreter, "LOC_CLIFFACE")
	interpreter.submit("up")
	check(interpreter.state.current_location == "LOC_FOOTSLIP",
		"climbing without the rabbit foot slips into LOC_FOOTSLIP")
	check(interpreter.state.travel_outcome == GameState.TravelOutcome.DEATH_PENDING,
		"LOC_FOOTSLIP resolves to a pending death")

	# With the rabbit foot, the same climb reaches LOC_CLIFFTOP.
	interpreter = Interpreter.new(world)
	interpreter.set_seed(1838473132)
	_place_at(interpreter, "LOC_CLIFFACE")
	interpreter.state.object_place["RABBITFOOT"] = GameState.CARRIED
	interpreter.submit("up")
	check(interpreter.state.current_location == "LOC_CLIFFLEDGE",
		"carrying the rabbit foot climbs through LOC_CLIFFTOP to LOC_CLIFFLEDGE")
	check(interpreter.visit_log.has("LOC_CLIFFTOP"),
		"the cliff top (LOC_CLIFFTOP) is traversed on the ascent")
	check(interpreter.state.travel_outcome == GameState.TravelOutcome.ARRIVED,
		"the rabbit-foot climb arrives cleanly")
	check(interpreter.state.is_carried("RABBITFOOT"), "the rabbit foot is still carried at the top")

	if failures == 0:
		print("PASS: %d footslip upstream-oracle checks completed with 0 failures" % checks)
		quit(0)
	else:
		printerr("FAILED: %d failures out of %d checks" % [failures, checks])
		quit(1)
