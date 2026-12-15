# Decoupled procedural audio controller: biome ambients + tactile SFX without external assets.
class_name AudioController
extends Node

const AMBIENT_RATE := 11025
const SFX_RATE := 22050
const AMBIENT_DB := -18.0
const SFX_DB := -10.0
const MUTED_DB := -80.0
const MAX_HISTORY := 64

const WATER_LOCATIONS := [
	"LOC_VALLEY", "LOC_SLIT", "LOC_SEWER", "LOC_WATERFALL",
	"LOC_RESERVOIR", "LOC_RESBOTTOM", "LOC_RESNORTH", "LOC_SMALLPIT",
	"LOC_EASTBANK", "LOC_WESTBANK", "LOC_MISTY", "LOC_SWCHASM", "LOC_NECHASM",
]

const VOLCANO_LOCATIONS := [
	"LOC_BREATHTAKING", "LOC_WARMWALLS", "LOC_BOULDERS2",
]

var muted: bool = false
var current_biome: String = ""
var last_sfx: String = ""
var sfx_history: Array[String] = []
var suppressed_when_muted_count: int = 0

var _ambient_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_cursor: int = 0
var _streams: Dictionary = {}
var _noise_state: int = 0x5A17C0DE


func _ready() -> void:
	_ambient_player = AudioStreamPlayer.new()
	_ambient_player.volume_db = MUTED_DB if muted else AMBIENT_DB
	add_child(_ambient_player)
	for _i in 2:
		var player := AudioStreamPlayer.new()
		player.volume_db = MUTED_DB if muted else SFX_DB
		add_child(player)
		_sfx_players.append(player)


func _next_noise() -> float:
	_noise_state = (_noise_state * 1664525 + 1013904223) & 0x7FFFFFFF
	return (float(_noise_state) / 1073741823.5) - 1.0


func classify_biome(location_id: String, world: WorldData) -> String:
	if location_id in VOLCANO_LOCATIONS:
		return "volcano"
	if location_id in WATER_LOCATIONS:
		return "water"
	if world != null:
		var data := world.get_structural_location(location_id)
		var ch := String(data.get("chapter_id", ""))
		var flags: Variant = data.get("flags", [])
		if typeof(flags) == TYPE_ARRAY and (("FLUID" in flags) or ("WATER" in flags)):
			return "water"
		if ch == "CH_SURFACE" or location_id.begins_with("LOC_FOREST"):
			return "surface"
	if location_id in ["LOC_START", "LOC_BUILDING", "LOC_ROADEND", "LOC_HILL", "LOC_CLIFF", "LOC_LEDGE", "LOC_GRATE"]:
		return "surface"
	return "cavern"


func set_muted(is_muted: bool) -> void:
	muted = is_muted
	if _ambient_player == null:
		return
	if muted:
		_ambient_player.stop()
		_ambient_player.volume_db = MUTED_DB
		for p in _sfx_players:
			p.stop()
			p.volume_db = MUTED_DB
	else:
		_ambient_player.volume_db = AMBIENT_DB
		for p in _sfx_players:
			p.volume_db = SFX_DB
		if not current_biome.is_empty():
			_ambient_player.stream = _get_stream("amb_" + current_biome)
			_ambient_player.play()


func toggle_mute() -> bool:
	set_muted(not muted)
	return muted


func sync_biome(location_id: String, world: WorldData) -> String:
	var biome := classify_biome(location_id, world)
	if biome == current_biome:
		return current_biome
	current_biome = biome
	if _ambient_player != null:
		_ambient_player.stream = _get_stream("amb_" + biome)
		if not muted:
			_ambient_player.volume_db = AMBIENT_DB
			_ambient_player.play()
	return current_biome


func play_sfx(sfx_name: String) -> void:
	if sfx_name.is_empty():
		return
	if muted:
		suppressed_when_muted_count += 1
		return
	last_sfx = sfx_name
	sfx_history.append(sfx_name)
	if sfx_history.size() > MAX_HISTORY:
		sfx_history.remove_at(0)
	if _sfx_players.is_empty():
		return
	var player := _sfx_players[_sfx_cursor]
	_sfx_cursor = (_sfx_cursor + 1) % _sfx_players.size()
	player.volume_db = SFX_DB
	player.stream = _get_stream("sfx_" + sfx_name)
	player.play()


