class_name CombatHudUI
extends Control

signal action_selected(action_data: Dictionary)
signal turbo_toggled(enabled: bool)
signal target_hovered(target_id: String)

const POOL_SIZE := 24

class _PocketWatchGauge extends Control:
	var sync_value: float = 0.0
	var pulse_time: float = 0.0

	func _draw() -> void:
		var center := Vector2(size.x * 0.5, size.y * 0.5)
		var r := minf(size.x, size.y) * 0.43
		draw_circle(center, r, Color(0.059, 0.090, 0.165, 0.90))
		var ready := sync_value >= 100.0
		var ring_col := UIThemeBuilder.TEXT_GOLD if ready else UIThemeBuilder.BORDER_GOLD
		draw_arc(center, r, 0.0, TAU, 48, ring_col, 3.0)
		# Top crown of pocket watch
		draw_circle(center + Vector2(0, -r - 5.0), 5.0, ring_col)

		var ratio := clampf(sync_value / 100.0, 0.0, 1.0)
		var start_a := -PI * 0.5
		var end_a := start_a + TAU * ratio
		draw_arc(center, r - 6.0, start_a, end_a, 40, UIThemeBuilder.BORDER_CYAN if not ready else UIThemeBuilder.TEXT_GOLD, 6.0)

		var hand := Vector2(cos(end_a), sin(end_a))
		draw_line(center, center + hand * (r - 12.0), UIThemeBuilder.TEXT_LIGHT, 2.0)
		draw_circle(center, 4.0, ring_col)


var _ctb_container: HBoxContainer
var _combo_banner: PanelContainer
var _combo_label: Label
var _turbo_btn: Button
var _party_cards: Dictionary = {}
var _sync_gauge: _PocketWatchGauge
var _sync_label: Label
var _turn_actor_label: Label

var _main_cmd_vbox: VBoxContainer
var _sub_menu_vbox: VBoxContainer
var _target_vbox: VBoxContainer
var _quickbar_hbox: HBoxContainer

var _btn_attack: Button
var _btn_skills: Button
var _btn_combo: Button
var _btn_defend: Button
var _btn_items: Button
var _btn_flee: Button

var _float_pool: Array[Dictionary] = []
var _current_actor_id: String = ""
var _current_state: Dictionary = {}
var _pending_action: Dictionary = {}
var _turbo_enabled: bool = false
var _combo_tween: Tween


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_build_ui()
	_build_float_pool()
	_apply_theme_and_locale()
	if DataDB != null:
		DataDB.locale_changed.connect(func(_l: String) -> void: _apply_theme_and_locale())
	if GameState != null:
		GameState.settings_changed.connect(_apply_theme_and_locale)


