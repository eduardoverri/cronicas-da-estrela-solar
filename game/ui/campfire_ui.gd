class_name CampfireUI
extends Control

signal cook_pressed
signal talk_oath_pressed
signal save_pressed
signal rest_dawn_pressed

var _title_label: Label
var _party_rows: Dictionary = {}
var _recipe_title_label: Label
var _recipe_name_label: Label
var _recipe_desc_label: Label
var _polaroid_thumb: TextureRect
var _polaroid_btn: Button
var _status_label: Label

var _btn_cook: Button
var _btn_oath: Button
var _btn_album: Button
var _btn_save: Button
var _btn_rest: Button

var _album_modal: PanelContainer
var _album_tex: TextureRect
var _album_caption: Label
var _album_prev: Button
var _album_next: Button
var _album_close: Button
var _album_ids: Array[String] = []
var _album_idx: int = 0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_build_ui()
	_apply_theme_and_locale()
	if DataDB != null:
		DataDB.locale_changed.connect(func(_l: String) -> void: _apply_theme_and_locale())
	if GameState != null:
		GameState.settings_changed.connect(_apply_theme_and_locale)
		GameState.party_updated.connect(refresh_state)


func _build_ui() -> void:
	# Top-left Campfire Title Banner (Mockup 09)
	var title_panel := PanelContainer.new()
	title_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	title_panel.offset_left = 20
	title_panel.offset_top = 18
	title_panel.offset_right = 430
	title_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(title_panel)

	_title_label = Label.new()
	_title_label.add_theme_color_override("font_color", UIThemeBuilder.TEXT_GOLD)
	title_panel.add_child(_title_label)

	# Party compact status below title
	var party_panel := PanelContainer.new()
	party_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	party_panel.offset_left = 20
	party_panel.offset_top = 74
	party_panel.offset_right = 270
	party_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(party_panel)

	var pvbox := VBoxContainer.new()
	pvbox.add_theme_constant_override("separation", 6)
	party_panel.add_child(pvbox)

	for mid in ["kael", "bram", "lina", "teo"]:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		pvbox.add_child(row)

		var port := TextureRect.new()
		port.custom_minimum_size = Vector2(34, 34)
		port.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		port.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		port.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		port.texture = UIThemeBuilder.load_portrait(mid, "smile")
		row.add_child(port)

		var ivbox := VBoxContainer.new()
		ivbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ivbox.add_theme_constant_override("separation", 2)
		row.add_child(ivbox)

		var nl := Label.new()
		ivbox.add_child(nl)

		var hpb := ProgressBar.new()
		hpb.show_percentage = false
		hpb.custom_minimum_size = Vector2(130, 8)
		ivbox.add_child(hpb)

		var spb := ProgressBar.new()
		spb.show_percentage = false
		spb.custom_minimum_size = Vector2(130, 6)
		ivbox.add_child(spb)

		_party_rows[mid] = {"name": nl, "hp": hpb, "sp": spb}

	# Bottom-left Teo's Recipe Book on parchment (Mockup 09)
	var recipe_panel := PanelContainer.new()
	recipe_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	recipe_panel.offset_left = 20
	recipe_panel.offset_top = -176
	recipe_panel.offset_right = 380
	recipe_panel.offset_bottom = -20
	recipe_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	recipe_panel.add_theme_stylebox_override("panel", UIThemeBuilder.build_parchment_style())
	add_child(recipe_panel)

	var rvbox := VBoxContainer.new()
	rvbox.add_theme_constant_override("separation", 6)
	recipe_panel.add_child(rvbox)

	_recipe_title_label = Label.new()
	_recipe_title_label.add_theme_color_override("font_color", UIThemeBuilder.WARM_PARCHMENT_TEXT)
	rvbox.add_child(_recipe_title_label)

	_recipe_name_label = Label.new()
	_recipe_name_label.add_theme_color_override("font_color", Color("#9A3412"))
	rvbox.add_child(_recipe_name_label)

	_recipe_desc_label = Label.new()
	_recipe_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_recipe_desc_label.add_theme_color_override("font_color", UIThemeBuilder.WARM_PARCHMENT_TEXT)
	rvbox.add_child(_recipe_desc_label)

	# Bottom-right Polaroid Miniature with Push-Pin + Campfire Action Menu (Mockup 09)
	var br_hbox := HBoxContainer.new()
	br_hbox.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	br_hbox.offset_left = -520
	br_hbox.offset_top = -270
	br_hbox.offset_right = -20
	br_hbox.offset_bottom = -20
	br_hbox.add_theme_constant_override("separation", 14)
	br_hbox.alignment = BoxContainer.ALIGNMENT_END
	add_child(br_hbox)

	# Clickable Polaroid card with push-pin
	var polaroid_card := PanelContainer.new()
	polaroid_card.custom_minimum_size = Vector2(174, 152)
	polaroid_card.size_flags_vertical = Control.SIZE_SHRINK_END
	var pol_sb := StyleBoxFlat.new()
	pol_sb.bg_color = Color("#F8FAFC")
	pol_sb.border_color = Color("#CBD5E1")
	pol_sb.set_border_width_all(2)
	pol_sb.content_margin_left = 8
	pol_sb.content_margin_right = 8
	pol_sb.content_margin_top = 8
	pol_sb.content_margin_bottom = 10
	polaroid_card.add_theme_stylebox_override("panel", pol_sb)
	br_hbox.add_child(polaroid_card)

	var pol_vbox := VBoxContainer.new()
	pol_vbox.add_theme_constant_override("separation", 4)
	polaroid_card.add_child(pol_vbox)

	var pin_lbl := Label.new()
	pin_lbl.text = "●"
	pin_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pin_lbl.add_theme_color_override("font_color", UIThemeBuilder.TEXT_GOLD)
	pol_vbox.add_child(pin_lbl)

	_polaroid_thumb = TextureRect.new()
	_polaroid_thumb.custom_minimum_size = Vector2(154, 88)
	_polaroid_thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_polaroid_thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_polaroid_thumb.texture = UIThemeBuilder.build_polaroid_texture("campfire_mirante_oath")
	pol_vbox.add_child(_polaroid_thumb)

	_polaroid_btn = Button.new()
	_polaroid_btn.pressed.connect(_open_album)
	pol_vbox.add_child(_polaroid_btn)

	# Action menu panel
	var action_panel := PanelContainer.new()
	action_panel.custom_minimum_size = Vector2(264, 0)
	br_hbox.add_child(action_panel)

	var avbox := VBoxContainer.new()
	avbox.add_theme_constant_override("separation", 6)
	action_panel.add_child(avbox)

	_btn_cook = Button.new()
	_btn_cook.pressed.connect(func() -> void: cook_pressed.emit())
	avbox.add_child(_btn_cook)

	_btn_oath = Button.new()
	_btn_oath.pressed.connect(func() -> void: talk_oath_pressed.emit())
	avbox.add_child(_btn_oath)

	_btn_album = Button.new()
	_btn_album.pressed.connect(_open_album)
	avbox.add_child(_btn_album)

	_btn_save = Button.new()
	_btn_save.pressed.connect(func() -> void: save_pressed.emit())
	avbox.add_child(_btn_save)

	_btn_rest = Button.new()
	_btn_rest.pressed.connect(func() -> void: rest_dawn_pressed.emit())
	avbox.add_child(_btn_rest)

	_status_label = Label.new()
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.add_theme_color_override("font_color", UIThemeBuilder.TEXT_GOLD)
	avbox.add_child(_status_label)

	_build_album_modal()


