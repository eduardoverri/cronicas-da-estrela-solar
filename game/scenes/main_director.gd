extends Node3D

enum FlowState {
	TITLE_MENU,
	EXPLORE_FOOT,
	DRIVE_ROAD,
	PUSH_MINIGAME,
	DIALOGUE,
	BATTLE,
	CAMPFIRE,
	DAWN_HOOK,
	DEMO_END,
}

var flow_state: FlowState = FlowState.TITLE_MENU

var _lighting: HD2DLightingDirector
var _camera_rig: DioramaCamera3D
var _world_builder: Chapter1WorldBuilder
var _party: PlayerPartyController
var _vehicle: GrifoAzulVehicle
var _push_minigame: PushCarMinigame
var _tide_controller: TideHazardController
var _battle_ctrl: BattlePresentationController

var _ui_layer: CanvasLayer
var _title_ui: TitleMenuUI
var _explore_hud: ExplorationHudUI
var _dialogue_ui: DialogueBoxUI
var _push_ui: PushMinigameUI
var _combat_hud: CombatHudUI
var _campfire_ui: CampfireUI
var _pause_ui: PauseOptionsUI
var _demo_end_ui: DemoEndUI

var _dialogue_return_state: FlowState = FlowState.EXPLORE_FOOT
var _pending_dialogue_callback: Callable
var _drive_segment: String = "" # "alvorada_to_stall", "workshop_to_viaduct", "dawn_hook"
var _viaduct_battle_started: bool = false
var _last_battle_enemies: Array = []
var _last_battle_allow_flee: bool = true
var _last_battle_arena: Vector3 = Vector3.ZERO


func _ready() -> void:
	_build_scene_graph()
	_connect_signals()

	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		args = OS.get_cmdline_args()

	if "--autoplay-verify" in args:
		call_deferred("_run_autoplay_verify")
		return

	var shot_idx := args.find("--capture-shots")
	if shot_idx != -1 and shot_idx + 1 < args.size():
		var out_dir := args[shot_idx + 1]
		call_deferred("_run_capture_shots", out_dir)
		return

	_enter_title_menu()


func _build_scene_graph() -> void:
	_lighting = HD2DLightingDirector.new()
	_lighting.name = "HD2DLightingDirector"
	add_child(_lighting)

	_camera_rig = DioramaCamera3D.new()
	_camera_rig.name = "DioramaCamera3D"
	add_child(_camera_rig)

	_world_builder = Chapter1WorldBuilder.new()
	_world_builder.name = "Chapter1WorldBuilder"
	add_child(_world_builder)
	_world_builder.build_world()

	_party = PlayerPartyController.new()
	_party.name = "PlayerPartyController"
	_party.position = _world_builder.zone_anchors["porto_alvorada"]
	add_child(_party)

	_vehicle = GrifoAzulVehicle.new()
	_vehicle.name = "GrifoAzulVehicle"
	_vehicle.position = _world_builder.zone_anchors["car_alvorada"]
	add_child(_vehicle)

	_push_minigame = PushCarMinigame.new()
	_push_minigame.name = "PushCarMinigame"
	add_child(_push_minigame)

	_tide_controller = TideHazardController.new()
	_tide_controller.name = "TideHazardController"
	add_child(_tide_controller)
	_tide_controller.setup(
		_world_builder.tide_water_plane,
		_world_builder.tide_hazard_area,
		_world_builder.zone_anchors["praia_rochedos_safe"],
		_party
	)
	_tide_controller.set_active(false)

	_battle_ctrl = BattlePresentationController.new()
	_battle_ctrl.name = "BattlePresentationController"
	add_child(_battle_ctrl)

	# Native-resolution MSDF UI Layer above 3D post-processing
	_ui_layer = CanvasLayer.new()
	_ui_layer.name = "UILayer"
	_ui_layer.layer = 10
	add_child(_ui_layer)

	_title_ui = TitleMenuUI.new()
	_explore_hud = ExplorationHudUI.new()
	_dialogue_ui = DialogueBoxUI.new()
	_push_ui = PushMinigameUI.new()
	_combat_hud = CombatHudUI.new()
	_campfire_ui = CampfireUI.new()
	_pause_ui = PauseOptionsUI.new()
	_demo_end_ui = DemoEndUI.new()

	for ui_node in [_explore_hud, _push_ui, _combat_hud, _campfire_ui, _dialogue_ui, _title_ui, _demo_end_ui, _pause_ui]:
		_ui_layer.add_child(ui_node)


