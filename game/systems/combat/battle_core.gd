class_name BattleCore
extends RefCounted

var scheduler: TurnScheduler = TurnScheduler.new()
var combo_eval: ComboEvaluator = ComboEvaluator.new()
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

var phase: String = "IDLE"
var active_actor_id: String = ""
var allow_flee: bool = true
var turn_count: int = 0
var bram_ramp_cue_triggered: bool = false

var allies: Array[Dictionary] = []
var enemies: Array[Dictionary] = []
var units_by_id: Dictionary = {}

var _combo_defs: Array[Dictionary] = []
var _item_defs: Dictionary = {}
var _local_inventory: Dictionary = {}
var _enemy_ai_step: Dictionary = {}


func start_battle(
	enemy_ids: Array,
	p_allow_flee: bool = true,
	seed_val: int = 12345,
	overrides: Dictionary = {}
) -> Dictionary:
	rng.seed = seed_val
	allow_flee = p_allow_flee
	turn_count = 0
	bram_ramp_cue_triggered = false
	phase = "ACTIVE"
	active_actor_id = ""
	allies.clear()
	enemies.clear()
	units_by_id.clear()
	_enemy_ai_step.clear()
	scheduler.clear()
	combo_eval.reset(int(overrides.get("initial_sync", 35)))

	_load_reference_data(overrides)
	_init_allies(overrides)
	_init_enemies(enemy_ids, overrides)

	_advance_turn()
	return get_state()