func _build_album_modal() -> void:
	_album_modal = PanelContainer.new()
	_album_modal.visible = false
	_album_modal.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_album_modal.offset_left = -280
	_album_modal.offset_right = 280
	_album_modal.offset_top = -210
	_album_modal.offset_bottom = 210
	_album_modal.add_theme_stylebox_override("panel", UIThemeBuilder.build_warm_panel_style())
	add_child(_album_modal)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	_album_modal.add_child(vbox)

	_album_caption = Label.new()
	_album_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_album_caption.add_theme_color_override("font_color", UIThemeBuilder.TEXT_GOLD)
	vbox.add_child(_album_caption)

	_album_tex = TextureRect.new()
	_album_tex.custom_minimum_size = Vector2(460, 280)
	_album_tex.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_album_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_album_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	vbox.add_child(_album_tex)

	var nav := HBoxContainer.new()
	nav.alignment = BoxContainer.ALIGNMENT_CENTER
	nav.add_theme_constant_override("separation", 12)
	vbox.add_child(nav)

	_album_prev = Button.new()
	_album_prev.text = "<"
	_album_prev.pressed.connect(func() -> void:
		if not _album_ids.is_empty():
			_album_idx = (_album_idx - 1 + _album_ids.size()) % _album_ids.size()
			_show_album_photo()
	)
	nav.add_child(_album_prev)

	_album_next = Button.new()
	_album_next.text = ">"
	_album_next.pressed.connect(func() -> void:
		if not _album_ids.is_empty():
			_album_idx = (_album_idx + 1) % _album_ids.size()
			_show_album_photo()
	)
	nav.add_child(_album_next)

	_album_close = Button.new()
	_album_close.pressed.connect(_close_album)
	nav.add_child(_album_close)