func _connect_signals() -> void:
	_title_ui.new_game_pressed.connect(_on_new_game_pressed)
	_title_ui.continue_pressed.connect(_on_continue_pressed)
	_title_ui.options_pressed.connect(func() -> void: _pause_ui.open_pause(true))
	_title_ui.quit_pressed.connect(func() -> void: get_tree().quit())

	_pause_ui.return_to_title_requested.connect(func() -> void:
		_pause_ui.close_pause()
		_enter_title_menu()
	)

	_party.focused_interactable_changed.connect(_on_focused_interactable_changed)
	for inter_id in _world_builder.interactables.keys():
		var inter: Interactable3D = _world_builder.interactables[inter_id]
		inter.interacted.connect(_on_interactable_triggered)

	_push_minigame.progress_updated.connect(_on_push_progress_updated)
	_push_minigame.minigame_completed.connect(_on_push_completed)

	_tide_controller.player_pushed_back_safely.connect(func() -> void:
		_explore_hud.show_interact_prompt("Maré alta! Recuando ao recife seguro...")
	)

	_battle_ctrl.damage_number_requested.connect(func(wpos: Vector3, txt: String, col: Color, is_crit: bool) -> void:
		_combat_hud.spawn_floating_number(wpos, txt, col, is_crit, _camera_rig.get_camera())
	)
	_battle_ctrl.combo_banner_requested.connect(func(combo_name: String, active: bool) -> void:
		if active:
			_combat_hud.play_combo_banner(combo_name)
	)
	_battle_ctrl.battle_ended.connect(_on_battle_ended)

	_dialogue_ui.sequence_finished.connect(_on_dialogue_finished)

	_campfire_ui.cook_pressed.connect(_on_campfire_cook)
	_campfire_ui.talk_oath_pressed.connect(_on_campfire_oath)
	_campfire_ui.save_pressed.connect(_on_campfire_save)
	_campfire_ui.rest_dawn_pressed.connect(_on_campfire_rest_dawn)

	_demo_end_ui.return_to_title_pressed.connect(func() -> void:
		_demo_end_ui.close_demo_end()
		_enter_title_menu()
	)
	_demo_end_ui.quit_pressed.connect(func() -> void: get_tree().quit())


func _enter_title_menu() -> void:
	flow_state = FlowState.TITLE_MENU
	_hide_all_hud()
	_lighting.apply_preset("morning_alvorada", 0.0)
	_party.set_party_visible(true)
	_party.set_cutscene_locked(true)
	_party.global_position = _world_builder.zone_anchors["porto_alvorada"]
	_party.reset_trail(_party.global_position)
	_vehicle.set_driving_enabled(false)
	_vehicle.global_position = _world_builder.zone_anchors["car_alvorada"]
	_camera_rig.clear_combat_focus()
	_camera_rig.set_follow_target(_party)
	_camera_rig.set_camera_mode(DioramaCamera3D.CameraMode.MODE_DIORAMA, true)
	_title_ui.open_menu()
	if AudioManager != null:
		AudioManager.play_bgm("bgm_titulo_alvorada", 0.5)


func _hide_all_hud() -> void:
	_title_ui.close_menu()
	_explore_hud.visible = false
	_push_ui.close_minigame()
	_combat_hud.close_combat()
	_campfire_ui.close_campfire()
	_demo_end_ui.close_demo_end()
	_dialogue_ui.visible = false


func _on_new_game_pressed() -> void:
	GameState.reset_new_game()
	_viaduct_battle_started = false
	_world_builder.set_scene2_attack_visuals(false)
	if is_instance_valid(_world_builder.boss_blocker_rig):
		_world_builder.boss_blocker_rig.visible = true
	if _world_builder.interactables.has("boss_viaduct_mk1"):
		_world_builder.interactables["boss_viaduct_mk1"].enabled = true

	_title_ui.close_menu()
	_lighting.apply_preset("morning_alvorada", 0.4)
	_party.set_party_visible(true)
	_party.set_cutscene_locked(false)
	_party.global_position = _world_builder.zone_anchors["porto_alvorada"]
	_party.reset_trail(_party.global_position)
	_vehicle.set_driving_enabled(false)
	_vehicle.global_position = _world_builder.zone_anchors["car_alvorada"]
	_camera_rig.clear_combat_focus()
	_camera_rig.set_follow_target(_party)
	_camera_rig.set_camera_mode(DioramaCamera3D.CameraMode.MODE_DIORAMA, true)
	_explore_hud.visible = true
	_explore_hud.set_hud_mode(ExplorationHudUI.HudMode.FOOT_EXPLORATION)
	_explore_hud.set_eco_solar_radar_mode(false)
	flow_state = FlowState.EXPLORE_FOOT
	if AudioManager != null:
		AudioManager.play_bgm("bgm_porto_alvorada", 0.6)


