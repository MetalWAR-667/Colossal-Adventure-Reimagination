# CAR-UX-002: Bilingual frustration-responsive parser easter-egg tests.
extends SceneTree

var checks := 0
var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + label)


func _run() -> void:
	print("Running CAR-UX-002: Bilingual frustration-responsive parser tests")
	var world := WorldData.load_default()
	var interp := Interpreter.new(world)
	var cant_apply_es := world.message("CANT_APPLY")

	# 1. Exact requested Spanish Easter egg + zero RNG consumption
	var rng_before := interp.rng.state
	var out := interp.submit("¡imbécil!")
	check(out.size() == 1 and out[0] == "¡Le dijo la sartén al cazo!", "imbecil triggers signature Spanish retort")
	check(interp.rng.state == rng_before, "frustration reply consumes zero OaRng")

	# 2. Multi-word insult, profanity, stuck, drama, and 5th-hit escalation footnote
	var out2 := interp.submit("eres un idiota")
	check(out2.size() == 1 and out2[0] != cant_apply_es and out2[0] != out[0] and interp._frustration_count == 2, "second insult rotates witty reply (count=%d)" % interp._frustration_count)

	var out3 := interp.submit("me cago en esta cueva")
	check(out3.size() == 1 and out3[0] != cant_apply_es and interp._frustration_count == 3, "Spanish curse triggers witty reply (count=%d)" % interp._frustration_count)

	var out4 := interp.submit("estoy harto")
	check(out4.size() == 1 and out4[0] != cant_apply_es and interp._frustration_count == 4, "Spanish cave frustration triggers witty reply (count=%d)" % interp._frustration_count)

	var out5 := interp.submit("IDDQD")
	check(out5.size() == 1 and out5[0] != cant_apply_es and out5[0].contains("paciencia del narrador"), "5th hit appends narrator patience footnote (got: %s)" % [str(out5)])

	# 3. Ordinary gibberish still returns CANT_APPLY
	var gib := interp.submit("BLORPFOO")
	check(gib.size() == 1 and gib[0] == cant_apply_es, "ordinary unknown input still returns CANT_APPLY")

	# 4. English locale mode replies
	world.set_locale("en")
	var cant_apply_en := world.message("CANT_APPLY")
	for word in ["idiot", "damn", "stuck", "ragequit", "iddqd"]:
		var res := interp.submit(word)
		check(res.size() == 1 and res[0] != cant_apply_en and not res[0].is_empty(), "English frustration keyword works: " + word)

	# 5. Historical verbs are never shadowed
	var hist := interp.submit("FUCK")
	check(hist.size() == 1 and not hist[0].is_empty(), "historical verb FUCK remains handled by engine")

	print("test_frustration_responses: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
