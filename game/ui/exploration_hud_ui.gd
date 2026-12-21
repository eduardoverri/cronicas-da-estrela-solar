class_name ExplorationHudUI
extends Control

enum HudMode { FOOT_EXPLORATION, VEHICLE_ROAD }

class _MinimapCanvas extends Control:
	var player_pos: Vector3 = Vector3.ZERO
	var player_yaw: float = 0.0
	var main_obj_pos: Vector3 = Vector3(0.0, 0.0, -25.0)
	var sq1_obj_pos: Vector3 = Vector3.INF
	var world_bounds: Rect2 = Rect2(-90.0, -180.0, 180.0, 220.0)

	func _draw() -> void:
		var sz := size
		if sz.x <= 4.0 or sz.y <= 4.0:
			return
		# Sea & coastal backdrop
		draw_rect(Rect2(Vector2.ZERO, sz), Color(0.07, 0.24, 0.34, 0.92), true)
		# Coastal land strip
		var land_poly := PackedVector2Array([
			Vector2(0.0, 0.0),
			Vector2(sz.x * 0.72, 0.0),
			Vector2(sz.x * 0.80, sz.y * 0.35),
			Vector2(sz.x * 0.68, sz.y * 0.68),
			Vector2(sz.x * 0.76, sz.y),
			Vector2(0.0, sz.y),
		])
		draw_colored_polygon(land_poly, Color(0.18, 0.36, 0.26, 0.95))

		# Highway & viaduct ribbon
		var road_pts := PackedVector2Array([
			_to_map(Vector3(0.0, 0.0, 18.0)),
			_to_map(Vector3(0.0, 0.0, -35.0)),
			_to_map(Vector3(10.0, 0.0, -85.0)),
			_to_map(Vector3(-8.0, 0.0, -145.0)),
		])
		draw_polyline(road_pts, Color(0.72, 0.68, 0.56, 0.9), 6.0)

		# Side Quest 1 reef trail
		var sq1_pts := PackedVector2Array([
			_to_map(Vector3(10.0, 0.0, -68.0)),
			_to_map(Vector3(46.0, 0.0, -76.0)),
		])
		draw_polyline(sq1_pts, Color(0.85, 0.72, 0.44, 0.85), 4.0)

		# SQ1 marker
		if sq1_obj_pos.is_finite():
			var p_sq := _to_map(sq1_obj_pos)
			draw_circle(p_sq, 5.5, UIThemeBuilder.BORDER_CYAN)
			draw_circle(p_sq, 2.5, Color("#E0F2FE"))

		# Main objective marker
		if main_obj_pos.is_finite():
			var p_obj := _to_map(main_obj_pos)
			var diamond := PackedVector2Array([
				p_obj + Vector2(0, -6),
				p_obj + Vector2(6, 0),
				p_obj + Vector2(0, 6),
				p_obj + Vector2(-6, 0),
			])
			draw_colored_polygon(diamond, UIThemeBuilder.BORDER_GOLD)

		# Player directional arrow
		var p_me := _to_map(player_pos)
		var fwd := Vector2(-sin(player_yaw), -cos(player_yaw)).normalized()
		var side := Vector2(-fwd.y, fwd.x)
		var arrow := PackedVector2Array([
			p_me + fwd * 8.0,
			p_me - fwd * 5.0 + side * 5.0,
			p_me - fwd * 2.5,
			p_me - fwd * 5.0 - side * 5.0,
		])
		draw_colored_polygon(arrow, Color("#F8FAFC"))
		draw_polyline(arrow + PackedVector2Array([arrow[0]]), UIThemeBuilder.BORDER_GOLD, 1.5)

		# Frame border
		draw_rect(Rect2(Vector2.ZERO, sz), UIThemeBuilder.BORDER_GOLD, false, 2.0)

	func _to_map(wpos: Vector3) -> Vector2:
		var nx := clampf((wpos.x - world_bounds.position.x) / maxf(1.0, world_bounds.size.x), 0.04, 0.96)
		var nz := clampf((wpos.z - world_bounds.position.y) / maxf(1.0, world_bounds.size.y), 0.04, 0.96)
		return Vector2(nx * size.x, nz * size.y)