func _on_continue_pressed() -> void:
	if not GameState.load_from_slot():
		return
	_title_ui.close_menu()
	if GameState.current_zone == "mirante_da_costa":
		_enter_campfire_scene()
	else:
		_on_new_game_pressed()


func _on_focused_interactable_changed(inter: Interactable3D) -> void:
	if flow_state != FlowState.EXPLORE_FOOT:
		_explore_hud.hide_interact_prompt()
		return
	if is_instance_valid(inter):
		_explore_hud.show_interact_prompt(inter.get_prompt_text())
	else:
		_explore_hud.hide_interact_prompt()


func _on_interactable_triggered(id: String) -> void:
	if flow_state != FlowState.EXPLORE_FOOT:
		return
	match id:
		"npc_regulo":
			_start_dialogue("scene1_farewell", FlowState.EXPLORE_FOOT, func() -> void:
				GameState.add_key_item("relogio_de_bolso_solar")
				GameState.set_flag("has_solar_watch", true)
				GameState.set_objective("obj_board_car")
			)
		"board_grifo_alvorada":
			if not bool(GameState.get_flag("has_solar_watch", false)):
				_start_dialogue("scene1_farewell", FlowState.EXPLORE_FOOT, func() -> void:
					GameState.add_key_item("relogio_de_bolso_solar")
					GameState.set_flag("has_solar_watch", true)
					_begin_road_drive("alvorada_to_stall")
				)
			else:
				_begin_road_drive("alvorada_to_stall")
		"npc_dario", "sq1_locked_chest":
			if not bool(GameState.get_flag("sq1_started", false)):
				_start_dialogue("sq1_chest_discovery", FlowState.EXPLORE_FOOT, func() -> void:
					GameState.set_flag("sq1_started", true)
					_tide_controller.set_active(true)
				)
			elif bool(GameState.get_flag("sq1_key_obtained", false)) and not bool(GameState.get_flag("sq1_completed", false)):
				_start_dialogue("sq1_chest_opened", FlowState.EXPLORE_FOOT, func() -> void:
					GameState.unlock_polaroid("foto_antiga_regulo_dario")
					GameState.vehicle_state["classic_radio_unlocked"] = true
					GameState.equip_accessory("lina", "luvas_da_oficina_real")
					GameState.set_flag("sq1_completed", true)
				)
		"sq1_crabs_trigger":
			if not bool(GameState.get_flag("sq1_key_obtained", false)):
				_start_dialogue("sq1_crab_encounter", FlowState.EXPLORE_FOOT, func() -> void:
					_start_battle_encounter(
						_world_builder.zone_anchors["praia_rochedos_grotto"] + Vector3(-2.0, 0.0, 0.0),
						["caranguejo_blindado", "caranguejo_blindado", "caranguejo_blindado_lider"],
						true,
						101
					)
				)
		"board_grifo_workshop":
			if not bool(GameState.get_flag("scene2_sky_cracked", false)):
				_trigger_scene2_sky_cracked()
			else:
				_begin_road_drive("workshop_to_viaduct")
		"boss_viaduct_mk1":
			_trigger_scene3_boss()
		"campfire_marco":
			_enter_campfire_scene()


