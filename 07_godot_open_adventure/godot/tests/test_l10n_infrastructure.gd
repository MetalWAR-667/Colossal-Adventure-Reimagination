# CAR-L10N-001: Modular localization infrastructure, bilingual ES/EN mode,
# Spanish parser normalization/vocabulary, hooks, and placeholder integrity.
extends SceneTree

var checks := 0
var failures := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + label)


func _output_contains(output: Array[String], needle: String) -> bool:
	for line in output:
		if String(line).contains(needle):
			return true
	return false


func _extract_placeholders(text: String) -> Array[String]:
	var found: Array[String] = []
	var i := 0
	while i < text.length():
		if text[i] == "%" and i + 1 < text.length():
			var code := text[i + 1]
			if code in ["d", "s", "S", "V"]:
				found.append("%" + code)
				i += 2
				continue
		elif text[i] == "{":
			var end_idx := text.find("}", i + 1)
			if end_idx != -1:
				found.append(text.substr(i, end_idx - i + 1))
				i = end_idx + 1
				continue
		i += 1
	found.sort()
	return found


func _initialize() -> void:
	print("Running CAR-L10N-001: l10n infrastructure & bilingual parser tests")

	var world := WorldData.load_default()

	# 1. Modular load verification
	check(world.get_locale() == "es", "default locale is es")
	check(not world.ui_text.is_empty(), "ui.json loaded")
	check(not world.ui_text_en.is_empty(), "ui_en.json loaded")
	check(world.l10n_locations.size() >= 164, "164+ location entries loaded")
	check(world.l10n_messages.size() >= 98, "98+ l10n_messages loaded")
	check(world.l10n_objects.size() >= 8, "8+ l10n_objects loaded")
	check(not world.l10n_parser_motions.is_empty(), "parser_es motions loaded")
	check(not world.l10n_parser_actions.is_empty(), "parser_es actions loaded")
	check(world.l10n_object_words_by_id.size() == 69, "all 69 real objects mapped in parser_es.json")

	var legacy_world := WorldData.new()
	check(legacy_world.load_l10n("res://data/l10n_es.json"), "legacy l10n_es.json redirects cleanly")
	check(legacy_world.l10n_locations.size() >= 164, "legacy redirect loads 164+ locations")
	check(legacy_world.l10n_object_words_by_id.size() == 69, "legacy redirect loads 69 objects")

	# 2. Locale switch es <-> en via WorldData & Interpreter
	var interpreter := Interpreter.new(world)
	check(world.describe("LOC_START").contains("casita de ladrillo"), "LOC_START in Spanish when locale=es")
	check(world.message("GRATE_NOWAY").contains("reja"), "GRATE_NOWAY in Spanish when locale=es")
	check(world.object_inventory_label(world.world_object("KEYS")) == "Un manojo de llaves", "KEYS label in Spanish")
	check(world.ui("title") == "La Cueva de la Lámpara de Latón", "ui title in Spanish")
	check(world.ui("subtitle").contains("Capítulos 01 a 11"), "ui subtitle covers full game")
	check(world.class_message(45).contains("principiante"), "CLASS_45 in Spanish")

	var res_en := interpreter.submit("IDIOMA EN")
	check(world.get_locale() == "en", "IDIOMA EN switches locale to en")
	check(_output_contains(res_en, "English"), "IDIOMA EN confirms switch")
	check(world.describe("LOC_START").contains("small brick building"), "LOC_START in English when locale=en")
	check(world.message("GRATE_NOWAY").contains("locked"), "GRATE_NOWAY in English when locale=en")
	check(world.object_inventory_label(world.world_object("KEYS")) == "Set of keys", "KEYS label in English")
	check(world.ui("title") == "The Brass Lantern Cave", "ui title in English")
	check(world.class_message(45).contains("amateur"), "CLASS_45 in English")

	var res_status := interpreter.submit("IDIOMA")
	check(_output_contains(res_status, "EN"), "IDIOMA reports current EN status")

	var res_es := interpreter.submit("IDIOMA ES")
	check(world.get_locale() == "es", "IDIOMA ES switches locale back to es")
	check(_output_contains(res_es, "español"), "IDIOMA ES confirms switch")

	# 3. Structural/system hooks with synthetic overlay + EN bypass
	var hook_world := WorldData.load_default()
	hook_world.l10n_objects["DRAGON"] = {
		"inventory": "*dragón de prueba",
		"descriptions": ["Un dragón verde descansa aquí."],
		"changes": ["¡Has matado al dragón!"],
		"texts": ["Texto de prueba del dragón."],
		"sounds": ["El dragón ruge."]
	}
	hook_world.l10n_objects["BIRD"] = {
		"inventory": "Pajarillo enjaulado",
		"sounds": ["", "", "", "El ave canta: %s"]
	}
	hook_world.l10n_hints["CAVE"] = {
		"question": "¿Intentas entrar en la cueva?",
		"hint": "Busca las llaves en el edificio."
	}
	hook_world.l10n_obituaries = [
		{"query": "¿Quieres que intente resucitarte?", "yes_response": "Adelante..."}
	]
	hook_world.l10n_turn_thresholds["350"] = "350 turnos ya. Pierdes puntos."

	check(hook_world.structural_object_inventory_label("DRAGON") == "*dragón de prueba", "structural inventory hook ES")
	check(hook_world.structural_object_description("DRAGON", "DRAGON_BARS") == "Un dragón verde descansa aquí.", "structural description hook ES")
	check(hook_world.structural_object_change_message("DRAGON", "DRAGON_BARS") == "¡Has matado al dragón!", "structural change hook ES")
	check(hook_world.structural_object_text("DRAGON", "DRAGON_BARS") == "Texto de prueba del dragón.", "structural text hook ES")
	check(hook_world.structural_object_sound("BIRD", 3).replace("%s", "X'ZZZ") == "El ave canta: X'ZZZ", "structural sound hook ES w/ %s")
	check(hook_world.hint_question("CAVE", "EN_Q") == "¿Intentas entrar en la cueva?", "hint_question hook ES")
	check(hook_world.hint_text("CAVE", "EN_H") == "Busca las llaves en el edificio.", "hint_text hook ES")
	check(hook_world.obituary_text(0, "query") == "¿Quieres que intente resucitarte?", "obituary_text hook ES")
	check(hook_world.turn_threshold_message(350, "EN_T") == "350 turnos ya. Pierdes puntos.", "turn_threshold hook ES")

	hook_world.set_locale("en")
	check(hook_world.structural_object_inventory_label("DRAGON") == "*dragon", "structural inventory hook bypasses in EN")
	check(hook_world.hint_question("CAVE", "EN_Q") == "EN_Q", "hint_question bypasses in EN")
	check(hook_world.obituary_text(0, "query").contains("reincarnate"), "obituary_text bypasses in EN")
	check(hook_world.turn_threshold_message(350, "EN_T") == "EN_T", "turn_threshold bypasses in EN")

	# 4. Diacritic normalization & inverted punctuation
	check(CommandParser.stem("lámpara") == "LAMPA", "stem folds lámpara -> LAMPA")
	check(CommandParser.stem("dragón") == "DRAGO", "stem folds dragón -> DRAGO")
	check(CommandParser.stem("cañón") == "CANON", "stem folds cañón -> CANON")
	check(CommandParser.stem("güisqui") == "GUISQ", "stem folds ü -> U")
	var tokens_exclam := interpreter.parser.tokenize("¡Mirar!")
	check(tokens_exclam.size() == 1 and tokens_exclam[0] == "MIRAR", "tokenize strips ¡ and !")
	var tokens_quest := interpreter.parser.tokenize("¿Ayuda?")
	check(tokens_quest.size() == 1 and tokens_quest[0] == "AYUDA", "tokenize strips ¿ and ?")

	# 5. Zero collisions & full 69-object parser coverage
	for k in world.l10n_parser_motions.keys():
		var stem_key := CommandParser.stem(String(k))
		var target := String(world.l10n_parser_motions[k])
		if world.motion_verbs.has(stem_key.to_lower()):
			check(String(world.motion_verbs[stem_key.to_lower()]) == target, "no motion collision for " + stem_key)
		check(not world.action_verbs.has(stem_key.to_lower()), "ES motion does not collide with EN action: " + stem_key)
	for k in world.l10n_parser_actions.keys():
		var stem_key := CommandParser.stem(String(k))
		var target := String(world.l10n_parser_actions[k])
		if world.action_verbs.has(stem_key.to_lower()):
			check(String(world.action_verbs[stem_key.to_lower()]) == target, "no action collision for " + stem_key)
		check(not world.motion_verbs.has(stem_key.to_lower()), "ES action does not collide with EN motion: " + stem_key)

	var cmd_no := interpreter.parser.parse("NO")
	check(cmd_no.is_action() and cmd_no.action == "NO", "NO resolves to ACTION: NO (not NW)")
	var cmd_entra := interpreter.parser.parse("ENTRA")
	check(cmd_entra.is_motion() and cmd_entra.motion == "ENTRANCE", "ENTRA keeps MOTION: ENTRANCE")

	for oid in world.structural_catalog.get_object_ids():
		if oid == "NO_OBJECT":
			continue
		check(world.l10n_object_words_by_id.has(oid), "parser_es has object entry for " + oid)
		var stems: PackedStringArray = world.l10n_object_words_by_id.get(oid, PackedStringArray())
		check(not stems.is_empty(), "parser_es has >=1 word for " + oid)
		if not stems.is_empty():
			var resolved := world.find_object_ids_by_word(stems[0])
			check(resolved.has(oid), "find_object_ids_by_word('%s') includes %s" % [stems[0], oid])

	# 6. Live Spanish gameplay smoke test (CH_01 -> LOC_BELOWGRATE + SÍ/NO + MAPA/LICENCIAS)
	var play := Interpreter.new(WorldData.load_default())
	play.submit("DENTRO")
	check(play.state.current_location == "LOC_BUILDING", "DENTRO enters LOC_BUILDING")
	play.submit("COGER LLAVES")
	play.submit("COGER LÁMPARA")
	check(play.state.is_carried("KEYS") and play.state.is_carried("LAMP"), "COGER LLAVES & LÁMPARA works")
	var inv_out := play.submit("INVENTARIO")
	check(_output_contains(inv_out, "Un manojo de llaves"), "INVENTARIO shows Spanish label")
	play.submit("ENCENDER LÁMPARA")
	check(play.state.state_of("LAMP") == "LAMP_BRIGHT", "ENCENDER LÁMPARA lights lamp")
	play.submit("SALIR")
	play.submit("SUR")
	play.submit("SUR")
	play.submit("SUR")
	check(play.state.current_location == "LOC_GRATE", "SUR x3 reaches LOC_GRATE")
	play.submit("ABRIR REJA")
	check(play.state.state_of("GRATE") == "GRATE_OPEN", "ABRIR REJA opens grate")
	play.submit("BAJAR")
	check(play.state.current_location == "LOC_BELOWGRATE", "BAJAR descends to LOC_BELOWGRATE")

	var map_out := play.submit("MAPA")
	check(_output_contains(map_out, "Mapa"), "MAPA command responds in Spanish")
	var lic_out := play.submit("LICENCIAS")
	check(_output_contains(lic_out, "MIT") and _output_contains(lic_out, "BSD-2-Clause"), "LICENCIAS command responds")

	play.submit("ABANDONAR")
	check(play.state.quit_pending, "ABANDONAR enters quit confirmation")
	play.submit("NO")
	check(not play.state.quit_pending and not play.state.finished, "NO cancels ABANDONAR")
	play.submit("ABANDONAR")
	play.submit("SÍ")
	check(play.state.finished, "SÍ confirms ABANDONAR and ends game")

	# 7. Placeholder integrity check for all currently localized messages
	for msg_id in world.l10n_messages.keys():
		var es_text := String(world.l10n_messages[msg_id])
		var en_text := ""
		if world.messages.has(msg_id):
			en_text = String(world.messages[msg_id])
		elif world.action_messages.has(msg_id):
			en_text = String(world.action_messages[msg_id])
		if en_text.is_empty():
			continue
		var ph_en := _extract_placeholders(en_text)
		var ph_es := _extract_placeholders(es_text)
		check(ph_en == ph_es, "placeholders match for %s (EN=%s ES=%s)" % [msg_id, str(ph_en), str(ph_es)])

	# 8. CAR-L10N-002 strict 100% coverage of system messages, action defaults, hints, obituaries, turn thresholds
	for msg_id in world.messages.keys():
		if String(world.messages[msg_id]).is_empty():
			continue
		check(world.l10n_messages.has(msg_id) and not String(world.l10n_messages[msg_id]).is_empty(), "l10n_messages has " + String(msg_id))
	for act_id in world.action_messages.keys():
		if String(world.action_messages[act_id]).is_empty():
			continue
		check(world.l10n_messages.has(act_id) and not String(world.l10n_messages[act_id]).is_empty(), "l10n_messages has action " + String(act_id))
	for h in Interpreter.HINTS:
		var hname := String(h["name"])
		check(world.l10n_hints.has(hname), "l10n_hints has " + hname)
		if world.l10n_hints.has(hname):
			var entry: Dictionary = world.l10n_hints[hname]
			check(not String(entry.get("question", "")).is_empty(), "hint question non-empty for " + hname)
			check(not String(entry.get("hint", "")).is_empty(), "hint body non-empty for " + hname)
	check(world.l10n_obituaries.size() == 3, "3 Spanish obituaries")
	for i in range(world.l10n_obituaries.size()):
		var ob: Dictionary = world.l10n_obituaries[i]
		check(not String(ob.get("query", "")).is_empty(), "obituary query non-empty #%d" % i)
		check(not String(ob.get("yes_response", "")).is_empty(), "obituary yes_response non-empty #%d" % i)
	for th_key in ["350", "500", "1000", "2500"]:
		check(world.l10n_turn_thresholds.has(th_key) and not String(world.l10n_turn_thresholds[th_key]).is_empty(), "turn_threshold non-empty for " + th_key)

	# 9. Live Spanish interactive dialogues (hints, obituaries, dragon, turn thresholds)
	var hint_play := Interpreter.new(WorldData.load_default())
	hint_play.submit("S")
	hint_play.submit("S")
	hint_play.submit("S")
	hint_play.submit("MIRAR")
	hint_play.submit("MIRAR")
	hint_play.submit("MIRAR")
	var hq := hint_play.submit("MIRAR")
	check(_output_contains(hq, "¿Intentas entrar en la cueva?"), "CAVE hint asks in Spanish")
	var hc := hint_play.submit("SÍ")
	check(_output_contains(hc, "2 puntos"), "CAVE hint cost warns in Spanish")
	var hb := hint_play.submit("SÍ")
	check(_output_contains(hb, "reja es muy sólida"), "CAVE hint body delivered in Spanish")

	var obit_play := Interpreter.new(WorldData.load_default())
	obit_play.state.current_location = "LOC_NECKBROKE"
	obit_play.state.pending_location = "LOC_NECKBROKE"
	obit_play.state.travel_outcome = GameState.TravelOutcome.DEATH_PENDING
	var oq := obit_play._consume_death_pending()
	check(_output_contains(oq, "resucitarte"), "obituary asks in Spanish")
	var oy := obit_play.submit("SÍ")
	check(_output_contains(oy, "humo naranja"), "obituary SÍ responds in Spanish")

	var dragon_play := Interpreter.new(WorldData.load_default())
	for loc_id in ["LOC_SECRET4", "LOC_SECRET5"]:
		dragon_play.world.enable_structural_location(loc_id)
	dragon_play.state.current_location = "LOC_SECRET4"
	dragon_play.state.pending_location = "LOC_SECRET4"
	var dq := dragon_play.submit("ATACAR DRAGÓN")
	check(_output_contains(dq, "manos desnudas"), "ATACAR DRAGÓN asks BARE_HANDS_QUERY in Spanish")
	var dn := dragon_play.submit("NO")
	check(_output_contains(dn, "mala pinta"), "NO declines dragon attack in Spanish")

	var th_play := Interpreter.new(WorldData.load_default())
	th_play.state.turn = 350
	var th_es := th_play.submit("MIRAR")
	check(_output_contains(th_es, "Un mago no necesitaría 350 turnos"), "turn threshold 350 in Spanish")
	th_play.world.set_locale("en")
	th_play.state.turn = 350
	var th_en := th_play.submit("LOOK")
	check(_output_contains(th_en, "350 turns"), "turn threshold 350 switches to English")

	# 10. CAR-L10N-003 strict 100% coverage of all 69 real objects
	for oid in world.structural_catalog.get_object_ids():
		if oid == "NO_OBJECT":
			continue
		check(world.l10n_objects.has(oid), "l10n_objects has " + oid)
		if not world.l10n_objects.has(oid):
			continue
		var data: Dictionary = world.get_structural_object(oid)
		var es_entry: Dictionary = world.l10n_objects[oid]
		if data.get("inventory_label") != null:
			check(not String(es_entry.get("inventory", "")).is_empty(), "inventory label non-empty for " + oid)
		for field in ["descriptions", "changes", "texts", "sounds"]:
			var src_arr: Array = data.get(field, [])
			var has_non_empty := false
			for item in src_arr:
				if not String(item).is_empty():
					has_non_empty = true
					break
			if not has_non_empty:
				continue
			var dst_val: Variant = es_entry.get(field, [])
			check(typeof(dst_val) == TYPE_ARRAY and (dst_val as Array).size() == src_arr.size(), "%s.%s matches source length" % [oid, field])
			if typeof(dst_val) == TYPE_ARRAY and (dst_val as Array).size() == src_arr.size():
				var dst_arr: Array = dst_val
				for idx in range(src_arr.size()):
					var en_s := String(src_arr[idx])
					var es_s := String(dst_arr[idx])
					if en_s.is_empty():
						check(es_s.is_empty(), "%s.%s[%d] preserves empty slot" % [oid, field, idx])
					else:
						check(not es_s.is_empty(), "%s.%s[%d] non-empty in Spanish" % [oid, field, idx])
						check(_extract_placeholders(en_s) == _extract_placeholders(es_s), "%s.%s[%d] placeholders match" % [oid, field, idx])

	# 11. Live Spanish object gameplay checks
	var obj_play := Interpreter.new(WorldData.load_default())
	obj_play.world.enable_structural_location("LOC_COBBLE")
	obj_play.world.enable_structural_location("LOC_DEBRIS")
	obj_play.world.enable_structural_location("LOC_DARKROOM")
	obj_play.state.object_place["LAMP"] = GameState.CARRIED
	obj_play.state.set_state("LAMP", "LAMP_BRIGHT")
	obj_play.state.current_location = "LOC_COBBLE"
	obj_play.state.pending_location = "LOC_COBBLE"
	obj_play.submit("COGER JAULA")
	obj_play.state.current_location = "LOC_DEBRIS"
	obj_play.state.pending_location = "LOC_DEBRIS"
	obj_play.submit("COGER VARA")
	var inv_es := obj_play.submit("INVENTARIO")
	check(_output_contains(inv_es, "Jaula de mimbre") and _output_contains(inv_es, "Vara negra"), "INVENTARIO shows Spanish structural labels")
	obj_play.world.enable_structural_location("LOC_ANTEROOM")
	obj_play.state.current_location = "LOC_ANTEROOM"
	obj_play.state.pending_location = "LOC_ANTEROOM"
	var read_mag := obj_play.submit("LEER REVISTA")
	check(_output_contains(read_mag, "enano") and _output_contains(read_mag, "obra"), "LEER REVISTA returns Spanish text")
	obj_play.world.set_locale("en")
	var inv_en := obj_play.submit("INVENTORY")
	check(_output_contains(inv_en, "Wicker cage") and _output_contains(inv_en, "Black rod"), "INVENTORY switches structural labels to English")

	var bird_play := Interpreter.new(WorldData.load_default())
	bird_play.state.current_location = "LOC_FOREST1"
	bird_play.state.pending_location = "LOC_FOREST1"
	bird_play.state.object_place["BIRD"] = "LOC_FOREST1"
	bird_play.state.set_state("BIRD", "BIRD_FOREST_UNCAGED")
	bird_play.state.blooded = true
	var bird_listen := bird_play.submit("ESCUCHAR")
	check(_output_contains(bird_listen, bird_play.zzword) and _output_contains(bird_listen, "pájaro"), "ESCUCHAR BIRD substitutes zzword in Spanish")

	var tab_play := Interpreter.new(WorldData.load_default())
	tab_play.world.enable_structural_location("LOC_DARKROOM")
	tab_play.state.object_place["LAMP"] = GameState.CARRIED
	tab_play.state.set_state("LAMP", "LAMP_BRIGHT")
	tab_play.state.current_location = "LOC_DARKROOM"
	tab_play.state.pending_location = "LOC_DARKROOM"
	var read_tab := tab_play.submit("LEER TABLILLA")
	check(_output_contains(read_tab, "cuarto oscuro"), "LEER TABLILLA returns Spanish tablet text")

	# 12. CAR-L10N-004 strict coverage of all 80 CH_02..CH_05 locations
	var ch_targets := ["CH_ENTRY", "CH_CENTRAL", "CH_MAZE_ALIKE", "CH_BEDQUILT"]
	var covered_count := 0
	for lid in world.structural_catalog.get_location_ids():
		var data: Dictionary = world.get_structural_location(lid)
		if not ch_targets.has(String(data.get("chapter_id", ""))):
			continue
		covered_count += 1
		check(world.l10n_locations.has(lid), "l10n_locations has " + lid)
		if not world.l10n_locations.has(lid):
			continue
		var l_entry: Dictionary = world.l10n_locations[lid]
		var raw_long: Variant = data.get("long_description")
		var en_long := "" if raw_long == null else String(raw_long)
		var raw_short: Variant = data.get("short_description")
		var en_short := "" if raw_short == null else String(raw_short)
		if not en_long.is_empty():
			check(not String(l_entry.get("desc", "")).is_empty(), lid + " desc non-empty")
			check(world.describe(lid) != en_long, lid + " describe(es) differs from English")
		if not en_short.is_empty():
			check(not String(l_entry.get("short", "")).is_empty(), lid + " short non-empty")
	check(covered_count == 80, "80 CH_02..CH_05 rooms checked")
	check(world.describe("LOC_DEBRIS").contains("XYZZY"), "LOC_DEBRIS preserves XYZZY")
	check(world.describe("LOC_GIANTROOM").contains("FEE FIE FOE FOO"), "LOC_GIANTROOM preserves FEE FIE FOE FOO")
	var alike_1 := world.describe("LOC_ALIKE1")
	for i in range(2, 15):
		check(world.describe("LOC_ALIKE%d" % i) == alike_1, "LOC_ALIKE%d matches LOC_ALIKE1" % i)
	world.set_locale("en")
	check(world.describe_short("LOC_MISTHALL").contains("Hall of Mists"), "LOC_MISTHALL switches to English")
	world.set_locale("es")
	check(world.describe_short("LOC_MISTHALL").contains("Sala de las Nieblas"), "LOC_MISTHALL switches back to Spanish")

	# 13. CAR-L10N-005 strict 100% coverage of all 185 locations
	var total_locs := 0
	for lid in world.structural_catalog.get_location_ids():
		total_locs += 1
		var data: Dictionary = world.get_structural_location(lid)
		var raw_long: Variant = data.get("long_description")
		var en_long := "" if raw_long == null else String(raw_long)
		var raw_short: Variant = data.get("short_description")
		var en_short := "" if raw_short == null else String(raw_short)
		if not en_long.is_empty():
			var es_long := world.describe(lid)
			check(not es_long.is_empty(), lid + " describe(es) non-empty")
			check(es_long != en_long, lid + " describe(es) differs from English")
		if not en_short.is_empty():
			var es_short := world.describe_short(lid)
			check(not es_short.is_empty(), lid + " describe_short(es) non-empty")
			check(es_short != en_short, lid + " describe_short(es) differs from English")
	check(total_locs == 185, "all 185 locations checked")

	var diff_seen: Dictionary = {}
	for i in range(1, 12):
		var d_txt := world.describe("LOC_DIFFERENT%d" % i)
		diff_seen[d_txt] = true
	check(diff_seen.size() == 11, "all 11 LOC_DIFFERENT rooms have unique Spanish descriptions")
	check(world.describe("LOC_WINDOW1").contains("derecha"), "LOC_WINDOW1 preserves derecha orientation")
	check(world.describe("LOC_WINDOW2").contains("izquierda"), "LOC_WINDOW2 preserves izquierda orientation")
	check(world.describe("LOC_Y2").contains("Y2"), "LOC_Y2 preserves Y2")
	check(world.describe("LOC_BREATHTAKING").contains("volcán"), "LOC_BREATHTAKING describes volcán")
	world.set_locale("en")
	check(world.describe("LOC_BREATHTAKING").contains("volcano"), "LOC_BREATHTAKING switches to English")
	check(world.describe_short("LOC_PLOVER").contains("Plover Room"), "LOC_PLOVER switches to English")
	world.set_locale("es")

	# 14. End-to-end Spanish playthrough smoke test (surface -> bird/snake -> XYZZY)
	var sp := Interpreter.new(WorldData.load_default())
	sp.set_seed(20251020)
	sp.state.dflag = -1 # avoid random dwarf ambush in deterministic smoke test
	for cmd in [
		"DENTRO", "COGER LLAVES", "COGER LÁMPARA", "ENCENDER LÁMPARA", "SALIR",
		"SUR", "SUR", "SUR", "ABRIR REJA", "BAJAR",
		"OESTE", "COGER JAULA", "OESTE", "COGER VARA", "OESTE",
		"OESTE", "SOLTAR VARA", "COGER PÁJARO", "COGER VARA",
		"OESTE", "OESTE", "BAJAR", "NORTE", "SOLTAR PÁJARO"
	]:
		sp.submit(cmd)
	check(sp.state.current_location == "LOC_KINGHALL", "Spanish playthrough reaches LOC_KINGHALL")
	check(sp.state.state_of("SNAKE") == "SNAKE_CHASED", "SOLTAR PÁJARO chases SNAKE in Spanish")
	var score_out := sp.submit("PUNTOS")
	check(_output_contains(score_out, "Puntuación"), "PUNTOS reports Spanish score")
	sp.submit("OESTE")
	sp.submit("SUBIR")
	sp.submit("OESTE")
	var xy_out := sp.submit("XYZZY")
	check(sp.state.current_location == "LOC_BUILDING" or sp.state.current_location == "LOC_DEBRIS" or _output_contains(xy_out, "ocurre"), "XYZZY executes cleanly in Spanish")

	print("Checks: %d, Failures: %d" % [checks, failures])
	quit(0 if failures == 0 else 1)