class _SolarSpeedometer extends Control:
	var speed_kmh: float = 0.0
	var turbo_ratio: float = 0.75

	func _draw() -> void:
		var center := Vector2(size.x * 0.5, size.y * 0.5)
		var radius := minf(size.x, size.y) * 0.44
		draw_circle(center, radius, Color(0.059, 0.090, 0.165, 0.88))
		draw_arc(center, radius, 0.0, TAU, 48, UIThemeBuilder.BORDER_GOLD, 3.0)
		draw_arc(center, radius - 6.0, deg_to_rad(135.0), deg_to_rad(405.0), 36, Color(0.22, 0.30, 0.42, 0.9), 5.0)

		var ratio := clampf(speed_kmh / 240.0, 0.0, 1.0)
		var end_ang := deg_to_rad(135.0 + 270.0 * ratio)
		draw_arc(center, radius - 6.0, deg_to_rad(135.0), end_ang, 36, UIThemeBuilder.BORDER_CYAN, 6.0)

		# Needle
		var needle_dir := Vector2(cos(end_ang), sin(end_ang))
		draw_line(center, center + needle_dir * (radius - 12.0), UIThemeBuilder.TEXT_GOLD, 2.5)
		draw_circle(center, 5.0, UIThemeBuilder.BORDER_GOLD)


class _EcoSolarRadar extends Control:
	var sweep_angle: float = 0.0
	var pulse: float = 0.0

	func _draw() -> void:
		var center := Vector2(size.x * 0.5, size.y * 0.5)
		var radius := minf(size.x, size.y) * 0.44
		draw_circle(center, radius, Color(0.04, 0.12, 0.18, 0.90))
		draw_arc(center, radius, 0.0, TAU, 48, UIThemeBuilder.BORDER_GOLD, 3.0)
		draw_arc(center, radius * 0.66, 0.0, TAU, 36, Color(0.22, 0.74, 0.97, 0.35), 1.0)
		draw_arc(center, radius * 0.33, 0.0, TAU, 24, Color(0.22, 0.74, 0.97, 0.35), 1.0)
		draw_line(center - Vector2(radius, 0), center + Vector2(radius, 0), Color(0.22, 0.74, 0.97, 0.3), 1.0)
		draw_line(center - Vector2(0, radius), center + Vector2(0, radius), Color(0.22, 0.74, 0.97, 0.3), 1.0)

		# Sweep line
		var dir := Vector2(cos(sweep_angle), sin(sweep_angle))
		draw_line(center, center + dir * (radius - 4.0), Color(0.22, 0.74, 0.97, 0.85), 2.0)

		# Heart Solar Echo ping towards Red Wind Canyon
		var ping_pos := center + Vector2(radius * 0.38, -radius * 0.42)
		var ping_r := 4.0 + 4.0 * absf(sin(pulse * 4.0))
		draw_circle(ping_pos, ping_r, Color(0.98, 0.75, 0.14, 0.45))
		draw_circle(ping_pos, 3.5, UIThemeBuilder.TEXT_GOLD)


var _hud_mode: int = HudMode.FOOT_EXPLORATION
var _eco_radar_mode: bool = false

# Foot mode nodes
var _foot_root: Control
var _party_rows: Dictionary = {}
var _minimap: _MinimapCanvas
var _minimap_zone_label: Label
var _objective_label: Label
var _interact_pill: PanelContainer
var _interact_label: Label

# Vehicle mode nodes
var _vehicle_root: Control
var _road_title_label: Label
var _road_progress_bar: ProgressBar
var _speedometer: _SolarSpeedometer
var _speed_value_label: Label
var _turbo_bar: ProgressBar
var _turbo_label: Label
var _radio_panel: PanelContainer
var _radio_station_label: Label
var _radio_eq_bars: Array[ColorRect] = []
var _radio_hint_label: Label
var _radar_panel: PanelContainer
var _eco_radar: _EcoSolarRadar
var _eco_radar_label: Label