func open_campfire() -> void:
	visible = true
	_album_modal.visible = false
	_status_label.text = ""
	_apply_theme_and_locale()
	refresh_state()
	_btn_cook.grab_focus()


func close_campfire() -> void:
	_album_modal.visible = false
	visible = false


func set_status_message(msg: String) -> void:
	if _status_label != null:
		_status_label.text = msg


func refresh_state() -> void:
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
		(row["hp"] as ProgressBar).max_value = max_hp
		(row["hp"] as ProgressBar).value = int(m.get("hp", max_hp))
		(row["sp"] as ProgressBar).max_value = max_mp
		(row["sp"] as ProgressBar).value = int(m.get("mp", max_mp))

	var cooked := bool(GameState.get_flag("campfire_cooked", false))
	_btn_cook.disabled = cooked
	var photos := GameState.unlocked_polaroids
	var thumb_id := "campfire_mirante_oath"
	if not photos.is_empty():
		thumb_id = photos[photos.size() - 1]
	_polaroid_thumb.texture = UIThemeBuilder.build_polaroid_texture(thumb_id)


func _open_album() -> void:
	_album_ids.clear()
	if GameState != null and not GameState.unlocked_polaroids.is_empty():
		for pid in GameState.unlocked_polaroids:
			_album_ids.append(pid)
	else:
		_album_ids.append("campfire_mirante_oath")
	_album_idx = 0
	_album_modal.visible = true
	_show_album_photo()
	_album_close.grab_focus()


func _close_album() -> void:
	_album_modal.visible = false
	if visible:
		_btn_album.grab_focus()


func _show_album_photo() -> void:
	if _album_ids.is_empty():
		return
	var pid := _album_ids[_album_idx]
	_album_tex.texture = UIThemeBuilder.build_polaroid_texture(pid)
	var cap := _tr("photo_" + pid, pid.replace("_", " ").capitalize())
	_album_caption.text = "%s (%d/%d)" % [cap, _album_idx + 1, _album_ids.size()]


func _apply_theme_and_locale() -> void:
	var scale := UIThemeBuilder.get_text_scale()
	theme = UIThemeBuilder.build_theme(scale, true)
	if _title_label != null:
		_title_label.text = _tr("ui_campfire_title", "Acampamento - Marco da Estrada")
	if _recipe_title_label != null:
		_recipe_title_label.text = _tr("ui_teo_recipe_book", "Caderno de Receitas do Téo")
	if _recipe_name_label != null:
		_recipe_name_label.text = _tr("recipe_ensopado_name", "Ensopado Dourado da Estrada")
	if _recipe_desc_label != null:
		_recipe_desc_label.text = _tr("recipe_ensopado_desc", "Cura 100% HP/MP + 25 HP Máx e +15% DEF por 5 batalhas.")
	if _polaroid_btn != null:
		_polaroid_btn.text = _tr("ui_view_photo", "Ver Foto")
	if _btn_cook != null:
		_btn_cook.text = _tr("ui_cook_stew", "Cozinhar Ensopado")
	if _btn_oath != null:
		_btn_oath.text = _tr("ui_talk_oath", "Conversar (Juramento)")
	if _btn_album != null:
		_btn_album.text = _tr("ui_polaroid_album", "Álbum Polaroide")
	if _btn_save != null:
		_btn_save.text = _tr("ui_save_marco", "Salvar no Marco")
	if _btn_rest != null:
		_btn_rest.text = _tr("ui_rest_dawn", "Descansar até o Amanhecer")
	if _album_close != null:
		_album_close.text = _tr("ui_close", "Fechar")


func _tr(key: String, fallback: String) -> String:
	if DataDB != null:
		return DataDB.tr_ui(key, fallback)
	return fallback
