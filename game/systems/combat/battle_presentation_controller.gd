class_name BattlePresentationController
extends Node3D

signal battle_started(enemy_ids: Array)
signal battle_ended(victory: bool)
signal damage_number_requested(world_pos: Vector3, text: String, color: Color, is_crit: bool)
signal combo_banner_requested(combo_name: String, active: bool)
signal bram_ramp_cue_requested

const PARTY_ORDER := ["kael", "bram", "lina", "teo"]

var battle_core: RefCounted
var is_in_battle: bool = false

var _arena_root: Node3D
var _vfx_root: Node3D
var _party_rigs: Dictionary = {}   # id -> Node3D
var _enemy_rigs: Dictionary = {}   # uid -> Node3D
var _party_anchors: Dictionary = {}
var _enemy_anchors: Dictionary = {}

var _camera_rig: Node3D
var _lighting_director: Node3D
var _party_controller: PlayerPartyController
var _combat_hud: Control

var _hitstop_until_usec: int = 0
var _hitstop_prev_scale: float = 1.0
var _awaiting_player_input: bool = false
var _auto_battle_mode: bool = false


func _ready() -> void:
	_arena_root = Node3D.new()
	_arena_root.name = "BattleArenaRoot"
	add_child(_arena_root)

	_vfx_root = Node3D.new()
	_vfx_root.name = "BattleVFXRoot"
	add_child(_vfx_root)


func _exit_tree() -> void:
	_restore_hitstop()


func _process(_delta: float) -> void:
	if _hitstop_until_usec > 0 and Time.get_ticks_usec() >= _hitstop_until_usec:
		_restore_hitstop()


func _get_speed_mult() -> float:
	if GameState != null and bool(GameState.settings.get("combat_turbo", false)):
		return 2.0
	return 1.0


func _scaled_wait(sec: float) -> void:
	var t := maxf(0.02, sec / _get_speed_mult())
	await get_tree().create_timer(t, false, false, true).timeout


func _trigger_hitstop(duration_sec: float, slow_scale: float = 0.06) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var dur := duration_sec / _get_speed_mult()
	if dur <= 0.0:
		return
	if _hitstop_until_usec == 0:
		_hitstop_prev_scale = Engine.time_scale
	_hitstop_until_usec = maxi(_hitstop_until_usec, Time.get_ticks_usec() + ceili(dur * 1_000_000.0))
	Engine.time_scale = minf(Engine.time_scale, slow_scale)


func _restore_hitstop() -> void:
	if _hitstop_until_usec > 0:
		Engine.time_scale = _hitstop_prev_scale
		_hitstop_until_usec = 0


func start_battle(
	arena_center: Vector3,
	enemy_ids: Array,
	allow_flee: bool,
	seed_val: int,
	camera_rig: Node3D,
	lighting_director: Node3D,
	party_controller: PlayerPartyController,
	combat_hud: Control,
	auto_resolve_for_verify: bool = false
) -> void:
	if is_in_battle:
		return
	is_in_battle = true
	_auto_battle_mode = auto_resolve_for_verify
	_camera_rig = camera_rig
	_lighting_director = lighting_director
	_party_controller = party_controller
	_combat_hud = combat_hud

	_clear_arena()
	_arena_root.global_position = arena_center

	# Instantiate decoupled BattleCore
	var core_script: Variant = load("res://systems/combat/battle_core.gd")
	if core_script is GDScript:
		battle_core = (core_script as GDScript).new()
	else:
		push_error("BattlePresentationController: battle_core.gd missing!")
		is_in_battle = false
		battle_ended.emit(true)
		return

	if battle_core.has_method("start_battle"):
		battle_core.start_battle(enemy_ids, allow_flee, seed_val)

	# Hide exploration party and spawn combat rigs on Battle Anchors
	if is_instance_valid(_party_controller):
		_party_controller.set_cutscene_locked(true)
		_party_controller.set_party_visible(false)

	_spawn_party_anchors(arena_center)
	_spawn_enemy_anchors(arena_center)

	# Focus diorama camera on combat arena
	if is_instance_valid(_camera_rig) and _camera_rig.has_method("focus_combat_arena"):
		_camera_rig.focus_combat_arena(arena_center, 0.0)

	# Music stinger
	var is_boss := "blindado_imperial_mk1" in enemy_ids
	if AudioManager != null:
		AudioManager.play_battle_stinger_and_bgm("bgm_chefe_viaduto" if is_boss else "bgm_batalha_costeira")

	# Connect HUD signals safely
	_bind_hud_signals()
	battle_started.emit(enemy_ids)

	await _scaled_wait(0.45)
	if is_instance_valid(_combat_hud) and _combat_hud.has_method("open_combat") and battle_core != null:
		_combat_hud.open_combat(battle_core.get_state())
	_sync_hud_state()
	_advance_battle_loop()