var _eq_time: float = 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_foot_hud()
	_build_vehicle_hud()
	_apply_theme_and_locale()
	set_hud_mode(HudMode.FOOT_EXPLORATION)

	if GameState != null:
		GameState.party_updated.connect(refresh_party)
		GameState.objective_changed.connect(func(_k: String) -> void: refresh_objective())
		GameState.radio_changed.connect(func(_s: String) -> void: refresh_radio())
		GameState.settings_changed.connect(_apply_theme_and_locale)
	if DataDB != null:
		DataDB.locale_changed.connect(func(_l: String) -> void: _apply_theme_and_locale())

	refresh_party()
	refresh_objective()
	refresh_radio()


func _build_foot_hud() -> void:
	_foot_root = Control.new()
	_foot_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_foot_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_foot_root)

	# Top-left Party Window (Mockup 06)
	var party_panel := PanelContainer.new()
	party_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	party_panel.offset_left = 18
	party_panel.offset_top = 18
	party_panel.offset_right = 278
	party_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_foot_root.add_child(party_panel)

	var party_vbox := VBoxContainer.new()
	party_vbox.add_theme_constant_override("separation", 6)
	party_panel.add_child(party_vbox)

	for mid in ["kael", "bram", "lina", "teo"]:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		party_vbox.add_child(row)

		var portrait := TextureRect.new()
		portrait.custom_minimum_size = Vector2(36, 36)
		portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.texture = UIThemeBuilder.load_portrait(mid, "neutral")
		row.add_child(portrait)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_constant_override("separation", 2)
		row.add_child(info)

		var head := HBoxContainer.new()
		info.add_child(head)

		var name_lbl := Label.new()
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		head.add_child(name_lbl)

		var buff_lbl := Label.new()
		buff_lbl.add_theme_color_override("font_color", UIThemeBuilder.TEXT_GOLD)
		head.add_child(buff_lbl)

		var hp_bar := ProgressBar.new()
		hp_bar.show_percentage = false
		hp_bar.custom_minimum_size = Vector2(140, 8)
		info.add_child(hp_bar)

		var sp_bar := ProgressBar.new()
		sp_bar.show_percentage = false
		sp_bar.custom_minimum_size = Vector2(140, 6)
		var sp_fill := StyleBoxFlat.new()
		sp_fill.bg_color = UIThemeBuilder.SP_CYAN
		sp_bar.add_theme_stylebox_override("fill", sp_fill)
		info.add_child(sp_bar)

		_party_rows[mid] = {
			"name": name_lbl,
			"buff": buff_lbl,
			"hp": hp_bar,
			"sp": sp_bar,
		}

	# Top-right Regional Minimap (Mockup 06)
	var map_panel := PanelContainer.new()
	map_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	map_panel.offset_left = -210
	map_panel.offset_top = 18
	map_panel.offset_right = -18
	map_panel.offset_bottom = 228
	map_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_foot_root.add_child(map_panel)

	var map_vbox := VBoxContainer.new()
	map_vbox.add_theme_constant_override("separation", 4)
	map_panel.add_child(map_vbox)

	_minimap = _MinimapCanvas.new()
	_minimap.custom_minimum_size = Vector2(168, 162)
	_minimap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_vbox.add_child(_minimap)

	_minimap_zone_label = Label.new()
	_minimap_zone_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_minimap_zone_label.add_theme_color_override("font_color", UIThemeBuilder.BORDER_CYAN)
	map_vbox.add_child(_minimap_zone_label)

	# Bottom objective & interaction prompt
	var bottom_box := VBoxContainer.new()
	bottom_box.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom_box.offset_top = -102
	bottom_box.offset_bottom = -16
	bottom_box.offset_left = 220
	bottom_box.offset_right = -220
	bottom_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_box.alignment = BoxContainer.ALIGNMENT_END
	bottom_box.add_theme_constant_override("separation", 6)
	_foot_root.add_child(bottom_box)

	_interact_pill = PanelContainer.new()
	_interact_pill.visible = false
	_interact_pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_interact_pill.add_theme_stylebox_override(
		"panel",
		UIThemeBuilder.build_holo_panel_style(UIThemeBuilder.BORDER_CYAN, UIThemeBuilder.BG_HOLO_DARK, 8, 2)
	)
	bottom_box.add_child(_interact_pill)

	_interact_label = Label.new()
	_interact_label.add_theme_color_override("font_color", UIThemeBuilder.TEXT_GOLD)
	_interact_pill.add_child(_interact_label)

	var obj_panel := PanelContainer.new()
	obj_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	obj_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_box.add_child(obj_panel)

	_objective_label = Label.new()
	_objective_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	obj_panel.add_child(_objective_label)


