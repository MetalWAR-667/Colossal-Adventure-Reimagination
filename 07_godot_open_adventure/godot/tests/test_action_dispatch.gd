# CAR-CORE-004 / T3: action dispatch refactor regression tests.
#
# Ensures the Dictionary-based dispatcher keeps every existing behaviour and
# adds a controlled fallback for YAML-recognised actions with no handler yet.
extends SceneTree

var checks := 0
var failures := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + label)


func _initialize() -> void:
	print("Running action dispatch refactor tests...")

	var world := WorldData.load_default()
	var interpreter := Interpreter.new(world)

	# A handled action still works through the dispatch table.
	interpreter.submit("e")
	var output := interpreter.submit("take lamp")
	check(interpreter.state.is_carried("LAMP"), "CARRY handler still takes objects")
	check(_output_contains(output, "Cogido"), "CARRY handler still reports the take message")

	# An action recognised by the YAML vocabulary but with no handler returns
	# the controlled action_message fallback instead of CANT_APPLY.
	interpreter = Interpreter.new(world)
	output = interpreter.submit("go")
	check(_output_contains(output, world.action_message("GO")),
		"unhandled GO returns its action_message fallback")
	check(not _output_contains(output, world.message("CANT_APPLY")),
		"unhandled GO does not return generic CANT_APPLY")

	# Same for another unhandled recognised action.
	interpreter = Interpreter.new(world)
	output = interpreter.submit("tame")
	check(_output_contains(output, world.action_message("TAME")),
		"unhandled TAME returns its action_message fallback")

	# A completely unknown word still returns CANT_APPLY.
	interpreter = Interpreter.new(world)
	output = interpreter.submit("xyrgh")
	check(_output_contains(output, world.message("CANT_APPLY")),
		"unknown word returns CANT_APPLY")

	if failures == 0:
		print("PASS: %d action-dispatch checks completed with 0 failures" % checks)
		quit(0)
	else:
		printerr("FAILED: %d failures out of %d checks" % [failures, checks])
		quit(1)


func _output_contains(output: Array[String], text: String) -> bool:
	if text.is_empty():
		return false
	for line in output:
		if String(line).contains(text):
			return true
	return false
