class_name TitleMenuUI
extends Control

signal new_game_pressed
signal continue_pressed
signal options_pressed
signal quit_pressed

var _title_label: Label
var _subtitle_label: Label
var _btn_new: Button
var _btn_continue: Button
var _btn_gallery: Button
var _btn_options: Button
var _btn_quit: Button
var _footer_label: Label

var _gallery_modal: PanelContainer
var _gallery_tex: TextureRect
var _gallery_caption: Label
var _gallery_status: Label
var _gallery_prev: Button
var _gallery_next: Button
var _gallery_close: Button
var _gallery_files: Array[String] = []
var _gallery_index: int = 0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()
	_apply_theme_and_locale()
	if DataDB != null:
		DataDB.locale_changed.connect(_on_locale_changed)
	if GameState != null:
		GameState.settings_changed.connect(_apply_theme_and_locale)
	refresh_continue_state()


func _build_ui() -> void:
	var root_margin := MarginContainer.new()
	root_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_margin.add_theme_constant_override("margin_left", 48)
	root_margin.add_theme_constant_override("margin_right", 48)
	root_margin.add_theme_constant_override("margin_top", 36)
	root_margin.add_theme_constant_override("margin_bottom", 28)
	add_child(root_margin)

	var layout := VBoxContainer.new()
	layout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_theme_constant_override("separation", 20)
	root_margin.add_child(layout)

	# Sumi-e brush-stroke title banner
	var banner := PanelContainer.new()
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var banner_sb := UIThemeBuilder.build_holo_panel_style(UIThemeBuilder.BORDER_GOLD, Color(0.05, 0.07, 0.12, 0.90), 10, 3)
	banner_sb.content_margin_left = 28
	banner_sb.content_margin_right = 36
	banner_sb.content_margin_top = 18
	banner_sb.content_margin_bottom = 18
	banner.add_theme_stylebox_override("panel", banner_sb)
	layout.add_child(banner)

	var title_box := VBoxContainer.new()
	title_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_box.add_theme_constant_override("separation", 6)
	banner.add_child(title_box)

	_title_label = Label.new()
	_title_label.add_theme_color_override("font_color", UIThemeBuilder.TEXT_GOLD)
	title_box.add_child(_title_label)

	_subtitle_label = Label.new()
	_subtitle_label.add_theme_color_override("font_color", UIThemeBuilder.BORDER_CYAN)
	title_box.add_child(_subtitle_label)

	var spacer := Control.new()
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(spacer)

	# Main menu card
	var bottom_row := HBoxContainer.new()
	bottom_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_child(bottom_row)

	var menu_panel := PanelContainer.new()
	menu_panel.custom_minimum_size = Vector2(300, 0)
	bottom_row.add_child(menu_panel)

	var menu_vbox := VBoxContainer.new()
	menu_vbox.add_theme_constant_override("separation", 10)
	menu_panel.add_child(menu_vbox)

	_btn_new = Button.new()
	_btn_new.pressed.connect(func() -> void:
		_play_click()
		new_game_pressed.emit()
	)
	menu_vbox.add_child(_btn_new)

	_btn_continue = Button.new()
	_btn_continue.pressed.connect(func() -> void:
		_play_click()
		continue_pressed.emit()
	)
	menu_vbox.add_child(_btn_continue)

	_btn_gallery = Button.new()
	_btn_gallery.pressed.connect(func() -> void:
		_play_click()
		_open_gallery()
	)
	menu_vbox.add_child(_btn_gallery)

	_btn_options = Button.new()
	_btn_options.pressed.connect(func() -> void:
		_play_click()
		options_pressed.emit()
	)
	menu_vbox.add_child(_btn_options)

	_btn_quit = Button.new()
	_btn_quit.pressed.connect(func() -> void:
		_play_click()
		quit_pressed.emit()
	)
	menu_vbox.add_child(_btn_quit)

	var right_spacer := Control.new()
	right_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom_row.add_child(right_spacer)

	_footer_label = Label.new()
	_footer_label.size_flags_vertical = Control.SIZE_SHRINK_END
	_footer_label.add_theme_color_override("font_color", UIThemeBuilder.TEXT_MUTED)
	bottom_row.add_child(_footer_label)

	_build_gallery_modal()