func _build_vehicle_hud() -> void:
	_vehicle_root = Control.new()
	_vehicle_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_vehicle_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_vehicle_root)

	# Top-center Highway Progress Bar (Mockup 07 / 10)
	var top_bar_panel := PanelContainer.new()
	top_bar_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	top_bar_panel.offset_left = -240
	top_bar_panel.offset_right = 240
	top_bar_panel.offset_top = 18
	top_bar_panel.offset_bottom = 86
	top_bar_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vehicle_root.add_child(top_bar_panel)

	var top_vbox := VBoxContainer.new()
	top_vbox.add_theme_constant_override("separation", 4)
	top_bar_panel.add_child(top_vbox)

	_road_progress_bar = ProgressBar.new()
	_road_progress_bar.show_percentage = false
	_road_progress_bar.min_value = 0.0
	_road_progress_bar.max_value = 100.0
	_road_progress_bar.value = 15.0
	_road_progress_bar.custom_minimum_size = Vector2(420, 14)
	top_vbox.add_child(_road_progress_bar)

	_road_title_label = Label.new()
	_road_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_road_title_label.add_theme_color_override("font_color", UIThemeBuilder.TEXT_GOLD)
	top_vbox.add_child(_road_title_label)

	# Bottom-left Circular Solar Pocket Watch Speedometer + Turbo Solar (Mockup 07 / 10)
	var speed_panel := PanelContainer.new()
	speed_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	speed_panel.offset_left = 20
	speed_panel.offset_top = -170
	speed_panel.offset_right = 336
	speed_panel.offset_bottom = -18
	speed_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vehicle_root.add_child(speed_panel)

	var speed_hbox := HBoxContainer.new()
	speed_hbox.add_theme_constant_override("separation", 12)
	speed_panel.add_child(speed_hbox)

	var dial_wrap := Control.new()
	dial_wrap.custom_minimum_size = Vector2(124, 124)
	speed_hbox.add_child(dial_wrap)

	_speedometer = _SolarSpeedometer.new()
	_speedometer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dial_wrap.add_child(_speedometer)

	_speed_value_label = Label.new()
	_speed_value_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_speed_value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_speed_value_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_speed_value_label.text = "0\nKM/H"
	_speed_value_label.add_theme_color_override("font_color", UIThemeBuilder.TEXT_LIGHT)
	dial_wrap.add_child(_speed_value_label)

	var turbo_vbox := VBoxContainer.new()
	turbo_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	turbo_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	turbo_vbox.add_theme_constant_override("separation", 6)
	speed_hbox.add_child(turbo_vbox)

	_turbo_label = Label.new()
	_turbo_label.add_theme_color_override("font_color", UIThemeBuilder.TEXT_GOLD)
	turbo_vbox.add_child(_turbo_label)

	_turbo_bar = ProgressBar.new()
	_turbo_bar.show_percentage = false
	_turbo_bar.min_value = 0.0
	_turbo_bar.max_value = 100.0
	_turbo_bar.value = 80.0
	_turbo_bar.custom_minimum_size = Vector2(140, 16)
	var tfill := StyleBoxFlat.new()
	tfill.bg_color = UIThemeBuilder.BORDER_CYAN
	_turbo_bar.add_theme_stylebox_override("fill", tfill)
	turbo_vbox.add_child(_turbo_bar)

	# Bottom-right Radio Cristal module (Mockup 07)
	_radio_panel = PanelContainer.new()
	_radio_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_radio_panel.offset_left = -336
	_radio_panel.offset_top = -142
	_radio_panel.offset_right = -20
	_radio_panel.offset_bottom = -18
	_radio_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vehicle_root.add_child(_radio_panel)

	var radio_vbox := VBoxContainer.new()
	radio_vbox.add_theme_constant_override("separation", 6)
	_radio_panel.add_child(radio_vbox)

	_radio_station_label = Label.new()
	_radio_station_label.add_theme_color_override("font_color", UIThemeBuilder.BORDER_CYAN)
	radio_vbox.add_child(_radio_station_label)

	var eq_row := HBoxContainer.new()
	eq_row.custom_minimum_size = Vector2(0, 28)
	eq_row.add_theme_constant_override("separation", 4)
	radio_vbox.add_child(eq_row)
	for i in range(12):
		var bar := ColorRect.new()
		bar.color = UIThemeBuilder.BORDER_CYAN if i % 2 == 0 else UIThemeBuilder.BORDER_GOLD
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.custom_minimum_size = Vector2(8, 12)
		eq_row.add_child(bar)
		_radio_eq_bars.append(bar)

	_radio_hint_label = Label.new()
	_radio_hint_label.add_theme_color_override("font_color", UIThemeBuilder.TEXT_MUTED)
	radio_vbox.add_child(_radio_hint_label)

	# Bottom-right ECO SOLAR Radar (Mockup 10)
	_radar_panel = PanelContainer.new()
	_radar_panel.visible = false
	_radar_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_radar_panel.offset_left = -210
	_radar_panel.offset_top = -210
	_radar_panel.offset_right = -20
	_radar_panel.offset_bottom = -18
	_radar_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vehicle_root.add_child(_radar_panel)

	var radar_vbox := VBoxContainer.new()
	radar_vbox.add_theme_constant_override("separation", 4)
	_radar_panel.add_child(radar_vbox)

	_eco_radar = _EcoSolarRadar.new()
	_eco_radar.custom_minimum_size = Vector2(148, 140)
	_eco_radar.size_flags_vertical = Control.SIZE_EXPAND_FILL
	radar_vbox.add_child(_eco_radar)

	_eco_radar_label = Label.new()
	_eco_radar_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_eco_radar_label.text = "ECO SOLAR"
	_eco_radar_label.add_theme_color_override("font_color", UIThemeBuilder.TEXT_GOLD)
	radar_vbox.add_child(_eco_radar_label)