func capture_snapshot(state: GameState, world: WorldData) -> Dictionary:
	if state == null:
		return {}
	var found_treasures := 0
	var carried_treasures := 0
	var deposited_treasures := 0
	if world != null and world.structural_catalog != null:
		for oid in world.structural_catalog.get_object_ids():
			var odata := world.get_structural_object(oid)
			if not bool(odata.get("treasure", false)):
				continue
			if bool(state.found_objects.get(oid, false)):
				found_treasures += 1
			var place := String(state.object_place.get(oid, "LOC_NOWHERE"))
			if place == GameState.CARRIED:
				carried_treasures += 1
			elif place == "LOC_BUILDING":
				deposited_treasures += 1
	var dwarves_here := 0
	for i in range(1, state.dwarves.size()):
		var d: Dictionary = state.dwarves[i]
		if int(d.get("seen", 0)) > 0 and String(d.get("loc", "")) == state.current_location:
			dwarves_here += 1
	var dragon_state := state.state_of("DRAGON")
	var dragon_place := String(state.object_place.get("DRAGON", ""))
	var dragon_here := dragon_place == state.current_location and dragon_state != "DRAGON_DEAD"
	return {
		"location": state.current_location,
		"lamp": state.state_of("LAMP"),
		"found_treasures": found_treasures,
		"carried_treasures": carried_treasures,
		"deposited_treasures": deposited_treasures,
		"dwarves_here": dwarves_here,
		"dkill": state.dkill,
		"dragon_state": dragon_state,
		"dragon_here": dragon_here,
		"attack_pending": state.attack_pending,
		"death_count": state.death_count,
		"session_phase": state.session_phase,
		"finished": state.finished,
		"bonus": state.bonus,
	}


func observe_turn(before: Dictionary, state: GameState, world: WorldData) -> void:
	if state == null:
		return
	sync_biome(state.current_location, world)
	if before.is_empty():
		return
	var after := capture_snapshot(state, world)

	if bool(after["finished"]) and not bool(before.get("finished", false)) and int(after["bonus"]) == 3:
		play_sfx("victory")
		return
	if (
		int(after["death_count"]) > int(before.get("death_count", 0))
		or (int(after["session_phase"]) == GameState.SessionPhase.REINCARNATION_PENDING and int(before.get("session_phase", 0)) != GameState.SessionPhase.REINCARNATION_PENDING)
		or (bool(after["finished"]) and not bool(before.get("finished", false)) and int(after["bonus"]) <= 2)
	):
		play_sfx("death")
		return
	if String(after["lamp"]) != String(before.get("lamp", "")):
		play_sfx("lamp_on" if String(after["lamp"]) == "LAMP_BRIGHT" else "lamp_off")
		return
	if (
		int(after["deposited_treasures"]) > int(before.get("deposited_treasures", 0))
		or int(after["carried_treasures"]) > int(before.get("carried_treasures", 0))
		or int(after["found_treasures"]) > int(before.get("found_treasures", 0))
	):
		play_sfx("treasure")
		return
	if (
		int(after["dkill"]) > int(before.get("dkill", 0))
		or (String(before.get("dragon_state", "")) != "DRAGON_DEAD" and String(after["dragon_state"]) == "DRAGON_DEAD")
	):
		play_sfx("combat")
		return
	if (
		int(after["dwarves_here"]) > int(before.get("dwarves_here", 0))
		or (bool(after["dragon_here"]) and not bool(before.get("dragon_here", false)))
		or (String(after["attack_pending"]) == "DRAGON" and String(before.get("attack_pending", "")) != "DRAGON")
	):
		play_sfx("danger")
		return
	if String(after["location"]) != String(before.get("location", "")):
		play_sfx("move")


func _get_stream(key: String) -> AudioStreamWAV:
	if _streams.has(key):
		return _streams[key]
	var wav := _synthesize_stream(key)
	_streams[key] = wav
	return wav


