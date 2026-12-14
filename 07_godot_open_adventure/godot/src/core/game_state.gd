# Mutable state of a play session: where the player is, what they carry and
# the state of every object of the chapter.
class_name GameState
extends RefCounted

const CARRIED := ""  ## sentinel used as "object place" for carried items
const INITIAL_LAMP_ENERGY := 330  ## advent.h:GAMELIMIT
const WARNTIME := 30  ## advent.h: turns from last treasure to close warning
const FLASHTIME := 50  ## advent.h: turns from warning till blinding flash
const PANICTIME := 15  ## advent.h: time left after closing
const INVLIMIT := 7  ## advent.h:INVLIMIT

enum TravelOutcome { IDLE, ARRIVED, SPOKE, REJECTED, FRONTIER, DEATH_PENDING, DEPENDENCY_PENDING, CYCLE_ERROR }
enum SessionPhase { PLAYING, REINCARNATION_PENDING, FINISHED }

var current_location: String = ""
var previous_location: String = ""
var previous_previous_location: String = ""  ## historical oldlc2
var pending_location: String = ""  ## historical newloc, including unresolved outcomes
var travel_outcome: TravelOutcome = TravelOutcome.IDLE
var travel_dependency: String = ""
var visited: Dictionary = {}
var object_place: Dictionary = {}
var object_state: Dictionary = {}
var turn: int = 0
var lamp_energy: int = INITIAL_LAMP_ENERGY  ## historical game.limit
var lamp_warned: bool = false  ## historical lmwarn
var was_dark: bool = false  ## historical wzdark snapshot
var treasures_taken: int = 0
var death_count: int = 0  ## historical game.numdie
var session_phase: SessionPhase = SessionPhase.PLAYING
var cave_closing: bool = false  ## minimal historical game.closng contract
var last_death_cause: String = ""
var last_death_location: String = ""
var finished: bool = false
var attack_pending: String = ""  ## object id awaiting a bare-hands yes/no confirmation

# Actor state for dwarves and pirate (CAR-CORE-006).
# dwarves[0] is unused so that dwarf indices match the upstream 1..6 convention.
var dflag: int = 0
var dtotal: int = 0
var dkill: int = 0
var knfloc: String = "LOC_NOWHERE"
var chloc: String = "LOC_MAZEEND12"
var chloc2: String = "LOC_DEADEND13"
var dwarves: Array[Dictionary] = []
var pirate_seen: bool = false

# CAR-CORE-009: closecheck/endgame, full scoring and save/resume state.
var tally: int = 0  ## historical game.tally: treasures not yet located
var clock1: int = WARNTIME  ## historical game.clock1
var clock2: int = FLASHTIME  ## historical game.clock2
var closed: bool = false  ## historical game.closed (repository phase)
var bonus: int = 0  ## historical game.bonus (0 none, 1 splatter, 2 defeat, 3 victory)
var clshnt: bool = false  ## historical game.clshnt (read the endgame clue)
var novice: bool = false  ## historical game.novice (asked for instructions)
var saved: int = 0  ## historical game.saved (save point penalty)
var trnluz: int = 0  ## historical game.trnluz (turn point loss)
var panic: bool = false  ## historical game.panic (tried to leave while closing)
var foobar: int = 0  ## historical game.foobar (FEE/FIE/FOE/FOO magic-word progress)
var seenbigwords: bool = false  ## historical game.seenbigwords
var found_objects: Dictionary = {}  ## object id -> true once located (drives tally)
var hints_used: Dictionary = {}  ## hint index -> true
var brief_mode: bool = false  ## actions.c:brief
var quit_pending: bool = false  ## actions.c:quit confirmation
var clshnt_pending: bool = false  ## actions.c:read OYSTER clue prompt
var hint_lc: Dictionary = {}  ## hint index (0..9) -> turns spent eligible
var hint_pending: int = -1  ## active hint index awaiting yes/no, -1 if none
var hint_stage: int = 0  ## 0 none, 1 question, 2 WANT_HINT
var blooded: bool = false  ## actions.c:drink BLOOD
var old_obj: String = ""  ## last referenced object (drives BIRD hint)
var stashed_objects: Dictionary = {}  ## repository put() objects hidden until moved


