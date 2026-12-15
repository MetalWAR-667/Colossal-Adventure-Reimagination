# The game engine: it consumes typed commands and returns the text the player
# reads.  No UI knowledge lives here, so the whole game can be exercised from
# a headless test.
#
# Movement follows `playermove()` in codigo_fuente_open_adventure/main.c:
# the first travel rule of the room whose motion matches the verb wins, and a
# failing condition walks forward to the next rule with a different
# destination, which is how "enter grate" turns into "the grate is locked".
class_name Interpreter
extends RefCounted

const MAX_RULE_WALK := 64
const LAMP_WARNING_TURNS := 30  ## advent.h:WARNTIME
const BATTERY_LIFE := 2500  ## advent.h:BATTERYLIFE
const PIT_KILL_PERCENT := 35  ## advent.h:PIT_KILL_PROB

## advent.h: closing clock.  WARNTIME is the turns from locating the last
## treasure to the first warning; FLASHTIME from warning to blinding flash.
const WARNTIME := 30
const FLASHTIME := 50
const PANICTIME := 15

## score.c turn thresholds, ported verbatim from the YAML turn_thresholds.
const TURN_THRESHOLDS: Array[Dictionary] = [
	{"threshold": 350, "point_loss": 2, "message": "Tsk!  A wizard wouldn't have to take 350 turns.  This is going to cost you a couple of points."},
	{"threshold": 500, "point_loss": 3, "message": "500 turns?  That's another few points you've lost."},
	{"threshold": 1000, "point_loss": 5, "message": "Are you still at it?  Five points off for exceeding 1000 turns!"},
	{"threshold": 2500, "point_loss": 10, "message": "Good grief, don't you *EVER* give up?  Do you realize you've spent over 2500 turns at this?  That's another ten points off, a total of twenty points lost for taking so long."},
]

## Hint penalties in source order (YAML hints, hints[i].penalty).
const HINT_PENALTIES: Array[int] = [2, 2, 2, 4, 5, 3, 2, 2, 4, 4]

## All 10 historical hints from adventure.yaml in source order.
const HINTS: Array[Dictionary] = [
	{"name": "CAVE", "turns": 4, "penalty": 2, "question": "Are you trying to get into the cave?", "hint": "The grate is very solid and has a hardened steel lock.  You cannot\nenter without a key, and there are no keys nearby.  I would recommend\nlooking elsewhere for the keys."},
	{"name": "BIRD", "turns": 5, "penalty": 2, "question": "Are you trying to catch the bird?", "hint": "Something about you seems to be frightening the bird.  Perhaps you\nmight figure out what it is."},
	{"name": "SNAKE", "turns": 8, "penalty": 2, "question": "Are you trying to somehow deal with the snake?", "hint": "You can't kill the snake, or drive it away, or avoid it, or anything\nlike that.  There is a way to get by, but you don't have the necessary\nresources right now."},
	{"name": "MAZE", "turns": 75, "penalty": 4, "question": "Do you need help getting out of the maze?", "hint": "You can make the passages look less alike by dropping things."},
	{"name": "DARK", "turns": 25, "penalty": 5, "question": "Are you trying to explore beyond the plover room?", "hint": "There is a way to explore that region without having to worry about\nfalling into a pit.  None of the objects available is immediately\nuseful in discovering the secret."},
	{"name": "WITT", "turns": 20, "penalty": 3, "question": "Do you need help getting out of here?", "hint": "Don't go west.\n"},
	{"name": "CLIFF", "turns": 8, "penalty": 2, "question": "Are you wondering what to do here?", "hint": "This section is quite advanced.  Find the cave first.\n"},
	{"name": "WOODS", "turns": 25, "penalty": 2, "question": "Would you like to be shown out of the forest?", "hint": "Go east ten times.  If that doesn't get you out, then go south, then\nwest twice, then south."},
	{"name": "OGRE", "turns": 10, "penalty": 4, "question": "Do you need help dealing with the ogre?", "hint": "There is nothing the presence of which will prevent you from defeating\nhim; thus it can't hurt to fetch everything you possibly can."},
	{"name": "JADE", "turns": 1, "penalty": 4, "question": "You're missing only one other treasure.  Do you need help finding it?", "hint": "Once you've found all the other treasures, it is no longer possible to\nlocate the one you're now missing."},
]

## score.c scorebonus enum values.
const BONUS_NONE := 0
const BONUS_SPLATTER := 1
const BONUS_DEFEAT := 2
const BONUS_VICTORY := 3

const _SPANISH_FILLERS: PackedStringArray = [
	"EL", "LA", "LOS", "LAS", "UN", "UNA", "UNOS", "UNAS",
	"AL", "DEL", "A", "DE", "EN", "POR",
]

var world: WorldData
var state: GameState
var parser: CommandParser
var rng := OaRng.new()

## Rooms visited during this session, in order, for the map view.
var visit_log: PackedStringArray = PackedStringArray()

## Action-name -> Callable handlers, replacing the hard-coded _handle_action
## switch.  Populated in _init from the YAML action vocabulary.
var _action_handlers: Dictionary = {}
var _frustration_count: int = 0

## Set of action names that the YAML vocabulary recognises, used to return a
## controlled fallback when a handler has not been implemented yet.
var _recognized_actions: Dictionary = {}

## Per-game dynamic magic word for the reservoir (actions.c / misc.c Z'ZZZ).
var zzword: String = ""


func _init(world_data: WorldData) -> void:
	world = world_data
	parser = CommandParser.new(world_data)
	state = GameState.new()
	state.reset(world)
	state.tally = _treasure_count()
	rng.set_seed(20251020)
	zzword = _generate_zzword()
	_build_action_handlers()


## Set the upstream-compatible LCG seed for this session (misc.c:set_seed).
func set_seed(seedval: int) -> void:
	rng.set_seed(seedval)
	zzword = _generate_zzword()


## Generate the per-game Z'ZZZ word (misc.c:set_seed).  The second character is
## forced to an apostrophe; the other four are uppercase letters from the seeded
## RNG.  This keeps the game deterministic for a fixed seed.
func _generate_zzword() -> String:
	var chars: Array[String] = []
	for i in range(5):
		chars.append(String.chr(65 + rng.randrange(26)))
	chars[1] = "'"
	return "".join(chars)


## Lazy initialisation for objects that belong to later chapters and are not
## loaded into WorldData.objects.  The first handler that needs a structural
## object seeds its runtime place/state from the catalog.
func _ensure_structural_object(object_id: String) -> void:
	if state.object_place.has(object_id):
		return
	var data: Dictionary = world.get_structural_object(object_id)
	if data.is_empty():
		return
	var raw_state: Variant = data.get("initial_state")
	var state_name := "" if raw_state == null else String(raw_state)
	if object_id == "RUG":
		state_name = "RUG_DRAGON"
	elif object_id == "CHAIN":
		state_name = "CHAINING_BEAR"
	# Objects that exist at multiple locations initially (e.g. the troll on both
	# sides of the chasm) must keep their structural location list so that
	# "is here" is true on every side.  Once they are moved we set a single
	# runtime location explicitly.
	if bool(data.get("has_multiple_locations", false)):
		if not state.object_state.has(object_id):
			state.object_state[object_id] = state_name
	else:
		var place := String(data.get("primary_location", "LOC_NOWHERE"))
		_ensure_object_state(object_id, place, state_name)


func _ensure_object_state(object_id: String, place: String, state_name: String) -> void:
	if not state.object_place.has(object_id):
		state.object_place[object_id] = place
	if not state.object_state.has(object_id):
		state.object_state[object_id] = state_name


## Resolve a noun stem to an object id, disambiguating by presence when
## multiple objects share the same word (e.g. ROD vs ROD2).
func _resolve_object_id(stem: String, prefer_uncarried: bool = false) -> String:
	if stem.is_empty():
		return ""
	var candidates := world.find_object_ids_by_word(stem)
	if candidates.is_empty():
		return ""
	if prefer_uncarried:
		for oid in candidates:
			if _is_here(oid) and not state.is_carried(oid):
				return oid
		for oid in candidates:
			if state.is_carried(oid):
				return oid
	else:
		for oid in candidates:
			if state.is_carried(oid):
				return oid
		for oid in candidates:
			if _is_here(oid):
				return oid
	return candidates[0]


## Return the description text for a structural object state (Spanish first, English fallback).
func _structural_description(object_id: String, state_name: String) -> String:
	return world.structural_object_description(object_id, state_name)


## Return the change message for a structural object state.
func _structural_change_message(object_id: String, state_name: String) -> String:
	return world.structural_object_change_message(object_id, state_name)


## Return the readable text for a structural object state.
func _structural_text(object_id: String, state_name: String) -> String:
	return world.structural_object_text(object_id, state_name)


## Inventory label for a structural object (used when the object is outside the
## active chapter catalogue).
func _structural_inventory_label(object_id: String) -> String:
	return world.structural_object_inventory_label(object_id)


## Extended "is here" check that also works for structural puzzle objects.
## Mirrors the upstream HERE(OBJ) macro: AT(OBJ) || TOTING(OBJ).
## Once an object has runtime state, that state is authoritative; otherwise the
## structural catalog's initial locations are consulted.
func _is_here(object_id: String) -> bool:
	if object_id == "RUG" and state.state_of("RUG") == "RUG_HOVER":
		return state.current_location in ["LOC_CLIFF", "LOC_LEDGE"]
	if state.object_place.has(object_id):
		return state.is_here(object_id) or state.is_carried(object_id)
	var data: Dictionary = world.get_structural_object(object_id)
	if data.is_empty():
		return false
	for loc_id: Variant in data.get("all_initial_locations", []):
		if String(loc_id) == state.current_location:
			return true
	return false


func _is_gemstone(object_id: String) -> bool:
	return object_id in ["EMERALD", "RUBY", "AMBER", "SAPPH"]


# ---------------------------------------------------------------------------
# structural flag helpers (for locations outside the active chapter too)
# ---------------------------------------------------------------------------

func _structural_flag(location_id: String, flag_name: String) -> bool:
	var data: Dictionary = world.get_structural_location(location_id)
	if data.is_empty():
		return false
	var flags: Dictionary = data.get("flags", {})
	return bool(flags.get(flag_name, false))


func _is_deep(location_id: String) -> bool:
	return _structural_flag(location_id, "DEEP")


func _is_outside(location_id: String) -> bool:
	return _structural_flag(location_id, "ABOVE") or _structural_flag(location_id, "FOREST")


func _is_forced_structural(location_id: String) -> bool:
	# Mirrors FORCED(LOC) in advent.h / init.c:47-51: a non-null location with
	# a long description whose first travel rule is the implicit HERE motion.
	if location_id == "LOC_NOWHERE":
		return false
	var data: Dictionary = world.get_structural_location(location_id)
	if not bool(data.get("has_long_description", true)):
		return false
	var travel: Array = data.get("travel", [])
	if travel.is_empty():
		return false
	var first: Dictionary = travel[0]
	return first.get("verbs", []).is_empty()


func _is_noarrr(location_id: String) -> bool:
	return _structural_flag(location_id, "NOARRR")


func _is_noback(location_id: String) -> bool:
	return _structural_flag(location_id, "NOBACK")


func _is_treasure(object_id: String) -> bool:
	var obj := world.world_object(object_id)
	if obj != null:
		return obj.treasure
	var data: Dictionary = world.get_structural_object(object_id)
	return bool(data.get("treasure", false))


func _is_found(object_id: String) -> bool:
	# OBJECT_IS_FOUND: the object has been seen (not stashed/notfound).
	# For runtime objects we treat any explicit placement other than NOWHERE
	# as found; structural treasures are "not found" until moved from NOWHERE.
	var place := String(state.object_place.get(object_id, "LOC_NOWHERE"))
	return place != "LOC_NOWHERE"


## Whether an object has been located (seen).  For treasures this gates the
## +2 "found" bonus in score.c.  Explicit found_objects tracking overrides the
## place-based fallback so a treasure resting at its initial structural
## location stays "not found" until the player actually encounters it.
func _object_found(object_id: String) -> bool:
	if state.found_objects.has(object_id):
		return bool(state.found_objects[object_id])
	# Carrying implies the object was located; an untouched treasure still
	# resting at its initial location has not been found yet (score.c's
	# STATE_NOTFOUND initial state).
	return state.is_carried(object_id)


## Mark an object as located and, for treasures, decrement the closing tally
## the first time (main.c:listobjects --tally).
func _mark_found(object_id: String) -> void:
	if state.found_objects.has(object_id):
		return
	state.found_objects[object_id] = true
	if _is_treasure(object_id) and state.tally > 0:
		state.tally -= 1


## Count the treasures of the source dungeon (structural catalog).
func _treasure_count() -> int:
	var n := 0
	for oid in world.structural_catalog.get_object_ids():
		if _is_treasure(oid):
			n += 1
	return n


## Return the index of the first live dwarf at a location, 0 if none (or
## dwarves not active yet), -1 if all five regular dwarves are dead.
func _atdwrf(where: String) -> int:
	if state.dflag < 2:
		return 0
	var at := -1
	for i in range(1, 6):  # dwarves 1..5
		if state.dwarves[i].loc == where:
			return i
		if state.dwarves[i].loc != "LOC_NOWHERE":
			at = 0
	return at


# ---------------------------------------------------------------------------
# actor systems: pirate, dwarves, axe combat (main.c, actions.c)
# ---------------------------------------------------------------------------

const DALTLC := "LOC_NUGGET"  ## advent.h: alternate dwarf location
const PIRATE := 6


## Move every carried or present treasure (except pyramid in Plover/dark-room)
## into the pirate's chest location.
func _move_treasures_to_chest() -> void:
	var obj_ids := world.structural_catalog.get_object_ids()
	for oid in obj_ids:
		var data: Dictionary = world.get_structural_object(oid)
		if not bool(data.get("treasure", false)):
			continue
		if oid == "PYRAMID" and state.current_location in ["LOC_PLOVER", "LOC_ALCOVE"]:
			continue
		if state.is_here(oid) or state.is_carried(oid):
			_ensure_structural_object(oid)
			state.object_place[oid] = state.chloc