func _build_ui() -> void:
	# Top CTB Turn Order Bar + Turbo button
	var top_bar := HBoxContainer.new()
	top_bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_left = 24
	top_bar.offset_right = -24
	top_bar.offset_top = 14
	top_bar.offset_bottom = 66
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_bar.add_theme_constant_override("separation", 12)
	add_child(top_bar)

	var ctb_panel := PanelContainer.new()
	ctb_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ctb_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_bar.add_child(ctb_panel)

	_ctb_container = HBoxContainer.new()
	_ctb_container.add_theme_constant_override("separation", 8)
	_ctb_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ctb_panel.add_child(_ctb_container)

	_turbo_btn = Button.new()
	_turbo_btn.custom_minimum_size = Vector2(140, 42)
	_turbo_btn.pressed.connect(func() -> void:
		set_turbo(not _turbo_enabled)
	)
	top_bar.add_child(_turbo_btn)

	# Sumi-e Combo Banner (Mockup 08)
	_combo_banner = PanelContainer.new()
	_combo_banner.visible = false
	_combo_banner.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_combo_banner.offset_left = -260
	_combo_banner.offset_right = 260
	_combo_banner.offset_top = 76
	_combo_banner.offset_bottom = 132
	_combo_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_combo_banner.add_theme_stylebox_override(
		"panel",
		UIThemeBuilder.build_holo_panel_style(UIThemeBuilder.TEXT_GOLD, Color(0.03, 0.04, 0.07, 0.94), 4, 3)
	)
	add_child(_combo_banner)

	_combo_label = Label.new()
	_combo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_combo_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_combo_label.add_theme_color_override("font_color", UIThemeBuilder.TEXT_GOLD)
	_combo_banner.add_child(_combo_label)

	# Bottom HUD Row (Mockup 08)
	var bottom_anchor := HBoxContainer.new()
	bottom_anchor.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom_anchor.offset_left = 18
	bottom_anchor.offset_right = -18
	bottom_anchor.offset_top = -178
	bottom_anchor.offset_bottom = -14
	bottom_anchor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_anchor.add_theme_constant_override("separation", 12)
	add_child(bottom_anchor)

	# 4 Horizontal Party Cards (bottom-left / center)
	var cards_hbox := HBoxContainer.new()
	cards_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards_hbox.size_flags_vertical = Control.SIZE_SHRINK_END
	cards_hbox.add_theme_constant_override("separation", 8)
	cards_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_anchor.add_child(cards_hbox)

	for mid in ["kael", "bram", "lina", "teo"]:
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(120, 86)
		cards_hbox.add_child(card)

		var chbox := HBoxContainer.new()
		chbox.add_theme_constant_override("separation", 6)
		card.add_child(chbox)

		var port := TextureRect.new()
		port.custom_minimum_size = Vector2(38, 48)
		port.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		port.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		port.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		port.texture = UIThemeBuilder.load_portrait(mid, "determined")
		chbox.add_child(port)

		var cvbox := VBoxContainer.new()
		cvbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cvbox.add_theme_constant_override("separation", 2)
		chbox.add_child(cvbox)

		var nl := Label.new()
		cvbox.add_child(nl)

		var hp_l := Label.new()
		hp_l.add_theme_color_override("font_color", UIThemeBuilder.HP_GREEN)
		cvbox.add_child(hp_l)

		var hp_b := ProgressBar.new()
		hp_b.show_percentage = false
		hp_b.custom_minimum_size = Vector2(0, 8)
		cvbox.add_child(hp_b)

		var sp_b := ProgressBar.new()
		sp_b.show_percentage = false
		sp_b.custom_minimum_size = Vector2(0, 6)
		var sp_fill := StyleBoxFlat.new()
		sp_fill.bg_color = UIThemeBuilder.SP_CYAN
		sp_b.add_theme_stylebox_override("fill", sp_fill)
		cvbox.add_child(sp_b)

		_party_cards[mid] = {
			"panel": card,
			"name": nl,
			"hp_text": hp_l,
			"hp_bar": hp_b,
			"sp_bar": sp_b,
		}

	# Pocket Watch Sync Gauge
	var sync_panel := PanelContainer.new()
	sync_panel.custom_minimum_size = Vector2(88, 112)
	sync_panel.size_flags_vertical = Control.SIZE_SHRINK_END
	bottom_anchor.add_child(sync_panel)

	var sync_vbox := VBoxContainer.new()
	sync_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	sync_panel.add_child(sync_vbox)

	var gauge_wrap := Control.new()
	gauge_wrap.custom_minimum_size = Vector2(82, 82)
	sync_vbox.add_child(gauge_wrap)

	_sync_gauge = _PocketWatchGauge.new()
	_sync_gauge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	gauge_wrap.add_child(_sync_gauge)

	_sync_label = Label.new()
	_sync_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sync_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sync_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_sync_label.text = "0%"
	gauge_wrap.add_child(_sync_label)

	# Tactical Menu + F1-F8 Quickbar (bottom-right)
	var cmd_panel := PanelContainer.new()
	cmd_panel.custom_minimum_size = Vector2(356, 148)
	cmd_panel.size_flags_vertical = Control.SIZE_SHRINK_END
	bottom_anchor.add_child(cmd_panel)

	var cmd_vbox := VBoxContainer.new()
	cmd_vbox.add_theme_constant_override("separation", 6)
	cmd_panel.add_child(cmd_vbox)

	_turn_actor_label = Label.new()
	_turn_actor_label.add_theme_color_override("font_color", UIThemeBuilder.TEXT_GOLD)
	cmd_vbox.add_child(_turn_actor_label)

	var cmd_body := HBoxContainer.new()
	cmd_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cmd_body.add_theme_constant_override("separation", 8)
	cmd_vbox.add_child(cmd_body)

	_main_cmd_vbox = VBoxContainer.new()
	_main_cmd_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_main_cmd_vbox.add_theme_constant_override("separation", 4)
	cmd_body.add_child(_main_cmd_vbox)

	var row1 := HBoxContainer.new()
	row1.add_theme_constant_override("separation", 4)
	_main_cmd_vbox.add_child(row1)
	_btn_attack = _make_cmd_btn(row1, func() -> void: _begin_target_pick({"type": "attack", "skill_id": "basic_attack"}))
	_btn_skills = _make_cmd_btn(row1, _open_skills_submenu)
	_btn_combo = _make_cmd_btn(row1, _open_combo_submenu)

	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 4)
	_main_cmd_vbox.add_child(row2)
	_btn_defend = _make_cmd_btn(row2, func() -> void: _emit_action({"type": "defend", "target_id": _current_actor_id}))
	_btn_items = _make_cmd_btn(row2, _open_items_submenu)
	_btn_flee = _make_cmd_btn(row2, func() -> void: _emit_action({"type": "flee"}))

	_sub_menu_vbox = VBoxContainer.new()
	_sub_menu_vbox.visible = false
	_sub_menu_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sub_menu_vbox.add_theme_constant_override("separation", 4)
	cmd_body.add_child(_sub_menu_vbox)

	_target_vbox = VBoxContainer.new()
	_target_vbox.visible = false
	_target_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_target_vbox.add_theme_constant_override("separation", 4)
	cmd_body.add_child(_target_vbox)

	# Quickbar F1-F8 (1-8)
	_quickbar_hbox = HBoxContainer.new()
	_quickbar_hbox.add_theme_constant_override("separation", 3)
	cmd_vbox.add_child(_quickbar_hbox)
	for i in range(8):
		var qbtn := Button.new()
		qbtn.text = "F%d" % (i + 1)
		qbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		qbtn.custom_minimum_size = Vector2(32, 26)
		var idx := i
		qbtn.pressed.connect(func() -> void: _trigger_quick_slot(idx))
		_quickbar_hbox.add_child(qbtn)