func _synthesize_stream(key: String) -> AudioStreamWAV:
	match key:
		"amb_surface":
			return _build_ambient(110.0, 165.0, 0.08, 0.14, false)
		"amb_water":
			return _build_ambient(146.8, 220.0, 0.24, 0.10, false)
		"amb_cavern":
			return _build_ambient(73.4, 110.0, 0.06, 0.18, true)
		"amb_volcano":
			return _build_ambient(55.0, 82.4, 0.20, 0.22, false)
		"sfx_command":
			return _build_tone_seq([[520.0, 0.045]], 0.14, 0.12)
		"sfx_move":
			return _build_tone_seq([[130.0, 0.06], [98.0, 0.06]], 0.20, 0.25)
		"sfx_lamp_on":
			return _build_tone_seq([[440.0, 0.07], [659.25, 0.13]], 0.24, 0.05)
		"sfx_lamp_off":
			return _build_tone_seq([[493.88, 0.06], [329.63, 0.08]], 0.20, 0.04)
		"sfx_treasure":
			return _build_tone_seq([[587.33, 0.09], [739.99, 0.09], [880.0, 0.20]], 0.28, 0.0)
		"sfx_danger":
			return _build_tone_seq([[146.83, 0.14], [138.59, 0.18]], 0.28, 0.12)
		"sfx_combat":
			return _build_tone_seq([[185.0, 0.09], [110.0, 0.13]], 0.30, 0.35)
		"sfx_death":
			return _build_tone_seq([[293.66, 0.14], [246.94, 0.14], [196.0, 0.20]], 0.28, 0.06)
		"sfx_victory":
			return _build_tone_seq([[523.25, 0.11], [659.25, 0.11], [783.99, 0.11], [1046.5, 0.22]], 0.30, 0.0)
		_:
			return _build_tone_seq([[440.0, 0.05]], 0.10, 0.0)


func _build_ambient(base_hz: float, overtone_hz: float, noise_amt: float, tone_amt: float, drip: bool) -> AudioStreamWAV:
	var duration := 1.2
	var total := int(AMBIENT_RATE * duration)
	var samples := PackedFloat32Array()
	samples.resize(total)
	var lp := 0.0
	for i in total:
		var t := float(i) / float(AMBIENT_RATE)
		lp = lp * 0.92 + _next_noise() * 0.08
		var tone := sin(TAU * base_hz * t) * 0.65 + sin(TAU * overtone_hz * t) * 0.35
		var val := tone * tone_amt + lp * noise_amt
		if drip and i > int(total * 0.6) and i < int(total * 0.72):
			var dt := float(i - int(total * 0.6)) / float(AMBIENT_RATE)
			val += sin(TAU * 880.0 * dt) * exp(-dt * 28.0) * 0.12
		samples[i] = val
	# Smooth loop boundary crossfade over first/last 256 samples
	var fade := mini(256, total / 4)
	for i in fade:
		var w := float(i) / float(fade)
		samples[i] = samples[i] * w + samples[total - fade + i] * (1.0 - w)
	return _pack_wav(samples, AMBIENT_RATE, AudioStreamWAV.LOOP_FORWARD, total)


func _build_tone_seq(notes: Array, gain: float, noise_mix: float) -> AudioStreamWAV:
	var total_dur := 0.0
	for pair in notes:
		total_dur += float(pair[1])
	var total := maxi(64, int(SFX_RATE * total_dur))
	var samples := PackedFloat32Array()
	samples.resize(total)
	var idx := 0
	for pair in notes:
		var freq := float(pair[0])
		var dur := float(pair[1])
		var count := maxi(16, int(SFX_RATE * dur))
		for j in count:
			if idx >= total:
				break
			var u := float(j) / float(count)
			var env := minf(1.0, u / 0.08) * (1.0 - u)
			var s := sin(TAU * freq * (float(j) / float(SFX_RATE))) * (1.0 - noise_mix) + _next_noise() * noise_mix
			samples[idx] = s * env * gain
			idx += 1
	return _pack_wav(samples, SFX_RATE, AudioStreamWAV.LOOP_DISABLED, 0)


func _pack_wav(samples: PackedFloat32Array, rate: int, loop_mode: AudioStreamWAV.LoopMode, loop_end: int) -> AudioStreamWAV:
	var pcm := PackedByteArray()
	pcm.resize(samples.size() * 2)
	for i in samples.size():
		var clamped := clampf(samples[i], -1.0, 1.0)
		var v := int(roundf(clamped * 32767.0))
		if v < 0:
			v += 65536
		pcm[i * 2] = v & 0xFF
		pcm[i * 2 + 1] = (v >> 8) & 0xFF
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = pcm
	wav.loop_mode = loop_mode
	wav.loop_begin = 0
	wav.loop_end = loop_end
	return wav