func _clear_arena() -> void:
	for k in _party_rigs.keys():
		if is_instance_valid(_party_rigs[k]):
			_party_rigs[k].queue_free()
	for k in _enemy_rigs.keys():
		if is_instance_valid(_enemy_rigs[k]):
			_enemy_rigs[k].queue_free()
	for c in _vfx_root.get_children():
		c.queue_free()
	_party_rigs.clear()
	_enemy_rigs.clear()
	_party_anchors.clear()
	_enemy_anchors.clear()


func _spawn_party_anchors(center: Vector3) -> void:
	# Match mockup 08: Kael, Bram, Lina, Téo on left/front side facing right
	var offsets := {
		"teo": Vector3(-5.8, 0.0, 0.9),
		"bram": Vector3(-3.6, 0.0, 1.4),
		"lina": Vector3(-4.5, 0.0, -0.6),
		"kael": Vector3(-2.6, 0.0, -0.1),
	}
	for pid in PARTY_ORDER:
		var world_pos: Vector3 = center + (offsets[pid] as Vector3)
		_party_anchors[pid] = world_pos
		var rig := _create_rig(pid, false)
		_arena_root.add_child(rig)
		rig.global_position = world_pos + Vector3(-2.5, 0.0, 0.0)
		_party_rigs[pid] = rig
		if rig.has_method("set_facing"):
			rig.set_facing(Vector2(1.0, 0.0))
		if rig.has_method("play_state"):
			rig.play_state("battle_idle")
		var tw := create_tween()
		tw.tween_property(rig, "global_position", world_pos, 0.40 / _get_speed_mult()) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _spawn_enemy_anchors(center: Vector3) -> void:
	var state: Dictionary = battle_core.get_state() if battle_core.has_method("get_state") else {}
	var enemies: Array = state.get("enemies", [])
	var count := enemies.size()
	var base_offsets := [
		Vector3(3.4, 0.0, 0.0),
		Vector3(4.6, 0.0, -1.7),
		Vector3(4.6, 0.0, 1.7),
	]
	for i in count:
		var e: Dictionary = enemies[i]
		var uid := str(e.get("id", "enemy_%d" % i))
		var eid := str(e.get("template_id", uid))
		var offset: Vector3 = base_offsets[i] if i < base_offsets.size() else Vector3(3.8 + float(i) * 0.8, 0.0, 0.0)
		var world_pos := center + offset
		_enemy_anchors[uid] = world_pos
		var cell_px := 96 if eid == "blindado_imperial_mk1" else 64
		var rig := _create_rig(eid, true, cell_px)
		_arena_root.add_child(rig)
		rig.global_position = world_pos
		var custom_scale := float(e.get("scale", 1.0))
		if custom_scale != 1.0:
			rig.scale = Vector3.ONE * custom_scale
		_enemy_rigs[uid] = rig
		if rig.has_method("set_facing"):
			rig.set_facing(Vector2(-1.0, 0.0))
		if rig.has_method("play_state"):
			rig.play_state("idle")


func _create_rig(entity_id: String, is_enemy: bool, cell_px: int = 64) -> Node3D:
	var rig_path := "res://core/hd2d/hd2d_character_rig.gd"
	if ResourceLoader.exists(rig_path) or FileAccess.file_exists(rig_path):
		var script_res: Variant = load(rig_path)
		if script_res is GDScript:
			var inst: Node3D = (script_res as GDScript).new()
			inst.name = "Rig_" + entity_id
			if inst.has_method("setup"):
				inst.setup(entity_id, cell_px)
			return inst
	var fallback := Node3D.new()
	fallback.name = "Rig_" + entity_id
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(1.6, 2.4, 1.2) if entity_id == "blindado_imperial_mk1" else Vector3(0.7, 1.4, 0.5)
	mi.mesh = box
	mi.position.y = box.size.y * 0.5
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.35, 0.38, 0.44) if is_enemy else Color(0.2, 0.5, 0.9)
	mi.material_override = mat
	fallback.add_child(mi)
	return fallback