func execute_player_action(action: Dictionary) -> Dictionary:
	if phase != "PLAYER_TURN":
		return {"ok": false, "reason": "not_player_turn"}

	var actor_id: String = str(action.get("actor_id", active_actor_id))
	if actor_id != active_actor_id or not units_by_id.has(actor_id):
		return {"ok": false, "reason": "invalid_actor"}

	var actor: Dictionary = units_by_id[actor_id]
	if not bool(actor.get("is_ally", false)) or not bool(actor.get("alive", false)):
		return {"ok": false, "reason": "actor_unavailable"}

	var act_type: String = str(action.get("type", "ATTACK")).to_upper()
	var events: Array[String] = []
	var hits: Array[Dictionary] = []
	var skill_name: String = ""

	if act_type == "FLEE":
		if not allow_flee:
			return {
				"ok": false,
				"flee_blocked": true,
				"reason": "flee_blocked",
				"state": get_state(),
			}
		phase = "FLED"
		return {
			"ok": true,
			"type": "FLEE",
			"actor_id": actor_id,
			"flee_blocked": false,
			"events": ["fled"],
			"state": get_state(),
		}

	actor["is_guarding"] = false

	if act_type == "GUARD":
		actor["is_guarding"] = true
		combo_eval.add_sync(15)
		events.append("guard")
		skill_name = "Defender"

	elif act_type == "ATTACK":
		var target_id: String = _resolve_enemy_target(str(action.get("target_id", "")))
		if target_id.is_empty():
			return {"ok": false, "reason": "no_valid_target"}
		var target: Dictionary = units_by_id[target_id]
		var res: Dictionary = DamageCalculator.calculate_damage(actor, target, 1.0, "PHYSICAL", false, rng, false)
		_apply_damage(target, int(res["damage"]))
		combo_eval.add_sync(18)
		hits.append(_build_hit_entry(target_id, res, false))
		skill_name = "Atacar"

	elif act_type == "SKILL":
		var skill_id: String = str(action.get("skill_id", ""))
		var skill_def: Dictionary = _find_actor_skill(actor, skill_id)
		if skill_def.is_empty():
			return {"ok": false, "reason": "unknown_skill"}
		var mp_cost: int = int(skill_def.get("mpCost", 0))
		if int(actor.get("mp", 0)) < mp_cost:
			return {"ok": false, "reason": "insufficient_mp"}
		actor["mp"] = int(actor["mp"]) - mp_cost
		skill_name = str(skill_def.get("name_pt", skill_id))

		var sk_type: String = str(skill_def.get("type", "DAMAGE"))
		var sk_target_mode: String = str(skill_def.get("target", "ENEMY"))
		if sk_type == "BUFF_GUARD":
			actor["is_guarding"] = true
			actor["def_buff_turns"] = 2
			combo_eval.add_sync(20)
			events.append("guard_buff")
			hits.append({"target_id": actor_id, "heal": 0, "tag": "GUARDA"})
		elif sk_type == "HEAL":
			var heal_amt: int = DamageCalculator.calculate_heal(float(skill_def.get("power", 50)), int(actor.get("mag", 10)), false)
			if sk_target_mode == "ALL_ALLIES":
				for a in allies:
					if bool(a["alive"]):
						_apply_heal(a, heal_amt, false)
						hits.append({"target_id": a["id"], "heal": heal_amt, "tag": ""})
			else:
				var ally_id: String = _resolve_ally_target(str(action.get("target_id", actor_id)), false)
				if not ally_id.is_empty():
					_apply_heal(units_by_id[ally_id], heal_amt, false)
					hits.append({"target_id": ally_id, "heal": heal_amt, "tag": ""})
			combo_eval.add_sync(15)
		else:
			var target_id: String = _resolve_enemy_target(str(action.get("target_id", "")))
			if target_id.is_empty():
				return {"ok": false, "reason": "no_valid_target"}
			var target: Dictionary = units_by_id[target_id]
			var elem: String = str(skill_def.get("element", "PHYSICAL"))
			var is_mag: bool = bool(skill_def.get("isMagic", false))
			var pwr: float = float(skill_def.get("power", 1.2))
			var res: Dictionary = DamageCalculator.calculate_damage(actor, target, pwr, elem, is_mag, rng, false)
			_apply_damage(target, int(res["damage"]))
			var delay: float = float(skill_def.get("ctbDelay", 0.0))
			if delay > 0.0 and bool(target["alive"]):
				scheduler.push_back_target(target_id, delay)
				events.append("ctb_delay")
			combo_eval.add_sync(22)
			hits.append(_build_hit_entry(target_id, res, delay > 0.0))

	elif act_type == "COMBO":
		var combo_id: String = str(action.get("combo_id", "combo_relampago_da_muralha"))
		var combo_def: Dictionary = _find_combo_def(combo_id)
		var check: Dictionary = combo_eval.can_use_combo(combo_def, units_by_id)
		if not bool(check["ok"]):
			return {"ok": false, "reason": str(check["reason"])}
		var target_id: String = _resolve_enemy_target(str(action.get("target_id", "")))
		if target_id.is_empty():
			return {"ok": false, "reason": "no_valid_target"}

		combo_eval.consume_combo_cost(combo_def, units_by_id)
		skill_name = str(combo_def.get("name_pt", combo_id))

		if combo_id == "combo_relampago_da_muralha":
			bram_ramp_cue_triggered = true
			events.append("bram_ramp_cue")

		var target: Dictionary = units_by_id[target_id]
		if bool(combo_def.get("appliesArmorShred", false)):
			target["armor_shredded"] = true
			events.append("armor_shred")

		var combined_actor := _build_combo_attacker(combo_def)
		var mult: float = float(combo_def.get("powerMultiplier", 3.6))
		var elem: String = str(combo_def.get("element", "LIGHTNING"))
		var res: Dictionary = DamageCalculator.calculate_damage(combined_actor, target, mult, elem, false, rng, true)
		_apply_damage(target, int(res["damage"]))
		hits.append(_build_hit_entry(target_id, res, false, bool(combo_def.get("appliesArmorShred", false))))

	elif act_type == "ITEM":
		var item_id: String = str(action.get("item_id", ""))
		var item_def: Dictionary = _item_defs.get(item_id, {})
		if item_def.is_empty() or int(_local_inventory.get(item_id, 0)) <= 0:
			return {"ok": false, "reason": "item_unavailable"}
		_local_inventory[item_id] = int(_local_inventory[item_id]) - 1
		_sync_inventory_consume_to_gamestate(item_id)
		skill_name = str(item_def.get("name_pt", item_id))
		var heal_hp: int = int(item_def.get("healHp", 0))
		var heal_mp: int = int(item_def.get("healMp", 0))
		var can_revive: bool = bool(item_def.get("revive", false))
		if str(item_def.get("target", "ALLY")) == "ALL_ALLIES":
			for a in allies:
				if bool(a["alive"]) or can_revive:
					_apply_heal(a, heal_hp, can_revive, heal_mp)
					hits.append({"target_id": a["id"], "heal": heal_hp, "heal_mp": heal_mp})
		else:
			var ally_id: String = _resolve_ally_target(str(action.get("target_id", actor_id)), can_revive)
			if not ally_id.is_empty():
				_apply_heal(units_by_id[ally_id], heal_hp, can_revive, heal_mp)
				hits.append({"target_id": ally_id, "heal": heal_hp, "heal_mp": heal_mp})
		events.append("item_used")
	else:
		return {"ok": false, "reason": "unknown_action_type"}

	turn_count += 1
	_check_battle_end_or_advance()
	return {
		"ok": true,
		"type": act_type,
		"actor_id": actor_id,
		"skill_name": skill_name,
		"hits": hits,
		"events": events,
		"state": get_state(),
	}