## Run dwarf/pirate movement for the turn and return any messages the player
## should read.  Sets state.travel_outcome to DEATH_PENDING when knives kill.
func _dwarfmove() -> Array[String]:
	var lines: Array[String] = []
	if state.current_location == "LOC_NOWHERE" or _is_forced_structural(state.current_location) or _is_noarrr(state.pending_location):
		return lines

	if state.dflag == 0:
		if _is_deep(state.current_location):
			state.dflag = 1
		return lines

	if state.dflag == 1:
		if not _is_deep(state.current_location) or (rng.pct(95) and (not _is_noback(state.current_location) or rng.pct(85))):
			return lines
		state.dflag = 2
		for i in range(2):
			var j := 1 + rng.randrange(5)
			if rng.pct(50):
				state.dwarves[j].loc = "LOC_NOWHERE"
		for i in range(1, 6):
			if state.dwarves[i].loc == state.current_location:
				state.dwarves[i].loc = DALTLC
			state.dwarves[i].oldloc = state.dwarves[i].loc
		_ensure_structural_object("AXE")
		state.object_place["AXE"] = state.current_location
		state.set_state("AXE", "AXE_HERE")
		lines.append(world.message("DWARF_RAN"))
		return lines

	state.dtotal = 0
	var attack := 0
	var stick := 0
	var pirate_message := ""
	for i in range(1, 7):
		if state.dwarves[i].loc == "LOC_NOWHERE":
			continue
		var tk: Array[String] = []
		var records := world.get_structural_travel_records(state.dwarves[i].loc)
		for tr in records:
			if String(tr.get("action_type", "")) != "goto":
				continue
			var newloc := String(tr.get("destination_location_id", ""))
			if newloc.is_empty():
				continue
			if not _is_deep(newloc):
				continue
			if newloc == state.dwarves[i].oldloc:
				continue
			if tk.size() > 0 and newloc == tk[tk.size() - 1]:
				continue
			if newloc == state.dwarves[i].loc:
				continue
			if _is_forced_structural(newloc):
				continue
			if i == PIRATE and _is_noarrr(newloc):
				continue
			var cond_type := String(tr.get("condition_type", ""))
			var cond: Dictionary = tr.get("condition", {})
			if cond_type == "nodwarves" or cond.get("type") == "no_dwarves":
				continue
			tk.append(newloc)
		tk.append(state.dwarves[i].oldloc)
		var j := tk.size()
		if j >= 2:
			j -= 1
		j = rng.randrange(j)
		state.dwarves[i].oldloc = state.dwarves[i].loc
		state.dwarves[i].loc = tk[j]
		state.dwarves[i].seen = (state.dwarves[i].seen and _is_deep(state.current_location)) or (state.dwarves[i].loc == state.current_location or state.dwarves[i].oldloc == state.current_location)
		if not state.dwarves[i].seen:
			continue
		state.dwarves[i].loc = state.current_location
		if i == PIRATE:
			if state.current_location == state.chloc or _object_found("CHEST"):
				continue
			var snarfed := 0
			var movechest := false
			var robplayer := false
			var obj_ids := world.structural_catalog.get_object_ids()
			for oid in obj_ids:
				var data: Dictionary = world.get_structural_object(oid)
				if not bool(data.get("treasure", false)):
					continue
				if oid == "PYRAMID" and state.current_location in ["LOC_DARKROOM", "LOC_PLOVER"]:
					continue
				var here := state.is_here(oid) or state.is_carried(oid)
				if here:
					snarfed += 1
				if state.is_carried(oid):
					movechest = true
					robplayer = true
			if state.tally == 1 and snarfed == 0 and String(state.object_place.get("CHEST", "LOC_NOWHERE")) == "LOC_NOWHERE" and _lamp_here() and state.state_of("LAMP") == "LAMP_BRIGHT":
				pirate_message = "PIRATE_SPOTTED"
				movechest = true
			elif robplayer:
				pirate_message = "PIRATE_POUNCES"
			if movechest:
				_ensure_structural_object("CHEST")
				_ensure_structural_object("MESSAG")
				state.object_place["CHEST"] = state.chloc
				state.object_place["MESSAG"] = state.chloc2
				state.dwarves[PIRATE].loc = state.chloc
				state.dwarves[PIRATE].oldloc = state.chloc
				state.dwarves[PIRATE].seen = false
				_move_treasures_to_chest()
			elif robplayer:
				_move_treasures_to_chest()
			elif state.dwarves[PIRATE].oldloc != state.dwarves[PIRATE].loc and rng.pct(20):
				pirate_message = "PIRATE_RUSTLES"
			continue
		state.dtotal += 1
		if state.dwarves[i].oldloc == state.dwarves[i].loc:
			attack += 1
			if state.knfloc != "LOC_NOWHERE":
				state.knfloc = state.current_location
			if rng.randrange(1000) < 95 * (state.dflag - 2):
				stick += 1

	if not pirate_message.is_empty():
		lines.append(world.message(pirate_message))

	if state.dtotal == 0:
		return lines

	lines.append(world.message("DWARF_SINGLE" if state.dtotal == 1 else "DWARF_PACK").replace("%d", str(state.dtotal)))

	if attack == 0:
		return lines
	if state.dflag == 2:
		state.dflag = 3
	if attack > 1:
		lines.append(world.message("THROWN_KNIVES").replace("%d", str(attack)))
		if stick > 1:
			lines.append(world.message("MULTIPLE_HITS").replace("%d", str(stick)))
		elif stick == 1:
			lines.append(world.message("ONE_HIT"))
		else:
			lines.append(world.message("NONE_HIT"))
	else:
		lines.append(world.message("KNIFE_THROWN"))
		lines.append(world.message("GETS_YOU" if stick == 1 else "MISSES_YOU"))

	if stick == 0:
		return lines
	state.previous_previous_location = state.current_location
	state.travel_outcome = GameState.TravelOutcome.DEATH_PENDING
	state.travel_dependency = "dwarf_knives"
	return lines


# ---------------------------------------------------------------------------
# cave closing and endgame repository (main.c:closecheck ~935-990)
# ---------------------------------------------------------------------------

## Ensure a structural object exists and overwrite its runtime place and state
## (the source put()).
func _put_object(object_id: String, place: String, state_name: String) -> void:
	_ensure_structural_object(object_id)
	state.object_place[object_id] = place
	state.object_state[object_id] = state_name


## Ensure a structural object exists and move it to a place (the source move()).
func _move_object(object_id: String, place: String) -> void:
	_ensure_structural_object(object_id)
	state.object_place[object_id] = place


## Set up the final repository (main.c:closecheck clock2==0 branch): place the
## puzzle objects at LOC_NE/LOC_SW, move the player to LOC_NE and drop every
## carried object so no disallowed object enters the repository.
func _setup_repository() -> void:
	var stashed := [
		["BOTTLE", "LOC_NE", "EMPTY_BOTTLE"],
		["PLANT", "LOC_NE", "PLANT_THIRSTY"],
		["OYSTER", "LOC_NE", "STATE_FOUND"],
		["LAMP", "LOC_NE", "LAMP_DARK"],
		["ROD", "LOC_NE", "STATE_FOUND"],
		["DWARF", "LOC_NE", "STATE_FOUND"],
		["SNAKE", "LOC_SW", "SNAKE_CHASED"],
		["BIRD", "LOC_SW", "BIRD_CAGED"],
		["CAGE", "LOC_SW", "STATE_FOUND"],
		["ROD2", "LOC_SW", "STATE_FOUND"],
		["PILLOW", "LOC_SW", "STATE_FOUND"],
		["MIRROR", "LOC_NE", "MIRROR_UNBROKEN"],
	]
	for entry in stashed:
		_put_object(entry[0], entry[1], entry[2])
		state.stashed_objects[entry[0]] = true
	state.current_location = "LOC_NE"
	state.previous_location = "LOC_NE"
	state.previous_previous_location = "LOC_NE"
	state.pending_location = "LOC_NE"
	state.visited["LOC_NE"] = true
	_move_object("GRATE", "LOC_SW")
	_move_object("SIGN", "LOC_SW")
	state.set_state("SIGN", "ENDGAME_SIGN")
	for object_id in state.carried_objects():
		state.object_place[object_id] = "LOC_NOWHERE"


## Handle the closing of the cave (main.c:closecheck).  Returns the lines the
## player reads; when the cave definitively closes it also moves the player into
## the repository and sets state.closed, and the caller must abandon the
## triggering command (main.c:do_command).
func _closecheck() -> Array[String]:
	var lines: Array[String] = []

	# Turn threshold penalties.
	for threshold in TURN_THRESHOLDS:
		if state.turn == int(threshold["threshold"]) + 1:
			state.trnluz += int(threshold["point_loss"])
			lines.append(world.turn_threshold_message(int(threshold["threshold"]), String(threshold["message"])))

	# Tick clock1 only when well into the cave (and not at Y2).
	if state.tally == 0 and _is_deep(state.current_location) and state.current_location != "LOC_Y2":
		state.clock1 -= 1

	if state.clock1 == 0:
		# First warning: lock the grate, drop the crystal bridge, kill the
		# dwarves (and pirate), remove troll and bear (unless dead), free the
		# chain and axe.
		_ensure_structural_object("GRATE")
		state.set_state("GRATE", "GRATE_CLOSED")
		_ensure_structural_object("FISSURE")
		state.set_state("FISSURE", "UNBRIDGED")
		for i in range(1, 7):
			state.dwarves[i].seen = false
			state.dwarves[i].loc = "LOC_NOWHERE"
		_ensure_structural_object("TROLL")
		_ensure_structural_object("TROLL2")
		_ensure_structural_object("CHASM")
		_ensure_structural_object("BEAR")
		state.object_place["TROLL"] = "LOC_NOWHERE"
		state.object_place["TROLL2"] = "LOC_NOWHERE"
		state.set_state("CHASM", "BRIDGE_WRECKED")
		if state.state_of("BEAR") != "BEAR_DEAD":
			state.object_place["BEAR"] = "LOC_NOWHERE"
		_ensure_structural_object("CHAIN")
		state.set_state("CHAIN", "CHAIN_HEAP")
		_ensure_structural_object("AXE")
		state.set_state("AXE", "AXE_HERE")
		lines.append(world.message("CAVE_CLOSING"))
		state.clock1 = -1
		state.cave_closing = true
		return lines
	elif state.clock1 < 0:
		state.clock2 -= 1

	if state.clock2 == 0:
		# Definitive closure: transport into the final puzzle.
		_setup_repository()
		lines.append(world.message("CAVE_CLOSED"))
		state.closed = true
		return lines

	lines.append_array(_lamp_check())
	return lines


# ---------------------------------------------------------------------------
# entry point
# ---------------------------------------------------------------------------

func submit(line: String) -> Array[String]:
	var output: Array[String] = []
	if state.finished:
		return output
	if state.session_phase == GameState.SessionPhase.REINCARNATION_PENDING:
		return _answer_reincarnation(line)
	if state.attack_pending != "":
		return _answer_attack(line)
	if state.quit_pending:
		return _answer_quit(line)
	if state.clshnt_pending:
		return _answer_clshnt(line)
	if state.hint_pending != -1:
		return _answer_hint(line)
	if state.travel_outcome in [GameState.TravelOutcome.DEPENDENCY_PENDING, GameState.TravelOutcome.CYCLE_ERROR]:
		return output
	# main.c:do_command: the thrown knife disappears if the player leaves the room.
	if state.knfloc != "LOC_NOWHERE" and state.knfloc != state.current_location:
		state.knfloc = "LOC_NOWHERE"
	# misc.c:get_command_input rejects empty/overlong input before counting.
	var input_words := line.strip_edges().replace("\t", " ").split(" ", false)
	if input_words.is_empty():
		return output
	if input_words.size() > 2 and world.is_localized():
		var compact := PackedStringArray([input_words[0]])
		for i in range(1, input_words.size()):
			var norm_w := CommandParser.normalize_word(String(input_words[i]))
			if not _SPANISH_FILLERS.has(norm_w):
				compact.append(input_words[i])
		if compact.size() <= 2:
			input_words = compact
			line = " ".join(compact)
	if input_words.size() > 2:
		var multi_quip := FrustrationResponses.match_response(line, world.is_localized(), _frustration_count)
		if not multi_quip.is_empty():
			_frustration_count += 1
			return [multi_quip]
		return [world.message("TWO_WORDS")]
	# main.c:do_command snapshots darkness before reading each accepted input;
	# closecheck/lampcheck then runs before the parsed command is executed.
	state.was_dark = _is_dark_here()
	state.turn += 1
	state.foobar = -state.foobar if state.foobar > 0 else 0
	state.travel_outcome = GameState.TravelOutcome.IDLE
	state.travel_dependency = ""
	state.pending_location = state.current_location
	# main.c:do_command runs closecheck (which ends with lampcheck) after the
	# input is read and preprocessed, before the command is executed.  When the
	# cave closes here, the triggering command is abandoned and the repository
	# is described instead.
	var was_closed := state.closed
	output.append_array(_closecheck())
	if state.closed and not was_closed:
		output.append_array(_describe_current(true))
		return output

	if not zzword.is_empty() and line.strip_edges().to_upper() == zzword:
		output.append_array(_do_reservoir())
		output.append_array(_consume_death_pending())
		return output

	var command := parser.parse(line)

	# Historical preprocess_command (main.c ~1098-1185): handle special
	# phrasing before the regular motion/action dispatch.
	var preprocessed := _preprocess_command(command)
	if preprocessed.size() > 0:
		output.append_array(preprocessed)
		return output

	# Interface commands that are not part of the source vocabulary.
	if command.verb_stem in ["LICEN", "ABOUT", "ACERC"]:
		output.append_array(_do_licenses())
		return output
	if command.verb_stem in ["MAP", "MAPA"]:
		output.append(world.ui("map_hint"))
		return output
	if command.verb_stem in ["LANGU", "LANG", "IDIOM"]:
		output.append_array(_do_language(command))
		return output

	if command.kind == Command.Kind.UNKNOWN:
		var quip := FrustrationResponses.match_response(line, world.is_localized(), _frustration_count)
		if not quip.is_empty():
			_frustration_count += 1
			output.append(quip)
		else:
			output.append(world.message("CANT_APPLY"))
		return output

	if command.is_motion():
		output.append_array(_handle_motion(command))
		output.append_array(_check_dark_fall())
		output.append_array(_consume_death_pending())
		if not state.finished and not state.closed and state.session_phase == GameState.SessionPhase.PLAYING:
			output.append_array(_check_hints())
		return output

	if command.is_action():
		output.append_array(_handle_action(command))
		if not state.finished and not state.closed and state.session_phase == GameState.SessionPhase.PLAYING and not state.quit_pending and not state.clshnt_pending and state.attack_pending == "":
			output.append_array(_check_hints())
		return output

	return output


# ---------------------------------------------------------------------------
# death and reincarnation (main.c:croak, misc.c:yes_or_no)
# ---------------------------------------------------------------------------

func _consume_death_pending() -> Array[String]:
	if state.travel_outcome != GameState.TravelOutcome.DEATH_PENDING or state.session_phase != GameState.SessionPhase.PLAYING:
		return []
	var obituary_index := state.death_count
	state.last_death_cause = state.travel_dependency
	state.last_death_location = state.current_location
	state.death_count += 1
	if state.cave_closing:
		var lines: Array[String] = [world.message("DEATH_CLOSING")]
		lines.append_array(_terminate_endgame())
		return lines
	state.session_phase = GameState.SessionPhase.REINCARNATION_PENDING
	return [_obituary_text(obituary_index, "query")]


func _parse_yes_no(line: String) -> String:
	var first_word := line.strip_edges().split(" ", false)
	if first_word.is_empty():
		return ""
	var norm := CommandParser.normalize_word(String(first_word[0]))
	if norm.begins_with("Y") or norm == "S" or norm == "SI":
		return "yes"
	if norm.begins_with("N"):
		return "no"
	return ""


func _do_language(command: Command) -> Array[String]:
	if not command.has_noun():
		return [world.ui("locale_status").replace("{locale}", world.get_locale().to_upper())]
	var arg := command.noun_stem
	if arg in ["ES", "ESP", "ESPAN", "SPANI", "CASTE"]:
		world.set_locale("es")
		return [world.ui("locale_set_es")]
	if arg in ["EN", "ENG", "ENGLI", "INGLE"]:
		world.set_locale("en")
		return [world.ui("locale_set_en")]
	return [world.ui("locale_unknown")]


func _answer_reincarnation(line: String) -> Array[String]:
	var obituary_index := state.death_count - 1
	var yn := _parse_yes_no(line)
	if yn == "yes":
		var lines: Array[String] = [_obituary_text(obituary_index, "yes_response")]
		if state.death_count >= world.num_deaths:
			lines.append_array(_terminate_endgame())
			return lines
		_reincarnate()
		lines.append_array(_describe_current(true))
		return lines
	if yn == "no":
		var lines: Array[String] = [world.message("OK_MAN")]
		lines.append_array(_terminate_endgame())
		return lines
	return [world.message("PLEASE_ANSWER"), _obituary_text(obituary_index, "query")]


func _obituary_text(index: int, key: String) -> String:
	return world.obituary_text(index, key)


func _finish_after_death() -> void:
	state.session_phase = GameState.SessionPhase.FINISHED
	state.finished = true


func _reincarnate() -> void:
	# main.c:croak destroys loose liquids before dropping carried objects.
	for liquid_id in ["WATER", "OIL"]:
		if state.object_place.has(liquid_id):
			state.object_place[liquid_id] = "LOC_NOWHERE"
	# CH_01 represents bottle contents as BOTTLE state rather than separate
	# WATER/OIL objects, so clear the equivalent state without resetting energy.
	if state.state_of("BOTTLE") in ["WATER_BOTTLE", "OIL_BOTTLE"]:
		state.set_state("BOTTLE", "EMPTY_BOTTLE")
	var death_drop := state.previous_previous_location
	for object_id in state.carried_objects():
		if object_id == "LAMP":
			state.set_state("LAMP", "LAMP_DARK")
			state.object_place[object_id] = "LOC_START"
		else:
			state.object_place[object_id] = death_drop
	state.current_location = "LOC_BUILDING"
	state.previous_location = "LOC_BUILDING"
	state.pending_location = "LOC_BUILDING"
	state.travel_outcome = GameState.TravelOutcome.IDLE
	state.travel_dependency = ""
	state.was_dark = false
	state.session_phase = GameState.SessionPhase.PLAYING


## Handles the yes/no confirmation that follows a bare-hands attack on the
## dragon (actions.c:attack).  Mirrors the silent_yes_or_no() loop: empty or
## unrecognised input re-prompts, "n" backs off, "y" completes the kill.
func _answer_attack(line: String) -> Array[String]:
	var yn := _parse_yes_no(line)
	if yn == "yes":
		state.attack_pending = ""
		return _complete_dragon_kill()
	if yn == "no":
		state.attack_pending = ""
		var lines: Array[String] = [world.message("NASTY_DRAGON")]
		lines.append_array(_describe_current(true))
		return lines
	return [world.message("PLEASE_ANSWER")]


