# Procedural music-reactive day/night & seasonal atmosphere overlay for TitleView (zero text).
class_name TitleAtmosphereOverlay
extends Control

const CANVAS_W := 736.0
const CANVAS_H := 400.0
const HORIZON_Y := 204.0
const DAY_CYCLE_SECONDS := 24.0
const PARTICLE_COUNT := 34

const SEASON_NAMES := ["spring", "summer", "autumn", "winter"]
const DOORWAY_POS := Vector2(471.0, 232.0)
const STREAM_GLINTS := [
	Vector2(562.0, 282.0),
	Vector2(578.0, 316.0),
	Vector2(598.0, 352.0),
	Vector2(622.0, 382.0),
]

var hero_art: Control = null
var audio: AudioController = null

var day_phase: float = 0.30
var season_index: int = 0
var music_low: float = 0.0
var music_high: float = 0.0

var _intro_alpha: float = 0.0
var _time_acc: float = 0.0
var _has_test_energy: bool = false
var _test_low: float = 0.0
var _test_high: float = 0.0
var _stars: Array[Dictionary] = []
var _particles: Array[Dictionary] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	_seed_stars()
	_seed_particles()


func _seed_stars() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 0x51A7BEEF
	var attempts := 0
	while _stars.size() < 22 and attempts < 200:
		attempts += 1
		var sx := rng.randf_range(22.0, CANVAS_W - 22.0)
		var sy := rng.randf_range(14.0, 152.0)
		# Avoid the brick building roof/chimney silhouette
		if sx > 415.0 and sx < 595.0 and sy > 78.0:
			continue
		_stars.append({
			"pos": Vector2(sx, sy),
			"radius": rng.randf_range(0.9, 1.9),
			"phase": rng.randf_range(0.0, TAU),
			"rate": rng.randf_range(1.6, 3.4),
		})


func _seed_particles() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 0xC01055A1
	for i in PARTICLE_COUNT:
		_particles.append({
			"pos": Vector2(rng.randf_range(0.0, CANVAS_W), rng.randf_range(0.0, CANVAS_H)),
			"vx": rng.randf_range(-12.0, -4.0),
			"vy": rng.randf_range(10.0, 26.0),
			"size": rng.randf_range(1.6, 3.4),
			"phase": rng.randf_range(0.0, TAU),
			"tint_idx": i % 3,
		})


func _process(delta: float) -> void:
	_step(delta)


func advance_for_test(delta: float) -> void:
	_step(delta)


func set_music_energy_for_test(low: float, high: float) -> void:
	_has_test_energy = true
	_test_low = clampf(low, 0.0, 1.0)
	_test_high = clampf(high, 0.0, 1.0)


func clear_music_energy_override() -> void:
	_has_test_energy = false


func get_time_of_day() -> String:
	if day_phase < 0.14:
		return "dawn"
	if day_phase < 0.34:
		return "day"
	if day_phase < 0.54:
		return "sunset"
	return "night"


func get_season_name() -> String:
	return SEASON_NAMES[season_index % SEASON_NAMES.size()]


func _step(delta: float) -> void:
	var dt := maxf(0.0, delta)
	_time_acc += dt

	# Fade in smoothly once LOC_START ink drawing has begun
	var art_ready := true
	if hero_art != null and hero_art.get("model") != null:
		var model: Variant = hero_art.get("model")
		if model != null and not bool(model.complete) and float(model.elapsed) < 0.4:
			art_ready = false
	if art_ready:
		_intro_alpha = minf(1.0, _intro_alpha + dt * 1.65)

	day_phase += dt / DAY_CYCLE_SECONDS
	while day_phase >= 1.0:
		day_phase -= 1.0
		season_index = (season_index + 1) % SEASON_NAMES.size()

	var target := Vector2(_test_low, _test_high) if _has_test_energy else (audio.sample_music_bands() if audio != null else Vector2.ZERO)
	var low_rate := 14.0 if target.x > music_low else 4.5
	var high_rate := 14.0 if target.y > music_high else 4.5
	music_low = lerpf(music_low, target.x, minf(1.0, dt * low_rate))
	music_high = lerpf(music_high, target.y, minf(1.0, dt * high_rate))

	_update_particles(dt)
	queue_redraw()