func _bind_hud_signals() -> void:
	if not is_instance_valid(_combat_hud):
		return
	var cb := Callable(self, "_on_hud_action_submitted")
	if _combat_hud.has_signal("action_selected") and not _combat_hud.is_connected("action_selected", cb):
		_combat_hud.connect("action_selected", cb)
	elif _combat_hud.has_signal("action_submitted") and not _combat_hud.is_connected("action_submitted", cb):
		_combat_hud.connect("action_submitted", cb)


func _sync_hud_state() -> void:
	if not is_instance_valid(_combat_hud) or battle_core == null:
		return
	var st: Dictionary = battle_core.get_state()
	if _combat_hud.has_method("update_battle_state"):
		_combat_hud.update_battle_state(st)


func _advance_battle_loop() -> void:
	while is_in_battle and battle_core != null:
		var st: Dictionary = battle_core.get_state()
		var phase := str(st.get("phase", "IDLE"))
		if phase == "VICTORY" or phase == "DEFEAT" or phase == "FLED":
			await _handle_battle_outcome(phase)
			return

		var active_id := str(st.get("active_actor_id", ""))
		if phase == "PLAYER_TURN":
			if _auto_battle_mode:
				await _scaled_wait(0.08)
				var auto_cmd := _pick_auto_command(st, active_id)
				var res: Dictionary = battle_core.execute_player_action(auto_cmd)
				await _play_action_result(res)
				_sync_hud_state()
			else:
				_awaiting_player_input = true
				if is_instance_valid(_combat_hud) and _combat_hud.has_method("prompt_player_turn"):
					_combat_hud.prompt_player_turn(active_id, st)
				return
		elif phase == "ENEMY_TURN":
			await _scaled_wait(0.35)
			var res: Dictionary = battle_core.execute_enemy_turn()
			await _play_action_result(res)
			_sync_hud_state()
		else:
			await _scaled_wait(0.1)


func submit_player_action(action_dict: Dictionary) -> void:
	if not _awaiting_player_input or not is_in_battle or battle_core == null:
		return
	_awaiting_player_input = false
	var res: Dictionary = battle_core.execute_player_action(action_dict)
	if not bool(res.get("ok", false)):
		if bool(res.get("flee_blocked", false)):
			var wpos := _arena_root.global_position + Vector3(0.0, 2.2, 0.0)
			damage_number_requested.emit(wpos, "Fuga Bloqueada!", Color(0.94, 0.27, 0.27), false)
		_awaiting_player_input = true
		return
	await _play_action_result(res)
	_sync_hud_state()
	_advance_battle_loop()


func _on_hud_action_submitted(action_dict: Dictionary) -> void:
	submit_player_action(action_dict)


func _pick_auto_command(st: Dictionary, active_id: String) -> Dictionary:
	var enemies: Array = st.get("enemies", [])
	var target_id := ""
	for e in enemies:
		if bool(e.get("alive", false)):
			target_id = str(e.get("id", ""))
			break
	var sync_val := float(st.get("sync_gauge", 0.0))
	if sync_val >= 100.0 and (active_id == "kael" or active_id == "bram"):
		return {"actor_id": active_id, "type": "COMBO", "combo_id": "combo_relampago_da_muralha", "target_id": target_id}
	return {"actor_id": active_id, "type": "ATTACK", "target_id": target_id}