## Completes the bare-hands dragon kill (actions.c:100-129): the dragon dies,
## the rug is released, both move to LOC_SECRET5 with the spilled blood, and
## the player is moved there as well.
func _complete_dragon_kill() -> Array[String]:
	_ensure_structural_object("DRAGON")
	_ensure_structural_object("RUG")
	_ensure_structural_object("BLOOD")
	state.set_state("DRAGON", "DRAGON_DEAD")
	state.set_state("RUG", "RUG_FLOOR")
	state.object_place["DRAGON"] = "LOC_SECRET5"
	state.object_place["RUG"] = "LOC_SECRET5"
	state.object_place["BLOOD"] = "LOC_SECRET5"
	state.current_location = "LOC_SECRET5"
	state.pending_location = "LOC_SECRET5"
	state.visited["LOC_SECRET5"] = true
	state.travel_outcome = GameState.TravelOutcome.ARRIVED
	var lines: Array[String] = []
	var msg := _structural_change_message("DRAGON", "DRAGON_DEAD")
	if not msg.is_empty():
		lines.append(msg)
	lines.append_array(_describe_current(true))
	lines.append_array(_dwarfmove())
	return lines


# ---------------------------------------------------------------------------
# motions
# ---------------------------------------------------------------------------

func _handle_motion(command: Command) -> Array[String]:
	match command.motion:
		"LOOK":
			# playermove(LOOK) clears wzdark so looking into darkness cannot
			# immediately trigger the pit-fall check in do_move(); do_move()
			# still runs dwarfmove() before describe_location().
			state.was_dark = false
			var look_lines := _dwarfmove()
			if state.travel_outcome == GameState.TravelOutcome.DEATH_PENDING:
				return look_lines
			look_lines.append_array(_describe_current(true))
			return look_lines
		"BACK":
			return _go_back()
		"CAVE":
			return _cave_hint()
		_:
			pass

	_advance_history()
	var result := _try_move(command.motion)
	if result["handled"]:
		return result["lines"]

	# A word that is both a motion and an action may still make sense as an
	# action ("CONTINUE" is a travel motion but also means "go").
	if parser.has_action_fallback(command):
		return _handle_action(command)

	return _movement_failure(command)


func _movement_failure(command: Command) -> Array[String]:
	state.travel_outcome = GameState.TravelOutcome.REJECTED
	var compass := [
		"EAST", "WEST", "NORTH", "SOUTH",
		"NE", "NW", "SE", "SW", "UP", "DOWN",
	]
	var msg := world.message("CANT_APPLY")
	if command.motion in compass:
		msg = world.message("BAD_DIRECTION")
	elif command.motion in ["FORWARD", "LEFT", "RIGHT"]:
		msg = world.message("UNSURE_FACING")
	elif command.motion in ["OUTSIDE", "INSIDE"]:
		msg = world.message("NO_INOUT_HERE")
	elif command.motion in ["XYZZY", "PLUGH"]:
		msg = world.message("NOTHING_HAPPENS")
	elif command.motion == "CRAWL":
		msg = world.message("WHICH_WAY")
	var lines: Array[String] = [msg]
	lines.append_array(_dwarfmove())
	return lines


func _try_move(motion: String) -> Dictionary:
	var result := {"handled": false, "moved": false, "spoke": false, "lines": [] as Array[String]}
	var disconnected: Array[String] = [world.message("NOT_CONNECTED")]
	var loc := world.location(state.current_location)
	if loc == null:
		result["handled"] = true
		result["lines"] = disconnected
		return result
	var rule := _select_rule(loc, motion)
	if rule == null:
		if state.travel_outcome in [GameState.TravelOutcome.DEPENDENCY_PENDING, GameState.TravelOutcome.CYCLE_ERROR]:
			result["handled"] = true
			result["lines"] = disconnected
		return result
	return _execute_move(rule)


func _execute_move(rule: TravelRule) -> Dictionary:
	var result := {"handled": true, "moved": false, "spoke": false, "lines": [] as Array[String]}
	var lines: Array[String] = []
	result["lines"] = lines
	var candidate := rule
	for step in range(MAX_RULE_WALK):
		var loc := world.location(state.current_location)
		if candidate.action_type == TravelRule.ActionType.SPECIAL:
			match candidate.special_id:
				1:
					# main.c: Plover passage permits no load or only emerald.
					var carried := state.carried_objects()
					if carried.size() > 1 or (carried.size() == 1 and carried[0] != "EMERALD"):
						state.travel_outcome = GameState.TravelOutcome.SPOKE
						lines.append(world.message("MUST_DROP"))
						result["spoke"] = true
						return result
					var passage := TravelRule.new()
					passage.target = "LOC_ALCOVE" if state.current_location == "LOC_PLOVER" else "LOC_PLOVER"
					candidate = passage
				2:
					_ensure_structural_object("EMERALD")
					if (not world.objects.has("EMERALD") and world.get_structural_object("EMERALD").is_empty()) or not state.object_place.has("EMERALD"):
						_pending_dependency("special_2: global EMERALD state")
						return result
					if loc == null or not loc.travel.has(candidate):
						_travel_error("special_2 without source alternative")
						return result
					state.object_place["EMERALD"] = state.current_location
					candidate = _select_from(loc, _next_distinct(loc, loc.travel.find(candidate)))
					if candidate == null:
						return result
					continue
				3:
					# main.c: Troll bridge special travel.  Dwarves must not wander
					# across, so this logic is only evaluated as a special motion.
					_ensure_structural_object("TROLL")
					_ensure_structural_object("TROLL2")
					_ensure_structural_object("CHASM")
					_ensure_structural_object("BEAR")
					var troll_data: Dictionary = world.get_structural_object("TROLL")
					var bridge_locs: Array = troll_data.get("all_initial_locations", [])
					if bridge_locs.size() < 2:
						_travel_error("special_3: missing bridge locations")
						return result
					var near: String = String(bridge_locs[0])
					var far: String = String(bridge_locs[1])
					var other_side: String = far if state.current_location == near else near
					var troll_state: String = state.state_of("TROLL")
					if troll_state == "TROLL_PAIDONCE":
						# The troll steps out from under the bridge and blocks passage,
						# then resets to guard both sides again.
						var block_msg := _structural_description("TROLL", "TROLL_PAIDONCE")
						if not block_msg.is_empty():
							lines.append(block_msg)
						state.set_state("TROLL", "TROLL_UNPAID")
						state.object_place["TROLL2"] = "LOC_NOWHERE"
						# Remove the runtime location so the structural multi-location
						# fallback makes the troll guard both sides again.
						state.object_place.erase("TROLL")
						state.travel_outcome = GameState.TravelOutcome.SPOKE
						result["spoke"] = true
						return result
					if troll_state == "TROLL_UNPAID":
						state.set_state("TROLL", "TROLL_PAIDONCE")
					if state.is_carried("BEAR"):
						# The bridge collapses under the bear; the player falls.
						state.set_state("CHASM", "BRIDGE_WRECKED")
						state.set_state("TROLL", "TROLL_GONE")
						state.object_place["BEAR"] = other_side
						state.set_state("BEAR", "BEAR_DEAD")
						state.previous_previous_location = other_side
						state.pending_location = "LOC_NOWHERE"
						state.travel_outcome = GameState.TravelOutcome.DEATH_PENDING
						state.travel_dependency = "bridge_collapse"
						var collapse_msg := _structural_change_message("CHASM", "BRIDGE_WRECKED")
						if not collapse_msg.is_empty():
							lines.append(collapse_msg)
						return result
					var goto := TravelRule.new()
					goto.action_type = TravelRule.ActionType.GOTO
					goto.target = other_side
					candidate = goto
					continue
				_:
					_travel_error("unknown special travel")
					return result
		if candidate.action_type == TravelRule.ActionType.SPEAK:
			state.pending_location = state.current_location
			state.travel_outcome = GameState.TravelOutcome.SPOKE
			result["spoke"] = true
			lines.append(world.message(candidate.target))
			lines.append_array(_dwarfmove())
			return result
		state.pending_location = candidate.target
		if candidate.target == "LOC_NOWHERE" and loc != null and loc.is_forced():
			# do_move() calls croak after entering a lethal forced destination.
			state.travel_outcome = GameState.TravelOutcome.DEATH_PENDING
			state.travel_dependency = "lethal_destination"
			return result
		if not world.is_in_chapter(candidate.target):
			state.travel_outcome = GameState.TravelOutcome.FRONTIER
			if candidate.target.begins_with("LOC_FOOF"):
				lines.append(world.message("MAGIC_FOOF"))
			lines.append(world.ui("frontier"))
			return result
		# Closing cave: cannot leave outside (main.c:do_move ~1202).
		if state.cave_closing and candidate.target != "LOC_NOWHERE" and _is_outside(candidate.target):
			state.pending_location = state.current_location
			state.travel_outcome = GameState.TravelOutcome.REJECTED
			if not state.panic:
				state.clock2 = PANICTIME
			state.panic = true
			lines.append(world.message("EXIT_CLOSED"))
			return result
		# Dwarf exit block: a seen dwarf guarding the destination stops the move.
		if candidate.target != state.current_location and not _is_forced_structural(state.current_location) and not _is_noarrr(state.current_location):
			var blocked := false
			for i in range(1, 6):
				if state.dwarves[i].oldloc == candidate.target and state.dwarves[i].seen:
					state.pending_location = state.current_location
					state.travel_outcome = GameState.TravelOutcome.REJECTED
					lines.append(world.message("DWARF_BLOCK"))
					blocked = true
					break
			if blocked:
				lines.append_array(_dwarfmove())
				if state.travel_outcome == GameState.TravelOutcome.DEATH_PENDING:
					return result
				lines.append_array(_describe_current(false))
				return result
		result["moved"] = result["moved"] or candidate.target != state.current_location
		state.move_to(candidate.target, false)
		loc = world.location(state.current_location)
		if not loc.is_forced():
			var dwarf_lines := _dwarfmove()
			lines.append_array(dwarf_lines)
			if state.travel_outcome == GameState.TravelOutcome.DEATH_PENDING:
				return result
			lines.append_array(_describe_current(false))
			state.travel_outcome = GameState.TravelOutcome.ARRIVED
			return result
		lines.append_array(_describe_current(false))
		# do_command describes forced room, calls playermove(HERE), then
		# next do_move. No new input or turn between these steps.
		_advance_history()
		candidate = _select_rule(loc, "HERE")
		if candidate == null:
			if state.travel_outcome != GameState.TravelOutcome.DEPENDENCY_PENDING:
				_travel_error("FORCED location has no eligible HERE destination")
			return result
	_travel_error("travel cycle exceeded %d dispatches" % MAX_RULE_WALK)
	return result


func _advance_history() -> void:
	state.previous_previous_location = state.previous_location
	state.previous_location = state.current_location


func _pending_dependency(reason: String) -> void:
	state.travel_outcome = GameState.TravelOutcome.DEPENDENCY_PENDING
	state.travel_dependency = reason
	state.pending_location = state.current_location


func _travel_error(reason: String) -> void:
	state.travel_outcome = GameState.TravelOutcome.CYCLE_ERROR
	state.travel_dependency = reason


func _select_rule(loc: WorldLocation, verb: String) -> TravelRule:
	for index in range(loc.travel.size()):
		if loc.travel[index].matches_verb(verb):
			return _select_from(loc, index)
	return null


func _next_distinct(loc: WorldLocation, index: int) -> int:
	var probe := index + 1
	while probe < loc.travel.size() and loc.travel[index].is_equivalent_to(loc.travel[probe]):
		probe += 1
	return probe


func _select_from(loc: WorldLocation, index: int) -> TravelRule:
	while index < loc.travel.size():
		var candidate := loc.travel[index]
		if candidate.cond_object != "" and not world.objects.has(candidate.cond_object):
			_ensure_structural_object(candidate.cond_object)
			if not state.object_place.has(candidate.cond_object) and not state.object_state.has(candidate.cond_object):
				_pending_dependency("travel condition requires object " + candidate.cond_object)
				return null
		if _condition_holds(candidate):
			return candidate
		if state.travel_outcome == GameState.TravelOutcome.CYCLE_ERROR:
			return null
		index = _next_distinct(loc, index)
	_travel_error("conditional travel has no distinct alternative")
	return null


func _condition_holds(rule: TravelRule) -> bool:
	match rule.cond_type:
		"always":
			return true
		"not_state":
			return state.state_of(rule.cond_object) != rule.cond_state
		"carry":
			return state.is_carried(rule.cond_object)
		"with":
			return state.is_here(rule.cond_object) or state.is_carried(rule.cond_object)
		"pct":
			return rng.pct(rule.cond_percent)
		"no_dwarves":
			# make_dungeon.py:519-520 encodes [nodwarves] as cond_goto with
			# condarg1=100; main.c:721-722 evaluates PCT(100), always true
			# while consuming one LCG draw.
			return rng.pct(100)
		_:
			_travel_error("unknown travel condition " + rule.cond_type)
			return false


# ---------------------------------------------------------------------------
# darkness and lamp lifecycle (advent.h:IS_DARK_HERE, main.c:lampcheck/do_move)
# ---------------------------------------------------------------------------

func _lamp_here() -> bool:
	return state.is_here("LAMP") or state.is_carried("LAMP")


func _is_dark_here() -> bool:
	var loc := world.location(state.current_location)
	if loc == null or loc.has_condition("LIT"):
		return false
	return state.state_of("LAMP") != "LAMP_BRIGHT" or not _lamp_here()


func _battery_here() -> bool:
	return state.is_here("BATTERY") or state.is_carried("BATTERY")


func _lamp_check() -> Array[String]:
	var lines: Array[String] = []
	if state.state_of("LAMP") == "LAMP_BRIGHT":
		state.lamp_energy -= 1

	if state.lamp_energy <= LAMP_WARNING_TURNS:
		if _battery_here() and state.state_of("BATTERY") == "FRESH_BATTERIES" and _lamp_here():
			lines.append(world.message("REPLACE_BATTERIES"))
			state.set_state("BATTERY", "DEAD_BATTERIES")
			state.lamp_energy += BATTERY_LIFE
			state.lamp_warned = false
		elif not state.lamp_warned and _lamp_here():
			state.lamp_warned = true
			if state.state_of("BATTERY") == "DEAD_BATTERIES":
				lines.append(world.message("MISSING_BATTERIES"))
			elif String(state.object_place.get("BATTERY", "LOC_NOWHERE")) == "LOC_NOWHERE":
				lines.append(world.message("LAMP_DIM"))
			else:
				lines.append(world.message("GET_BATTERIES"))

	if state.lamp_energy == 0:
		state.lamp_energy = -1
		state.set_state("LAMP", "LAMP_DARK")
		if _lamp_here():
			lines.append(world.message("LAMP_OUT"))
	return lines


func _check_dark_fall() -> Array[String]:
	# A motion that only produced a spoken message did not move the player, so
	# the historical pit-fall check applies to actual arrivals and rejections.
	if state.travel_outcome in [GameState.TravelOutcome.DEATH_PENDING, GameState.TravelOutcome.DEPENDENCY_PENDING, GameState.TravelOutcome.CYCLE_ERROR, GameState.TravelOutcome.FRONTIER, GameState.TravelOutcome.SPOKE]:
		return []
	var loc := world.location(state.current_location)
	if loc == null or loc.is_forced() or not state.was_dark or not _is_dark_here():
		return []
	if not rng.pct(PIT_KILL_PERCENT):
		return []
	# main.c stores the lethal room in oldlc2 before croak().  CUT D will
	# consume this typed result; this cut does not reincarnate or lose objects.
	state.previous_previous_location = state.current_location
	state.pending_location = "LOC_NOWHERE"
	state.travel_outcome = GameState.TravelOutcome.DEATH_PENDING
	state.travel_dependency = "darkness_fall"
	return [world.message("PIT_FALL")]


func _go_back() -> Array[String]:
	var loc := world.location(state.current_location)
	var target := state.previous_location
	var previous := world.location(target)
	if previous != null and previous.is_forced():
		target = state.previous_previous_location
	_advance_history()
	if loc != null and loc.forbids_back():
		state.travel_outcome = GameState.TravelOutcome.REJECTED
		return [world.message("TWIST_TURN")]
	if target == state.current_location:
		state.travel_outcome = GameState.TravelOutcome.REJECTED
		return [world.message("FORGOT_PATH")]
	var fallback: TravelRule = null
	if loc != null:
		for rule in loc.travel:
			if rule.action_type != TravelRule.ActionType.GOTO:
				continue
			if rule.target == target:
				return _try_move(_rule_motion(rule))["lines"]
			var via := world.location(rule.target)
			if via != null and via.is_forced() and via.travel[0].target == target:
				fallback = rule
	if fallback != null:
		return _try_move(_rule_motion(fallback))["lines"]
	state.travel_outcome = GameState.TravelOutcome.REJECTED
	return [world.message("NOT_CONNECTED")]