func _update_particles(dt: float) -> void:
	var gust := music_low * 22.0
	for p in _particles:
		var pos: Vector2 = p["pos"]
		var phase: float = p["phase"]
		var vx: float = p["vx"]
		var vy: float = p["vy"]
		if season_index == 1:
			# Summer: gentle rising golden motes / wandering fireflies
			pos.x += (sin(_time_acc * 1.4 + phase) * 14.0 + gust * 0.45) * dt
			pos.y += (-absf(vy) * 0.42 + cos(_time_acc * 1.9 + phase) * 8.0) * dt
		elif season_index == 3:
			# Winter: steady diagonal snowfall swaying with music_low
			pos.x += (vx * 1.25 - gust * 0.85 + sin(_time_acc * 1.8 + phase) * 6.0) * dt
			pos.y += vy * 1.15 * dt
		elif season_index == 2:
			# Autumn: drifting falling leaves
			pos.x += (vx * 1.5 - gust * 0.9 + sin(_time_acc * 2.2 + phase) * 14.0) * dt
			pos.y += vy * 0.92 * dt
		else:
			# Spring: light floating petals & breeze
			pos.x += (absf(vx) * 0.9 + gust * 0.8 + sin(_time_acc * 1.7 + phase) * 10.0) * dt
			pos.y += vy * 0.55 * dt

		if pos.x < -12.0:
			pos.x = CANVAS_W + 10.0
		elif pos.x > CANVAS_W + 12.0:
			pos.x = -10.0
		if pos.y < -12.0:
			pos.y = CANVAS_H + 10.0
		elif pos.y > CANVAS_H + 12.0:
			pos.y = -10.0
		p["pos"] = pos


func _night_factor() -> float:
	if day_phase < 0.14:
		return clampf(1.0 - (day_phase / 0.14), 0.0, 1.0)
	if day_phase < 0.44:
		return 0.0
	if day_phase < 0.56:
		return clampf((day_phase - 0.44) / 0.12, 0.0, 1.0)
	if day_phase < 0.90:
		return 1.0
	return clampf(1.0 - ((day_phase - 0.90) / 0.10), 0.0, 1.0)


func _sunset_factor() -> float:
	if day_phase < 0.14:
		return sin((day_phase / 0.14) * PI) * 0.72
	if day_phase >= 0.34 and day_phase <= 0.54:
		return sin(((day_phase - 0.34) / 0.20) * PI)
	return 0.0


