# Decoupled procedural audio controller: biome ambients + tactile SFX without external assets.
class_name AudioController
extends Node

const AMBIENT_RATE := 16000
const SFX_RATE := 22050
const AMBIENT_DB := -13.0
const TITLE_MUSIC_DB := -10.0
const SFX_DB := -8.0
const MUTED_DB := -80.0
const MAX_HISTORY := 64

const TITLE_MUSIC_CANDIDATES := [
	"res://assets/audio/Grazia Pizzuto - Ruler of the Storm.ogg",
	"res://assets/audio/title_theme.ogg",
	"res://assets/audio/title_theme.wav",
	"res://assets/audio/title_theme.mp3",
]

const CREDITS_MUSIC_CANDIDATES := [
	"res://assets/audio/Grazia Pizzuto - Melody.ogg",
	"res://assets/audio/credits_theme.ogg",
	"res://assets/audio/credits_theme.wav",
	"res://assets/audio/credits_theme.mp3",
]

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
var title_music_path: String = ""
var credits_music_path: String = ""
var last_sfx: String = ""
var sfx_history: Array[String] = []
var suppressed_when_muted_count: int = 0

var _ambient_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_cursor: int = 0
var _streams: Dictionary = {}
var _title_music_stream: AudioStream = null
var _credits_music_stream: AudioStream = null
var _fade_tween: Tween = null
var _spectrum_effect_idx: int = -1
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
	_ensure_spectrum_analyzer()


func _ensure_spectrum_analyzer() -> void:
	for i in AudioServer.get_bus_effect_count(0):
		if AudioServer.get_bus_effect(0, i) is AudioEffectSpectrumAnalyzer:
			_spectrum_effect_idx = i
			return
	var fx := AudioEffectSpectrumAnalyzer.new()
	fx.buffer_length = 0.2
	fx.fft_size = AudioEffectSpectrumAnalyzer.FFT_SIZE_1024
	AudioServer.add_bus_effect(0, fx)
	_spectrum_effect_idx = AudioServer.get_bus_effect_count(0) - 1


func sample_music_bands() -> Vector2:
	if muted or _ambient_player == null or not _ambient_player.playing or _spectrum_effect_idx < 0:
		return Vector2.ZERO
	var inst := AudioServer.get_bus_effect_instance(0, _spectrum_effect_idx) as AudioEffectSpectrumAnalyzerInstance
	if inst == null:
		return Vector2.ZERO
	var low_mag := inst.get_magnitude_for_frequency_range(40.0, 240.0).length()
	var high_mag := inst.get_magnitude_for_frequency_range(1200.0, 6000.0).length()
	var low_db := linear_to_db(maxf(low_mag, 0.00001))
	var high_db := linear_to_db(maxf(high_mag, 0.00001))
	var low := clampf((low_db + 56.0) / 42.0, 0.0, 1.0)
	var high := clampf((high_db + 56.0) / 42.0, 0.0, 1.0)
	return Vector2(low, high)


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


func _kill_fade_tween() -> void:
	if _fade_tween != null and is_instance_valid(_fade_tween):
		_fade_tween.kill()
	_fade_tween = null


func set_muted(is_muted: bool) -> void:
	muted = is_muted
	_kill_fade_tween()
	if _ambient_player == null:
		return
	if muted:
		_ambient_player.stop()
		_ambient_player.volume_db = MUTED_DB
		for p in _sfx_players:
			p.stop()
			p.volume_db = MUTED_DB
	else:
		var is_menu_music := current_biome in ["title", "credits"]
		_ambient_player.volume_db = TITLE_MUSIC_DB if is_menu_music else AMBIENT_DB
		for p in _sfx_players:
			p.volume_db = SFX_DB
		if current_biome == "title":
			if _title_music_stream != null:
				_ambient_player.stream = _title_music_stream
				_ambient_player.play()
		elif current_biome == "credits":
			if _credits_music_stream != null:
				_ambient_player.stream = _credits_music_stream
				_ambient_player.play()
		elif not current_biome.is_empty():
			_ambient_player.stream = _get_stream("amb_" + current_biome)
			_ambient_player.play()


func _find_first_existing(candidates: Array) -> String:
	for candidate in candidates:
		var path := String(candidate)
		if ResourceLoader.exists(path):
			return path
	return ""


func find_title_music_path() -> String:
	return _find_first_existing(TITLE_MUSIC_CANDIDATES)


func has_custom_title_music() -> bool:
	return not find_title_music_path().is_empty()


func find_credits_music_path() -> String:
	return _find_first_existing(CREDITS_MUSIC_CANDIDATES)


func has_custom_credits_music() -> bool:
	return not find_credits_music_path().is_empty()


func _load_looping_stream(path: String) -> AudioStream:
	if path.is_empty():
		return null
	var loaded := ResourceLoader.load(path)
	if not (loaded is AudioStream):
		return null
	var stream := loaded as AudioStream
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	elif stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = true
	elif stream is AudioStreamWAV:
		var wav := stream as AudioStreamWAV
		if wav.loop_mode == AudioStreamWAV.LOOP_DISABLED:
			wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	return stream