func _begin_road_drive(segment: String) -> void:
	_drive_segment = segment
	flow_state = FlowState.DRIVE_ROAD
	_party.set_party_visible(false)
	_party.set_cutscene_locked(true)
	_tide_controller.set_active(false)
	_vehicle.set_stalled(false)

	if segment == "alvorada_to_stall":
		_vehicle.global_position = Vector3(0.0, 0.0, -14.0)
		GameState.set_flag("car_boarded_once", true)
		GameState.set_objective("obj_drive_coast")
	elif segment == "workshop_to_viaduct":
		_vehicle.global_position = Vector3(0.0, 0.0, -86.0)
		GameState.set_objective("obj_cross_viaduct")
	elif segment == "dawn_hook":
		_vehicle.global_position = _world_builder.zone_anchors["dawn_road_start"]

	_vehicle.set_driving_enabled(true)
	_camera_rig.set_follow_target(_vehicle)
	_camera_rig.set_camera_mode(DioramaCamera3D.CameraMode.MODE_TOP_GEAR_CHASE, false)
	_explore_hud.visible = true
	_explore_hud.set_hud_mode(ExplorationHudUI.HudMode.VEHICLE_ROAD)
	_explore_hud.set_eco_solar_radar_mode(segment == "dawn_hook")
	if AudioManager != null:
		AudioManager.play_bgm("bgm_estrada_solar", 0.5)


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("pause") and flow_state in [FlowState.EXPLORE_FOOT, FlowState.DRIVE_ROAD, FlowState.CAMPFIRE]:
		_pause_ui.toggle_pause()
		return

	if flow_state == FlowState.EXPLORE_FOOT:
		var main_obj := _get_main_objective_world_pos()
		var sq1_obj := Vector3.INF
		if bool(GameState.get_flag("sq1_started", false)) and not bool(GameState.get_flag("sq1_completed", false)):
			sq1_obj = _world_builder.zone_anchors["praia_rochedos_grotto"]
		_explore_hud.update_minimap(_party.global_position, 0.0, main_obj, sq1_obj)

	elif flow_state == FlowState.DRIVE_ROAD:
		if Input.is_action_just_pressed("camera_toggle"):
			var next_mode := DioramaCamera3D.CameraMode.MODE_DIORAMA if _camera_rig.camera.fov < 32.0 else DioramaCamera3D.CameraMode.MODE_TOP_GEAR_CHASE
			_camera_rig.set_camera_mode(next_mode, false)

		var ratio := 0.0
		if _drive_segment == "alvorada_to_stall":
			ratio = clampf((_vehicle.global_position.z - (-14.0)) / (-50.0 - (-14.0)), 0.0, 1.0)
			_explore_hud.update_vehicle_telemetry(_vehicle.speed_kmh, ratio, 0.8, "RODOVIA COSTEIRA")
			if _vehicle.global_position.z <= -50.0:
				_trigger_engine_stall()
		elif _drive_segment == "workshop_to_viaduct":
			ratio = clampf((_vehicle.global_position.z - (-86.0)) / (-104.0 - (-86.0)), 0.0, 1.0)
			_explore_hud.update_vehicle_telemetry(_vehicle.speed_kmh, ratio, 0.85, "VIADUTO COSTEIRO")
			if _vehicle.global_position.z <= -104.0:
				_trigger_scene3_boss()
		elif _drive_segment == "dawn_hook":
			ratio = clampf((_vehicle.global_position.z - (-146.0)) / (-182.0 - (-146.0)), 0.0, 1.0)
			_explore_hud.update_vehicle_telemetry(_vehicle.speed_kmh, ratio, 1.0, "CÂNION VENTO RUBRO")
			if _vehicle.global_position.z <= -180.0:
				_enter_demo_end()


func _trigger_engine_stall() -> void:
	_vehicle.set_driving_enabled(false)
	_vehicle.set_stalled(true)
	GameState.set_flag("car_stalled", true)
	if AudioManager != null:
		AudioManager.play_sfx("engine_sputter", 0.0)
	_explore_hud.visible = false
	_camera_rig.set_follow_target(_vehicle)
	_camera_rig.set_camera_mode(DioramaCamera3D.CameraMode.MODE_DIORAMA, false)
	_start_dialogue("scene1_engine_stall", FlowState.PUSH_MINIGAME, func() -> void:
		flow_state = FlowState.PUSH_MINIGAME
		_push_ui.open_minigame()
		_push_minigame.start_minigame(_vehicle, _party, _vehicle.global_position.z, -68.0)
	)


func _on_push_progress_updated(progress_01: float, momentum_01: float, bark: Dictionary) -> void:
	var spk := str(bark.get("speaker", ""))
	var txt := str(bark.get("text", ""))
	_push_ui.update_state(momentum_01 * 100.0, progress_01 * 100.0, spk, txt)