func _draw() -> void:
	if _intro_alpha <= 0.01:
		return
	var scale := minf(size.x / CANVAS_W, size.y / CANVAS_H)
	if scale <= 0.0:
		return
	var draw_size := Vector2(CANVAS_W, CANVAS_H) * scale
	var origin := (size - draw_size) * 0.5
	var canvas_rect := Rect2(origin, draw_size)
	var night := _night_factor()
	var sunset := _sunset_factor()
	var alpha := _intro_alpha

	draw_set_transform(origin, 0.0, Vector2.ONE * scale)

	# 1. Atmospheric lighting wash over the illustration
	var season_tints: Array[Color] = [
		Color(0.84, 0.94, 0.84, 0.05),
		Color(0.98, 0.88, 0.64, 0.06),
		Color(0.90, 0.64, 0.36, 0.10),
		Color(0.76, 0.86, 0.96, 0.11),
	]
	var season_tint: Color = season_tints[season_index]
	season_tint.a *= (1.0 - night * 0.65) * alpha
	if season_tint.a > 0.005:
		draw_rect(Rect2(Vector2.ZERO, Vector2(CANVAS_W, CANVAS_H)), season_tint)

	if sunset > 0.01:
		draw_rect(
			Rect2(Vector2.ZERO, Vector2(CANVAS_W, CANVAS_H)),
			Color(0.90, 0.45, 0.20, 0.22 * sunset * alpha)
		)

	if night > 0.01:
		draw_rect(
			Rect2(Vector2.ZERO, Vector2(CANVAS_W, CANVAS_H)),
			Color(0.075, 0.115, 0.20, 0.40 * night * alpha)
		)

	# 2. Sky-clipped celestial arc (sun and moon rise/set cleanly behind the hills)
	var sky_rect := Rect2(Vector2.ZERO, Vector2(CANVAS_W, HORIZON_Y))
	_draw_celestial_sky(sky_rect, night, sunset, alpha)

	# 3. Subtle winter / dawn mist band along horizon
	var mist_strength := (0.14 if season_index == 3 else 0.0) + (0.09 if day_phase < 0.14 else 0.0)
	if mist_strength > 0.01:
		draw_rect(
			Rect2(Vector2(0.0, 174.0), Vector2(CANVAS_W, 44.0)),
			Color(0.88, 0.92, 0.94, mist_strength * alpha)
		)

	# 4. Warm brass lantern glow at brick building doorway at dusk / night
	var glow_strength := clampf(night * 0.95 + sunset * 0.35, 0.0, 1.0)
	if glow_strength > 0.05:
		var pulse := 1.0 + music_low * 0.22
		draw_circle(DOORWAY_POS, 46.0 * pulse, Color(0.95, 0.72, 0.30, 0.12 * glow_strength * alpha))
		draw_circle(DOORWAY_POS, 26.0 * pulse, Color(0.98, 0.80, 0.40, 0.24 * glow_strength * alpha))
		draw_circle(DOORWAY_POS, 12.0 * pulse, Color(1.0, 0.93, 0.68, 0.46 * glow_strength * alpha))

	# 5. Stream sparkles reactive to music_high
	for i in STREAM_GLINTS.size():
		var gpos: Vector2 = STREAM_GLINTS[i]
		var twinkle := 0.35 + 0.65 * (0.5 + 0.5 * sin(_time_acc * 3.8 + float(i) * 1.7))
		var glint_alpha := (0.18 + music_high * 0.55) * twinkle * (1.0 - night * 0.45) * alpha
		var glint_len := (5.0 + music_high * 7.0) * twinkle
		var glint_col := Color(0.98, 0.95, 0.80, glint_alpha) if night < 0.5 else Color(0.78, 0.88, 0.98, glint_alpha)
		draw_line(gpos - Vector2(glint_len, 0.0), gpos + Vector2(glint_len, 0.0), glint_col, 1.5, true)

	# 6. Seasonal particles (petals, fireflies/motes, autumn leaves, snow)
	_draw_particles(night, alpha)

	# Reset transform and ensure clean clipping boundary
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if canvas_rect.size.x <= 0.0:
		return


