# CAR-CORE-005 / T3: upstream-oracle regression for vending machine / batteries.
#
# Replays spans from codigo_fuente_open_adventure/tests/lampdim.log and
# axeorama.log.  Assertions are on object states and message keys, not exact
# English output.
extends SceneTree

const UPSTREAM_LAMPDIM_LOG := "../../codigo_fuente_open_adventure/tests/lampdim.log"
const UPSTREAM_AXEORAMA_LOG := "../../codigo_fuente_open_adventure/tests/axeorama.log"

var checks := 0
var failures := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + label)


func _output_contains(output: Array[String], text: String) -> bool:
	if text.is_empty():
		return false
	for line in output:
		if String(line).contains(text):
			return true
	return false


func _enable_vending(world: WorldData) -> void:
	world.enable_structural_location_for_test("LOC_DEADEND13")


func _initialize() -> void:
	print("Running upstream oracle: lampdim.log / axeorama.log (vending & batteries)")

	var world := WorldData.load_default()
	_enable_vending(world)

	# ---- lampdim span: coins → fresh batteries ----
	var interpreter := Interpreter.new(world)
	interpreter.state.current_location = "LOC_DEADEND13"
	interpreter.state.pending_location = "LOC_DEADEND13"
	interpreter.state.object_place["COINS"] = GameState.CARRIED
	interpreter.state.object_place["LAMP"] = GameState.CARRIED
	interpreter.state.object_state["LAMP"] = "LAMP_BRIGHT"

	var out := interpreter.submit("drop coins")
	check(not interpreter.state.is_carried("COINS"), "coins are consumed by the vending machine")
	check(interpreter.state.object_place["BATTERY"] == "LOC_DEADEND13", "fresh batteries appear at the machine")
	check(interpreter.state.state_of("BATTERY") == "FRESH_BATTERIES", "battery state is fresh")

	# ---- lampdim span: taking batteries recharges a dim lamp ----
	interpreter = Interpreter.new(world)
	interpreter.state.current_location = "LOC_DEADEND13"
	interpreter.state.pending_location = "LOC_DEADEND13"
	interpreter.state.object_place["LAMP"] = GameState.CARRIED
	interpreter.state.object_state["LAMP"] = "LAMP_BRIGHT"
	interpreter.state.object_place["BATTERY"] = "LOC_DEADEND13"
	interpreter.state.object_state["BATTERY"] = "FRESH_BATTERIES"
	interpreter.state.lamp_energy = 5

	out = interpreter.submit("take batteries")
	check(interpreter.state.is_carried("BATTERY"), "batteries are now carried")
	check(interpreter.state.state_of("BATTERY") == "DEAD_BATTERIES", "batteries are drained replacing the lamp charge")
	check(interpreter.state.lamp_energy > 5, "lamp energy is replenished by fresh batteries")

	# ---- axeorama span: attacking the vending machine swings it open ----
	interpreter = Interpreter.new(world)
	interpreter.state.current_location = "LOC_DEADEND13"
	interpreter.state.pending_location = "LOC_DEADEND13"
	interpreter.state.object_place["LAMP"] = GameState.CARRIED
	interpreter.state.object_state["LAMP"] = "LAMP_BRIGHT"

	out = interpreter.submit("kill machine")
	check(interpreter.state.state_of("VEND") == "VEND_UNBLOCKS", "vending machine is swung open after attack")
	check(_output_contains(out, "pivots") or _output_contains(out, "revela") or _output_contains(out, "vending"),
		"attack emits the vending-machine-open change message")

	# Dropping coins at the already-open machine still yields batteries.
	interpreter.state.object_place["COINS"] = GameState.CARRIED
	out = interpreter.submit("drop coins")
	check(interpreter.state.object_place["BATTERY"] == "LOC_DEADEND13",
		"dropping coins at the open machine still dispenses batteries")

	if failures == 0:
		print("PASS: %d vending/battery upstream-oracle checks completed with 0 failures" % checks)
		quit(0)
	else:
		printerr("FAILED: %d failures out of %d checks" % [failures, checks])
		quit(1)