func set_hud_mode(mode: int) -> void:
	_hud_mode = mode
	_foot_root.visible = (mode == HudMode.FOOT_EXPLORATION)
	_vehicle_root.visible = (mode == HudMode.VEHICLE_ROAD)


func set_eco_solar_radar_mode(enabled: bool) -> void:
	_eco_radar_mode = enabled
	_radio_panel.visible = not enabled
	_radar_panel.visible = enabled
	if enabled:
		_road_title_label.text = _tr("ui_road_canyon", "CÂNION VENTO RUBRO")
	else:
		_road_title_label.text = _tr("ui_road_alvorada", "CAP. 01 — PORTO ALVORADA")


func update_vehicle_telemetry(speed_kmh: float, progress_ratio: float, turbo_ratio: float = 0.80, location_label: String = "") -> void:
	if _speedometer != null:
		_speedometer.speed_kmh = speed_kmh
		_speedometer.turbo_ratio = turbo_ratio
		_speedometer.queue_redraw()
	if _speed_value_label != null:
		_speed_value_label.text = "%d\nKM/H" % int(round(speed_kmh))
	if _turbo_bar != null:
		_turbo_bar.value = clampf(turbo_ratio * 100.0, 0.0, 100.0)
	if _road_progress_bar != null:
		_road_progress_bar.value = clampf(progress_ratio * 100.0, 0.0, 100.0)
	if not location_label.is_empty() and _road_title_label != null:
		_road_title_label.text = location_label