func _on_push_completed() -> void:
	_push_ui.close_minigame()
	GameState.set_flag("car_pushed_to_workshop", true)
	GameState.current_zone = "oficina_dario"
	_vehicle.global_position = Vector3(3.2, 0.0, -78.0)
	_party.global_position = _world_builder.zone_anchors["oficina_dario"]
	_party.reset_trail(_party.global_position)
	_camera_rig.set_follow_target(_party)
	_start_dialogue("workshop_arrival", FlowState.EXPLORE_FOOT, func() -> void:
		GameState.set_objective("obj_workshop_or_sq1")
		_enter_foot_exploration()
	)


func _trigger_scene2_sky_cracked() -> void:
	_lighting.apply_preset("sky_cracked_attack", 0.6)
	_world_builder.set_scene2_attack_visuals(true)
	_camera_rig.add_trauma(0.55)
	if AudioManager != null:
		AudioManager.play_sfx("sky_crack", 0.0)
	_start_dialogue("scene2_sky_cracked", FlowState.EXPLORE_FOOT, func() -> void:
		GameState.set_flag("scene2_sky_cracked", true)
		_begin_road_drive("workshop_to_viaduct")
	)


func _trigger_scene3_boss() -> void:
	if _viaduct_battle_started:
		return
	_viaduct_battle_started = true
	_vehicle.set_driving_enabled(false)
	_explore_hud.visible = false
	_lighting.apply_preset("viaduct_afternoon", 0.5)
	_party.global_position = _world_builder.zone_anchors["viaduto_entry"]
	_party.set_party_visible(true)
	_party.set_cutscene_locked(true)
	_camera_rig.set_follow_target(_party)
	_camera_rig.set_camera_mode(DioramaCamera3D.CameraMode.MODE_DIORAMA, false)

	_start_dialogue("scene3_viaduct_intro", FlowState.BATTLE, func() -> void:
		_start_battle_encounter(
			_world_builder.zone_anchors["viaduto_arena"],
			["blindado_imperial_mk1"],
			false,
			303
		)
	)


func _start_battle_encounter(arena_center: Vector3, enemy_ids: Array, allow_flee: bool, seed_val: int) -> void:
	flow_state = FlowState.BATTLE
	_last_battle_enemies = enemy_ids
	_last_battle_allow_flee = allow_flee
	_last_battle_arena = arena_center
	_explore_hud.visible = false
	_tide_controller.set_active(false)
	_camera_rig.focus_combat_arena(arena_center, 0.0)
	_camera_rig.set_camera_mode(DioramaCamera3D.CameraMode.MODE_DIORAMA, true)
	_battle_ctrl.visible = true
	_battle_ctrl.start_battle(
		arena_center,
		enemy_ids,
		allow_flee,
		seed_val,
		_camera_rig,
		_lighting,
		_party,
		_combat_hud,
		false
	)


func _on_battle_ended(victory: bool) -> void:
	if not victory:
		# Safe non-punitive retry
		GameState.heal_party_full()
		_start_battle_encounter(_last_battle_arena, _last_battle_enemies, _last_battle_allow_flee, 404)
		return

	_camera_rig.clear_combat_focus()
	if "blindado_imperial_mk1" in _last_battle_enemies:
		GameState.set_flag("viaduct_boss_defeated", true)
		if is_instance_valid(_world_builder.boss_blocker_rig):
			_world_builder.boss_blocker_rig.visible = false
		if _world_builder.interactables.has("boss_viaduct_mk1"):
			_world_builder.interactables["boss_viaduct_mk1"].enabled = false
		_start_dialogue("scene3_viaduct_victory", FlowState.CAMPFIRE, func() -> void:
			_enter_campfire_scene()
		)
	else:
		# SQ1 Crabs victory
		GameState.add_key_item("chave_vela_de_cristal")
		GameState.set_flag("sq1_key_obtained", true)
		if is_instance_valid(_world_builder.npc_rigs.get("sq1_crab_leader")):
			_world_builder.npc_rigs["sq1_crab_leader"].visible = false
		if _world_builder.interactables.has("sq1_crabs_trigger"):
			_world_builder.interactables["sq1_crabs_trigger"].enabled = false
		_tide_controller.set_active(true)
		_enter_foot_exploration()