func _build_gallery_modal() -> void:
	_gallery_modal = PanelContainer.new()
	_gallery_modal.visible = false
	_gallery_modal.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_gallery_modal.custom_minimum_size = Vector2(780, 500)
	_gallery_modal.offset_left = -390
	_gallery_modal.offset_right = 390
	_gallery_modal.offset_top = -250
	_gallery_modal.offset_bottom = 250
	_gallery_modal.add_theme_stylebox_override(
		"panel",
		UIThemeBuilder.build_holo_panel_style(UIThemeBuilder.BORDER_CYAN, UIThemeBuilder.BG_HOLO_DARK, 10, 2)
	)
	add_child(_gallery_modal)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	_gallery_modal.add_child(vbox)

	_gallery_caption = Label.new()
	_gallery_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_gallery_caption.add_theme_color_override("font_color", UIThemeBuilder.TEXT_GOLD)
	vbox.add_child(_gallery_caption)

	_gallery_tex = TextureRect.new()
	_gallery_tex.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_gallery_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_gallery_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	vbox.add_child(_gallery_tex)

	_gallery_status = Label.new()
	_gallery_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_gallery_status.visible = false
	vbox.add_child(_gallery_status)

	var nav := HBoxContainer.new()
	nav.alignment = BoxContainer.ALIGNMENT_CENTER
	nav.add_theme_constant_override("separation", 14)
	vbox.add_child(nav)

	_gallery_prev = Button.new()
	_gallery_prev.text = "<"
	_gallery_prev.pressed.connect(func() -> void:
		if not _gallery_files.is_empty():
			_gallery_index = (_gallery_index - 1 + _gallery_files.size()) % _gallery_files.size()
			_show_gallery_item()
	)
	nav.add_child(_gallery_prev)

	_gallery_next = Button.new()
	_gallery_next.text = ">"
	_gallery_next.pressed.connect(func() -> void:
		if not _gallery_files.is_empty():
			_gallery_index = (_gallery_index + 1) % _gallery_files.size()
			_show_gallery_item()
	)
	nav.add_child(_gallery_next)

	_gallery_close = Button.new()
	_gallery_close.pressed.connect(_close_gallery)
	nav.add_child(_gallery_close)


func open_menu() -> void:
	visible = true
	refresh_continue_state()
	_apply_theme_and_locale()
	if _btn_continue != null and not _btn_continue.disabled:
		_btn_continue.grab_focus()
	elif _btn_new != null:
		_btn_new.grab_focus()


func close_menu() -> void:
	_close_gallery()
	visible = false


func refresh_continue_state() -> void:
	if _btn_continue == null:
		return
	var can_continue := GameState != null and GameState.has_save()
	_btn_continue.disabled = not can_continue


func _open_gallery() -> void:
	_scan_gallery_files()
	_gallery_modal.visible = true
	_show_gallery_item()
	_gallery_close.grab_focus()


func _close_gallery() -> void:
	if _gallery_modal != null:
		_gallery_modal.visible = false
	if visible and _btn_gallery != null:
		_btn_gallery.grab_focus()


func _scan_gallery_files() -> void:
	_gallery_files.clear()
	var dirs := [
		ProjectSettings.globalize_path("res://../docs/identidade-visual/assets"),
		"docs/identidade-visual/assets",
	]
	for d in dirs:
		if DirAccess.dir_exists_absolute(d):
			var da := DirAccess.open(d)
			if da != null:
				da.list_dir_begin()
				var fname := da.get_next()
				while not fname.is_empty():
					if not da.current_is_dir() and fname.to_lower().ends_with(".png"):
						_gallery_files.append(d.path_join(fname))
					fname = da.get_next()
				da.list_dir_end()
				_gallery_files.sort()
				if not _gallery_files.is_empty():
					return


func _show_gallery_item() -> void:
	if _gallery_files.is_empty():
		_gallery_tex.texture = UIThemeBuilder.build_polaroid_texture("campfire_mirante_oath")
		_gallery_status.visible = true
		_gallery_status.text = _tr("ui_gallery_unavailable", "Artes conceituais externas indisponíveis neste build.")
		_gallery_caption.text = _tr("ui_gallery", "Galeria Conceitual")
		return
	_gallery_status.visible = false
	var path := _gallery_files[_gallery_index]
	var img := Image.load_from_file(path)
	if img != null and not img.is_empty():
		_gallery_tex.texture = ImageTexture.create_from_image(img)
	_gallery_caption.text = "%s (%d/%d) — %s" % [
		_tr("ui_gallery", "Galeria Conceitual"),
		_gallery_index + 1,
		_gallery_files.size(),
		path.get_file(),
	]


func _on_locale_changed(_new_locale: String) -> void:
	_apply_theme_and_locale()


func _apply_theme_and_locale() -> void:
	var scale := UIThemeBuilder.get_text_scale()
	theme = UIThemeBuilder.build_theme(scale, false)
	if _title_label != null:
		_title_label.text = _tr("game_title", "CRÔNICAS DA ESTRADA SOLAR")
		_title_label.add_theme_font_size_override("font_size", int(round(34.0 * scale)))
	if _subtitle_label != null:
		_subtitle_label.text = _tr("game_subtitle", "Capítulo 1: Partida sob o Céu de Alvorada")
		_subtitle_label.add_theme_font_size_override("font_size", int(round(18.0 * scale)))
	if _btn_new != null:
		_btn_new.text = _tr("ui_new_game", "Novo Jogo")
	if _btn_continue != null:
		_btn_continue.text = _tr("ui_continue", "Continuar")
	if _btn_gallery != null:
		_btn_gallery.text = _tr("ui_gallery", "Galeria Conceitual")
	if _btn_options != null:
		_btn_options.text = _tr("ui_options", "Opções")
	if _btn_quit != null:
		_btn_quit.text = _tr("ui_quit", "Sair")
	if _gallery_close != null:
		_gallery_close.text = _tr("ui_close", "Fechar")
	if _footer_label != null:
		_footer_label.text = _tr("ui_title_footer", "Demo Vertical HD-2D • Godot 4.8 • WASD / Setas + [E] / Mouse")


func _tr(key: String, fallback: String) -> String:
	if DataDB != null:
		return DataDB.tr_ui(key, fallback)
	return fallback


func _play_click() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("ui_confirm", 0.02)