func _rule_motion(rule: TravelRule) -> String:
	if rule.is_here():
		return "HERE"
	# BACK selects an expanded C motion, so aliases must re-enter rule
	# selection by normalized motion identity rather than one raw spelling.
	return rule.motion_names[0] if not rule.motion_names.is_empty() else rule.verbs[0]


func _cave_hint() -> Array[String]:
	var loc := world.location(state.current_location)
	if loc != null and loc.is_above_ground() and state.current_location != "LOC_GRATE":
		return [world.message("FOLLOW_STREAM")]
	return [world.message("NEED_DETAIL")]


# ---------------------------------------------------------------------------
# command preprocessing (main.c:preprocess_command, ~1098-1185)
# ---------------------------------------------------------------------------

const _PREPROCESS_DEPRESSION_LOCATIONS: PackedStringArray = [
	"LOC_START",
	"LOC_VALLEY",
	"LOC_SLIT",
]
const _PREPROCESS_ENTRANCE_LOCATIONS: PackedStringArray = [
	"LOC_COBBLE",
	"LOC_DEBRIS",
	"LOC_AWKWARD",
	"LOC_BIRDCHAMBER",
	"LOC_PITTOP",
]


## Returns output lines when the command is consumed by preprocessing (e.g.
## "enter water") and should not be dispatched further.  Returns an empty
## array when the command should proceed through normal handling, possibly
## after being mutated in place.
func _preprocess_command(command: Command) -> Array[String]:
	var tokens: PackedStringArray = parser.tokenize(command.raw)
	if tokens.is_empty() or tokens.size() > 2:
		return []

	var stems: PackedStringArray = PackedStringArray()
	for token in tokens:
		stems.append(parser.stem(token))

	var words: Array[Dictionary] = []
	for i in range(tokens.size()):
		words.append(_classify_word(stems[i]))

	# "enter water" / "enter stream" -> wet feet or "where?", then re-read.
	# STREAM is a motion verb, WATER is an object word; match either idiom.
	if words.size() == 2 and _word_has_motion(words[0], "ENTER") and (_word_has_object(words[1], "WATER") or _word_has_motion(words[1], "STREAM")):
		var loc := world.location(state.current_location)
		if loc != null and loc.has_condition("FLUID"):
			return [world.message("FEET_WET")]
		return [world.message("WHERE_QUERY")]

	# <object> <verb> -> <verb> <object>
	if words.size() == 2 and words[0].object_id != "" and words[1].action != "":
		var swapped_raw := "%s %s" % [String(tokens[1]).to_lower(), String(tokens[0]).to_lower()]
		var swapped := parser.parse(swapped_raw)
		_copy_command_fields(command, swapped)
		# Recompute classification from the reordered command.
		tokens = parser.tokenize(command.raw)
		stems.clear()
		for token in tokens:
			stems.append(parser.stem(token))
		words.clear()
		for i in range(tokens.size()):
			words.append(_classify_word(stems[i]))

	# Bare "grate" object -> motion DEPRESSION/ENTRANCE depending on location.
	if words.size() == 1 and words[0].object_id == "GRATE":
		command.kind = Command.Kind.MOTION
		command.action = ""
		command.verb_stem = stems[0]
		if _PREPROCESS_DEPRESSION_LOCATIONS.has(state.current_location):
			command.motion = "DEPRESSION"
		elif _PREPROCESS_ENTRANCE_LOCATIONS.has(state.current_location):
			command.motion = "ENTRANCE"
		else:
			command.motion = "GRATE"
		return []

	# "water plant", "oil plant", "water door", "oil door" -> "pour water/oil"
	# only when the plant/door is present.
	if words.size() == 2 and _word_has_object(words[0], ["WATER", "OIL"]) and _word_has_object(words[1], ["PLANT", "DOOR"]):
		if _is_object_here(words[1].object_id):
			command.kind = Command.Kind.ACTION
			command.action = "POUR"
			command.verb_stem = "POUR"
			command.noun_stem = words[0].object_id
			command.noun_text = String(tokens[0]).to_lower()
		return []

	# "cage bird" / "enjaular pajaro" / "atrapar pajaro" -> "carry bird" only when both cage and bird are present.
	if words.size() == 2 and (_word_is_cage(words[0]) or stems[0] in ["ENJAU", "ATRAP"]) and _word_has_object(words[1], "BIRD"):
		if _is_object_here("CAGE") and _is_object_here("BIRD"):
			command.kind = Command.Kind.ACTION
			command.action = "CARRY"
			command.verb_stem = "CARRY"
			command.noun_stem = "BIRD"
			command.noun_text = "bird"
		return []

	# "subir planta" / "escalar planta" -> MOT_56 (CLIMB) when PLANT is here and room has a climb rule.
	if words.size() == 2 and (_word_has_motion(words[0], "UP") or stems[0] == "ESCAL") and _word_has_object(words[1], ["PLANT", "PLANT2"]) and _is_object_here("PLANT") and _room_has_motion(state.current_location, "MOT_56"):
		command.kind = Command.Kind.MOTION
		command.motion = "MOT_56"
		command.action = ""
		command.noun_stem = ""
		command.noun_text = ""
		return []

	# "tirar hacha" / "tira el hacha" -> "throw axe" when an axe target is present.
	if words.size() == 2 and stems[0] in ["TIRAR", "TIRA"] and _word_has_object(words[1], "AXE"):
		var has_axe_target := (
			_atdwrf(state.current_location) > 0
			or (_is_here("DRAGON") and state.state_of("DRAGON") == "DRAGON_BARS")
			or _is_here("TROLL")
			or _is_here("OGRE")
			or (_is_here("BEAR") and state.state_of("BEAR") == "UNTAMED_BEAR")
		)
		if has_axe_target:
			command.kind = Command.Kind.ACTION
			command.action = "THROW"
			command.verb_stem = "THROW"
			command.noun_stem = "AXE"
			command.noun_text = String(tokens[1]).to_lower()
			return []

	# "meter/echar monedas" -> "drop coins" when the vending machine is present.
	if words.size() == 2 and stems[0] in ["METER", "METE", "ECHAR", "ECHA"] and _word_has_object(words[1], "COINS") and _is_here("VEND"):
		command.kind = Command.Kind.ACTION
		command.action = "DROP"
		command.verb_stem = "DROP"
		command.noun_stem = "COINS"
		command.noun_text = String(tokens[1]).to_lower()
		return []

	# Contextual fallback for ENTRAR ("ENTRANCE") in rooms without an ENTRANCE
	# rule (e.g. LOC_START -> INSIDE / HOUSE), preserving historical ENTRANCE
	# where it exists (e.g. LOC_GRATE).
	if command.kind == Command.Kind.MOTION and command.motion == "ENTRANCE" and not _room_has_motion(state.current_location, "ENTRANCE"):
		if words.size() == 2 and not String(words[1].get("motion", "")).is_empty():
			command.motion = String(words[1].get("motion", ""))
		elif _room_has_motion(state.current_location, "INSIDE"):
			command.motion = "INSIDE"
		elif _room_has_motion(state.current_location, "ENTER"):
			command.motion = "ENTER"

	return []


func _room_has_motion(location_id: String, motion_name: String) -> bool:
	var loc := world.location(location_id)
	if loc == null:
		return false
	for rule in loc.travel:
		if rule.motion_names.has(motion_name):
			return true
	return false


func _classify_word(stem: String) -> Dictionary:
	var result := parser.classify(stem)
	result["object_id"] = world.find_object_id_by_word(stem)
	return result


func _copy_command_fields(target: Command, source: Command) -> void:
	target.raw = source.raw
	target.verb_stem = source.verb_stem
	target.noun_stem = source.noun_stem
	target.noun_text = source.noun_text
	target.kind = source.kind
	target.motion = source.motion
	target.action = source.action


func _word_has_motion(word: Dictionary, motion_name: String) -> bool:
	return String(word.get("motion", "")) == motion_name


func _word_has_action(word: Dictionary, action_name: String) -> bool:
	return String(word.get("action", "")) == action_name


func _word_has_object(word: Dictionary, object_ids: Variant) -> bool:
	var candidate := String(word.get("object_id", ""))
	if object_ids is String:
		return candidate == String(object_ids)
	if object_ids is Array or object_ids is PackedStringArray:
		for oid in object_ids:
			if candidate == String(oid):
				return true
	return false


func _word_is_cage(word: Dictionary) -> bool:
	return word.get("object_id", "") == "CAGE" or _word_has_action(word, "CARRY")


func _is_object_here(object_id: String) -> bool:
	if state.is_here(object_id):
		return true
	if state.is_carried(object_id):
		return true
	for loc_id in world.get_structural_object_locations(object_id):
		if loc_id == state.current_location:
			return true
	return false


# ---------------------------------------------------------------------------
# actions
# ---------------------------------------------------------------------------

## Build the dispatch table once at construction time.  Each handler receives
## the parsed [Command] and returns the lines the player reads.  New chapter
## handlers can be registered here; an action that exists in the YAML
## vocabulary but has no handler falls through to the controlled fallback.
func _build_action_handlers() -> void:
	_action_handlers = {
		"CARRY": _do_carry,
		"DROP": _do_drop,
		"THROW": _do_throw,
		"FEED": _do_feed,
		"INVENTORY": _do_inventory_action,
		"UNLOCK": _do_unlock_action,
		"LOCK": _do_lock_action,
		"LIGHT": _do_light,
		"EXTINGUISH": _do_extinguish,
		"READ": _do_read,
		"DRINK": _do_drink_action,
		"FILL": _do_fill_action,
		"POUR": _do_pour_action,
		"WAVE": _do_wave,
		"EAT": _do_eat,
		"ATTACK": _do_attack,
		"WAKE": _do_wake,
		"LISTEN": _do_listen_action,
		"TREE": _do_tree,
		"SCORE": _do_score_action,
		"HELP": _do_help_action,
		"INFO": _do_help_action,
		"QUIT": _do_quit_action,
		"FIND": _do_find,
		"BRIEF": _do_brief,
		"WASTE": _do_waste,
		"BREAK": _do_break,
		"RUB": _do_rub,
		"FLY": _do_fly,
		"SAY": _do_say,
		"NOTHING": _do_nothing,
		"SEED": _do_seed,
		"BLAST": _do_blast,
		"SAVE": _do_save,
		"RESUME": _do_resume,
		"FEE": _do_bigword,
		"FIE": _do_bigword,
		"FOE": _do_bigword,
		"FOO": _do_bigword,
		"FUM": _do_bigword,
	}
	_recognized_actions.clear()
	for action_name in world.action_verbs.values():
		_recognized_actions[String(action_name)] = true


func _handle_action(command: Command) -> Array[String]:
	var handler: Variant = _action_handlers.get(command.action)
	if handler is Callable:
		return (handler as Callable).call(command)

	if _recognized_actions.has(command.action):
		var fallback := world.action_message(command.action)
		if fallback.is_empty():
			fallback = world.message("CANT_APPLY")
		return [fallback]

	return [world.message("CANT_APPLY")]


func _do_unlock_action(command: Command) -> Array[String]:
	return _do_lock(command, true)


func _do_lock_action(command: Command) -> Array[String]:
	return _do_lock(command, false)


func _do_light(command: Command) -> Array[String]:
	return _do_lamp(command, true)


func _do_extinguish(command: Command) -> Array[String]:
	return _do_lamp(command, false)


func _do_eat(command: Command) -> Array[String]:
	if not command.has_noun():
		if _is_here("FOOD"):
			state.object_place["FOOD"] = "LOC_NOWHERE"
			return [world.message("THANKS_DELICIOUS")]
		return [world.action_message("EAT")]
	var obj_id := _resolve_object_id(command.noun_stem)
	if obj_id == "FOOD" and _is_here("FOOD"):
		state.object_place["FOOD"] = "LOC_NOWHERE"
		return [world.message("THANKS_DELICIOUS")]
	if obj_id in ["BIRD", "SNAKE", "CLAM", "OYSTER", "DWARF", "DRAGON", "TROLL", "BEAR", "OGRE"]:
		return [world.message("LOST_APPETITE")]
	return [world.action_message("EAT")]


func _do_wake(command: Command) -> Array[String]:
	var obj_id := _resolve_object_id(command.noun_stem) if command.has_noun() else ""
	if obj_id == "DWARF" and state.closed:
		var lines: Array[String] = [world.message("PROD_DWARF"), world.message("DWARVES_AWAKEN")]
		lines.append_array(_terminate_endgame())
		return lines
	return [world.action_message("WAKE")]


func _do_break(command: Command) -> Array[String]:
	var obj_id := _resolve_object_id(command.noun_stem) if command.has_noun() else ""
	if obj_id == "MIRROR" and _is_here("MIRROR"):
		if state.closed:
			_ensure_structural_object("MIRROR")
			state.set_state("MIRROR", "MIRROR_BROKEN")
			var lines: Array[String] = [_structural_change_message("MIRROR", "MIRROR_BROKEN"), world.message("DWARVES_AWAKEN")]
			lines.append_array(_terminate_endgame())
			return lines
		return [world.message("TOO_FAR")]
	if obj_id == "VASE" and _is_here("VASE") and state.state_of("VASE") == "VASE_WHOLE":
		_ensure_structural_object("VASE")
		state.object_place["VASE"] = state.current_location
		state.set_state("VASE", "VASE_BROKEN")
		return [_structural_change_message("VASE", "VASE_BROKEN")]
	return [world.action_message("BREAK")]


func _do_rub(command: Command) -> Array[String]:
	var obj_id := _resolve_object_id(command.noun_stem) if command.has_noun() else ""
	if obj_id == "URN" and _is_here("URN") and state.state_of("URN") == "URN_LIT":
		state.object_place["URN"] = "LOC_NOWHERE"
		_ensure_structural_object("AMBER")
		state.object_place["AMBER"] = state.current_location
		state.set_state("AMBER", "AMBER_IN_ROCK")
		_mark_found("AMBER")
		_ensure_structural_object("CAVITY")
		state.object_place["CAVITY"] = state.current_location
		state.set_state("CAVITY", "CAVITY_FULL")
		return [world.message("URN_GENIES")]
	if obj_id != "LAMP":
		return [world.message("PECULIAR_NOTHING")]
	return [world.action_message("RUB")]


func _do_fly(command: Command) -> Array[String]:
	var obj_id := ""
	if not command.has_noun():
		if not _is_here("RUG"):
			return [world.message("FLAP_ARMS")]
		if state.state_of("RUG") != "RUG_HOVER":
			return [world.message("RUG_NOTHING2")]
		obj_id = "RUG"
	else:
		obj_id = _resolve_object_id(command.noun_stem)
	if obj_id != "RUG":
		return [world.action_message("FLY")]
	if not _is_here("RUG") or state.state_of("RUG") != "RUG_HOVER":
		return [world.message("RUG_NOTHING1")]
	if state.current_location == "LOC_CLIFF":
		_advance_history()
		state.move_to("LOC_LEDGE", false)
		return _finish_go_move([world.message("RUG_GOES")])
	if state.current_location == "LOC_LEDGE":
		_advance_history()
		state.move_to("LOC_CLIFF", false)
		return _finish_go_move([world.message("RUG_RETURNS")])
	return [world.message("NOTHING_HAPPENS")]


func _do_attack(command: Command) -> Array[String]:
	if not command.has_noun():
		return [world.message("NO_TARGET")]
	var obj_id := _resolve_object_id(command.noun_stem, true)
	if obj_id != "":
		_ensure_structural_object(obj_id)
	match obj_id:
		"BIRD":
			if _is_here("BIRD"):
				state.object_place["BIRD"] = "LOC_NOWHERE"
				return [world.message("BIRD_DEAD")]
		"VEND":
			if _is_here("VEND"):
				var new_state := "VEND_UNBLOCKS" if state.state_of("VEND") == "VEND_BLOCKS" else "VEND_BLOCKS"
				state.set_state("VEND", new_state)
				return [_structural_change_message("VEND", new_state)]
		"BEAR":
			match state.state_of("BEAR"):
				"UNTAMED_BEAR":
					return [world.message("BEAR_HANDS")]
				"SITTING_BEAR", "CONTENTED_BEAR":
					return [world.message("BEAR_CONFUSED")]
				"BEAR_DEAD":
					return [world.message("ALREADY_DEAD")]
		"TROLL":
			return [world.message("ROCKY_TROLL")]
		"DRAGON":
			if state.state_of("DRAGON") == "DRAGON_BARS":
				state.attack_pending = "DRAGON"
				return [world.message("BARE_HANDS_QUERY")]
			return [world.message("ALREADY_DEAD")]
		"OGRE":
			if _is_here("OGRE"):
				var lines: Array[String] = [world.message("OGRE_DODGE")]
				if _atdwrf(state.current_location) <= 0:
					return lines
				lines.append(world.message("KNIFE_THROWN"))
				state.object_place["OGRE"] = "LOC_NOWHERE"
				var dwarves_here := 0
				for i in range(1, 6):
					if state.dwarves[i].loc == state.current_location:
						dwarves_here += 1
						state.dwarves[i].loc = "LOC_LONGWEST"
						state.dwarves[i].seen = false
				lines.append(world.message("OGRE_PANIC1" if dwarves_here > 1 else "OGRE_PANIC2"))
				return lines
		"SNAKE":
			return [world.message("SNAKE_WARNING")]
		"CLAM", "OYSTER":
			return [world.message("SHELL_IMPERVIOUS")]
		"DWARF":
			if _atdwrf(state.current_location) > 0:
				return [world.message("BARE_HANDS_QUERY")]
			return [world.action_message("ATTACK")]
	return [world.action_message("ATTACK")]