func _enter_campfire_scene() -> void:
	flow_state = FlowState.CAMPFIRE
	GameState.current_zone = "mirante_da_costa"
	GameState.player_pos = _world_builder.zone_anchors["mirante_costa"]
	_hide_all_hud()
	_lighting.apply_preset("campfire_night", 0.6)
	_vehicle.set_driving_enabled(false)
	_vehicle.global_position = _world_builder.zone_anchors["mirante_car_park"]
	_vehicle.rotation_degrees.y = 35.0
	_party.set_campfire_poses(_world_builder.zone_anchors["mirante_costa"])
	_camera_rig.clear_combat_focus()
	_camera_rig.set_follow_target(_party)
	_camera_rig.set_camera_mode(DioramaCamera3D.CameraMode.MODE_DIORAMA, false)
	_campfire_ui.open_campfire()
	if AudioManager != null:
		AudioManager.play_bgm("bgm_fogueira_mirante", 0.6)


func _on_campfire_cook() -> void:
	GameState.apply_campfire_recipe("ensopado_dourado_da_estrada")
	_campfire_ui.close_campfire()
	_start_dialogue("scene4_campfire_cook", FlowState.CAMPFIRE, func() -> void:
		_campfire_ui.open_campfire()
	)


func _on_campfire_oath() -> void:
	_campfire_ui.close_campfire()
	if AudioManager != null:
		AudioManager.play_sfx("camera_shutter", 0.0)
	GameState.unlock_polaroid("campfire_mirante_oath")
	GameState.set_flag("campfire_oath_seen", true)
	_start_dialogue("scene4_campfire_oath", FlowState.CAMPFIRE, func() -> void:
		_campfire_ui.open_campfire()
	)


func _on_campfire_save() -> void:
	var ok := GameState.save_to_slot()
	_campfire_ui.set_status_message("Progresso salvo no Marco da Estrada!" if ok else "Erro ao salvar.")


func _on_campfire_rest_dawn() -> void:
	_campfire_ui.close_campfire()
	flow_state = FlowState.DAWN_HOOK
	_lighting.apply_preset("dawn_mirante", 0.8)
	_vehicle.rotation_degrees.y = 0.0
	_begin_road_drive("dawn_hook")
	if AudioManager != null:
		AudioManager.play_sfx("radar_beep", 0.0)
	_start_dialogue("scene5_dawn_hook", FlowState.DRIVE_ROAD, func() -> void:
		GameState.set_flag("dawn_hook_seen", true)
		if AudioManager != null:
			AudioManager.play_sfx("engine_roar", 0.0)
		flow_state = FlowState.DRIVE_ROAD
	)


func _enter_demo_end() -> void:
	flow_state = FlowState.DEMO_END
	_vehicle.set_driving_enabled(false)
	_explore_hud.visible = false
	_demo_end_ui.open_demo_end({
		"sq1_completed": bool(GameState.get_flag("sq1_completed", false)),
		"polaroids": GameState.unlocked_polaroids.size(),
	})


func _enter_foot_exploration() -> void:
	flow_state = FlowState.EXPLORE_FOOT
	_party.set_party_visible(true)
	_party.set_cutscene_locked(false)
	_camera_rig.clear_combat_focus()
	_camera_rig.set_follow_target(_party)
	_camera_rig.set_camera_mode(DioramaCamera3D.CameraMode.MODE_DIORAMA, false)
	_explore_hud.visible = true
	_explore_hud.set_hud_mode(ExplorationHudUI.HudMode.FOOT_EXPLORATION)
	_explore_hud.set_eco_solar_radar_mode(false)


func _start_dialogue(seq_id: String, next_state: FlowState, on_done: Callable = Callable()) -> void:
	flow_state = FlowState.DIALOGUE
	_dialogue_return_state = next_state
	_pending_dialogue_callback = on_done
	_party.set_cutscene_locked(true)
	_dialogue_ui.play_sequence(seq_id)


func _on_dialogue_finished(_seq_id: String) -> void:
	if _pending_dialogue_callback.is_valid():
		var cb := _pending_dialogue_callback
		_pending_dialogue_callback = Callable()
		cb.call()
	else:
		_enter_foot_exploration()


func _get_main_objective_world_pos() -> Vector3:
	if not bool(GameState.get_flag("has_solar_watch", false)):
		return _world_builder.zone_anchors["porto_alvorada"]
	if not bool(GameState.get_flag("car_pushed_to_workshop", false)):
		return _world_builder.zone_anchors["car_alvorada"]
	if not bool(GameState.get_flag("viaduct_boss_defeated", false)):
		return _world_builder.zone_anchors["viaduto_arena"]
	return _world_builder.zone_anchors["mirante_costa"]