func _play_action_result(res: Dictionary) -> void:
	var act_type := str(res.get("type", ""))
	var actor_id := str(res.get("actor_id", ""))
	var events: Array = res.get("events", [])
	var hits: Array = res.get("hits", [])

	if act_type == "COMBO" or ("bram_ramp_cue" in events):
		var first_target := str(hits[0].get("target_id", "")) if not hits.is_empty() else ""
		await _play_relampago_da_muralha_choreography({"target_uid": first_target})

	var actor_rig := _get_rig(actor_id)
	if is_instance_valid(actor_rig) and actor_rig.has_method("play_state"):
		actor_rig.play_state("attack")
	if AudioManager != null:
		AudioManager.play_sfx("sword_slash" if act_type == "ATTACK" else "skill_cast", 0.05)
	await _scaled_wait(0.20)
	if is_instance_valid(actor_rig) and actor_rig.has_method("play_state"):
		actor_rig.play_state("idle")

	for h in hits:
		if not (h is Dictionary):
			continue
		var target_id := str(h.get("target_id", ""))
		var target_rig := _get_rig(target_id)
		var wpos := target_rig.global_position + Vector3(0.0, 1.5, 0.0) if is_instance_valid(target_rig) else _arena_root.global_position

		if h.has("damage") and int(h["damage"]) > 0:
			var dmg := int(h["damage"])
			var is_crit := bool(h.get("is_crit", false))
			if is_instance_valid(target_rig):
				if target_rig.has_method("trigger_hit_flash"):
					target_rig.trigger_hit_flash()
				if target_rig.has_method("play_state"):
					target_rig.play_state("hurt")
			_spawn_impact_burst(wpos, is_crit)
			_trigger_hitstop(0.09 if is_crit else 0.045)
			if is_instance_valid(_camera_rig) and _camera_rig.has_method("add_trauma"):
				_camera_rig.add_trauma(0.45 if is_crit else 0.22)
			if AudioManager != null:
				AudioManager.play_sfx("hit_heavy" if is_crit else "hit_light", 0.06)
			var col := Color(0.984, 0.749, 0.141) if is_crit else Color(0.95, 0.96, 0.98)
			damage_number_requested.emit(wpos, str(dmg) + ("!" if is_crit else ""), col, is_crit)
		elif h.has("heal") and int(h["heal"]) > 0:
			if AudioManager != null:
				AudioManager.play_sfx("heal_chime")
			damage_number_requested.emit(wpos, "+%d" % int(h["heal"]), Color(0.29, 0.87, 0.50), false)

		var tag := str(h.get("tag", ""))
		if not tag.is_empty():
			damage_number_requested.emit(wpos + Vector3(0.0, 0.6, 0.0), tag, Color(0.22, 0.74, 0.97), true)
		await _scaled_wait(0.14)

	# Hide KO'd enemies
	var st: Dictionary = res.get("state", {})
	for e in st.get("enemies", []):
		if not bool(e.get("alive", true)):
			var erig := _get_rig(str(e.get("id", "")))
			if is_instance_valid(erig) and erig.visible:
				var tw := create_tween()
				tw.tween_property(erig, "scale", Vector3(1.1, 0.05, 1.1), 0.22 / _get_speed_mult())
				tw.tween_callback(func() -> void:
					if is_instance_valid(erig):
						erig.visible = false
				)


func _play_relampago_da_muralha_choreography(ev: Dictionary) -> void:
	var kael_rig := _get_rig("kael")
	var bram_rig := _get_rig("bram")
	var target_uid := str(ev.get("target_uid", ""))
	var target_rig := _get_rig(target_uid)
	var target_pos := target_rig.global_position if is_instance_valid(target_rig) else (_arena_root.global_position + Vector3(3.4, 0.0, 0.0))

	# 1. Battle Dimmer + Sumi-e Banner
	if is_instance_valid(_lighting_director) and _lighting_director.has_method("set_battle_dimmer"):
		_lighting_director.set_battle_dimmer(true)
	combo_banner_requested.emit("RELÂMPAGO DA MURALHA", true)

	if is_instance_valid(_camera_rig) and _camera_rig.has_method("play_combo_camera_cut"):
		_camera_rig.play_combo_camera_cut(bram_rig.global_position if is_instance_valid(bram_rig) else _arena_root.global_position, target_pos)

	# 2. Bram sprints forward & plants Escudo-Martelo Titã as a ramp
	if is_instance_valid(bram_rig):
		var ramp_pos := _arena_root.global_position + Vector3(-0.6, 0.0, 0.0)
		var tw_b := create_tween()
		tw_b.tween_property(bram_rig, "global_position", ramp_pos, 0.24 / _get_speed_mult())
		await tw_b.finished
		if bram_rig.has_method("play_state"):
			bram_rig.play_state("attack")
	if AudioManager != null:
		AudioManager.play_sfx("shield_slam", 0.0)
	if is_instance_valid(_camera_rig) and _camera_rig.has_method("add_trauma"):
		_camera_rig.add_trauma(0.32)
	bram_ramp_cue_requested.emit()
	await _scaled_wait(0.35)

	# 3. Kael runs up the shield ramp, leaps, throws Espada Astral & Passo Relâmpago teleports!
	if is_instance_valid(kael_rig):
		var mid_ramp := _arena_root.global_position + Vector3(-0.4, 1.3, 0.0)
		var apex_pos := target_pos + Vector3(-0.6, 4.2, 0.0)
		var tw_k := create_tween()
		tw_k.tween_property(kael_rig, "global_position", mid_ramp, 0.20 / _get_speed_mult())
		tw_k.tween_property(kael_rig, "global_position", apex_pos, 0.22 / _get_speed_mult()) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		await tw_k.finished
		if AudioManager != null:
			AudioManager.play_sfx("lightning_dash", 0.0)
		_spawn_lightning_bolt(apex_pos, target_pos + Vector3(0.0, 1.0, 0.0))

		# Vertical lightning slash descent!
		if kael_rig.has_method("play_state"):
			kael_rig.play_state("attack")
		var tw_drop := create_tween()
		tw_drop.tween_property(kael_rig, "global_position", target_pos + Vector3(-1.4, 0.0, 0.0), 0.14 / _get_speed_mult()) \
			.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
		await tw_drop.finished

	_trigger_hitstop(0.14, 0.04)
	if is_instance_valid(_camera_rig) and _camera_rig.has_method("add_trauma"):
		_camera_rig.add_trauma(0.88)
	if AudioManager != null:
		AudioManager.play_sfx("combo_thunder", 0.0)
	await _scaled_wait(0.45)

	# 4. Restore anchors and lighting
	combo_banner_requested.emit("", false)
	if is_instance_valid(_lighting_director) and _lighting_director.has_method("set_battle_dimmer"):
		_lighting_director.set_battle_dimmer(false)
	if is_instance_valid(_camera_rig) and _camera_rig.has_method("focus_combat_arena"):
		_camera_rig.focus_combat_arena(_arena_root.global_position, 0.0)

	if is_instance_valid(bram_rig) and _party_anchors.has("bram"):
		var tw1 := create_tween()
		tw1.tween_property(bram_rig, "global_position", _party_anchors["bram"], 0.25 / _get_speed_mult())
	if is_instance_valid(kael_rig) and _party_anchors.has("kael"):
		var tw2 := create_tween()
		tw2.tween_property(kael_rig, "global_position", _party_anchors["kael"], 0.25 / _get_speed_mult())
	await _scaled_wait(0.28)