func execute_enemy_turn() -> Dictionary:
	if phase != "ENEMY_TURN":
		return {"ok": false, "reason": "not_enemy_turn"}
	if not units_by_id.has(active_actor_id):
		return {"ok": false, "reason": "invalid_enemy"}

	var enemy: Dictionary = units_by_id[active_actor_id]
	if bool(enemy.get("is_ally", true)) or not bool(enemy.get("alive", false)):
		return {"ok": false, "reason": "enemy_unavailable"}

	var skills: Array = enemy.get("skills", [])
	var step: int = int(_enemy_ai_step.get(active_actor_id, 0))
	var chosen: Dictionary = {}
	if not skills.is_empty():
		chosen = skills[step % skills.size()]
	_enemy_ai_step[active_actor_id] = step + 1

	var hits: Array[Dictionary] = []
	var events: Array[String] = []
	var skill_name: String = str(chosen.get("name_pt", "Ataque"))
	var target_mode: String = str(chosen.get("target", "ALLY"))

	if target_mode == "SELF":
		enemy["atk_boosted"] = true
		events.append("enemy_charge")
		hits.append({"target_id": active_actor_id, "damage": 0, "tag": "PRESSURIZAR"})
	elif target_mode == "ALL_ALLIES":
		var pwr: float = float(chosen.get("power", 0.85))
		var elem: String = str(chosen.get("element", "PHYSICAL"))
		for a in allies:
			if bool(a["alive"]):
				var res: Dictionary = DamageCalculator.calculate_damage(enemy, a, pwr, elem, false, rng, false)
				_apply_damage(a, int(res["damage"]))
				hits.append(_build_hit_entry(str(a["id"]), res, false))
	else:
		var living_allies: Array[Dictionary] = []
		for a in allies:
			if bool(a["alive"]):
				living_allies.append(a)
		if not living_allies.is_empty():
			var idx: int = rng.randi_range(0, living_allies.size() - 1)
			var target: Dictionary = living_allies[idx]
			var pwr: float = float(chosen.get("power", 1.0))
			var elem: String = str(chosen.get("element", "PHYSICAL"))
			var res: Dictionary = DamageCalculator.calculate_damage(enemy, target, pwr, elem, false, rng, false)
			_apply_damage(target, int(res["damage"]))
			hits.append(_build_hit_entry(str(target["id"]), res, false))

	combo_eval.add_sync(12)
	turn_count += 1
	_check_battle_end_or_advance()
	return {
		"ok": true,
		"type": "ENEMY_ACTION",
		"actor_id": active_actor_id,
		"skill_name": skill_name,
		"hits": hits,
		"events": events,
		"state": get_state(),
	}


func get_state() -> Dictionary:
	var timeline: Array[Dictionary] = scheduler.peek_timeline(6)
	var avail_combos: Array[Dictionary] = combo_eval.get_available_combos(_combo_defs, units_by_id)
	return {
		"phase": phase,
		"active_actor_id": active_actor_id,
		"allow_flee": allow_flee,
		"turn_count": turn_count,
		"sync_gauge": combo_eval.sync_gauge,
		"bram_ramp_cue_triggered": bram_ramp_cue_triggered,
		"allies": allies.duplicate(true),
		"enemies": enemies.duplicate(true),
		"timeline": timeline,
		"available_combos": avail_combos,
		"inventory": _local_inventory.duplicate(true),
	}


func _check_battle_end_or_advance() -> void:
	var any_enemy_alive := false
	for e in enemies:
		if bool(e["alive"]):
			any_enemy_alive = true
			break
	if not any_enemy_alive:
		phase = "VICTORY"
		active_actor_id = ""
		_sync_party_to_gamestate()
		return

	var any_ally_alive := false
	for a in allies:
		if bool(a["alive"]):
			any_ally_alive = true
			break
	if not any_ally_alive:
		phase = "DEFEAT"
		active_actor_id = ""
		return

	_advance_turn()


func _advance_turn() -> void:
	var next_id: String = scheduler.advance_to_next()
	active_actor_id = next_id
	if next_id.is_empty():
		phase = "DEFEAT"
		return
	var u: Dictionary = units_by_id[next_id]
	phase = "PLAYER_TURN" if bool(u["is_ally"]) else "ENEMY_TURN"