func _do_tree(_command: Command) -> Array[String]:
	return [world.message("TREE")]


func _do_nothing(_command: Command) -> Array[String]:
	return [world.message("NOTHING_HAPPENS")]


func _do_seed(command: Command) -> Array[String]:
	# actions.c:seed() sets the upstream LCG seed and regenerates Z'ZZZ.
	var raw := command.raw.strip_edges().to_upper()
	var seed_str := ""
	if raw.begins_with("SEED"):
		seed_str = raw.substr(4).strip_edges()
	else:
		seed_str = command.noun_text.strip_edges()
	var seedval := seed_str.to_int()
	set_seed(seedval)
	state.turn -= 1  # seed is a meta command and does not consume a turn
	var msg := world.action_message("SEED")
	if msg.is_empty():
		msg = world.message("SEED")
	if msg.is_empty():
		return ["Seed set to %d" % seedval]
	return [msg.replace("%d", str(seedval))]


func _do_blast(_command: Command) -> Array[String]:
	# actions.c:blast — detonate the rod/dynamite in the repository.
	_ensure_structural_object("ROD2")
	if not _is_found("ROD2") or not state.closed:
		return [world.message("REQUIRES_DYNAMITE")]
	var lines: Array[String] = []
	if _is_here("ROD2"):
		state.bonus = BONUS_SPLATTER
		lines.append(world.message("SPLATTER_MESSAGE"))
	elif state.current_location == "LOC_NE":
		state.bonus = BONUS_DEFEAT
		lines.append(world.message("DEFEAT_MESSAGE"))
	else:
		state.bonus = BONUS_VICTORY
		lines.append(world.message("VICTORY_MESSAGE"))
	lines.append_array(_terminate_endgame())
	return lines


func _do_bigword(command: Command) -> Array[String]:
	# actions.c:bigwords — the FEE FIE FOE FOO magic sequence.  On FOO the eggs
	# are zipped back to the Giant Room.
	var word := command.action
	var id := 0
	match word:
		"FEE": id = 1
		"FIE": id = 2
		"FOE": id = 3
		"FOO": id = 4
		"FUM": id = 5
	var foobar: int = abs(state.foobar)
	# Only FEE can start the sequence.
	if foobar == 0 and id != 1:
		return [world.message("NOTHING_HAPPENS")]
	if (foobar == 0 and id == 1) or (foobar == 1 and id == 2) or (foobar == 2 and id == 3) or (foobar == 3 and id == 4):
		state.foobar = id
		if id != 4:
			return [world.message("OK_MAN")]
		state.foobar = 0
		_ensure_structural_object("EGGS")
		var eggs_place := String(state.object_place.get("EGGS", "LOC_NOWHERE"))
		var original_place := String(world.get_structural_object("EGGS").get("primary_location", "LOC_GIANTROOM"))
		if eggs_place == original_place or (state.is_carried("EGGS") and state.current_location == original_place):
			return [world.message("NOTHING_HAPPENS")]
		# Bring back the troll if we steal the eggs back from him before crossing.
		if eggs_place == "LOC_NOWHERE" and String(state.object_place.get("TROLL", "")) == "LOC_NOWHERE" and state.state_of("TROLL") == "TROLL_UNPAID":
			state.set_state("TROLL", "TROLL_PAIDONCE")
		var message := ""
		if _is_here("EGGS"):
			message = _structural_description("EGGS", "EGGS_VANISHED")
		elif state.current_location == original_place:
			message = _structural_description("EGGS", "EGGS_HERE")
		else:
			message = _structural_description("EGGS", "EGGS_DONE")
		state.object_place["EGGS"] = original_place
		if message.is_empty():
			message = world.message("NOTHING_HAPPENS")
		return [message]
	# Sequence broken.
	state.foobar = 0
	if state.seenbigwords:
		return [world.message("START_OVER")]
	return [world.message("WELL_POINTLESS")]


## Serialize the complete interpreter session to a JSON-ready Dictionary.
func _serialize_state() -> Dictionary:
	return {
		"version": 1,
		"current_location": state.current_location,
		"previous_location": state.previous_location,
		"previous_previous_location": state.previous_previous_location,
		"pending_location": state.pending_location,
		"travel_outcome": int(state.travel_outcome),
		"travel_dependency": state.travel_dependency,
		"visited": state.visited.duplicate(),
		"object_place": state.object_place.duplicate(),
		"object_state": state.object_state.duplicate(),
		"turn": state.turn,
		"lamp_energy": state.lamp_energy,
		"lamp_warned": state.lamp_warned,
		"was_dark": state.was_dark,
		"treasures_taken": state.treasures_taken,
		"death_count": state.death_count,
		"session_phase": int(state.session_phase),
		"cave_closing": state.cave_closing,
		"last_death_cause": state.last_death_cause,
		"last_death_location": state.last_death_location,
		"finished": state.finished,
		"attack_pending": state.attack_pending,
		"dflag": state.dflag,
		"dtotal": state.dtotal,
		"dkill": state.dkill,
		"knfloc": state.knfloc,
		"chloc": state.chloc,
		"chloc2": state.chloc2,
		"dwarves": state.dwarves.duplicate(true),
		"pirate_seen": state.pirate_seen,
		"tally": state.tally,
		"clock1": state.clock1,
		"clock2": state.clock2,
		"closed": state.closed,
		"bonus": state.bonus,
		"clshnt": state.clshnt,
		"novice": state.novice,
		"saved": state.saved,
		"trnluz": state.trnluz,
		"panic": state.panic,
		"foobar": state.foobar,
		"seenbigwords": state.seenbigwords,
		"found_objects": state.found_objects.duplicate(),
		"hints_used": state.hints_used.duplicate(),
		"brief_mode": state.brief_mode,
		"quit_pending": state.quit_pending,
		"clshnt_pending": state.clshnt_pending,
		"hint_lc": state.hint_lc.duplicate(),
		"hint_pending": state.hint_pending,
		"hint_stage": state.hint_stage,
		"blooded": state.blooded,
		"old_obj": state.old_obj,
		"stashed_objects": state.stashed_objects.duplicate(),
		"lcg_x": rng.state,
		"zzword": zzword,
	}


## Restore a serialized session.  Returns false when the payload is malformed.
func _deserialize_state(data: Dictionary) -> bool:
	if int(data.get("version", 0)) != 1:
		return false
	state.current_location = String(data.get("current_location", ""))
	state.previous_location = String(data.get("previous_location", ""))
	state.previous_previous_location = String(data.get("previous_previous_location", ""))
	state.pending_location = String(data.get("pending_location", ""))
	state.travel_outcome = int(data.get("travel_outcome", 0))
	state.travel_dependency = String(data.get("travel_dependency", ""))
	state.visited = (data.get("visited", {}) as Dictionary).duplicate()
	state.object_place = (data.get("object_place", {}) as Dictionary).duplicate()
	state.object_state = (data.get("object_state", {}) as Dictionary).duplicate()
	state.turn = int(data.get("turn", 0))
	state.lamp_energy = int(data.get("lamp_energy", GameState.INITIAL_LAMP_ENERGY))
	state.lamp_warned = bool(data.get("lamp_warned", false))
	state.was_dark = bool(data.get("was_dark", false))
	state.treasures_taken = int(data.get("treasures_taken", 0))
	state.death_count = int(data.get("death_count", 0))
	state.session_phase = int(data.get("session_phase", 0))
	state.cave_closing = bool(data.get("cave_closing", false))
	state.last_death_cause = String(data.get("last_death_cause", ""))
	state.last_death_location = String(data.get("last_death_location", ""))
	state.finished = bool(data.get("finished", false))
	state.attack_pending = String(data.get("attack_pending", ""))
	state.dflag = int(data.get("dflag", 0))
	state.dtotal = int(data.get("dtotal", 0))
	state.dkill = int(data.get("dkill", 0))
	state.knfloc = String(data.get("knfloc", "LOC_NOWHERE"))
	state.chloc = String(data.get("chloc", "LOC_MAZEEND12"))
	state.chloc2 = String(data.get("chloc2", "LOC_DEADEND13"))
	state.dwarves.clear()
	for entry in data.get("dwarves", []):
		state.dwarves.append({
			"loc": String(entry.get("loc", "LOC_NOWHERE")),
			"oldloc": String(entry.get("oldloc", "LOC_NOWHERE")),
			"seen": bool(entry.get("seen", false)),
		})
	state.pirate_seen = bool(data.get("pirate_seen", false))
	state.tally = int(data.get("tally", 0))
	state.clock1 = int(data.get("clock1", GameState.WARNTIME))
	state.clock2 = int(data.get("clock2", GameState.FLASHTIME))
	state.closed = bool(data.get("closed", false))
	state.bonus = int(data.get("bonus", 0))
	state.clshnt = bool(data.get("clshnt", false))
	state.novice = bool(data.get("novice", false))
	state.saved = int(data.get("saved", 0))
	state.trnluz = int(data.get("trnluz", 0))
	state.panic = bool(data.get("panic", false))
	state.foobar = int(data.get("foobar", 0))
	state.seenbigwords = bool(data.get("seenbigwords", false))
	state.found_objects = (data.get("found_objects", {}) as Dictionary).duplicate()
	state.hints_used = (data.get("hints_used", {}) as Dictionary).duplicate()
	state.brief_mode = bool(data.get("brief_mode", false))
	state.quit_pending = bool(data.get("quit_pending", false))
	state.clshnt_pending = bool(data.get("clshnt_pending", false))
	state.hint_lc = (data.get("hint_lc", {}) as Dictionary).duplicate()
	state.hint_pending = int(data.get("hint_pending", -1))
	state.hint_stage = int(data.get("hint_stage", 0))
	state.blooded = bool(data.get("blooded", false))
	state.old_obj = String(data.get("old_obj", ""))
	state.stashed_objects = (data.get("stashed_objects", {}) as Dictionary).duplicate()
	rng.set_state(int(data.get("lcg_x", 0)))
	zzword = String(data.get("zzword", ""))
	return true


func _raw_filename_arg(command: Command) -> String:
	var parts := command.raw.strip_edges().replace("\t", " ").split(" ", false)
	if parts.size() >= 2:
		return " ".join(parts.slice(1))
	return ""


func _save_path_for(filename: String) -> String:
	var name := filename.strip_edges()
	if name.is_empty():
		name = "adventure.save"
	# Keep only safe filename characters.  A single digit is not a valid
	# identifier start, so build the whitelist explicitly instead of using
	# is_valid_identifier() per character.
	var allowed := "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789._-"
	var safe := ""
	for ch in name:
		if allowed.contains(ch):
			safe += ch
	safe = safe.to_lower()
	# A bare dot sequence cannot name a save file.
	if safe.is_empty() or safe.replace(".", "").is_empty():
		safe = "adventure.save"
	return "user://" + safe


func _do_save(command: Command) -> Array[String]:
	var path := _save_path_for(_raw_filename_arg(command))
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return [world.message("BAD_SAVE")]
	state.saved += 5
	file.store_string(JSON.stringify(_serialize_state()))
	file.close()
	var help := world.message("RESUME_HELP")
	if help.is_empty():
		help = "To resume your Adventure, start a new game and then say \"RESUME\"."
	return [help]


func _do_resume(command: Command) -> Array[String]:
	var path := _save_path_for(_raw_filename_arg(command))
	if not FileAccess.file_exists(path):
		return [world.message("BAD_SAVE")]
	var text := FileAccess.get_file_as_string(path)
	if text.is_empty():
		return [world.message("BAD_SAVE")]
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY or not _deserialize_state(parsed):
		return [world.message("BAD_SAVE")]
	return _describe_current(true)


func _do_inventory_action(_command: Command) -> Array[String]:
	return _do_inventory()


func _do_drink_action(command: Command) -> Array[String]:
	return _do_drink(command)


func _do_fill_action(command: Command) -> Array[String]:
	return _do_fill(command)


func _do_pour_action(command: Command) -> Array[String]:
	return _do_pour(command)


func _do_listen_action(_command: Command) -> Array[String]:
	return _do_listen()


func _do_score_action(_command: Command) -> Array[String]:
	return _do_score()


func _do_help_action(_command: Command) -> Array[String]:
	return _do_help()


func _do_quit_action(_command: Command) -> Array[String]:
	return _do_quit()