func _spawn_impact_burst(world_pos: Vector3, is_crit: bool) -> void:
	var mi := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.75 if is_crit else 0.42
	mi.mesh = sph
	mi.global_position = world_pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.98, 0.75, 0.14, 0.85) if is_crit else Color(0.22, 0.74, 0.97, 0.85)
	mat.emission_enabled = true
	mat.emission = mat.albedo_color
	mat.emission_energy_multiplier = 3.0
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mi.material_override = mat
	_vfx_root.add_child(mi)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(mi, "scale", Vector3.ONE * 2.2, 0.22 / _get_speed_mult())
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.22 / _get_speed_mult())
	tw.chain().tween_callback(mi.queue_free)


func _spawn_lightning_bolt(from_pos: Vector3, to_pos: Vector3) -> void:
	var mi := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.14
	cyl.bottom_radius = 0.22
	cyl.height = from_pos.distance_to(to_pos)
	mi.mesh = cyl
	mi.global_position = (from_pos + to_pos) * 0.5
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.98, 0.85, 0.25, 0.95)
	mat.emission_enabled = true
	mat.emission = Color(0.98, 0.75, 0.14)
	mat.emission_energy_multiplier = 4.5
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mi.material_override = mat
	_vfx_root.add_child(mi)
	var tw := create_tween()
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.35 / _get_speed_mult())
	tw.tween_callback(mi.queue_free)


func _get_rig(uid: String) -> Node3D:
	if _party_rigs.has(uid):
		return _party_rigs[uid]
	if _enemy_rigs.has(uid):
		return _enemy_rigs[uid]
	return null


func _handle_battle_outcome(outcome: String) -> void:
	if outcome == "VICTORY" or outcome == "FLED":
		for pid in _party_rigs.keys():
			var rig: Node3D = _party_rigs[pid]
			if is_instance_valid(rig) and rig.has_method("play_state"):
				rig.play_state("victory")
		if AudioManager != null:
			AudioManager.play_sfx("victory_fanfare", 0.0)
		await _scaled_wait(0.85)
		_cleanup_after_battle()
		battle_ended.emit(true)
	else:
		await _scaled_wait(0.6)
		_cleanup_after_battle()
		battle_ended.emit(false)


func _cleanup_after_battle() -> void:
	is_in_battle = false
	_awaiting_player_input = false
	if is_instance_valid(_combat_hud) and _combat_hud.has_method("close_combat"):
		_combat_hud.close_combat()
	_clear_arena()
	if is_instance_valid(_party_controller):
		_party_controller.set_party_visible(true)
		_party_controller.set_cutscene_locked(false)
	if is_instance_valid(_camera_rig):
		if _camera_rig.has_method("set_follow_target") and is_instance_valid(_party_controller):
			_camera_rig.set_follow_target(_party_controller)
		if _camera_rig.has_method("set_camera_mode"):
			_camera_rig.set_camera_mode(0, false)
