# CAR-CORE-007 / T1: bit-exact PRNG verification for OaRng vs misc.c.
#
# Reference: codigo_fuente_open_adventure/misc.c:750-776.
# set_seed() stores seedval % LCG_M (normalised to non-negative).
# get_next_lcg_value() returns the *pre-update* state and then iterates:
#   x = (LCG_A * x + LCG_C) % LCG_M
# randrange(n) = n * old_x / LCG_M (integer division).
#
# Expected values below were computed from the LCG constants by hand.
extends SceneTree

const LCG_M := 1048576

var checks := 0
var failures := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + label)


func _initialize() -> void:
	print("Running OaRng bit-exact check")

	# Reference pre-update LCG state sequence for seed 12345:
	# x[0] = 12345
	# x[n+1] = (1093 * x[n] + 221587) % 1048576
	var expected_raw := [12345, 83184, 964163, 232866, 988733, 873476, 726695, 727190, 219649, 174040]
	var expected_randrange_100 := [1, 7, 91, 22, 94, 83, 69, 69, 20, 16]
	var expected_randrange_6 := [0, 0, 5, 1, 5, 4, 4, 4, 1, 0]

	var rng := OaRng.new()
	rng.set_seed(12345)
	check(rng.state == 12345, "seed 12345 is stored directly")

	var rng100 := OaRng.new()
	rng100.set_seed(12345)
	var rng6 := OaRng.new()
	rng6.set_seed(12345)
	var rng_m := OaRng.new()
	rng_m.set_seed(12345)

	for i in range(expected_raw.size()):
		var raw := rng.state
		check(raw == expected_raw[i], "raw state #%d matches (got %d, expected %d)" % [i, raw, expected_raw[i]])

		# randrange(LCG_M) returns the pre-update state unchanged.
		var m_value := rng_m.randrange(LCG_M)
		check(m_value == expected_raw[i], "randrange(M) #%d returns pre-update state (got %d, expected %d)" % [i, m_value, expected_raw[i]])

		# randrange(100) and randrange(6) consume the same LCG sequence.
		var r100 := rng100.randrange(100)
		check(r100 == expected_randrange_100[i], "randrange(100) #%d matches (got %d, expected %d)" % [i, r100, expected_randrange_100[i]])
		var r6 := rng6.randrange(6)
		check(r6 == expected_randrange_6[i], "randrange(6) #%d matches (got %d, expected %d)" % [i, r6, expected_randrange_6[i]])

		# Advance the raw-state checker by one LCG step.
		rng.randrange(LCG_M)

	# Negative seeds are normalised the same way as misc.c:set_seed().
	var neg := OaRng.new()
	neg.set_seed(-1)
	check(neg.state == LCG_M - 1, "seed -1 normalises to M-1")
	neg.set_seed(-1048576)
	check(neg.state == 0, "seed -M normalises to 0")
	neg.set_seed(-1048577)
	check(neg.state == LCG_M - 1, "seed -(M+1) normalises to M-1")

	if failures == 0:
		print("PASS: %d OaRng bit-exact checks completed with 0 failures" % checks)
		quit(0)
	else:
		printerr("FAILED: %d failures out of %d checks" % [failures, checks])
		quit(1)