func _do_carry(command: Command) -> Array[String]:
	if not command.has_noun():
		return [world.message("TAKE_WHAT")]
	var obj := _resolve_object(command.noun_stem)
	if obj != null:
		state.old_obj = obj.id
		if state.is_carried(obj.id):
			return [world.message("ALREADY_CARRYING")]
		if not state.is_here(obj.id):
			return [world.message("NO_SUCH_THING").replace("{noun}", command.noun_text.to_lower())]
		if obj.immovable:
			return [world.message("IMMOVABLE")]
		if state.carried_objects().size() >= GameState.INVLIMIT:
			return [world.message("CARRY_LIMIT")]

		state.object_place[obj.id] = GameState.CARRIED
		state.stashed_objects.erase(obj.id)
		if _is_gemstone(obj.id) and state.state_of(obj.id) in ["STATE_IN_CAVITY", "AMBER_IN_ROCK"]:
			state.set_state(obj.id, "STATE_FOUND")
			state.set_state("CAVITY", "CAVITY_EMPTY")
		var label := _object_label(obj)
		var lines: Array[String] = [world.message("TAKEN").replace("{object}", label)]
		_mark_found(obj.id)
		if obj.treasure:
			state.treasures_taken += 1
		return lines

	var obj_id := _resolve_object_id(command.noun_stem, true)
	if obj_id == "":
		return [world.message("NO_SUCH_THING").replace("{noun}", command.noun_text.to_lower())]
	state.old_obj = obj_id
	_ensure_structural_object(obj_id)
	if obj_id == "MESSAG" and _is_here("MESSAG"):
		state.object_place["MESSAG"] = "LOC_NOWHERE"
		return [world.message("REMOVE_MESSAGE")]
	if obj_id in ["WATER", "OIL"]:
		var bottle_liquid := "WATER" if state.state_of("BOTTLE") == "WATER_BOTTLE" else ("OIL" if state.state_of("BOTTLE") == "OIL_BOTTLE" else "")
		if _is_here("BOTTLE") and bottle_liquid == obj_id:
			if state.is_carried("BOTTLE"):
				return [world.message("ALREADY_CARRYING")]
			if state.carried_objects().size() >= GameState.INVLIMIT:
				return [world.message("CARRY_LIMIT")]
			state.object_place["BOTTLE"] = GameState.CARRIED
			state.stashed_objects.erase("BOTTLE")
			_mark_found("BOTTLE")
			var bottle_obj := world.world_object("BOTTLE")
			var bottle_label := _object_label(bottle_obj) if bottle_obj != null else _structural_inventory_label("BOTTLE")
			return [world.message("TAKEN").replace("{object}", bottle_label)]
		if not state.is_carried("BOTTLE"):
			return [world.message("NO_CONTAINER")]
		if state.state_of("BOTTLE") == "EMPTY_BOTTLE":
			return _do_fill(Command.new())
		return [world.message("BOTTLE_FULL")]
	if obj_id == "KNIFE" and state.knfloc == state.current_location:
		state.knfloc = "LOC_NOWHERE"
		return [world.message("KNIVES_VANISH")]
	if state.is_carried(obj_id):
		return [world.message("ALREADY_CARRYING")]
	if not _is_here(obj_id):
		return [world.message("NO_SUCH_THING").replace("{noun}", command.noun_text.to_lower())]
	var data: Dictionary = world.get_structural_object(obj_id)
	var is_immovable := not data.is_empty() and bool(data.get("immovable", false))
	if obj_id == "BEAR":
		if state.state_of("BEAR") == "CONTENTED_BEAR":
			is_immovable = false
		elif state.state_of("BEAR") == "SITTING_BEAR":
			return [world.message("BEAR_CHAINED")]
		else:
			return [world.message("YOU_JOKING")]
	elif obj_id == "CHAIN":
		if state.state_of("CHAIN") == "CHAIN_HEAP":
			is_immovable = false
		elif state.state_of("BEAR") != "UNTAMED_BEAR":
			return [world.message("STILL_LOCKED")]
		else:
			return [world.message("YOU_JOKING")]
	elif obj_id == "RUG":
		if state.state_of("RUG") == "RUG_FLOOR":
			is_immovable = false
		elif state.state_of("RUG") == "RUG_HOVER":
			return [world.message("RUG_HOVERS")]
		else:
			return [world.message("YOU_JOKING")]
	elif obj_id == "VASE" and state.state_of("VASE") in ["VASE_DROPPED", "VASE_BROKEN"]:
		return [world.message("YOU_JOKING")]
	if is_immovable:
		match obj_id:
			"PLANT":
				return [world.message("DEEP_ROOTS" if state.state_of("PLANT") == "PLANT_THIRSTY" else "YOU_JOKING")]
			"URN":
				return [world.message("URN_NOBUDGE")]
			"CAVITY":
				return [world.message("DOUGHNUT_HOLES")]
			"BLOOD":
				return [world.message("FEW_DROPS")]
			"SIGN":
				return [world.message("HAND_PASSTHROUGH")]
		return [world.message("IMMOVABLE")]
	if state.carried_objects().size() >= GameState.INVLIMIT:
		return [world.message("CARRY_LIMIT")]

	# actions.c:vcarry — bird/cage coupling and BIRD_CAGED reconciliation.
	# Carrying the free bird requires the cage (and no rod); doing so cages it.
	# Carrying either a caged bird or its cage also carries the other.
	if obj_id == "BIRD" and state.state_of("BIRD") != "BIRD_CAGED":
		if state.state_of("BIRD") == "BIRD_FOREST_UNCAGED":
			state.object_place["BIRD"] = "LOC_NOWHERE"
			return [world.message("BIRD_CRAP")]
		if not state.is_carried("CAGE"):
			return [world.message("CANNOT_CARRY")]
		if state.is_carried("ROD"):
			return [world.message("BIRD_EVADES")]
		state.set_state("BIRD", "BIRD_CAGED")
	if (obj_id == "BIRD" or obj_id == "CAGE") and state.state_of("BIRD") == "BIRD_CAGED":
		var other := "CAGE" if obj_id == "BIRD" else "BIRD"
		_ensure_structural_object(other)
		state.object_place[other] = GameState.CARRIED

	state.object_place[obj_id] = GameState.CARRIED
	state.stashed_objects.erase(obj_id)
	if _is_gemstone(obj_id) and state.state_of(obj_id) in ["STATE_IN_CAVITY", "AMBER_IN_ROCK"]:
		state.set_state(obj_id, "STATE_FOUND")
		state.set_state("CAVITY", "CAVITY_EMPTY")
	var label := _structural_inventory_label(obj_id)
	var lines: Array[String] = [world.message("TAKEN").replace("{object}", label)]
	_mark_found(obj_id)
	if not data.is_empty() and bool(data.get("treasure", false)):
		state.treasures_taken += 1
	return lines


func _do_drop(command: Command) -> Array[String]:
	if not command.has_noun():
		return [world.message("DROP_WHAT")]
	var stem := command.noun_stem
	var obj := _resolve_object(stem)
	if obj != null and state.is_carried(obj.id):
		if _is_gemstone(obj.id) and _is_here("CAVITY") and state.state_of("CAVITY") != "CAVITY_FULL":
			return _drop_gemstone_in_cavity(obj.id)
		state.object_place[obj.id] = state.current_location
		state.stashed_objects.erase(obj.id)
		return [world.message("DROPPED").replace("{object}", _object_label(obj))]

	var obj_id := _resolve_object_id(stem)
	if obj_id == "":
		return [world.message("NOT_CARRYING")]
	_ensure_structural_object(obj_id)

	if _is_gemstone(obj_id) and state.is_carried(obj_id) and _is_here("CAVITY") and state.state_of("CAVITY") != "CAVITY_FULL":
		return _drop_gemstone_in_cavity(obj_id)

	# Vending machine: DROP/INSERT coins produces fresh batteries.
	if obj_id == "COINS" and state.is_carried("COINS"):
		if _is_here("VEND"):
			state.object_place["COINS"] = "LOC_NOWHERE"
			state.object_place["BATTERY"] = state.current_location
			state.set_state("BATTERY", "FRESH_BATTERIES")
			var msg := _structural_description("BATTERY", "FRESH_BATTERIES")
			return [msg if not msg.is_empty() else world.message("OK_MAN")]
		state.object_place["COINS"] = state.current_location
		return [world.message("DROPPED").replace("{object}", _structural_inventory_label("COINS"))]

	# Releasing the bear near the troll scares the troll away.
	if obj_id == "BEAR" and state.is_carried("BEAR") and _is_here("TROLL"):
		state.set_state("TROLL", "TROLL_GONE")
		state.object_place["TROLL"] = "LOC_NOWHERE"
		state.object_place["TROLL2"] = "LOC_NOWHERE"
		state.object_place["BEAR"] = state.current_location
		return [world.message("OK_MAN")]

	# actions.c:discard() special cases for bird, cage, and vase.
	if obj_id == "VASE" and state.is_carried("VASE") and state.current_location != "LOC_SOFTROOM":
		var new_vase := "VASE_WHOLE" if (_is_here("PILLOW") and not state.is_carried("PILLOW")) else "VASE_DROPPED"
		state.set_state("VASE", new_vase)
		state.object_place["VASE"] = state.current_location
		state.stashed_objects.erase("VASE")
		return [_structural_change_message("VASE", new_vase)]
	if obj_id == "BIRD" and state.is_carried("BIRD"):
		return _drop_bird()
	if obj_id == "CAGE" and state.is_carried("CAGE") and state.state_of("BIRD") == "BIRD_CAGED":
		state.object_place["BIRD"] = state.current_location

	# Generic structural-object drop.
	if state.is_carried(obj_id):
		state.object_place[obj_id] = state.current_location
		state.stashed_objects.erase(obj_id)
		return [world.message("DROPPED").replace("{object}", _structural_inventory_label(obj_id))]

	return [world.message("NOT_CARRYING")]


func _drop_gemstone_in_cavity(obj_id: String) -> Array[String]:
	var lines: Array[String] = [world.message("GEM_FITS")]
	state.set_state(obj_id, "STATE_IN_CAVITY")
	state.set_state("CAVITY", "CAVITY_FULL")
	if _is_here("RUG"):
		_ensure_structural_object("RUG")
		if (obj_id == "EMERALD" and state.state_of("RUG") != "RUG_HOVER") or (obj_id == "RUBY" and state.state_of("RUG") == "RUG_HOVER"):
			if obj_id == "RUBY":
				lines.append(world.message("RUG_SETTLES"))
				state.set_state("RUG", "RUG_FLOOR")
				state.object_place["RUG"] = state.current_location
			elif state.is_carried("RUG"):
				lines.append(world.message("RUG_WIGGLES"))
			else:
				lines.append(world.message("RUG_RISES"))
				state.set_state("RUG", "RUG_HOVER")
				state.object_place["RUG"] = state.current_location
	state.object_place[obj_id] = state.current_location
	state.stashed_objects.erase(obj_id)
	return lines


func _drop_bird() -> Array[String]:
	# actions.c:discard() special cases for dropping/releasing the bird.
	if _is_here("DRAGON") and state.state_of("DRAGON") == "DRAGON_BARS":
		state.object_place["BIRD"] = "LOC_NOWHERE"
		return [world.message("BIRD_BURNT")]
	if _is_here("SNAKE"):
		if state.cave_closing:
			var lines: Array[String] = [world.message("DWARVES_AWAKEN")]
			lines.append_array(_terminate_endgame())
			return lines
		state.object_place["SNAKE"] = "LOC_NOWHERE"
		state.set_state("SNAKE", "SNAKE_CHASED")
		_set_bird_freed_state()
		state.object_place["BIRD"] = state.current_location
		return [world.message("BIRD_ATTACKS")]
	_set_bird_freed_state()
	state.object_place["BIRD"] = state.current_location
	return [world.message("OK_MAN")]


func _set_bird_freed_state() -> void:
	var loc := world.location(state.current_location)
	var new_state := "BIRD_FOREST_UNCAGED" if loc != null and loc.has_condition("FOREST") else "BIRD_UNCAGED"
	state.set_state("BIRD", new_state)


func _do_inventory() -> Array[String]:
	var carried := state.carried_objects()
	var items: Array[String] = []
	var has_bear := false
	for object_id in carried:
		if object_id == "BEAR":
			has_bear = true
			continue
		var obj := world.world_object(object_id)
		if obj != null:
			items.append("  - " + _object_label(obj))
		else:
			items.append("  - " + _structural_inventory_label(object_id))
	if items.is_empty():
		var empty_lines: Array[String] = [world.message("INVENTORY_EMPTY")]
		if has_bear:
			empty_lines.append(world.message("TAME_BEAR"))
		return empty_lines
	var lines: Array[String] = [world.message("INVENTORY_HEADER")]
	lines.append_array(items)
	if has_bear:
		lines.append(world.message("TAME_BEAR"))
	return lines


func _do_chain(unlocking: bool) -> Array[String]:
	_ensure_structural_object("CHAIN")
	_ensure_structural_object("BEAR")
	if unlocking:
		if state.state_of("BEAR") == "UNTAMED_BEAR":
			return [world.message("BEAR_BLOCKS")]
		if state.state_of("CHAIN") == "CHAIN_HEAP":
			return [world.message("ALREADY_UNLOCKED")]
		state.set_state("CHAIN", "CHAIN_HEAP")
		if state.state_of("BEAR") != "BEAR_DEAD":
			state.set_state("BEAR", "CONTENTED_BEAR")
		return [world.message("CHAIN_UNLOCKED")]
	if state.state_of("CHAIN") != "CHAIN_HEAP":
		return [world.message("ALREADY_LOCKED")]
	if state.current_location != "LOC_BARRENROOM":
		return [world.message("NO_LOCKSITE")]
	state.set_state("CHAIN", "CHAIN_FIXED")
	if state.is_carried("CHAIN"):
		state.object_place["CHAIN"] = state.current_location
	return [world.message("CHAIN_LOCKED")]


func _do_lock(command: Command, unlocking: bool) -> Array[String]:
	var target_id := ""
	if command.has_noun():
		target_id = _resolve_object_id(command.noun_stem)
	else:
		# actions.c:lock() intransitive resolution: clam, oyster, door, grate, chain.
		for candidate_id in ["CLAM", "OYSTER", "DOOR", "GRATE", "CHAIN"]:
			if _is_here(candidate_id):
				target_id = candidate_id
				break
	if target_id == "":
		return [world.message("NOTHING_LOCKED")]

	match target_id:
		"CHAIN":
			if not _is_here("KEYS"):
				return [world.message("NO_KEYS")]
			return _do_chain(unlocking)
		"GRATE":
			# The source rule: the grate only opens for whoever holds the keys.
			if not state.is_carried("KEYS") and not state.is_here("KEYS"):
				return [world.message("NO_KEYS")]
			if state.cave_closing:
				if not state.panic:
					state.clock2 = PANICTIME
				state.panic = true
				return [world.message("EXIT_CLOSED")]
			var target_state := "GRATE_OPEN" if unlocking else "GRATE_CLOSED"
			state.set_state("GRATE", target_state)
			return [world.object_change_message(world.world_object("GRATE"), target_state)]
		"CLAM":
			if not unlocking:
				return [world.message("HUH_MAN")]
			if state.is_carried("CLAM"):
				return [world.message("DROP_CLAM")]
			if not state.is_carried("TRIDENT"):
				return [world.message("CLAM_OPENER")]
			_ensure_structural_object("CLAM")
			state.object_place["CLAM"] = "LOC_NOWHERE"
			_ensure_structural_object("OYSTER")
			state.object_place["OYSTER"] = state.current_location
			_ensure_structural_object("PEARL")
			state.object_place["PEARL"] = "LOC_CULDESAC"
			return [world.message("PEARL_FALLS")]
		"OYSTER":
			if not unlocking:
				return [world.message("HUH_MAN")]
			if state.is_carried("OYSTER"):
				return [world.message("DROP_OYSTER")]
			if not state.is_carried("TRIDENT"):
				return [world.message("OYSTER_OPENER")]
			return [world.message("OYSTER_OPENS")]
		"DOOR":
			return [world.message("OK_MAN" if state.state_of("DOOR") == "DOOR_UNRUSTED" else "RUSTY_DOOR")]
		"CAGE":
			return [world.message("NO_LOCK")]
		"KEYS":
			return [world.message("CANNOT_UNLOCK")]

	return [world.action_message("UNLOCK" if unlocking else "LOCK")]


func _do_lamp(command: Command, lighting: bool) -> Array[String]:
	var target_id := ""
	if command.has_noun():
		target_id = _resolve_object_id(command.noun_stem)
	else:
		var lamp_candidate := _lamp_here() and ((lighting and state.state_of("LAMP") != "LAMP_BRIGHT" and state.lamp_energy >= 0) or (not lighting and state.state_of("LAMP") == "LAMP_BRIGHT"))
		var urn_candidate := _is_here("URN") and ((lighting and state.state_of("URN") == "URN_DARK") or (not lighting and state.state_of("URN") == "URN_LIT"))
		if lamp_candidate and not urn_candidate:
			target_id = "LAMP"
		elif urn_candidate and not lamp_candidate:
			target_id = "URN"
	if target_id == "URN" and _is_here("URN"):
		if lighting:
			if state.state_of("URN") == "URN_EMPTY":
				return [_structural_change_message("URN", "URN_EMPTY")]
			state.set_state("URN", "URN_LIT")
			return [_structural_change_message("URN", "URN_LIT")]
		if state.state_of("URN") != "URN_EMPTY":
			state.set_state("URN", "URN_DARK")
		return [_structural_change_message("URN", "URN_DARK")]
	if not lighting and target_id in ["DRAGON", "VOLCANO"] and _is_here(target_id):
		return [world.message("BEYOND_POWER")]
	if target_id != "LAMP":
		return [world.action_message("LIGHT" if lighting else "EXTINGUISH")]
	var obj := world.world_object("LAMP")
	if not _lamp_here():
		return [world.message("NO_SUCH_THING").replace("{noun}", "lámpara")]
	if lighting and state.lamp_energy < 0:
		return [world.message("LAMP_OUT")]
	var target_state := "LAMP_BRIGHT" if lighting else "LAMP_DARK"
	state.set_state("LAMP", target_state)
	var lines: Array[String] = [world.object_change_message(obj, target_state)]
	# actions.c:light returns to the top when light restores a room whose
	# pre-command snapshot was dark.  Re-describe it without another input.
	if lighting and state.was_dark:
		lines.append_array(_describe_current(true))
	elif not lighting and _is_dark_here():
		lines.append(world.message("PITCH_DARK"))
	return lines


func _answer_clshnt(line: String) -> Array[String]:
	var yn := _parse_yes_no(line)
	if yn == "yes":
		state.clshnt_pending = false
		state.clshnt = true
		return [world.message("WAYOUT_CLUE")]
	if yn == "no":
		state.clshnt_pending = false
		return [world.message("OK_MAN")]
	return [world.message("PLEASE_ANSWER"), world.message("CLUE_QUERY")]


func _do_read(command: Command) -> Array[String]:
	var obj: WorldObject = null
	var structural_id := ""
	if command.has_noun():
		obj = _resolve_object(command.noun_stem)
		if obj == null:
			structural_id = _resolve_object_id(command.noun_stem)
			if structural_id != "":
				_ensure_structural_object(structural_id)
		if _is_dark_here():
			return [world.message("NO_SEE").replace("%s", command.noun_text)]
	else:
		var readable: Array[WorldObject] = []
		for object_id in world.objects.keys():
			var candidate: WorldObject = world.objects[object_id]
			if not candidate.texts.is_empty() and (state.is_here(candidate.id) or state.is_carried(candidate.id)):
				readable.append(candidate)
		if readable.size() == 1 and not _is_dark_here():
			obj = readable[0]
	if structural_id == "OYSTER":
		if not state.is_carried("OYSTER") or not state.closed:
			return [world.message("DONT_UNDERSTAND")]
		if not state.clshnt:
			state.clshnt_pending = true
			return [world.message("CLUE_QUERY")]
		return [world.message("WAYOUT_CLUE")]
	if obj != null and (state.is_here(obj.id) or state.is_carried(obj.id)) and not obj.texts.is_empty():
		return [obj.text_for(state.state_of(obj.id))]
	if structural_id != "" and (state.is_here(structural_id) or state.is_carried(structural_id)):
		var text := _structural_text(structural_id, state.state_of(structural_id))
		if not text.is_empty():
			return [text]
	return [world.action_message("READ")]