func _draw_celestial_sky(sky_rect: Rect2, night: float, sunset: float, alpha: float) -> void:
	# Stars (visible at night, twinkle with music_high)
	if night > 0.12:
		for star in _stars:
			var sp: Vector2 = star["pos"]
			if not sky_rect.has_point(sp):
				continue
			var tw := 0.45 + 0.55 * sin(_time_acc * float(star["rate"]) + float(star["phase"]))
			var s_alpha := clampf(night * (0.35 + tw * 0.45 + music_high * 0.42) * alpha, 0.0, 0.95)
			var sr := float(star["radius"]) * (1.0 + music_high * 0.35)
			draw_circle(sp, sr, Color(0.95, 0.93, 0.84, s_alpha))

	# Sun arc (day_phase in 0.0 .. 0.55)
	if day_phase <= 0.55:
		var u := clampf(day_phase / 0.55, 0.0, 1.0)
		var sun_x := lerpf(92.0, 644.0, u)
		var peak_y := 46.0 if season_index == 1 else (76.0 if season_index == 3 else 56.0)
		var sun_y := 200.0 - sin(u * PI) * (200.0 - peak_y)
		var sun_pos := Vector2(sun_x, sun_y)
		var vis := clampf(sin(u * PI) * 2.2, 0.0, 1.0)
		if sun_pos.y - 42.0 < sky_rect.end.y:
			var halo_scale := 1.0 + music_low * 0.20
			var sun_core := Color(0.96, 0.84, 0.46).lerp(Color(0.94, 0.52, 0.26), sunset)
			var sun_a := vis * alpha
			draw_circle(sun_pos, 34.0 * halo_scale, Color(sun_core.r, sun_core.g, sun_core.b, 0.14 * sun_a))
			draw_circle(sun_pos, 22.0 * halo_scale, Color(sun_core.r, sun_core.g, sun_core.b, 0.26 * sun_a))
			draw_circle(sun_pos, 13.5, Color(sun_core.r, sun_core.g, sun_core.b, 0.92 * sun_a))
			# Solar-Line rays pulsing with music_high
			var ray_inner := 17.0
			var ray_outer := 23.0 + music_high * 11.0
			var ray_col := Color(sun_core.r, sun_core.g, sun_core.b, (0.42 + music_high * 0.40) * sun_a)
			for r_idx in 8:
				var ang := float(r_idx) * (TAU / 8.0) + _time_acc * 0.18
				var dir := Vector2(cos(ang), sin(ang))
				if (sun_pos + dir * ray_outer).y <= HORIZON_Y + 4.0:
					draw_line(sun_pos + dir * ray_inner, sun_pos + dir * ray_outer, ray_col, 1.6, true)

	# Crescent Moon arc (day_phase in 0.50 .. 1.0)
	if day_phase >= 0.50:
		var m := clampf((day_phase - 0.50) / 0.50, 0.0, 1.0)
		var moon_x := lerpf(118.0, 622.0, m)
		var moon_y := 196.0 - sin(m * PI) * 136.0
		var moon_pos := Vector2(moon_x, moon_y)
		var m_vis := clampf(sin(m * PI) * 2.2, 0.0, 1.0) * alpha
		if moon_pos.y < sky_rect.end.y:
			var halo_scale := 1.0 + music_low * 0.16
			draw_circle(moon_pos, 26.0 * halo_scale, Color(0.86, 0.90, 0.98, 0.12 * m_vis))
			draw_circle(moon_pos, 11.5, Color(0.95, 0.92, 0.84, 0.90 * m_vis))
			draw_circle(moon_pos + Vector2(4.5, -2.5), 9.5, Color(0.11, 0.16, 0.26, 0.90 * m_vis))


func _draw_particles(night: float, alpha: float) -> void:
	for p in _particles:
		var pos: Vector2 = p["pos"]
		var sz: float = p["size"]
		var phase: float = p["phase"]
		var tidx: int = p["tint_idx"]
		if season_index == 0:
			# Spring petals
			var spring_cols: Array[Color] = [Color("#f7e8d8"), Color("#ecc6b9"), Color("#dce8cb")]
			var col: Color = spring_cols[tidx]
			col.a = 0.65 * (1.0 - night * 0.4) * alpha
			draw_circle(pos, sz * 0.85, col)
		elif season_index == 1:
			# Summer: golden motes by day, fireflies by night
			if night > 0.35:
				var pulse := 0.45 + 0.55 * sin(_time_acc * 3.4 + phase)
				var fa := clampf(night * (0.45 + pulse * 0.35 + music_high * 0.45) * alpha, 0.0, 1.0)
				draw_circle(pos, sz * (1.4 + music_high * 0.7), Color(0.92, 0.94, 0.52, 0.24 * fa))
				draw_circle(pos, sz * 0.65, Color(0.98, 0.98, 0.74, fa))
			else:
				var ma := (0.28 + music_high * 0.35) * (1.0 - night) * alpha
				draw_circle(pos, sz * 0.7, Color(0.97, 0.87, 0.56, ma))
		elif season_index == 2:
			# Autumn falling leaves
			var autumn_cols: Array[Color] = [Color("#d67e45"), Color("#e0b04f"), Color("#b85a3a")]
			var lcol: Color = autumn_cols[tidx]
			lcol.a = 0.78 * (1.0 - night * 0.35) * alpha
			var ang := _time_acc * 1.6 + phase
			var tip := Vector2(cos(ang), sin(ang)) * (sz * 1.25)
			draw_line(pos - tip, pos + tip, lcol, 2.2, true)
		else:
			# Winter snowfall
			var sa := (0.68 + music_high * 0.22) * alpha
			draw_circle(pos, sz * 0.72, Color(0.93, 0.96, 0.98, sa))