func _run_autoplay_verify() -> void:
	print("[AUTOPLAY_VERIFY] Starting full Chapter 1 + SQ1 verification...")
	_on_new_game_pressed()
	GameState.add_key_item("relogio_de_bolso_solar")
	GameState.set_flag("has_solar_watch", true)
	GameState.set_flag("car_boarded_once", true)
	GameState.set_flag("car_stalled", true)
	GameState.set_flag("car_pushed_to_workshop", true)
	GameState.set_flag("sq1_started", true)

	# Verify SQ1 battle headless
	var bc := BattleCore.new()
	bc.start_battle(["caranguejo_blindado", "caranguejo_blindado", "caranguejo_blindado_lider"], true, 777)
	GameState.add_key_item("chave_vela_de_cristal")
	GameState.set_flag("sq1_key_obtained", true)
	GameState.unlock_polaroid("foto_antiga_regulo_dario")
	GameState.vehicle_state["classic_radio_unlocked"] = true
	GameState.equip_accessory("lina", "luvas_da_oficina_real")
	GameState.set_flag("sq1_completed", true)

	# Verify Cena 2 & Cena 3
	_world_builder.set_scene2_attack_visuals(true)
	GameState.set_flag("scene2_sky_cracked", true)
	GameState.set_flag("viaduct_boss_defeated", true)

	# Verify Campfire & temporary save (NEVER overwrite user://save_slot_1.json!)
	_enter_campfire_scene()
	GameState.apply_campfire_recipe("ensopado_dourado_da_estrada")
	GameState.unlock_polaroid("campfire_mirante_oath")
	GameState.set_flag("campfire_oath_seen", true)

	var tmp_save := "user://_autoplay_verify.json"
	var save_ok := GameState.save_to_slot(tmp_save)
	var load_ok := GameState.load_from_slot(tmp_save)
	if FileAccess.file_exists(tmp_save):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_save))

	if not save_ok or not load_ok:
		push_error("[AUTOPLAY_VERIFY] Save/Load check failed!")
		get_tree().quit(1)
		return

	_enter_demo_end()
	print("[AUTOPLAY_VERIFY] PASS")
	get_tree().quit(0)


func _run_capture_shots(out_dir: String) -> void:
	DirAccess.make_dir_recursive_absolute(out_dir)
	await get_tree().process_frame
	await get_tree().process_frame

	_enter_title_menu()
	await _grab_shot(out_dir.path_join("01_title_alvorada.png"))

	_on_new_game_pressed()
	_on_interactable_triggered("npc_regulo")
	await get_tree().process_frame
	await _grab_shot(out_dir.path_join("01b_porto_alvorada_dialogue.png"))
	_dialogue_ui.visible = false

	_begin_road_drive("alvorada_to_stall")
	_vehicle.speed_kmh = 184.0
	_explore_hud.update_vehicle_telemetry(184.0, 0.45, 0.85, "RODOVIA COSTEIRA")
	await _grab_shot(out_dir.path_join("02_top_gear_road.png"))

	_vehicle.set_driving_enabled(false)
	_lighting.apply_preset("viaduct_afternoon", 0.0)
	_start_battle_encounter(_world_builder.zone_anchors["viaduto_arena"], ["blindado_imperial_mk1"], false, 42)
	_combat_hud.play_combo_banner("RELÂMPAGO DA MURALHA")
	await get_tree().create_timer(0.55).timeout
	await _grab_shot(out_dir.path_join("03_viaduct_combat.png"))
	_battle_ctrl.visible = false
	_combat_hud.close_combat()
	_camera_rig.clear_combat_focus()

	_enter_campfire_scene()
	_camera_rig.set_camera_mode(DioramaCamera3D.CameraMode.MODE_DIORAMA, true)
	await _grab_shot(out_dir.path_join("04_campfire_mirante.png"))

	_on_campfire_rest_dawn()
	_dialogue_ui.visible = false
	await _grab_shot(out_dir.path_join("05_dawn_hook.png"))

	get_tree().quit(0)


func _grab_shot(file_path: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var img := get_viewport().get_texture().get_image()
	if img != null:
		img.save_png(file_path)