func _make_cmd_btn(parent: Control, cb: Callable) -> Button:
	var b := Button.new()
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(cb)
	parent.add_child(b)
	return b


func _build_float_pool() -> void:
	for i in range(POOL_SIZE):
		var lbl := Label.new()
		lbl.visible = false
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.06, 0.12, 0.95))
		lbl.add_theme_constant_override("outline_size", 4)
		add_child(lbl)
		_float_pool.append({
			"label": lbl,
			"active": false,
			"age": 0.0,
			"duration": 1.0,
			"world_pos": Vector3.ZERO,
			"screen_offset": Vector2.ZERO,
			"camera": null,
		})


func open_combat(battle_state: Dictionary) -> void:
	visible = true
	_combo_banner.visible = false
	if GameState != null:
		set_turbo(bool(GameState.settings.get("combat_turbo", false)))
	update_battle_state(battle_state)


func close_combat() -> void:
	visible = false
	for slot in _float_pool:
		slot["active"] = false
		(slot["label"] as Label).visible = false


func set_turbo(enabled: bool) -> void:
	_turbo_enabled = enabled
	if _turbo_btn != null:
		_turbo_btn.text = "[T] 2x TURBO" if enabled else "[T] 1x NORMAL"
	if GameState != null:
		GameState.update_setting("combat_turbo", enabled)
	turbo_toggled.emit(enabled)


func update_battle_state(battle_state: Dictionary) -> void:
	_current_state = battle_state
	var sync_val := float(battle_state.get("sync_gauge", 0.0))
	if _sync_gauge != null:
		_sync_gauge.sync_value = sync_val
		_sync_gauge.queue_redraw()
	if _sync_label != null:
		_sync_label.text = "%d%%" % int(round(sync_val))

	# Update party cards
	var allies: Array = battle_state.get("allies", [])
	for a in allies:
		if not (a is Dictionary):
			continue
		var aid := str(a.get("id", ""))
		if not _party_cards.has(aid):
			continue
		var card: Dictionary = _party_cards[aid]
		var hp := int(a.get("hp", 0))
		var max_hp := maxi(1, int(a.get("max_hp", 1)))
		var mp := int(a.get("mp", 0))
		var max_mp := maxi(1, int(a.get("max_mp", 1)))
		(card["name"] as Label).text = str(a.get("name", aid.capitalize()))
		(card["hp_text"] as Label).text = "%d/%d" % [hp, max_hp]
		var hpb := card["hp_bar"] as ProgressBar
		hpb.max_value = max_hp
		hpb.value = hp
		var spb := card["sp_bar"] as ProgressBar
		spb.max_value = max_mp
		spb.value = mp
		var is_active := (aid == _current_actor_id)
		var border := UIThemeBuilder.BORDER_CYAN if is_active else UIThemeBuilder.BORDER_GOLD
		(card["panel"] as PanelContainer).add_theme_stylebox_override(
			"panel",
			UIThemeBuilder.build_holo_panel_style(border, UIThemeBuilder.BG_HOLO, 6, 3 if is_active else 1)
		)

	_rebuild_ctb_bar(battle_state.get("timeline", []), false)