func reset(world: WorldData) -> void:
	current_location = _start_location(world)
	previous_location = ""
	previous_previous_location = ""
	pending_location = current_location
	travel_outcome = TravelOutcome.IDLE
	travel_dependency = ""
	visited = {}
	object_place = {}
	object_state = {}
	turn = 0
	lamp_energy = INITIAL_LAMP_ENERGY
	lamp_warned = false
	was_dark = false
	treasures_taken = 0
	death_count = 0
	session_phase = SessionPhase.PLAYING
	cave_closing = false
	last_death_cause = ""
	last_death_location = ""
	finished = false
	attack_pending = ""
	dflag = 0
	dtotal = 0
	dkill = 0
	knfloc = "LOC_NOWHERE"
	chloc = "LOC_MAZEEND12"
	chloc2 = "LOC_DEADEND13"
	dwarves.clear()
	var dwarflocs := world.get_structural_dwarflocs()
	for i in range(7):
		var loc := "LOC_NOWHERE"
		if i > 0 and i <= dwarflocs.size():
			loc = String(dwarflocs[i - 1])
		dwarves.append({"loc": loc, "oldloc": "LOC_NOWHERE", "seen": false})
	pirate_seen = false
	tally = 0
	clock1 = WARNTIME
	clock2 = FLASHTIME
	closed = false
	bonus = 0
	clshnt = false
	novice = false
	saved = 0
	trnluz = 0
	panic = false
	foobar = 0
	seenbigwords = false
	found_objects = {}
	hints_used = {}
	brief_mode = false
	quit_pending = false
	clshnt_pending = false
	hint_lc = {}
	hint_pending = -1
	hint_stage = 0
	blooded = false
	old_obj = ""
	stashed_objects = {}
	for object_id in world.objects.keys():
		var obj: WorldObject = world.objects[object_id]
		object_place[object_id] = obj.locations[0] if obj.locations.size() > 0 else CARRIED
		object_state[object_id] = obj.initial_state
	# BATTERY belongs to the global historical object set, not CH_01's playable
	# catalogue.  Keep only its runtime place/state so lampcheck can preserve the
	# source contract without exposing the object through WorldData or the parser.
	if not object_place.has("BATTERY"):
		object_place["BATTERY"] = "LOC_NOWHERE"
		object_state["BATTERY"] = "FRESH_BATTERIES"
	if not object_place.has("NUGGET"):
		object_place["NUGGET"] = "LOC_NUGGET"
		object_state["NUGGET"] = ""
	if not object_place.has("FISSURE"):
		object_place["FISSURE"] = "LOC_EASTBANK"
		object_state["FISSURE"] = "UNBRIDGED"


func _start_location(world: WorldData) -> String:
	if world.locations.has("LOC_START"):
		return "LOC_START"
	var keys := world.locations.keys()
	return String(keys[0]) if keys.size() > 0 else ""


func is_here(object_id: String) -> bool:
	return String(object_place.get(object_id, "")) == current_location


func is_carried(object_id: String) -> bool:
	return object_place.has(object_id) and String(object_place[object_id]) == CARRIED


func carried_objects() -> PackedStringArray:
	var result := PackedStringArray()
	for object_id in object_place.keys():
		if is_carried(String(object_id)):
			result.append(String(object_id))
	result.sort()
	return result


func objects_here() -> PackedStringArray:
	var result := PackedStringArray()
	for object_id in object_place.keys():
		if is_here(String(object_id)):
			result.append(String(object_id))
	result.sort()
	return result


func state_of(object_id: String) -> String:
	return String(object_state.get(object_id, ""))


func set_state(object_id: String, state_name: String) -> void:
	object_state[object_id] = state_name


func move_to(location_id: String, update_history: bool = true) -> void:
	if update_history:
		previous_previous_location = previous_location
		previous_location = current_location
	current_location = location_id
	pending_location = location_id
	visited[location_id] = true


func has_visited(location_id: String) -> bool:
	return visited.has(location_id)