func update_minimap(player_world_pos: Vector3, player_yaw: float, main_obj_pos: Vector3, sq1_pos: Vector3 = Vector3.INF) -> void:
	if _minimap == null:
		return
	_minimap.player_pos = player_world_pos
	_minimap.player_yaw = player_yaw
	_minimap.main_obj_pos = main_obj_pos
	_minimap.sq1_obj_pos = sq1_pos
	_minimap.queue_redraw()


func show_interact_prompt(text: String) -> void:
	_interact_label.text = text
	_interact_pill.visible = not text.is_empty()


func hide_interact_prompt() -> void:
	_interact_pill.visible = false


func refresh_party() -> void:
	if GameState == null:
		return
	for mid in _party_rows.keys():
		var m: Dictionary = GameState.party_members.get(mid, {})
		if m.is_empty():
			continue
		var row: Dictionary = _party_rows[mid]
		(row["name"] as Label).text = str(m.get("name", mid.capitalize()))
		var max_hp := maxi(1, GameState.get_stat(mid, "max_hp"))
		var max_mp := maxi(1, GameState.get_stat(mid, "max_mp"))
		var hp_bar := row["hp"] as ProgressBar
		hp_bar.max_value = max_hp
		hp_bar.value = clampi(int(m.get("hp", max_hp)), 0, max_hp)
		var sp_bar := row["sp"] as ProgressBar
		sp_bar.max_value = max_mp
		sp_bar.value = clampi(int(m.get("mp", max_mp)), 0, max_mp)
		var buff_rem := int(m.get("food_buff_battles", 0))
		(row["buff"] as Label).text = ("★%d" % buff_rem) if buff_rem > 0 else ""


func refresh_objective() -> void:
	if GameState == null or _objective_label == null:
		return
	var key := GameState.current_objective_key
	_objective_label.text = "%s: %s" % [
		_tr("ui_objective_prefix", "Objetivo"),
		_tr(key, key),
	]
	if _minimap_zone_label != null:
		_minimap_zone_label.text = _tr("zone_" + GameState.current_zone, GameState.current_zone.replace("_", " ").capitalize())


func refresh_radio() -> void:
	if GameState == null or _radio_station_label == null:
		return
	var station := str(GameState.vehicle_state.get("radio_station", "estrada_solar"))
	var station_label := _tr("radio_" + station, station.replace("_", " ").capitalize())
	_radio_station_label.text = "%s: %s" % [_tr("ui_radio_crystal", "RÁDIO CRISTAL"), station_label]


func _process(delta: float) -> void:
	if not visible:
		return
	_eq_time += delta
	if _vehicle_root.visible:
		if _eco_radar_mode and _eco_radar != null:
			_eco_radar.sweep_angle = fmod(_eco_radar.sweep_angle + delta * 2.2, TAU)
			_eco_radar.pulse = _eq_time
			_eco_radar.queue_redraw()
		elif not _eco_radar_mode:
			var active := GameState == null or str(GameState.vehicle_state.get("radio_station", "estrada_solar")) != "off"
			for i in range(_radio_eq_bars.size()):
				var b := _radio_eq_bars[i]
				var h := 4.0 if not active else (6.0 + 18.0 * absf(sin(_eq_time * 5.5 + float(i) * 0.65)))
				b.custom_minimum_size.y = h


func _apply_theme_and_locale() -> void:
	var scale := UIThemeBuilder.get_text_scale()
	theme = UIThemeBuilder.build_theme(scale, false)
	if _turbo_label != null:
		_turbo_label.text = _tr("ui_turbo_solar", "TURBO SOLAR")
	if _radio_hint_label != null:
		_radio_hint_label.text = _tr("ui_vehicle_hints", "[R] Rádio • [C] Câmera • [E] Sair")
	if _eco_radar_label != null:
		_eco_radar_label.text = _tr("ui_eco_solar", "ECO SOLAR")
	refresh_objective()
	refresh_radio()


func _tr(key: String, fallback: String) -> String:
	if DataDB != null:
		return DataDB.tr_ui(key, fallback)
	return fallback