func _rebuild_ctb_bar(timeline: Array, has_ghost: bool) -> void:
	for child in _ctb_container.get_children():
		child.queue_free()
	var count := mini(7, timeline.size())
	for i in range(count):
		var item: Variant = timeline[i]
		var actor_name := ""
		var is_enemy := false
		if item is Dictionary:
			var aid := str(item.get("id", ""))
			is_enemy = not bool(item.get("is_ally", true)) if item.has("is_ally") else bool(item.get("is_enemy", false))
			if item.has("name"):
				actor_name = str(item["name"])
			elif DataDB != null and not is_enemy:
				var ch := DataDB.get_character(aid)
				actor_name = str(ch.get("name", aid.capitalize())).split(" ")[0]
			elif DataDB != null and is_enemy:
				var base_eid := aid.split("_")[0] if aid.begins_with("caranguejo") else aid
				if aid.begins_with("blindado_imperial"):
					actor_name = "Blindado MK-I"
				elif aid.begins_with("caranguejo_blindado_lider"):
					actor_name = "Caranguejo Maior"
				elif aid.begins_with("caranguejo"):
					actor_name = "Caranguejo"
				else:
					var en := DataDB.get_enemy(base_eid)
					actor_name = str(en.get("name", aid.capitalize()))
			else:
				actor_name = aid.capitalize()
		else:
			actor_name = str(item)
		var pill := PanelContainer.new()
		pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var bcol := UIThemeBuilder.DANGER_RED if is_enemy else (UIThemeBuilder.TEXT_GOLD if i == 0 else UIThemeBuilder.BORDER_CYAN)
		pill.add_theme_stylebox_override("panel", UIThemeBuilder.build_holo_panel_style(bcol, UIThemeBuilder.BG_HOLO_DARK, 4, 1))
		var lbl := Label.new()
		lbl.text = ("%s (Prev)" % actor_name) if (has_ghost and i == 1) else actor_name
		pill.add_child(lbl)
		_ctb_container.add_child(pill)


func prompt_player_turn(actor_id: String, battle_state: Dictionary) -> void:
	_current_actor_id = actor_id
	update_battle_state(battle_state)
	_show_main_commands()
	var allow_flee := bool(battle_state.get("allow_flee", false))
	_btn_flee.disabled = not allow_flee
	var sync_val := float(battle_state.get("sync_gauge", 0.0))
	_btn_combo.disabled = sync_val < 100.0
	var actor_name := actor_id.capitalize()
	if DataDB != null:
		var ch := DataDB.get_character(actor_id)
		if not ch.is_empty():
			actor_name = str(ch.get("name", actor_name))
	_turn_actor_label.text = "%s — %s" % [_tr("ui_turn_of", "Turno de"), actor_name]
	_refresh_quickbar(actor_id)
	_btn_attack.grab_focus()


func _refresh_quickbar(actor_id: String) -> void:
	var skills: Array = []
	if DataDB != null:
		var ch := DataDB.get_character(actor_id)
		skills = ch.get("skills", [])
	var btns := _quickbar_hbox.get_children()
	for i in range(btns.size()):
		var b := btns[i] as Button
		if i == 0:
			b.text = "F1:%s" % _tr("cmd_attack", "Atacar").substr(0, 4)
			b.disabled = false
		elif i - 1 < skills.size():
			var sk := skills[i - 1] as Dictionary
			b.text = "F%d:%s" % [i + 1, str(sk.get("name", "Skill")).substr(0, 5)]
			b.disabled = false
		elif i == 6:
			b.text = "F7:Sync"
			b.disabled = float(_current_state.get("sync_gauge", 0.0)) < 100.0
		elif i == 7:
			b.text = "F8:Def"
			b.disabled = false
		else:
			b.text = "F%d" % (i + 1)
			b.disabled = true


