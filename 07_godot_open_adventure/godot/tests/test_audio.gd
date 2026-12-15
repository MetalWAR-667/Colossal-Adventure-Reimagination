# CAR-AUDIO-001: Decoupled procedural audio controller & mute toggle tests (headless Dummy driver).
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


func settle() -> void:
	for _i in 4:
		await process_frame


func _run() -> void:
	print("Running CAR-AUDIO-001: Procedural audio & mute toggle tests")
	var world := WorldData.load_default()

	# 1. Standalone AudioController: bounded node pool, biome ambients, all 9 SFX, mute
	var ctrl := AudioController.new()
	root.add_child(ctrl)
	await settle()

	check(ctrl.get_child_count() == 3, "audio controller creates fixed 3-player pool")
	check(ctrl.sync_biome("LOC_START", world) == "surface", "LOC_START classified as surface")
	check(ctrl.sync_biome("LOC_VALLEY", world) == "water", "LOC_VALLEY classified as water")
	check(ctrl.sync_biome("LOC_WATERFALL", world) == "water", "LOC_WATERFALL classified as water")
	check(ctrl.sync_biome("LOC_RESERVOIR", world) == "water", "LOC_RESERVOIR classified as water")
	check(ctrl.sync_biome("LOC_DEBRIS", world) == "cavern", "LOC_DEBRIS classified as cavern")
	check(ctrl.sync_biome("LOC_BREATHTAKING", world) == "volcano", "LOC_BREATHTAKING classified as volcano")

	for biome_key in ["amb_surface", "amb_water", "amb_cavern", "amb_volcano"]:
		var amb := ctrl._get_stream(biome_key)
		check(amb != null and amb is AudioStreamWAV, biome_key + " is AudioStreamWAV")
		check(amb.loop_mode == AudioStreamWAV.LOOP_FORWARD, biome_key + " loops forward")
		check(amb.data.size() >= 16000 * 6 * 2, biome_key + " is multi-second melodic loop")
		var min_win := 1e9
		var max_win := 0.0
		var win_samples := 4000
		var total_samples := amb.data.size() / 2
		for w_start in range(0, total_samples - win_samples, win_samples):
			var energy := 0.0
			for k in win_samples:
				var s := amb.data.decode_s16((w_start + k) * 2)
				energy += absf(float(s))
			energy /= float(win_samples)
			min_win = minf(min_win, energy)
			max_win = maxf(max_win, energy)
		check(max_win > 200.0 and max_win > min_win * 1.15, biome_key + " has dynamic melodic phrasing (not a flat drone)")

	for sfx_name in ["command", "move", "lamp_on", "lamp_off", "treasure", "danger", "combat", "death", "victory"]:
		ctrl.play_sfx(sfx_name)
		check(ctrl.last_sfx == sfx_name, "play_sfx records " + sfx_name)
		var stream := ctrl._get_stream("sfx_" + sfx_name)
		check(stream != null and stream is AudioStreamWAV and stream.data.size() > 64, "valid WAV buffer for " + sfx_name)
	check(ctrl.get_child_count() == 3, "playing SFX never spawns extra nodes")

	# 2. Event observation triggers across GameState transitions
	var state := GameState.new()
	state.reset(world)
	var snap := ctrl.capture_snapshot(state, world)
	state.current_location = "LOC_BUILDING"
	ctrl.observe_turn(snap, state, world)
	check(ctrl.last_sfx == "move", "observe_turn fires move on room change")

	snap = ctrl.capture_snapshot(state, world)
	state.set_state("LAMP", "LAMP_BRIGHT")
	ctrl.observe_turn(snap, state, world)
	check(ctrl.last_sfx == "lamp_on", "observe_turn fires lamp_on")

	snap = ctrl.capture_snapshot(state, world)
	state.set_state("LAMP", "LAMP_DARK")
	ctrl.observe_turn(snap, state, world)
	check(ctrl.last_sfx == "lamp_off", "observe_turn fires lamp_off")

	snap = ctrl.capture_snapshot(state, world)
	state.object_place["NUGGET"] = GameState.CARRIED
	state.found_objects["NUGGET"] = true
	ctrl.observe_turn(snap, state, world)
	check(ctrl.last_sfx == "treasure", "observe_turn fires treasure on pickup")

	snap = ctrl.capture_snapshot(state, world)
	state.object_place["NUGGET"] = "LOC_BUILDING"
	ctrl.observe_turn(snap, state, world)
	check(ctrl.last_sfx == "treasure", "observe_turn fires treasure on deposit")

	snap = ctrl.capture_snapshot(state, world)
	state.dwarves = [{}, {"loc": "LOC_DEBRIS", "oldloc": "LOC_DEBRIS", "seen": 1}]
	state.current_location = "LOC_DEBRIS"
	ctrl.observe_turn(snap, state, world)
	check(ctrl.last_sfx == "danger", "observe_turn fires danger on dwarf encounter")

	snap = ctrl.capture_snapshot(state, world)
	state.dkill += 1
	ctrl.observe_turn(snap, state, world)
	check(ctrl.last_sfx == "combat", "observe_turn fires combat on dwarf kill")

	snap = ctrl.capture_snapshot(state, world)
	state.death_count += 1
	ctrl.observe_turn(snap, state, world)
	check(ctrl.last_sfx == "death", "observe_turn fires death on death_count increment")

	snap = ctrl.capture_snapshot(state, world)
	state.finished = true
	state.bonus = 3
	ctrl.observe_turn(snap, state, world)
	check(ctrl.last_sfx == "victory", "observe_turn fires victory on endgame win")

	# 3. Mute suppression and resume
	var pre_suppressed := ctrl.suppressed_when_muted_count
	ctrl.set_muted(true)
	check(ctrl.muted and not ctrl._ambient_player.playing, "set_muted(true) stops ambient")
	ctrl.play_sfx("treasure")
	check(ctrl.suppressed_when_muted_count == pre_suppressed + 1, "muted state suppresses SFX playback")
	ctrl.toggle_mute()
	check(not ctrl.muted, "toggle_mute() unmutes audio")

	ctrl.free()

	# 4. Integrated main.tscn test: command echo + move SFX + localized mute button
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1280, 720)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)

	var main: Control = load("res://scenes/main.tscn").instantiate()
	viewport.add_child(main)
	await settle()

	check(main.audio != null and not main.audio.muted, "main initializes unmuted AudioController")
	check(main.audio.current_biome == "surface", "main starts in surface biome")
	check(main._btn_audio.text == "Sonido", "audio button shows Spanish label initially")

	main._on_command("E")
	await settle()
	check(main.audio.sfx_history.has("command") and main.audio.sfx_history.has("move"), "command and move SFX fired in main")

	main._btn_audio.pressed.emit()
	await settle()
	check(main.audio.muted and main._btn_audio.text == "Silenciado", "audio button toggles mute in Spanish")
	check(main.terminal.input.has_focus(), "audio button keeps terminal input focused")

	main.toggle_locale()
	await settle()
	check(main._btn_audio.text == "Muted", "audio button updates to Muted in English")
	main._btn_audio.pressed.emit()
	await settle()
	check(not main.audio.muted and main._btn_audio.text == "Audio", "audio button unmutes to Audio in English")

	main.free()
	viewport.free()

	print("test_audio: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