func _apply_damage(target: Dictionary, dmg: int) -> void:
	var new_hp: int = maxi(0, int(target["hp"]) - dmg)
	target["hp"] = new_hp
	if new_hp == 0:
		target["alive"] = false
		scheduler.set_unit_alive(str(target["id"]), false)


func _apply_heal(target: Dictionary, heal_hp: int, allow_revive: bool, heal_mp: int = 0) -> void:
	if not bool(target["alive"]) and not allow_revive:
		return
	if not bool(target["alive"]) and allow_revive:
		target["alive"] = true
		scheduler.set_unit_alive(str(target["id"]), true)
	if heal_hp > 0:
		target["hp"] = mini(int(target["max_hp"]), int(target["hp"]) + heal_hp)
	if heal_mp > 0:
		target["mp"] = mini(int(target["max_mp"]), int(target["mp"]) + heal_mp)


func _build_hit_entry(target_id: String, res: Dictionary, delayed: bool, shredded: bool = false) -> Dictionary:
	return {
		"target_id": target_id,
		"damage": int(res["damage"]),
		"is_weakness": bool(res["is_weakness"]),
		"is_crit": bool(res["is_crit"]),
		"frontal_blocked": bool(res["frontal_blocked"]),
		"delayed": delayed,
		"armor_shred": shredded,
	}


func _build_combo_attacker(combo_def: Dictionary) -> Dictionary:
	var total_atk: float = 0.0
	var members: Array = combo_def.get("members", [])
	for m_var in members:
		var mid: String = str(m_var)
		if units_by_id.has(mid):
			total_atk += float((units_by_id[mid] as Dictionary).get("atk", 20))
	var scaled_atk: int = maxi(1, int(round(total_atk * 0.65)))
	return {"atk": scaled_atk, "mag": scaled_atk}


func _find_actor_skill(actor: Dictionary, skill_id: String) -> Dictionary:
	for s_var in actor.get("skills", []):
		if s_var is Dictionary and str((s_var as Dictionary).get("id", "")) == skill_id:
			return s_var
	return {}


func _find_combo_def(combo_id: String) -> Dictionary:
	for c in _combo_defs:
		if str(c.get("id", "")) == combo_id:
			return c
	return {}


func _resolve_enemy_target(requested_id: String) -> String:
	if not requested_id.is_empty() and units_by_id.has(requested_id):
		var u: Dictionary = units_by_id[requested_id]
		if not bool(u["is_ally"]) and bool(u["alive"]):
			return requested_id
	for e in enemies:
		if bool(e["alive"]):
			return str(e["id"])
	return ""


func _resolve_ally_target(requested_id: String, allow_ko: bool) -> String:
	if not requested_id.is_empty() and units_by_id.has(requested_id):
		var u: Dictionary = units_by_id[requested_id]
		if bool(u["is_ally"]) and (bool(u["alive"]) or allow_ko):
			return requested_id
	for a in allies:
		if bool(a["alive"]) or allow_ko:
			return str(a["id"])
	return ""


func _load_reference_data(overrides: Dictionary) -> void:
	if overrides.has("combo_defs"):
		_combo_defs = overrides["combo_defs"]
	else:
		var cd_dict: Dictionary = _read_json("res://data/combo_techs.json")
		_combo_defs.clear()
		for c_var in cd_dict.get("combo_techs", []):
			if c_var is Dictionary:
				_combo_defs.append(c_var)

	if overrides.has("item_defs"):
		_item_defs = overrides["item_defs"]
	else:
		var id_dict: Dictionary = _read_json("res://data/items_and_recipes.json")
		_item_defs = id_dict.get("items", {})

	if overrides.has("inventory"):
		_local_inventory = (overrides["inventory"] as Dictionary).duplicate(true)
	else:
		var gs: Node = _get_autoload("GameState")
		if gs != null:
			_local_inventory = (gs.get("inventory") as Dictionary).duplicate(true)
		else:
			_local_inventory = {"tonico_solar": 4, "biscoito_da_estrada": 3, "eter_de_cristal": 3}