func _trigger_quick_slot(slot_idx: int) -> void:
	if not visible or _current_actor_id.is_empty():
		return
	if slot_idx == 0:
		_begin_target_pick({"type": "attack", "skill_id": "basic_attack"})
	elif slot_idx == 6:
		if float(_current_state.get("sync_gauge", 0.0)) >= 100.0:
			_begin_target_pick({"type": "combo", "combo_id": "combo_relampago_da_muralha"})
	elif slot_idx == 7:
		_emit_action({"type": "defend", "target_id": _current_actor_id})
	elif DataDB != null:
		var ch := DataDB.get_character(_current_actor_id)
		var skills: Array = ch.get("skills", [])
		var sidx := slot_idx - 1
		if sidx >= 0 and sidx < skills.size():
			var sk := skills[sidx] as Dictionary
			_begin_target_pick({"type": "skill", "skill_id": str(sk.get("id", ""))})


func _show_main_commands() -> void:
	_main_cmd_vbox.visible = true
	_sub_menu_vbox.visible = false
	_target_vbox.visible = false


func _open_skills_submenu() -> void:
	_clear_children(_sub_menu_vbox)
	var ch := DataDB.get_character(_current_actor_id) if DataDB != null else {}
	for sk in ch.get("skills", []):
		if not (sk is Dictionary):
			continue
		var sid := str(sk.get("id", ""))
		var sname := str(sk.get("name", sid))
		var mp_cost := int(sk.get("mpCost", 0))
		var b := Button.new()
		b.text = "%s (%d SP)" % [sname, mp_cost]
		b.pressed.connect(func() -> void:
			var tgt_type := str(sk.get("target", "single_enemy"))
			if tgt_type == "all_allies" or tgt_type == "self":
				_emit_action({"type": "skill", "skill_id": sid, "target_id": _current_actor_id})
			else:
				_begin_target_pick({"type": "skill", "skill_id": sid})
		)
		_sub_menu_vbox.add_child(b)
	_add_back_button(_sub_menu_vbox, _show_main_commands)
	_main_cmd_vbox.visible = false
	_sub_menu_vbox.visible = true
	if _sub_menu_vbox.get_child_count() > 0:
		(_sub_menu_vbox.get_child(0) as Control).grab_focus()


func _open_combo_submenu() -> void:
	_clear_children(_sub_menu_vbox)
	var b := Button.new()
	b.text = "Relâmpago da Muralha (Kael + Bram)"
	b.pressed.connect(func() -> void:
		_begin_target_pick({"type": "combo", "combo_id": "combo_relampago_da_muralha"})
	)
	_sub_menu_vbox.add_child(b)
	_add_back_button(_sub_menu_vbox, _show_main_commands)
	_main_cmd_vbox.visible = false
	_sub_menu_vbox.visible = true
	b.grab_focus()


func _open_items_submenu() -> void:
	_clear_children(_sub_menu_vbox)
	if GameState != null:
		for item_id in GameState.inventory.keys():
			var qty := int(GameState.inventory[item_id])
			if qty <= 0:
				continue
			var item_def := DataDB.get_item(item_id) if DataDB != null else {}
			var iname := str(item_def.get("name", item_id))
			var b := Button.new()
			b.text = "%s x%d" % [iname, qty]
			b.pressed.connect(func() -> void:
				_emit_action({"type": "item", "item_id": item_id, "target_id": _current_actor_id})
			)
			_sub_menu_vbox.add_child(b)
	_add_back_button(_sub_menu_vbox, _show_main_commands)
	_main_cmd_vbox.visible = false
	_sub_menu_vbox.visible = true
	if _sub_menu_vbox.get_child_count() > 0:
		(_sub_menu_vbox.get_child(0) as Control).grab_focus()


func _begin_target_pick(action_data: Dictionary) -> void:
	_pending_action = action_data
	_clear_children(_target_vbox)
	var enemies: Array = _current_state.get("enemies", [])
	for e in enemies:
		if not (e is Dictionary) or int(e.get("hp", 0)) <= 0:
			continue
		var eid := str(e.get("id", ""))
		var ename := str(e.get("name", eid))
		var b := Button.new()
		b.text = "%s (%d/%d HP)" % [ename, int(e.get("hp", 0)), int(e.get("max_hp", 1))]
		b.focus_entered.connect(func() -> void: target_hovered.emit(eid))
		b.mouse_entered.connect(func() -> void: target_hovered.emit(eid))
		b.pressed.connect(func() -> void:
			var final_act := _pending_action.duplicate(true)
			final_act["target_id"] = eid
			_emit_action(final_act)
		)
		_target_vbox.add_child(b)
	_add_back_button(_target_vbox, _show_main_commands)
	_main_cmd_vbox.visible = false
	_sub_menu_vbox.visible = false
	_target_vbox.visible = true
	if _target_vbox.get_child_count() > 0:
		(_target_vbox.get_child(0) as Control).grab_focus()