func _location_liquid(location_id: String) -> String:
	if _structural_flag(location_id, "FLUID"):
		return "OIL" if _structural_flag(location_id, "OILY") else "WATER"
	var loc := world.location(location_id)
	if loc != null and loc.has_water():
		return "WATER"
	return ""


func _do_drink(command: Command = null) -> Array[String]:
	var obj_id := ""
	if command != null and command.has_noun():
		obj_id = _resolve_object_id(command.noun_stem)
		if obj_id == "BLOOD" and _is_here("BLOOD"):
			state.object_place["BLOOD"] = "LOC_NOWHERE"
			state.set_state("DRAGON", "DRAGON_BLOODLESS")
			state.blooded = true
			return [_structural_change_message("DRAGON", "DRAGON_BLOODLESS")]
		if obj_id != "WATER":
			return [world.message("RIDICULOUS_ATTEMPT")]
	if _is_here("BOTTLE") and state.state_of("BOTTLE") == "WATER_BOTTLE":
		state.set_state("BOTTLE", "EMPTY_BOTTLE")
		state.object_place["WATER"] = "LOC_NOWHERE"
		var bottle := world.world_object("BOTTLE")
		var msg := world.object_change_message(bottle, "EMPTY_BOTTLE") if bottle != null else ""
		if msg.is_empty():
			msg = _structural_change_message("BOTTLE", "EMPTY_BOTTLE")
		return [msg]
	if _location_liquid(state.current_location) == "WATER":
		return [world.message("DRINK_STREAM")]
	return [world.action_message("DRINK")]


func _do_fill(command: Command = null) -> Array[String]:
	var target_id := ""
	if command != null and command.has_noun():
		target_id = _resolve_object_id(command.noun_stem)
	elif _is_here("BOTTLE"):
		target_id = "BOTTLE"
	if target_id == "VASE":
		if _location_liquid(state.current_location).is_empty():
			return [world.message("FILL_INVALID")]
		if not state.is_carried("VASE"):
			return [world.message("ARENT_CARRYING")]
		state.set_state("VASE", "VASE_BROKEN")
		state.object_place["VASE"] = state.current_location
		return [world.message("SHATTER_VASE")]
	if target_id == "URN" and _is_here("URN"):
		if state.state_of("URN") != "URN_EMPTY":
			return [world.message("FULL_URN")]
		if not _is_here("BOTTLE"):
			return [world.message("FILL_INVALID")]
		var b_state := state.state_of("BOTTLE")
		if b_state == "WATER_BOTTLE":
			state.set_state("BOTTLE", "EMPTY_BOTTLE")
			state.object_place["WATER"] = "LOC_NOWHERE"
			return [world.message("WATER_URN")]
		if b_state == "OIL_BOTTLE":
			state.set_state("URN", "URN_DARK")
			state.set_state("BOTTLE", "EMPTY_BOTTLE")
			state.object_place["OIL"] = "LOC_NOWHERE"
			return [world.message("OIL_URN")]
		return [world.message("FILL_INVALID")]
	if target_id == "BOTTLE":
		if not _is_here("BOTTLE"):
			return [world.action_message("FILL")]
		if _is_here("URN") and state.state_of("URN") != "URN_EMPTY":
			return [world.message("URN_NOPOUR")]
		if state.state_of("BOTTLE") != "EMPTY_BOTTLE":
			return [world.message("BOTTLE_FULL")]
		var liq := _location_liquid(state.current_location)
		if liq.is_empty():
			return [world.message("NO_LIQUID")]
		var new_state := "OIL_BOTTLE" if liq == "OIL" else "WATER_BOTTLE"
		state.set_state("BOTTLE", new_state)
		var bottle := world.world_object("BOTTLE")
		var msg := world.object_change_message(bottle, new_state) if bottle != null else ""
		if msg.is_empty():
			msg = _structural_change_message("BOTTLE", new_state)
		return [msg]
	return [world.action_message("FILL")]


func _do_find(command: Command) -> Array[String]:
	var obj_id := _resolve_object_id(command.noun_stem) if command.has_noun() else ""
	if obj_id != "" and state.is_carried(obj_id):
		return [world.message("ALREADY_CARRYING")]
	if state.closed:
		return [world.message("NEEDED_NEARBY")]
	if obj_id != "" and (_is_here(obj_id) or obj_id == _location_liquid(state.current_location) or (obj_id == "DWARF" and _atdwrf(state.current_location) > 0)):
		return [world.message("YOU_HAVEIT")]
	return [world.action_message("FIND")]


func _do_brief(_command: Command) -> Array[String]:
	state.brief_mode = true
	return [world.message("BRIEF_CONFIRM")]


func _do_waste(command: Command) -> Array[String]:
	var turns := int(command.noun_text) if command.has_noun() and command.noun_text.is_valid_int() else 1
	state.lamp_energy -= turns
	return [world.action_message("WASTE").replace("%d", str(state.lamp_energy))]


func _do_pour(command: Command) -> Array[String]:
	# Resolve the liquid being poured (WATER or OIL).  Intransitive "pour"
	# pours whatever the bottle currently holds.
	var liquid := ""
	if command.has_noun():
		liquid = _resolve_object_id(command.noun_stem)
		if liquid == "BOTTLE":
			if state.state_of("BOTTLE") == "WATER_BOTTLE":
				liquid = "WATER"
			elif state.state_of("BOTTLE") == "OIL_BOTTLE":
				liquid = "OIL"
			else:
				return [world.action_message("POUR")]
		elif (liquid == "PLANT" and _is_here("PLANT")) or (liquid == "DOOR" and _is_here("DOOR")):
			if not state.is_carried("BOTTLE"):
				return [world.message("FILL_THAT")]
			if state.state_of("BOTTLE") == "WATER_BOTTLE":
				liquid = "WATER"
			elif state.state_of("BOTTLE") == "OIL_BOTTLE":
				liquid = "OIL"
			else:
				return [world.action_message("POUR")]
	else:
		if state.state_of("BOTTLE") == "WATER_BOTTLE":
			liquid = "WATER"
		elif state.state_of("BOTTLE") == "OIL_BOTTLE":
			liquid = "OIL"
	if liquid != "WATER" and liquid != "OIL":
		return [world.message("FILL_THAT")]

	# The bottle must be carried and hold the requested liquid.
	if not state.is_carried("BOTTLE"):
		return [world.message("FILL_THAT")]
	var bottle_state := state.state_of("BOTTLE")
	var holds_liquid := (liquid == "WATER" and bottle_state == "WATER_BOTTLE") or (liquid == "OIL" and bottle_state == "OIL_BOTTLE")
	if not holds_liquid:
		return [world.action_message("POUR")]

	# Empty the bottle and dispose of the liquid.
	state.set_state("BOTTLE", "EMPTY_BOTTLE")
	state.object_place[liquid] = "LOC_NOWHERE"
	var lines: Array[String] = []
	var bottle := world.world_object("BOTTLE")
	if bottle != null:
		var empty_msg := world.object_change_message(bottle, "EMPTY_BOTTLE")
		if not empty_msg.is_empty():
			lines.append(empty_msg)

	# actions.c:pour — water/oil on the plant or the rusty door.
	if _is_here("PLANT"):
		_ensure_structural_object("PLANT")
		if liquid == "WATER":
			var plant_states := ["PLANT_THIRSTY", "PLANT_BELLOWING", "PLANT_GROWN"]
			var cur := state.state_of("PLANT")
			var idx := plant_states.find(cur)
			if idx < 0:
				idx = 0
			var next: String = plant_states[(idx + 1) % plant_states.size()]
			state.set_state("PLANT", next)
			state.set_state("PLANT2", next)
			var grow_msg := _structural_change_message("PLANT", next)
			if not grow_msg.is_empty():
				lines.append(grow_msg)
			lines.append_array(_dwarfmove())
			if state.travel_outcome == GameState.TravelOutcome.DEATH_PENDING:
				lines.append_array(_consume_death_pending())
				return lines
			lines.append_array(_describe_current(false))
			lines.append_array(_check_dark_fall())
			lines.append_array(_consume_death_pending())
			return lines
		lines.append(world.message("SHAKING_LEAVES"))
		return lines

	if _is_here("DOOR"):
		_ensure_structural_object("DOOR")
		var new_door := "DOOR_UNRUSTED" if liquid == "OIL" else "DOOR_RUSTED"
		state.set_state("DOOR", new_door)
		var door_msg := _structural_change_message("DOOR", new_door)
		if not door_msg.is_empty():
			lines.append(door_msg)
		return lines

	lines.append(world.message("GROUND_WET"))
	return lines


func _do_wave(command: Command) -> Array[String]:
	# actions.c:wave — waving the rod at the fissure toggles the crystal bridge.
	var obj_id := ""
	if command.has_noun():
		obj_id = _resolve_object_id(command.noun_stem)
	if obj_id != "ROD":
		return [world.action_message("WAVE")]
	if not state.is_carried("ROD"):
		return [world.message("ARENT_CARRYING")]
	if _is_here("BIRD") and state.state_of("BIRD") == "BIRD_UNCAGED" and state.current_location == "LOC_PITTOP" and not _object_found("JADE"):
		_ensure_structural_object("JADE")
		state.object_place["JADE"] = state.current_location
		_mark_found("JADE")
		return [world.message("NECKLACE_FLY")]
	if state.closed and _is_here("BIRD"):
		var lines: Array[String] = [world.message("CAGE_FLY" if state.state_of("BIRD") == "BIRD_CAGED" else "FREE_FLY"), world.message("DWARVES_AWAKEN")]
		lines.append_array(_terminate_endgame())
		return lines
	if state.cave_closing:
		if _is_here("BIRD"):
			return [world.message("CAGE_FLY" if state.state_of("BIRD") == "BIRD_CAGED" else "FREE_FLY")]
		return [world.action_message("WAVE")]
	# The fissure spans LOC_EASTBANK and LOC_WESTBANK.
	if state.current_location in ["LOC_EASTBANK", "LOC_WESTBANK"]:
		_ensure_structural_object("FISSURE")
		var new_state := "BRIDGED" if state.state_of("FISSURE") == "UNBRIDGED" else "UNBRIDGED"
		state.set_state("FISSURE", new_state)
		return [_structural_change_message("FISSURE", new_state)]
	return [world.action_message("WAVE")]


func _do_listen() -> Array[String]:
	var lines: Array[String] = []
	var soundlatch := false
	var loc := world.location(state.current_location)
	if loc != null and loc.sound != "":
		var sound_text := world.message(loc.sound)
		if not sound_text.is_empty():
			lines.append(sound_text)
			soundlatch = true
	if world.structural_catalog != null:
		for oid in world.structural_catalog.get_object_ids():
			if oid == "NO_OBJECT":
				continue
			if not _is_here(oid) or state.stashed_objects.has(oid):
				continue
			var data: Dictionary = world.get_structural_object(oid)
			var sounds: Array = data.get("sounds", [])
			if sounds.is_empty():
				continue
			var states: Array = data.get("states", [])
			var mi := states.find(state.state_of(oid))
			if mi < 0:
				mi = 0
			if oid == "BIRD" and state.blooded:
				mi += 3
			if mi >= 0 and mi < sounds.size():
				var stext := world.structural_object_sound(oid, mi).replace("%s", zzword)
				if not stext.is_empty():
					lines.append(stext)
					soundlatch = true
			if oid == "BIRD" and mi == 5:
				state.object_place["BIRD"] = "LOC_NOWHERE"
	if not soundlatch:
		lines.append(world.message("ALL_SILENT"))
	return lines


func _do_say(command: Command) -> Array[String]:
	# The tokenizer strips apostrophes, but the dynamic Z'ZZZ word and upstream
	# "say F'UNJ" tests need the raw argument preserved.  Recover it from the
	# original input line.
	var raw := command.raw.strip_edges().to_upper()
	var spoken := ""
	var space_idx := raw.find(" ")
	if space_idx >= 0:
		spoken = raw.substr(space_idx + 1).strip_edges()
		if (spoken.begins_with("\"") and spoken.ends_with("\"")) or (spoken.begins_with("«") and spoken.ends_with("»")):
			spoken = spoken.substr(1, spoken.length() - 2)
	else:
		spoken = command.noun_text.to_upper()
	if spoken == "XYZZY" or spoken == "PLUGH":
		var magic := Command.new()
		magic.kind = Command.Kind.MOTION
		magic.verb_stem = spoken.substr(0, 5)
		magic.motion = spoken
		return _handle_motion(magic)
	if spoken == zzword:
		return _do_reservoir()
	var echo := world.message("OKEY_DOKEY")
	if not echo.is_empty():
		return [echo.replace("%s", spoken if not spoken.is_empty() else command.noun_text)]
	return [world.message("NOTHING_HAPPENS")]


func _finish_go_move(lines: Array[String]) -> Array[String]:
	lines.append_array(_dwarfmove())
	if state.travel_outcome == GameState.TravelOutcome.DEATH_PENDING:
		lines.append_array(_consume_death_pending())
		return lines
	lines.append_array(_describe_current(false))
	lines.append_array(_check_dark_fall())
	lines.append_array(_consume_death_pending())
	return lines


func _do_throw(command: Command) -> Array[String]:
	if not command.has_noun():
		return [world.message("DROP_WHAT")]
	var obj_id := _resolve_object_id(command.noun_stem, true)
	if obj_id == "" or not state.is_carried(obj_id):
		return [world.action_message("THROW")]
	_ensure_structural_object(obj_id)

	var obj_data: Dictionary = world.get_structural_object(obj_id)
	var is_treasure := false
	if not obj_data.is_empty():
		is_treasure = bool(obj_data.get("treasure", false))

	# Throwing a treasure at the troll pays the toll.
	if is_treasure and _is_here("TROLL"):
		_ensure_structural_object("TROLL")
		_ensure_structural_object("TROLL2")
		if state.state_of("TROLL") in ["TROLL_UNPAID", "TROLL_PAIDONCE"]:
			state.object_place[obj_id] = "LOC_NOWHERE"
			state.object_place["TROLL"] = "LOC_NOWHERE"
			state.object_place["TROLL2"] = "LOC_SWCHASM"
			return [world.message("TROLL_SATISFIED")]

	# Throwing food to the bear feeds him.
	if obj_id == "FOOD" and _is_here("BEAR"):
		return _feed_bear()

	# The axe has several special targets; otherwise it is a normal attack.
	if obj_id == "AXE":
		if _is_here("DRAGON") and state.state_of("DRAGON") == "DRAGON_BARS":
			state.object_place["AXE"] = state.current_location
			return _finish_go_move([world.message("DRAGON_SCALES")])
		if _is_here("TROLL"):
			state.object_place["AXE"] = state.current_location
			return _finish_go_move([world.message("TROLL_RETURNS")])
		if _is_here("OGRE"):
			state.object_place["AXE"] = state.current_location
			return _finish_go_move([world.message("OGRE_DODGE")])
		if _is_here("BEAR") and state.state_of("BEAR") == "UNTAMED_BEAR":
			state.object_place["AXE"] = state.current_location
			state.set_state("AXE", "AXE_LOST")
			return [_structural_change_message("AXE", "AXE_LOST")]
		var dwarf_index := _atdwrf(state.current_location)
		if dwarf_index > 0:
			state.object_place["AXE"] = state.current_location
			if rng.randrange(7) < state.dflag:
				return _finish_go_move([world.message("DWARF_DODGES")])
			state.dwarves[dwarf_index].seen = false
			state.dwarves[dwarf_index].loc = "LOC_NOWHERE"
			state.dkill += 1
			var msg := "DWARF_SMOKE" if state.dkill == 1 else "KILLED_DWARF"
			return _finish_go_move([world.message(msg)])
		return [world.message("NO_TARGET")]

	# Default: throwing an object is equivalent to dropping it.
	return _do_drop(command)


