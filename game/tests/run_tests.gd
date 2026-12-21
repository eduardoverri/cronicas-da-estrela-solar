extends SceneTree

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	await process_frame
	var tests: Array[String] = [
		"test_json_and_scope_lock",
		"test_canonical_dialogues_pt_br",
		"test_modifier_stack_and_food",
		"test_damage_calculator",
		"test_turn_scheduler_ctb",
		"test_combo_evaluator",
		"test_battle_sq1_crabs",
		"test_battle_mk1_boss_and_flee_block",
		"test_save_load_roundtrip",
	]
	for t_name in tests:
		var ok: Variant = call(t_name)
		if ok != true:
			failed += 1
			push_error("FAIL %s: test did not complete cleanly" % t_name)

	print("Results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func assert_true(cond: bool, label: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		push_error("FAIL [%s]: expected true, got false" % label)


func assert_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual == expected:
		passed += 1
	else:
		failed += 1
		push_error("FAIL [%s]: expected '%s', got '%s'" % [label, str(expected), str(actual)])


func test_json_and_scope_lock() -> bool:
	var data_db: Node = root.get_node_or_null("DataDB")
	assert_true(data_db != null and bool(data_db.call("is_loaded")), "DataDB loaded")

	var chars: Array = data_db.call("get_all_characters")
	assert_eq(chars.size(), 4, "4 party characters loaded")

	var kael: Dictionary = data_db.call("get_character", "kael")
	var k_stats: Dictionary = kael.get("baseStats", {})
	assert_eq(int(k_stats.get("hp", 0)), 165, "Kael base HP 165")
	assert_eq(int(k_stats.get("atk", 0)), 28, "Kael base ATK 28")

	var combos: Array = data_db.call("get_all_combo_techs")
	assert_eq(combos.size(), 6, "Exactly 6 combo techs in demo DB")

	var unlocked_count: int = 0
	var alvorada_found: bool = false
	for c_var in combos:
		var c: Dictionary = c_var
		var cid: String = str(c.get("id", ""))
		var cname: String = str(c.get("name_pt", ""))
		if "alvorada" in cid.to_lower() or "alvorada dos quatro caminhos" in cname.to_lower():
			alvorada_found = true
		if bool(c.get("unlocked", false)):
			unlocked_count += 1
			assert_eq(cid, "combo_relampago_da_muralha", "Only Relampago da Muralha unlocked")
		else:
			assert_eq(str(c.get("unlockConditionFlag", "")), "locked_future_chapter", "Future combo locked flag: " + cid)

	assert_eq(unlocked_count, 1, "Exactly 1 unlocked combo")
	assert_true(not alvorada_found, "Alvorada dos Quatro Caminhos strictly excluded")

	var mk1: Dictionary = data_db.call("get_enemy", "blindado_imperial_mk1")
	assert_eq(int(mk1.get("hp", 0)), 660, "MK-I HP 660")
	assert_eq(float(mk1.get("frontalArmorMitigation", 0.0)), 0.45, "MK-I frontalArmorMitigation 0.45")

	var lider: Dictionary = data_db.call("get_enemy", "caranguejo_blindado_lider")
	assert_eq(str(lider.get("keyItemDrop", "")), "chave_vela_de_cristal", "Crab leader drops chave_vela_de_cristal")

	var gs: Node = root.get_node_or_null("GameState")
	assert_true(gs != null, "GameState autoload present")
	var vstate: Dictionary = gs.get("vehicle_state")
	assert_eq(str(vstate.get("mode", "")), "MODO_ESTRADA", "Grifo Azul locked to MODO_ESTRADA")

	data_db.call("set_locale", "en")
	assert_eq(str(data_db.call("tr_ui", "cmd_attack")), "Attack", "UI string EN localization")
	data_db.call("set_locale", "pt_BR")
	assert_eq(str(data_db.call("tr_ui", "cmd_attack")), "Atacar", "UI string PT-BR localization")
	return true


func test_canonical_dialogues_pt_br() -> bool:
	var data_db: Node = root.get_node_or_null("DataDB")
	data_db.call("set_locale", "pt_BR")

	var expected_seqs: Array[String] = [
		"scene1_farewell", "scene1_engine_stall", "scene1_push_barks",
		"workshop_arrival", "sq1_chest_discovery", "sq1_crab_encounter",
		"sq1_chest_opened", "scene2_sky_cracked", "scene3_viaduct_intro",
		"scene3_bram_ramp_cue", "scene3_viaduct_victory", "scene4_campfire_cook",
		"scene4_campfire_oath", "scene5_dawn_hook",
	]
	for seq in expected_seqs:
		var lines: Array = data_db.call("get_dialogue", seq)
		assert_true(lines.size() > 0, "Dialogue sequence non-empty: " + seq)

	var s1: Array = data_db.call("get_dialogue", "scene1_farewell")
	assert_eq(
		str((s1[1] as Dictionary).get("text", "")),
		"A coroa pode esperar, filho. A estrada ensina o que nenhum trono consegue. Cuidem uns dos outros até o Cânion Vento Rubro.",
		"Canonical Regulo farewell line"
	)

	var stall: Array = data_db.call("get_dialogue", "scene1_engine_stall")
	assert_eq(
		str((stall[1] as Dictionary).get("text", "")),
		"Eu avisei que você esqueceu de aquecer a bobina, Alteza Dorminhoca!",
		"Canonical Lina stall line"
	)
	assert_eq(
		str((stall[2] as Dictionary).get("text", "")),
		"Menos bronca e mais braço!",
		"Canonical Bram push line"
	)

	var s2: Array = data_db.call("get_dialogue", "scene2_sky_cracked")
	assert_eq(str((s2[2] as Dictionary).get("text", "")), "Meu pai!", "Canonical Kael sky cracked line")
	assert_eq(
		str((s2[3] as Dictionary).get("text", "")),
		"Kael, não volte! O Chanceler Vesper roubou metade do Coração Solar! Siga para o Cânion Vento Rubro com o relógio... encontre a força dos antigos antes do Império!",
		"Canonical Regulo radio emergency line"
	)

	var s3: Array = data_db.call("get_dialogue", "scene3_viaduct_intro")
	assert_eq(
		str((s3[0] as Dictionary).get("text", "")),
		"Entreguem o príncipe e o Relógio de Bolso Solar, e ninguém se machuca.",
		"Canonical Nyx viaduct line"
	)
	assert_eq(
		str((s3[1] as Dictionary).get("text", "")),
		"Acabei de descobrir a receita para passar por cima dessa lata!",
		"Canonical Teo viaduct line"
	)

	var ramp: Array = data_db.call("get_dialogue", "scene3_bram_ramp_cue")
	assert_eq(str((ramp[0] as Dictionary).get("text", "")), "Agora, Kael! Sobe!", "Canonical Bram ramp cue")

	var oath: Array = data_db.call("get_dialogue", "scene4_campfire_oath")
	assert_eq(
		str((oath[0] as Dictionary).get("text", "")),
		"Seu pai confiou você a nós. Rei nenhum caminha sozinho nesta estrada, irmão. Onde você for, vamos juntos.",
		"Canonical Bram campfire oath"
	)

	var sq1: Array = data_db.call("get_dialogue", "sq1_chest_opened")
	assert_eq(
		str((sq1[2] as Dictionary).get("text", "")),
		"Seu pai apertou cada parafuso comigo. Ele dizia que nenhum príncipe aprende a amar Solária trancado num salão.",
		"Canonical Dario SQ1 line"
	)
	return true


func test_modifier_stack_and_food() -> bool:
	var gs: Node = root.get_node_or_null("GameState")
	gs.call("reset_new_game")

	var base_mag: int = int(gs.call("get_stat", "lina", "mag"))
	var base_atk: int = int(gs.call("get_stat", "lina", "atk"))
	assert_eq(base_mag, 30, "Lina base MAG 30")
	assert_eq(base_atk, 18, "Lina base ATK 18")

	gs.call("equip_accessory", "lina", "luvas_da_oficina_real")
	assert_eq(int(gs.call("get_stat", "lina", "mag")), 36, "Lina MAG 36 with Royal Workshop Gloves")
	assert_eq(int(gs.call("get_stat", "lina", "atk")), 21, "Lina ATK 21 with Royal Workshop Gloves")

	gs.call("unequip_accessory", "lina")
	assert_eq(int(gs.call("get_stat", "lina", "mag")), 30, "Lina MAG returns to 30 after unequip")
	assert_eq(int(gs.call("get_stat", "lina", "atk")), 18, "Lina ATK returns to 18 after unequip")

	var base_kael_hp: int = int(gs.call("get_stat", "kael", "max_hp"))
	var base_bram_def: int = int(gs.call("get_stat", "bram", "def"))
	gs.call("apply_campfire_recipe", "ensopado_dourado_da_estrada")
	assert_eq(int(gs.call("get_stat", "kael", "max_hp")), base_kael_hp + 25, "Food buff +25 Max HP")
	assert_true(int(gs.call("get_stat", "bram", "def")) > base_bram_def, "Food buff +15% DEF")

	for _i in range(5):
		gs.call("consume_battle_food_tick")
	assert_eq(int(gs.call("get_stat", "kael", "max_hp")), base_kael_hp, "Food buff expires after 5 battles")
	return true


func test_damage_calculator() -> bool:
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var attacker := {"atk": 28, "mag": 30}
	var mk1_armored := {
		"def": 24,
		"frontalArmorMitigation": 0.45,
		"armor_shredded": false,
		"weaknesses": {"LIGHTNING": 1.45},
	}
	var mk1_shredded := {
		"def": 24,
		"frontalArmorMitigation": 0.45,
		"armor_shredded": true,
		"weaknesses": {"LIGHTNING": 1.45},
	}
	var r1: Dictionary = DamageCalculator.calculate_damage(attacker, mk1_armored, 1.0, "PHYSICAL", false, rng, false)
	var r2: Dictionary = DamageCalculator.calculate_damage(attacker, mk1_shredded, 1.0, "LIGHTNING", false, rng, false)
	assert_true(bool(r1["frontal_blocked"]), "MK-I frontal armor blocks normal hit")
	assert_true(bool(r2["is_weakness"]), "MK-I LIGHTNING weakness detected")
	assert_true(int(r2["damage"]) > int(r1["damage"]) * 2, "Shredded + Lightning deals much higher damage")
	return true


func test_turn_scheduler_ctb() -> bool:
	var sched := TurnScheduler.new()
	sched.register_unit("kael", 22, true)
	sched.register_unit("bram", 15, true)
	sched.register_unit("teo", 26, true)
	sched.register_unit("crab", 14, false)

	var av_before: float = sched.get_unit_av("crab")
	var preview: Array[Dictionary] = sched.peek_timeline(4, "teo", 0.0, "crab", 30.0)
	assert_eq(preview.size(), 4, "CTB preview returns 4 entries")
	assert_eq(str(preview[0]["id"]), "teo", "Fastest unit Teo acts first")
	assert_eq(sched.get_unit_av("crab"), av_before, "peek_timeline does not mutate scheduler state")

	var first: String = sched.advance_to_next()
	assert_eq(first, "teo", "advance_to_next returns teo")
	var crab_av_pre_delay: float = sched.get_unit_av("crab")
	sched.push_back_target("crab", 25.0)
	assert_true(sched.get_unit_av("crab") > crab_av_pre_delay, "push_back_target increases enemy AV")
	return true


func test_combo_evaluator() -> bool:
	var ce := ComboEvaluator.new()
	ce.reset(50)
	ce.add_sync(80)
	assert_eq(ce.sync_gauge, 100, "Sync gauge clamps at 100")

	var units := {
		"kael": {"alive": true, "mp": 20},
		"bram": {"alive": true, "mp": 20},
	}
	var data_db: Node = root.get_node_or_null("DataDB")
	var relampago: Dictionary = data_db.call("get_combo_tech", "combo_relampago_da_muralha")
	var locked_combo: Dictionary = data_db.call("get_combo_tech", "combo_turbilhao_gourmet")

	var check_ok: Dictionary = ce.can_use_combo(relampago, units)
	assert_true(bool(check_ok["ok"]), "Relampago da Muralha usable at 100 sync")
	var check_locked: Dictionary = ce.can_use_combo(locked_combo, units)
	assert_true(not bool(check_locked["ok"]), "Locked future combo rejected")
	return true


func test_battle_sq1_crabs() -> bool:
	var gs: Node = root.get_node_or_null("GameState")
	gs.call("reset_new_game")

	var bc := BattleCore.new()
	var st: Dictionary = bc.start_battle(
		["caranguejo_blindado", "caranguejo_blindado", "caranguejo_blindado_lider"],
		true,
		101
	)
	assert_eq(int((st["enemies"] as Array).size()), 3, "SQ1 spawns 3 crabs")

	var safety: int = 0
	while str(bc.phase) in ["PLAYER_TURN", "ENEMY_TURN"] and safety < 80:
		safety += 1
		if bc.phase == "PLAYER_TURN":
			var aid: String = bc.active_actor_id
			if aid == "teo":
				bc.execute_player_action({"type": "SKILL", "skill_id": "rajada_pendulo"})
			elif aid == "kael":
				bc.execute_player_action({"type": "SKILL", "skill_id": "passo_relampago"})
			elif aid == "lina":
				bc.execute_player_action({"type": "SKILL", "skill_id": "feixe_eletrico"})
			else:
				bc.execute_player_action({"type": "ATTACK"})
		else:
			bc.execute_enemy_turn()

	assert_eq(bc.phase, "VICTORY", "SQ1 crab battle ends in VICTORY")
	return true


func test_battle_mk1_boss_and_flee_block() -> bool:
	var gs: Node = root.get_node_or_null("GameState")
	gs.call("reset_new_game")

	var bc := BattleCore.new()
	bc.start_battle(["blindado_imperial_mk1"], false, 2026)

	var flee_res: Dictionary = bc.execute_player_action({"type": "FLEE"})
	assert_true(not bool(flee_res["ok"]) and bool(flee_res.get("flee_blocked", false)), "Flee is blocked in MK-I boss battle")
	assert_eq(bc.phase, "PLAYER_TURN", "Blocked flee does not consume turn")

	var safety: int = 0
	var used_combo := false
	while str(bc.phase) in ["PLAYER_TURN", "ENEMY_TURN"] and safety < 100:
		safety += 1
		if bc.phase == "PLAYER_TURN":
			var state: Dictionary = bc.get_state()
			var combos: Array = state.get("available_combos", [])
			var can_combo := false
			for c_var in combos:
				var c: Dictionary = c_var
				if str(c.get("id", "")) == "combo_relampago_da_muralha" and bool(c.get("can_use", false)):
					can_combo = true
					break
			if can_combo and not used_combo:
				var cres: Dictionary = bc.execute_player_action({
					"type": "COMBO",
					"combo_id": "combo_relampago_da_muralha",
					"target_id": "blindado_imperial_mk1",
				})
				used_combo = true
				assert_true("bram_ramp_cue" in cres.get("events", []), "Relampago da Muralha emits bram_ramp_cue")
				assert_true("armor_shred" in cres.get("events", []), "Relampago da Muralha emits armor_shred")
			else:
				var aid: String = bc.active_actor_id
				if aid == "kael":
					bc.execute_player_action({"type": "SKILL", "skill_id": "passo_relampago"})
				elif aid == "lina":
					bc.execute_player_action({"type": "SKILL", "skill_id": "feixe_eletrico"})
				elif aid == "teo":
					bc.execute_player_action({"type": "SKILL", "skill_id": "rajada_pendulo"})
				else:
					bc.execute_player_action({"type": "ATTACK"})
		else:
			bc.execute_enemy_turn()

	assert_true(used_combo, "Relampago da Muralha executed during MK-I boss fight")
	assert_true(bc.bram_ramp_cue_triggered, "bram_ramp_cue_triggered recorded on BattleCore")
	assert_eq(bc.phase, "VICTORY", "MK-I boss battle ends in VICTORY")
	return true


func test_save_load_roundtrip() -> bool:
	var gs: Node = root.get_node_or_null("GameState")
	gs.call("reset_new_game")
	gs.call("set_flag", "sq1_completed", true)
	gs.call("add_key_item", "relogio_de_bolso_solar")
	gs.call("unlock_polaroid", "campfire_mirante_oath")

	var tmp_save := "user://_test_save_tmp.json"
	var saved: bool = bool(gs.call("save_to_slot", tmp_save))
	assert_true(saved, "Save to temporary slot succeeded")

	gs.call("reset_new_game")
	assert_true(not bool(gs.call("get_flag", "sq1_completed")), "Flag cleared after reset")

	var loaded: bool = bool(gs.call("load_from_slot", tmp_save))
	assert_true(loaded, "Load from temporary slot succeeded")
	assert_true(bool(gs.call("get_flag", "sq1_completed")), "Flag restored after load")
	assert_true(bool(gs.call("has_key_item", "relogio_de_bolso_solar")), "Key item restored after load")

	DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_save))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_save + ".tmp"))
	return true
