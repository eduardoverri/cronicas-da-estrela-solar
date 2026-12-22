extends PanelContainer

@onready var rows_container: VBoxContainer = $MarginContainer/RowsContainer


func _ready() -> void:
	_apply_panel_style()
	_build_party_rows()
	GameState.hud_visibility_changed.connect(_on_hud_visibility_changed)


func _on_hud_visibility_changed(is_visible: bool) -> void:
	visible = is_visible


func _apply_panel_style() -> void:
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.075, 0.133, 0.227, 0.90)
	panel_style.border_color = Color(0.788, 0.643, 0.365, 1.0)
	panel_style.set_border_width_all(3)
	panel_style.set_corner_radius_all(6)
	panel_style.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	panel_style.shadow_size = 6
	add_theme_stylebox_override("panel", panel_style)


func _build_party_rows() -> void:
	for child in rows_container.get_children():
		child.queue_free()

	for i in range(GameState.party_members.size()):
		var member: Dictionary = GameState.party_members[i]
		var row := _create_member_row(member)
		rows_container.add_child(row)
		if i < GameState.party_members.size() - 1:
			var sep := HSeparator.new()
			var sep_style := StyleBoxFlat.new()
			sep_style.bg_color = Color(0.788, 0.643, 0.365, 0.28)
			sep_style.content_margin_top = 1
			sep_style.content_margin_bottom = 1
			sep.add_theme_stylebox_override("separator", sep_style)
			rows_container.add_child(sep)


func _create_member_row(member: Dictionary) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)

	# Avatar frame
	var avatar_panel := PanelContainer.new()
	avatar_panel.custom_minimum_size = Vector2(46, 46)
	var avatar_style := StyleBoxFlat.new()
	avatar_style.bg_color = (member.get("color", Color(0.25, 0.4, 0.7)) as Color).darkened(0.35)
	avatar_style.border_color = Color(0.788, 0.643, 0.365, 0.95)
	avatar_style.set_border_width_all(2)
	avatar_style.set_corner_radius_all(4)
	avatar_panel.add_theme_stylebox_override("panel", avatar_style)

	var avatar_path: String = member.get("avatar", "")
	var tex := GameState.load_texture_safe(avatar_path)
	if tex != null:
		var tex_rect := TextureRect.new()
		tex_rect.texture = tex
		tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tex_rect.custom_minimum_size = Vector2(42, 42)
		avatar_panel.add_child(tex_rect)
	else:
		var initial_lbl := Label.new()
		var member_name: String = member.get("name", "?")
		initial_lbl.text = member_name.substr(0, 1)
		initial_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		initial_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		initial_lbl.add_theme_font_size_override("font_size", 20)
		initial_lbl.add_theme_color_override("font_color", Color(0.98, 0.96, 0.90))
		avatar_panel.add_child(initial_lbl)

	row.add_child(avatar_panel)

	# Name + HP/SP bars
	var info_box := VBoxContainer.new()
	info_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_box.add_theme_constant_override("separation", 3)

	var name_lbl := Label.new()
	name_lbl.text = member.get("name", "")
	name_lbl.add_theme_font_size_override("font_size", 16)
	name_lbl.add_theme_color_override("font_color", Color(0.96, 0.97, 1.0))
	name_lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.7))
	name_lbl.add_theme_constant_override("shadow_offset_x", 1)
	name_lbl.add_theme_constant_override("shadow_offset_y", 1)
	info_box.add_child(name_lbl)

	info_box.add_child(_create_stat_bar(
		"HP",
		int(member.get("hp", 100)),
		int(member.get("max_hp", 100)),
		Color(0.32, 0.84, 0.42)
	))
	info_box.add_child(_create_stat_bar(
		"SP",
		int(member.get("sp", 50)),
		int(member.get("max_sp", 50)),
		Color(0.28, 0.70, 0.98)
	))

	row.add_child(info_box)
	return row


func _create_stat_bar(label_text: String, current_val: int, max_val: int, fill_color: Color) -> HBoxContainer:
	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 6)

	var lbl := Label.new()
	lbl.text = label_text
	lbl.custom_minimum_size = Vector2(22, 0)
	lbl.add_theme_font_size_override("font_size", 12)
	lbl.add_theme_color_override("font_color", Color(0.84, 0.89, 0.96))
	hbox.add_child(lbl)

	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = max_val
	bar.value = current_val
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(180, 9)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	var bg_style := StyleBoxFlat.new()
	bg_style.bg_color = Color(0.04, 0.08, 0.14, 0.95)
	bg_style.border_color = Color(0.35, 0.42, 0.54, 0.8)
	bg_style.set_border_width_all(1)
	bg_style.set_corner_radius_all(3)

	var fill_style := StyleBoxFlat.new()
	fill_style.bg_color = fill_color
	fill_style.set_corner_radius_all(2)

	bar.add_theme_stylebox_override("background", bg_style)
	bar.add_theme_stylebox_override("fill", fill_style)
	hbox.add_child(bar)

	return hbox