func _init_allies(overrides: Dictionary) -> void:
	var char_json: Dictionary = _read_json("res://data/characters.json")
	var chars_dict: Dictionary = char_json.get("characters", {})
	var gs: Node = _get_autoload("GameState")

	for mid in ["kael", "bram", "lina", "teo"]:
		var cdef: Dictionary = chars_dict.get(mid, {})
		var base: Dictionary = cdef.get("baseStats", {})
		var max_hp: int = int(base.get("hp", 150))
		var max_mp: int = int(base.get("mp", 40))
		var hp: int = max_hp
		var mp: int = max_mp
		var atk: int = int(base.get("atk", 20))
		var def_val: int = int(base.get("def", 15))
		var mag: int = int(base.get("mag", 20))
		var spd: int = int(base.get("spd", 20))

		if gs != null and not overrides.get("ignore_gamestate", false):
			max_hp = int(gs.call("get_stat", mid, "max_hp"))
			max_mp = int(gs.call("get_stat", mid, "max_mp"))
			atk = int(gs.call("get_stat", mid, "atk"))
			def_val = int(gs.call("get_stat", mid, "def"))
			mag = int(gs.call("get_stat", mid, "mag"))
			spd = int(gs.call("get_stat", mid, "spd"))
			var pm: Dictionary = gs.get("party_members")
			if pm.has(mid):
				hp = clampi(int((pm[mid] as Dictionary).get("hp", max_hp)), 1, max_hp)
				mp = clampi(int((pm[mid] as Dictionary).get("mp", max_mp)), 0, max_mp)

		var unit := {
			"id": mid,
			"name": str(cdef.get("name", mid.capitalize())),
			"is_ally": true,
			"alive": hp > 0,
			"hp": hp,
			"max_hp": max_hp,
			"mp": mp,
			"max_mp": max_mp,
			"atk": atk,
			"def": def_val,
			"mag": mag,
			"spd": spd,
			"is_guarding": false,
			"skills": cdef.get("skills", []).duplicate(true),
		}
		allies.append(unit)
		units_by_id[mid] = unit
		scheduler.register_unit(mid, spd, true)


func _init_enemies(enemy_ids: Array, _overrides: Dictionary) -> void:
	var en_json: Dictionary = _read_json("res://data/enemies.json")
	var en_dict: Dictionary = en_json.get("enemies", {})
	var counts: Dictionary = {}

	for idx in range(enemy_ids.size()):
		var eid: String = str(enemy_ids[idx])
		var edef: Dictionary = en_dict.get(eid, {})
		var c: int = int(counts.get(eid, 0)) + 1
		counts[eid] = c
		var uid: String = eid if enemy_ids.count(eid) == 1 else "%s_%d" % [eid, c]
		var hp: int = int(edef.get("hp", 120))
		var unit := {
			"id": uid,
			"template_id": eid,
			"name": str(edef.get("name_pt", eid)),
			"name_en": str(edef.get("name_en", eid)),
			"is_ally": false,
			"alive": true,
			"hp": hp,
			"max_hp": hp,
			"atk": int(edef.get("atk", 18)),
			"def": int(edef.get("def", 12)),
			"spd": int(edef.get("spd", 15)),
			"scale": float(edef.get("scale", 1.0)),
			"isBoss": bool(edef.get("isBoss", false)),
			"frontalArmorMitigation": float(edef.get("frontalArmorMitigation", 1.0)),
			"armor_shredded": false,
			"atk_boosted": false,
			"weaknesses": (edef.get("weaknesses", {}) as Dictionary).duplicate(true),
			"skills": (edef.get("skills", []) as Array).duplicate(true),
			"keyItemDrop": str(edef.get("keyItemDrop", "")),
		}
		enemies.append(unit)
		units_by_id[uid] = unit
		scheduler.register_unit(uid, int(unit["spd"]), false)


func _sync_party_to_gamestate() -> void:
	var gs: Node = _get_autoload("GameState")
	if gs == null:
		return
	var pm: Dictionary = gs.get("party_members")
	for a in allies:
		var mid: String = str(a["id"])
		if pm.has(mid):
			var m: Dictionary = pm[mid]
			m["hp"] = maxi(1, int(a["hp"]))
			m["mp"] = int(a["mp"])
	gs.call("consume_battle_food_tick")


func _sync_inventory_consume_to_gamestate(item_id: String) -> void:
	var gs: Node = _get_autoload("GameState")
	if gs != null:
		gs.call("consume_item", item_id, 1)


func _get_autoload(node_name: String) -> Node:
	var ml: MainLoop = Engine.get_main_loop()
	if ml is SceneTree:
		return (ml as SceneTree).root.get_node_or_null(node_name)
	return null


func _read_json(res_path: String) -> Dictionary:
	if not FileAccess.file_exists(res_path):
		return {}
	var f := FileAccess.open(res_path, FileAccess.READ)
	if f == null:
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	return parsed if parsed is Dictionary else {}
