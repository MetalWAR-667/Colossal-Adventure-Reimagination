# Deterministic PRNG ported from Open Adventure's misc.c LCG.
#
# The upstream generator (advent.h) is:
#   LCG_A = 1093, LCG_C = 221587, LCG_M = 1048576
#   x = (A * x + C) % M
#   randrange(n) = n * x / M   (integer division)
#   PCT(p)       = randrange(100) < p
#
# Seeding follows misc.c:set_seed(): the raw seed is reduced modulo M and
# normalised to a non-negative value.  Once seeded, randrange() consumes one
# LCG value per call and returns values in [0, range).
class_name OaRng
extends RefCounted

const LCG_A := 1093
const LCG_C := 221587
const LCG_M := 1048576

var _x: int = 0

var state: int:
	get:
		return _x


func set_seed(seedval: int) -> void:
	_x = seedval % LCG_M
	if _x < 0:
		_x = LCG_M + _x


## Restore the exact LCG state from a saved session (CAR-CORE-009).
func set_state(value: int) -> void:
	_x = value % LCG_M
	if _x < 0:
		_x = LCG_M + _x


func randrange(range_value: int) -> int:
	if range_value <= 0:
		return 0
	var old_x := _x
	_x = (LCG_A * _x + LCG_C) % LCG_M
	return (range_value * old_x) / LCG_M


func pct(percent: int) -> bool:
	return randrange(100) < percent


func randf() -> float:
	return float(randrange(LCG_M)) / float(LCG_M)