func _emit_action(action_data: Dictionary) -> void:
	action_data["actor_id"] = _current_actor_id
	_show_main_commands()
	action_selected.emit(action_data)


func _add_back_button(parent: Control, cb: Callable) -> void:
	var back := Button.new()
	back.text = _tr("ui_back", "Voltar [Esc]")
	back.pressed.connect(cb)
	parent.add_child(back)


func _clear_children(node: Node) -> void:
	for c in node.get_children():
		c.queue_free()


func play_combo_banner(title: String) -> void:
	_combo_label.text = title.to_upper()
	_combo_banner.visible = true
	_combo_banner.modulate.a = 0.0
	if is_instance_valid(_combo_tween):
		_combo_tween.kill()
	_combo_tween = create_tween()
	_combo_tween.tween_property(_combo_banner, "modulate:a", 1.0, 0.18)
	_combo_tween.tween_interval(1.6)
	_combo_tween.tween_property(_combo_banner, "modulate:a", 0.0, 0.30)
	_combo_tween.tween_callback(func() -> void: _combo_banner.visible = false)


func spawn_floating_number(
	world_pos: Vector3,
	text: String,
	color: Color = Color("#F8FAFC"),
	is_crit: bool = false,
	camera: Camera3D = null
) -> void:
	for slot in _float_pool:
		if not bool(slot["active"]):
			slot["active"] = true
			slot["age"] = 0.0
			slot["duration"] = 1.05 if not is_crit else 1.25
			slot["world_pos"] = world_pos
			slot["screen_offset"] = Vector2(randf_range(-18.0, 18.0), -20.0)
			slot["camera"] = camera
			var lbl := slot["label"] as Label
			lbl.text = text
			lbl.add_theme_color_override("font_color", color)
			var fsz := int(round((28.0 if is_crit else 20.0) * UIThemeBuilder.get_text_scale()))
			lbl.add_theme_font_size_override("font_size", fsz)
			lbl.modulate.a = 1.0
			lbl.visible = true
			return


func _process(delta: float) -> void:
	if not visible:
		return
	for slot in _float_pool:
		if not bool(slot["active"]):
			continue
		slot["age"] = float(slot["age"]) + delta
		var age := float(slot["age"])
		var dur := float(slot["duration"])
		var lbl := slot["label"] as Label
		if age >= dur:
			slot["active"] = false
			lbl.visible = false
			continue
		var cam: Camera3D = slot["camera"] as Camera3D
		if cam == null:
			cam = get_viewport().get_camera_3d()
		var base_pos := Vector2(640, 320)
		if cam != null:
			base_pos = cam.unproject_position(slot["world_pos"] as Vector3)
		var off := slot["screen_offset"] as Vector2
		lbl.position = base_pos + off + Vector2(0.0, -42.0 * (age / dur))
		lbl.modulate.a = 1.0 - clampf((age - dur * 0.55) / (dur * 0.45), 0.0, 1.0)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("turbo_toggle"):
		get_viewport().set_input_as_handled()
		set_turbo(not _turbo_enabled)
		return
	if event.is_action_pressed("cancel") and (_sub_menu_vbox.visible or _target_vbox.visible):
		get_viewport().set_input_as_handled()
		_show_main_commands()
		_btn_attack.grab_focus()
		return
	for i in range(8):
		if event.is_action_pressed("quick_%d" % (i + 1)):
			get_viewport().set_input_as_handled()
			_trigger_quick_slot(i)
			return


func _apply_theme_and_locale() -> void:
	var scale := UIThemeBuilder.get_text_scale()
	theme = UIThemeBuilder.build_theme(scale, false)
	if _btn_attack != null:
		_btn_attack.text = _tr("cmd_attack", "Atacar")
		_btn_skills.text = _tr("cmd_skills", "Habilidades")
		_btn_combo.text = _tr("cmd_combo", "Sincronia")
		_btn_defend.text = _tr("cmd_defend", "Defender")
		_btn_items.text = _tr("cmd_items", "Itens")
		_btn_flee.text = _tr("cmd_flee", "Fugir")
	if _combo_label != null:
		_combo_label.add_theme_font_size_override("font_size", int(round(24.0 * scale)))


func _tr(key: String, fallback: String) -> String:
	if DataDB != null:
		return DataDB.tr_ui(key, fallback)
	return fallback