func _do_feed(command: Command) -> Array[String]:
	if not command.has_noun():
		return [world.action_message("FEED")]
	var obj_id := _resolve_object_id(command.noun_stem, true)
	if obj_id != "":
		_ensure_structural_object(obj_id)
	match obj_id:
		"BIRD":
			return [world.message("BIRD_PINING")]
		"DRAGON":
			if state.state_of("DRAGON") == "DRAGON_BARS":
				return [world.message("NOTHING_EDIBLE")]
			return [world.message("RIDICULOUS_ATTEMPT")]
		"SNAKE":
			if _is_here("BIRD"):
				state.object_place["BIRD"] = "LOC_NOWHERE"
				return [world.message("BIRD_DEVOURED")]
			return [world.message("NOTHING_EDIBLE")]
		"TROLL":
			return [world.message("TROLL_VICES")]
		"DWARF":
			if _is_here("FOOD"):
				return [world.message("REALLY_MAD")]
			return [world.action_message("FEED")]
		"BEAR":
			return _feed_bear()
		"OGRE":
			if _is_here("FOOD"):
				return [world.message("OGRE_FULL")]
			return [world.action_message("FEED")]
	return [world.message("AM_GAME")]


func _feed_bear() -> Array[String]:
	match state.state_of("BEAR"):
		"BEAR_DEAD":
			return [world.message("RIDICULOUS_ATTEMPT")]
		"UNTAMED_BEAR":
			if state.is_carried("FOOD") or state.is_here("FOOD"):
				state.object_place["FOOD"] = "LOC_NOWHERE"
				state.set_state("AXE", "AXE_HERE")
				state.set_state("BEAR", "SITTING_BEAR")
				return [_structural_change_message("BEAR", "SITTING_BEAR")]
			return [world.message("NOTHING_EDIBLE")]
	return [world.action_message("FEED")]


func _do_reservoir() -> Array[String]:
	# actions.c:reservoir() — the dynamic Z'ZZZ word parts the waters.
	_ensure_structural_object("RESER")
	var at_reser := state.current_location in ["LOC_RESERVOIR", "LOC_RESNORTH"]
	if not at_reser and state.current_location != "LOC_RESBOTTOM":
		return [world.message("NOTHING_HAPPENS")]
	var new_state := "WATERS_PARTED" if state.state_of("RESER") == "WATERS_UNPARTED" else "WATERS_UNPARTED"
	state.set_state("RESER", new_state)
	if at_reser:
		return [_structural_change_message("RESER", new_state)]
	# Saying the word at the south (LOC_RESBOTTOM) is fatal.
	state.previous_previous_location = state.current_location
	state.pending_location = "LOC_NOWHERE"
	state.travel_outcome = GameState.TravelOutcome.DEATH_PENDING
	state.travel_dependency = "reservoir_flood"
	return [world.message("NOT_BRIGHT")]


func _do_score() -> Array[String]:
	var score := _score()
	var class_message := _class_for(score)
	var lines: Array[String] = [
		world.ui("score_line").replace("{score}", str(score)).replace("{class}", class_message)
	]
	lines.append(world.ui("turn_line").replace("{turn}", str(state.turn)))
	return lines


func _do_help() -> Array[String]:
	var lines: Array[String] = []
	for line in world.ui_lines("help"):
		lines.append(line)
	var footer := world.ui("help_footer")
	if not footer.is_empty():
		lines.append(footer)
	return lines


## HELP carries the short licence notice; LICENSES prints the project and
## third-party notices.
func _do_licenses() -> Array[String]:
	var lines: Array[String] = []
	for line in world.ui_lines("license_notice"):
		lines.append(line)
	return lines


func _do_quit() -> Array[String]:
	state.quit_pending = true
	return [world.message("REALLY_QUIT")]


func _answer_quit(line: String) -> Array[String]:
	var yn := _parse_yes_no(line)
	if yn == "yes":
		state.quit_pending = false
		var lines: Array[String] = [world.message("OK_MAN")]
		lines.append_array(_terminate_quit())
		return lines
	if yn == "no":
		state.quit_pending = false
		return [world.message("OK_MAN")]
	return [world.message("PLEASE_ANSWER"), world.message("REALLY_QUIT")]


func _terminate_quit() -> Array[String]:
	var detail := _score_detail("quitgame")
	var points := int(detail["points"])
	var max_points := int(detail["max_points"])
	var lines: Array[String] = []
	lines.append(_format_speak(world.message("TOTAL_SCORE"), [points, max_points, state.turn, state.turn], state.turn != 1))
	lines.append_array(_class_lines(points))
	state.session_phase = GameState.SessionPhase.FINISHED
	state.finished = true
	return lines


# ---------------------------------------------------------------------------
# scoring (mirrors score.c)
# ---------------------------------------------------------------------------

## Full score.c implementation.  `mode` is "scoregame" (default), "quitgame"
## or "endgame"; only "endgame" grants the +4 not-quitting bonus.
func _score_detail(mode: String) -> Dictionary:
	var points := 0
	var max_points := 0

	# Treasure tally: found treasures score 2, and the full k-2 more when they
	# are deposited in the building (score.c:52-61).
	for oid in world.structural_catalog.get_object_ids():
		if not _is_treasure(oid):
			continue
		var data := world.get_structural_object(oid)
		var source_index := int(data.get("source_index", -1))
		var k := 12
		if oid == "CHEST":
			k = 14
		elif source_index > world.chest_index:
			k = 16
		if _object_found(oid):
			points += 2
		if String(state.object_place.get(oid, "LOC_NOWHERE")) == "LOC_BUILDING" and _object_found(oid) and not (state.state_of(oid) in ["VASE_DROPPED", "VASE_BROKEN", "RUG_DRAGON", "CHAINING_BEAR"]):
			points += k - 2
		max_points += k

	# Surviving: (NDEATHS - numdie) * 10 (score.c:63-70).
	points += max(world.num_deaths - state.death_count, 0) * 10
	max_points += world.num_deaths * 10

	# Not quitting (only granted when the game actually ends).
	if mode == "endgame":
		points += 4
	max_points += 4

	if state.dflag != 0:
		points += 25
	max_points += 25

	if state.cave_closing:
		points += 25
	max_points += 25

	if state.closed:
		match state.bonus:
			BONUS_NONE:
				points += 10
			BONUS_SPLATTER:
				points += 25
			BONUS_DEFEAT:
				points += 30
			BONUS_VICTORY:
				points += 45
	max_points += 45

	# Witt's End magazine bonus.
	if String(state.object_place.get("MAGAZINE", "")) == "LOC_WITTSEND":
		points += 1
	max_points += 1

	# Round it off.
	points += 2
	max_points += 2

	# Deductions (score.c:114-130).
	for hint_index in state.hints_used.keys():
		if bool(state.hints_used[hint_index]):
			var hi := int(hint_index)
			if hi >= 0 and hi < HINT_PENALTIES.size():
				points -= HINT_PENALTIES[hi]
	if state.novice:
		points -= 5
	if state.clshnt:
		points -= 10
	points -= state.trnluz
	points -= state.saved

	return {"points": points, "max_points": max_points}


func _score(mode: String = "scoregame") -> int:
	return int(_score_detail(mode)["points"])


## Replace %d placeholders one at a time, then %S with the plural suffix.
func _format_speak(message: String, args: Array, plural: bool) -> String:
	var out := message
	for arg in args:
		var pos := out.find("%d")
		if pos == -1:
			break
		out = out.substr(0, pos) + str(arg) + out.substr(pos + 2)
	return out.replace("%S", "s" if plural else "")


## score.c:terminate — end of game summary and class ranking.
func _terminate_endgame() -> Array[String]:
	var detail := _score_detail("endgame")
	var points := int(detail["points"])
	var max_points := int(detail["max_points"])
	var lines: Array[String] = []
	if points + state.trnluz + 1 >= max_points and state.trnluz != 0:
		lines.append(world.message("TOOK_LONG"))
	if points + state.saved + 1 >= max_points and state.saved != 0:
		lines.append(world.message("WITHOUT_SUSPENDS"))
	lines.append(_format_speak(world.message("TOTAL_SCORE"), [points, max_points, state.turn, state.turn], state.turn != 1))
	lines.append_array(_class_lines(points))
	state.session_phase = GameState.SessionPhase.FINISHED
	state.finished = true
	return lines


## The class message plus the next-higher/no-higher remark (score.c:terminate).
func _class_lines(points: int) -> Array[String]:
	var classes := world.classes
	for i in range(1, classes.size()):
		var threshold := int(classes[i].get("threshold", 0))
		if threshold < points:
			continue
		var lines: Array[String] = []
		var message := _class_message_for_threshold(threshold)
		if not message.is_empty():
			lines.append(message)
		if i < classes.size() - 1:
			var nxt := threshold + 1 - points
			lines.append(_format_speak(world.message("NEXT_HIGHER"), [nxt, nxt], nxt != 1))
		else:
			lines.append(world.message("NO_HIGHER"))
		return lines
	return [world.message("OFF_SCALE")]


func _class_message_for_threshold(threshold: int) -> String:
	return world.class_message(threshold)


# ---------------------------------------------------------------------------
# hints and novice instructions (main.c:checkhints)
# ---------------------------------------------------------------------------

## Apply the initial "Would you like instructions?" answer (main.c).
func apply_instructions_answer(line: String) -> Array[String]:
	if _parse_yes_no(line) == "yes":
		state.novice = true
		state.lamp_energy = 1000
		return [world.action_message("HELP")]
	return []


func _room_has_visible_objects(location_id: String) -> bool:
	if location_id.is_empty() or world.structural_catalog == null:
		return false
	for oid in world.structural_catalog.get_object_ids():
		if oid == "NO_OBJECT":
			continue
		if state.object_place.has(oid):
			if String(state.object_place[oid]) == location_id:
				return true
		else:
			var data: Dictionary = world.get_structural_object(oid)
			if data.get("all_initial_locations", []).has(location_id):
				return true
	return false


func _check_hints() -> Array[String]:
	if world.structural_catalog == null:
		return []
	var loc_hints: Array = world.get_structural_location(state.current_location).get("hints", [])
	for hint in range(HINTS.size()):
		if bool(state.hints_used.get(hint, false)) or bool(state.hints_used.get(str(hint), false)):
			continue
		var hname := String(HINTS[hint]["name"])
		if not loc_hints.has(hname):
			state.hint_lc[hint] = -1
		state.hint_lc[hint] = int(state.hint_lc.get(hint, 0)) + 1
		if int(state.hint_lc[hint]) < int(HINTS[hint]["turns"]):
			continue
		var eligible := false
		match hint:
			0: # CAVE
				eligible = state.state_of("GRATE") == "GRATE_CLOSED" and not _is_here("KEYS")
				if not eligible:
					state.hint_lc[0] = 0
					return []
			1: # BIRD
				eligible = String(state.object_place.get("BIRD", "")) == state.current_location and state.is_carried("ROD") and state.old_obj == "BIRD"
				if not eligible:
					return []
			2: # SNAKE
				eligible = _is_here("SNAKE") and not _is_here("BIRD")
				if not eligible:
					state.hint_lc[2] = 0
					return []
			3: # MAZE
				eligible = not _room_has_visible_objects(state.current_location) and not _room_has_visible_objects(state.previous_location) and not _room_has_visible_objects(state.previous_previous_location) and state.carried_objects().size() > 1
				if not eligible:
					state.hint_lc[3] = 0
					return []
			4: # DARK
				eligible = _object_found("EMERALD") and not _object_found("PYRAMID")
				if not eligible:
					state.hint_lc[4] = 0
					return []
			5: # WITT
				eligible = true
			6: # CLIFF
				eligible = state.dflag == 0
				if not eligible:
					state.hint_lc[6] = 0
					return []
			7: # WOODS
				eligible = not _room_has_visible_objects(state.current_location) and not _room_has_visible_objects(state.previous_location) and not _room_has_visible_objects(state.previous_previous_location)
				if not eligible:
					return []
			8: # OGRE
				var d := _atdwrf(state.current_location)
				if d < 0:
					state.hint_lc[8] = 0
					return []
				eligible = _is_here("OGRE") and d == 0
				if not eligible:
					return []
			9: # JADE
				eligible = state.tally == 1 and not _object_found("JADE")
				if not eligible:
					state.hint_lc[9] = 0
					return []
		if eligible:
			state.hint_lc[hint] = 0
			state.hint_pending = hint
			state.hint_stage = 1
			return [world.hint_question(hname, String(HINTS[hint]["question"]))]
	return []


func _answer_hint(line: String) -> Array[String]:
	var idx := state.hint_pending
	if idx < 0 or idx >= HINTS.size():
		state.hint_pending = -1
		state.hint_stage = 0
		return []
	var hname := String(HINTS[idx]["name"])
	var question := world.hint_question(hname, String(HINTS[idx]["question"]))
	var hint_body := world.hint_text(hname, String(HINTS[idx]["hint"]))
	var yn := _parse_yes_no(line)
	if yn.is_empty():
		var prompt := question if state.hint_stage == 1 else world.message("WANT_HINT")
		return [world.message("PLEASE_ANSWER"), prompt]
	var pen := int(HINTS[idx]["penalty"])
	if state.hint_stage == 1:
		if yn == "yes":
			state.hint_stage = 2
			return [_format_speak(world.message("HINT_COST"), [pen, pen], pen != 1), world.message("WANT_HINT")]
		state.hint_pending = -1
		state.hint_stage = 0
		return [world.message("OK_MAN")]
	if yn == "yes":
		state.hints_used[idx] = true
		if state.lamp_energy > WARNTIME:
			state.lamp_energy += WARNTIME * pen
		state.hint_pending = -1
		state.hint_stage = 0
		return [hint_body]
	state.hint_pending = -1
	state.hint_stage = 0
	return [world.message("OK_MAN")]


func _class_for(score: int) -> String:
	for entry in world.classes:
		var threshold := int(entry.get("threshold", 0))
		if threshold < score:
			continue
		var message := String(entry.get("message", ""))
		if message.is_empty():
			continue
		return world.class_message(threshold, message)
	return world.message("OFF_SCALE")


# ---------------------------------------------------------------------------
# descriptions
# ---------------------------------------------------------------------------

func _describe_current(force_long: bool) -> Array[String]:
	var lines: Array[String] = []
	var location_id := state.current_location
	var loc := world.location(location_id)
	var dark := _is_dark_here()
	var forced := loc != null and loc.is_forced()
	var first_visit := not state.has_visited(location_id)
	visit_log.append(location_id)

	var description := ""
	if dark and not forced:
		description = world.message("PITCH_DARK")
	elif force_long or first_visit:
		description = world.describe(location_id)
	else:
		description = world.describe_short(location_id)
		if description.is_empty():
			description = world.describe(location_id)
	if not description.is_empty():
		lines.append(description)

	# main.c:describe() — at Y2 a hollow voice may say "PLUGH".
	if location_id == "LOC_Y2" and not state.cave_closing:
		if rng.pct(25):
			lines.append(world.message("SAYS_PLUGH"))
	if state.is_carried("BEAR"):
		lines.append(world.message("TAME_BEAR"))

	# listobjects() neither reveals objects nor advances description state in
	# darkness.  Forced rooms keep their special room-description behavior.
	if dark:
		return lines
	state.visited[location_id] = true
	var listed: Dictionary = {}
	for object_id in state.objects_here():
		var obj := world.world_object(object_id)
		if obj == null:
			continue
		listed[object_id] = true
		lines.append(world.object_description_for_state(obj, state.state_of(object_id)))
	if world.structural_catalog != null:
		for oid in world.structural_catalog.get_object_ids():
			if oid == "NO_OBJECT":
				continue
			if not _is_here(oid) or state.is_carried(oid):
				continue
			if not state.closed:
				if _is_treasure(oid):
					_mark_found(oid)
				if oid == "EGGS":
					state.seenbigwords = true
			if listed.has(oid):
				continue
			if state.closed and state.stashed_objects.has(oid):
				continue
			if oid == "STEPS" and state.is_carried("NUGGET"):
				continue
			var state_name := ""
			if oid == "STEPS":
				state_name = "STEPS_UP" if location_id == "LOC_MISTHALL" else "STEPS_DOWN"
			else:
				state_name = state.state_of(oid)
				if state_name.is_empty():
					var raw_state: Variant = world.get_structural_object(oid).get("initial_state")
					state_name = "" if raw_state == null else String(raw_state)
			var obj_desc := _structural_description(oid, state_name)
			if not obj_desc.is_empty():
				lines.append(obj_desc)
	return lines


func _object_label(obj: WorldObject) -> String:
	return world.object_inventory_label(obj)


func _resolve_object(stem: String) -> WorldObject:
	if stem.is_empty():
		return null
	var candidates := world.find_object_ids_by_word(stem)
	var best: WorldObject = null
	for oid in candidates:
		var obj := world.world_object(oid)
		if obj == null:
			continue
		if state.is_carried(obj.id):
			return obj
		if best == null:
			best = obj
	return best