func _transition_ambient_stream(stream: AudioStream, target_db: float, fade_sec: float = 0.35) -> void:
	_kill_fade_tween()
	if _ambient_player == null:
		return
	if muted or stream == null:
		_ambient_player.stop()
		_ambient_player.stream = stream
		_ambient_player.volume_db = MUTED_DB if muted else target_db
		return
	if _ambient_player.playing and _ambient_player.stream == stream:
		if is_inside_tree() and not is_equal_approx(_ambient_player.volume_db, target_db):
			_fade_tween = create_tween()
			_fade_tween.tween_property(_ambient_player, "volume_db", target_db, fade_sec)
		else:
			_ambient_player.volume_db = target_db
		return
	if _ambient_player.playing and _ambient_player.stream != stream and is_inside_tree():
		_fade_tween = create_tween()
		_fade_tween.tween_property(_ambient_player, "volume_db", target_db - 22.0, 0.20)
		_fade_tween.tween_callback(func() -> void:
			if _ambient_player == null or muted:
				return
			_ambient_player.stream = stream
			_ambient_player.play()
		)
		_fade_tween.tween_property(_ambient_player, "volume_db", target_db, fade_sec)
		return
	_ambient_player.stream = stream
	_ambient_player.volume_db = target_db - 18.0 if is_inside_tree() else target_db
	_ambient_player.play()
	if is_inside_tree():
		_fade_tween = create_tween()
		_fade_tween.tween_property(_ambient_player, "volume_db", target_db, fade_sec)


func play_title_music() -> bool:
	current_biome = "title"
	title_music_path = find_title_music_path()
	_title_music_stream = _load_looping_stream(title_music_path)
	_transition_ambient_stream(_title_music_stream, TITLE_MUSIC_DB)
	return _title_music_stream != null


func play_credits_music() -> bool:
	current_biome = "credits"
	credits_music_path = find_credits_music_path()
	_credits_music_stream = _load_looping_stream(credits_music_path)
	_transition_ambient_stream(_credits_music_stream, TITLE_MUSIC_DB)
	return _credits_music_stream != null


func stop_title_music() -> void:
	if current_biome in ["title", "credits"]:
		stop_ambient()


func stop_ambient() -> void:
	_kill_fade_tween()
	current_biome = ""
	if _ambient_player != null:
		_ambient_player.stop()


func toggle_mute() -> bool:
	set_muted(not muted)
	return muted


func sync_biome(location_id: String, world: WorldData) -> String:
	var biome := classify_biome(location_id, world)
	if biome == current_biome:
		return current_biome
	_kill_fade_tween()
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
			# Pastoral D-major harp theme (16 steps * 0.50 s = 8.0 s)
			return _build_melody_loop(
				0.50,
				[62, 66, 69, 0, 74, 73, 71, 69, 67, 71, 74, 0, 76, 74, 69, 0],
				[50, 0, 57, 0, 54, 0, 57, 0, 55, 0, 59, 0, 57, 0, 50, 0],
				"harp",
				0.25,
				0.22,
				0.012
			)
		"amb_cavern":
			# Mysterious D-minor subterranean harp with cave echo (16 * 0.56 s = 8.96 s)
			return _build_melody_loop(
				0.56,
				[62, 0, 69, 65, 64, 0, 62, 0, 65, 0, 72, 70, 69, 0, 64, 0],
				[50, 0, 0, 0, 48, 0, 0, 0, 46, 0, 0, 0, 45, 0, 0, 0],
				"harp",
				0.34,
				0.32,
				0.0
			)
		"amb_water":
			# Sparkling E-minor / G-major celesta-bell arpeggios (16 * 0.48 s = 7.68 s)
			return _build_melody_loop(
				0.48,
				[64, 67, 71, 74, 71, 67, 76, 0, 72, 74, 78, 76, 74, 71, 69, 0],
				[52, 0, 59, 0, 55, 0, 59, 0, 48, 0, 55, 0, 50, 0, 57, 0],
				"bell",
				0.28,
				0.28,
				0.025
			)
		"amb_volcano":
			# Dramatic E-Phrygian adventure theme (16 * 0.50 s = 8.0 s)
			return _build_melody_loop(
				0.50,
				[52, 53, 56, 57, 59, 0, 57, 56, 53, 52, 59, 60, 59, 57, 56, 0],
				[40, 0, 40, 0, 41, 0, 41, 0, 43, 0, 43, 0, 40, 0, 45, 0],
				"pulse",
				0.25,
				0.25,
				0.018
			)
		"sfx_command":
			return _build_tone_seq([[520.0, 0.045]], 0.14, 0.10, false)
		"sfx_move":
			return _build_tone_seq([[146.83, 0.06], [110.0, 0.07]], 0.22, 0.18, true)
		"sfx_lamp_on":
			return _build_tone_seq([[440.0, 0.07], [659.25, 0.14]], 0.26, 0.03, true)
		"sfx_lamp_off":
			return _build_tone_seq([[493.88, 0.06], [329.63, 0.09]], 0.22, 0.03, true)
		"sfx_treasure":
			return _build_tone_seq([[587.33, 0.09], [739.99, 0.09], [880.0, 0.22]], 0.30, 0.0, true)
		"sfx_danger":
			return _build_tone_seq([[146.83, 0.15], [138.59, 0.20]], 0.30, 0.08, true)
		"sfx_combat":
			return _build_tone_seq([[196.0, 0.09], [110.0, 0.14]], 0.32, 0.28, true)
		"sfx_death":
			return _build_tone_seq([[293.66, 0.15], [246.94, 0.15], [196.0, 0.24]], 0.30, 0.04, true)
		"sfx_victory":
			return _build_tone_seq([[523.25, 0.11], [659.25, 0.11], [783.99, 0.11], [1046.5, 0.26]], 0.32, 0.0, true)
		_:
			return _build_tone_seq([[440.0, 0.05]], 0.10, 0.0, false)


func _midi_to_hz(midi: int) -> float:
	return 440.0 * pow(2.0, float(midi - 69) / 12.0)


func _mix_note(
	buf: PackedFloat32Array,
	rate: int,
	start_sec: float,
	dur_sec: float,
	freq: float,
	amp: float,
	timbre: String
) -> void:
	var total := buf.size()
	var start_idx := int(start_sec * float(rate))
	var count := int(dur_sec * float(rate))
	var attack := maxi(1, int(0.008 * float(rate)))
	var decay_k := 4.2 if timbre == "bell" else (3.6 if timbre == "bass" else 4.8)
	if timbre == "pulse":
		decay_k = 5.5
	for j in count:
		var idx := (start_idx + j) % total
		var t := float(j) / float(rate)
		var env := minf(1.0, float(j) / float(attack)) * exp(-decay_k * (float(j) / float(count)))
		var w := TAU * freq * t
		var s := 0.0
		if timbre == "bell":
			s = sin(w) * 0.65 + sin(w * 2.0) * 0.25 * exp(-3.0 * float(j) / float(count)) + sin(w * 3.0) * 0.10 * exp(-5.0 * float(j) / float(count))
		elif timbre == "bass":
			s = sin(w) * 0.74 + sin(w * 2.0) * 0.26
		elif timbre == "pulse":
			s = sin(w) * 0.60 + sin(w * 2.0) * 0.28 + sin(w * 3.0) * 0.12
		else:
			s = sin(w) * 0.68 + sin(w * 2.0) * 0.24 + sin(w * 3.0) * 0.08 * exp(-4.0 * float(j) / float(count))
		buf[idx] += s * env * amp


func _build_melody_loop(
	step_sec: float,
	melody_midi: Array,
	bass_midi: Array,
	timbre: String,
	echo_sec: float,
	echo_mix: float,
	air_mix: float
) -> AudioStreamWAV:
	var steps := melody_midi.size()
	var total := int(float(AMBIENT_RATE) * step_sec * float(steps))
	var dry := PackedFloat32Array()
	dry.resize(total)

	for i in steps:
		var t0 := float(i) * step_sec
		var mel := int(melody_midi[i])
		if mel > 0:
			_mix_note(dry, AMBIENT_RATE, t0, step_sec * 1.65, _midi_to_hz(mel), 0.36, timbre)
		if i < bass_midi.size():
			var bass := int(bass_midi[i])
			if bass > 0:
				_mix_note(dry, AMBIENT_RATE, t0, step_sec * 2.2, _midi_to_hz(bass), 0.26, "bass")

	var wet := PackedFloat32Array()
	wet.resize(total)
	var delay_samples := maxi(1, int(echo_sec * float(AMBIENT_RATE)))
	var lp := 0.0
	var peak := 0.001
	for i in total:
		var delayed := dry[(i - delay_samples + total) % total]
		var val := dry[i] + delayed * echo_mix
		if air_mix > 0.0:
			lp = lp * 0.90 + _next_noise() * 0.10
			val += lp * air_mix
		wet[i] = val
		peak = maxf(peak, absf(val))

	if peak > 0.72:
		var scale := 0.72 / peak
		for i in total:
			wet[i] *= scale

	return _pack_wav(wet, AMBIENT_RATE, AudioStreamWAV.LOOP_FORWARD, total)


func _build_tone_seq(notes: Array, gain: float, noise_mix: float, warm_harmonic: bool = false) -> AudioStreamWAV:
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
			var env := minf(1.0, u / 0.06) * exp(-2.2 * u) * (1.0 - u)
			var phase := TAU * freq * (float(j) / float(SFX_RATE))
			var tone := sin(phase)
			if warm_harmonic:
				tone = tone * 0.75 + sin(phase * 2.0) * 0.25
			var s := tone * (1.0 - noise_mix) + _next_noise() * noise_mix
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
