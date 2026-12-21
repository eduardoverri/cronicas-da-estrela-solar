class_name PauseOptionsUI
extends Control

signal resumed
signal return_to_title_requested

var _tabs: TabContainer
var _party_list_vbox: VBoxContainer
var _recipes_vbox: VBoxContainer

var _master_slider: HSlider
var _bgm_slider: HSlider
var _sfx_slider: HSlider
var _scale_btn: Button
var _locale_btn: Button
var _quality_btn: Button
var _turbo_btn: Button
var _btn_resume: Button
var _btn_title: Button

var _tab_party: Control
var _tab_recipes: Control
var _tab_options: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_build_ui()
	_apply_theme_and_locale()
	if DataDB != null:
		DataDB.locale_changed.connect(func(_l: String) -> void: _apply_theme_and_locale())
	if GameState != null:
		GameState.settings_changed.connect(_apply_theme_and_locale)
		GameState.party_updated.connect(_refresh_tabs_data)


func _build_ui() -> void:
	var dimmer := ColorRect.new()
	dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dimmer.color = Color(0.02, 0.04, 0.08, 0.72)
	add_child(dimmer)

	var modal := PanelContainer.new()
	modal.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	modal.offset_left = -400
	modal.offset_right = 400
	modal.offset_top = -270
	modal.offset_bottom = 270
	add_child(modal)

	var outer_vbox := VBoxContainer.new()
	outer_vbox.add_theme_constant_override("separation", 10)
	modal.add_child(outer_vbox)

	_tabs = TabContainer.new()
	_tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer_vbox.add_child(_tabs)

	# Tab 1: Quarteto & Armas Samurai
	_tab_party = ScrollContainer.new()
	_tabs.add_child(_tab_party)
	_party_list_vbox = VBoxContainer.new()
	_party_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_party_list_vbox.add_theme_constant_override("separation", 8)
	_tab_party.add_child(_party_list_vbox)

	# Tab 2: Caderno de Receitas
	_tab_recipes = ScrollContainer.new()
	_tabs.add_child(_tab_recipes)
	_recipes_vbox = VBoxContainer.new()
	_recipes_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_recipes_vbox.add_theme_constant_override("separation", 8)
	_tab_recipes.add_child(_recipes_vbox)

	# Tab 3: Opções
	_tab_options = VBoxContainer.new()
	_tab_options.add_theme_constant_override("separation", 10)
	_tabs.add_child(_tab_options)

	_master_slider = _add_slider_row(_tab_options, "Master Volume", "master_vol")
	_bgm_slider = _add_slider_row(_tab_options, "BGM Volume", "bgm_vol")
	_sfx_slider = _add_slider_row(_tab_options, "SFX Volume", "sfx_vol")

	_scale_btn = Button.new()
	_scale_btn.pressed.connect(_cycle_text_scale)
	_tab_options.add_child(_scale_btn)

	_locale_btn = Button.new()
	_locale_btn.pressed.connect(_toggle_locale)
	_tab_options.add_child(_locale_btn)

	_quality_btn = Button.new()
	_quality_btn.pressed.connect(_toggle_quality)
	_tab_options.add_child(_quality_btn)

	_turbo_btn = Button.new()
	_turbo_btn.pressed.connect(_toggle_turbo)
	_tab_options.add_child(_turbo_btn)

	# Footer buttons
	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_END
	footer.add_theme_constant_override("separation", 12)
	outer_vbox.add_child(footer)

	_btn_title = Button.new()
	_btn_title.pressed.connect(func() -> void:
		close_pause()
		return_to_title_requested.emit()
	)
	footer.add_child(_btn_title)

	_btn_resume = Button.new()
	_btn_resume.pressed.connect(func() -> void:
		close_pause()
		resumed.emit()
	)
	footer.add_child(_btn_resume)


func _add_slider_row(parent: Control, label_text: String, setting_key: String) -> HSlider:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	parent.add_child(row)

	var lbl := Label.new()
	lbl.text = label_text
	lbl.custom_minimum_size = Vector2(180, 0)
	row.add_child(lbl)

	var sl := HSlider.new()
	sl.min_value = 0.0
	sl.max_value = 1.0
	sl.step = 0.05
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sl.value_changed.connect(func(v: float) -> void:
		if GameState != null:
			GameState.update_setting(setting_key, v)
	)
	row.add_child(sl)
	return sl


func open_pause(start_on_options: bool = false) -> void:
	visible = true
	_refresh_tabs_data()
	_sync_controls_from_settings()
	_tabs.current_tab = 2 if start_on_options else 0
	_btn_resume.grab_focus()


func close_pause() -> void:
	visible = false


func toggle_pause() -> void:
	if visible:
		close_pause()
		resumed.emit()
	else:
		open_pause(false)


func _refresh_tabs_data() -> void:
	for c in _party_list_vbox.get_children():
		c.queue_free()
	var weapons := {
		"kael": "Espada Astral (Uchigatana-Tachi Solar)",
		"bram": "Escudo-Martelo Titã (Kanabō-Tate)",
		"lina": "Chave-Canhão Solar (Ōzutsu-Tanegashima)",
		"teo": "Adagas-Pêndulo (Tantō-Kodachi + Kusari)",
	}
	for mid in ["kael", "bram", "lina", "teo"]:
		var card := PanelContainer.new()
		_party_list_vbox.add_child(card)
		var hbox := HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 10)
		card.add_child(hbox)

		var port := TextureRect.new()
		port.custom_minimum_size = Vector2(56, 56)
		port.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		port.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		port.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		port.texture = UIThemeBuilder.load_portrait(mid, "neutral")
		hbox.add_child(port)

		var info := Label.new()
		var hp := GameState.get_stat(mid, "max_hp") if GameState != null else 100
		var mp := GameState.get_stat(mid, "max_mp") if GameState != null else 40
		var atk := GameState.get_stat(mid, "atk") if GameState != null else 20
		var def_v := GameState.get_stat(mid, "def") if GameState != null else 15
		var mag := GameState.get_stat(mid, "mag") if GameState != null else 20
		var spd := GameState.get_stat(mid, "spd") if GameState != null else 20
		var acc := ""
		if GameState != null and GameState.party_members.has(mid):
			acc = str(GameState.party_members[mid].get("equipped_accessory", ""))
		var acc_txt := (" | Equip: %s" % acc) if not acc.is_empty() else ""
		info.text = "%s — %s\nHP %d | SP %d | ATK %d | DEF %d | MAG %d | SPD %d%s" % [
			mid.capitalize(),
			weapons.get(mid, ""),
			hp, mp, atk, def_v, mag, spd, acc_txt,
		]
		hbox.add_child(info)

	for c in _recipes_vbox.get_children():
		c.queue_free()
	var r_card := PanelContainer.new()
	r_card.add_theme_stylebox_override("panel", UIThemeBuilder.build_parchment_style())
	_recipes_vbox.add_child(r_card)
	var r_lbl := Label.new()
	r_lbl.add_theme_color_override("font_color", UIThemeBuilder.WARM_PARCHMENT_TEXT)
	r_lbl.text = "%s\n%s" % [
		_tr("recipe_ensopado_name", "Ensopado Dourado da Estrada"),
		_tr("recipe_ensopado_desc", "Cura 100% HP/MP + 25 HP Máx e +15% DEF por 5 batalhas."),
	]
	r_card.add_child(r_lbl)


func _sync_controls_from_settings() -> void:
	if GameState == null:
		return
	_master_slider.set_value_no_signal(float(GameState.settings.get("master_vol", 0.85)))
	_bgm_slider.set_value_no_signal(float(GameState.settings.get("bgm_vol", 0.80)))
	_sfx_slider.set_value_no_signal(float(GameState.settings.get("sfx_vol", 0.85)))
	var ts := float(GameState.settings.get("text_scale", 1.0))
	_scale_btn.text = "%s: %d%%" % [_tr("opt_text_scale", "Escala de Texto"), int(round(ts * 100.0))]
	var loc := str(GameState.settings.get("locale", "pt_BR"))
	_locale_btn.text = "%s: %s" % [_tr("opt_locale", "Idioma"), "Português (PT-BR)" if loc == "pt_BR" else "English (EN)"]
	var qual := str(GameState.settings.get("graphics_quality", "balanced"))
	_quality_btn.text = "%s: %s" % [
		_tr("opt_quality", "Qualidade Gráfica"),
		_tr("opt_quality_high", "Alta (SDFGI)") if qual == "high" else _tr("opt_quality_balanced", "Equilibrada (60 FPS)"),
	]
	var turbo := bool(GameState.settings.get("combat_turbo", false))
	_turbo_btn.text = "%s: %s" % [_tr("opt_turbo", "Velocidade de Combate"), "2x Turbo" if turbo else "1x Normal"]


func _cycle_text_scale() -> void:
	if GameState == null:
		return
	var cur := float(GameState.settings.get("text_scale", 1.0))
	var next := 1.25 if cur < 1.1 else (1.5 if cur < 1.4 else 1.0)
	GameState.update_setting("text_scale", next)


func _toggle_locale() -> void:
	if GameState == null:
		return
	var cur := str(GameState.settings.get("locale", "pt_BR"))
	GameState.update_setting("locale", "en" if cur == "pt_BR" else "pt_BR")


func _toggle_quality() -> void:
	if GameState == null:
		return
	var cur := str(GameState.settings.get("graphics_quality", "balanced"))
	GameState.update_setting("graphics_quality", "high" if cur == "balanced" else "balanced")


func _toggle_turbo() -> void:
	if GameState == null:
		return
	GameState.update_setting("combat_turbo", not bool(GameState.settings.get("combat_turbo", false)))


func _apply_theme_and_locale() -> void:
	var scale := UIThemeBuilder.get_text_scale()
	theme = UIThemeBuilder.build_theme(scale, false)
	if _tabs != null:
		_tabs.set_tab_title(0, _tr("tab_party", "Quarteto & Armas Samurai"))
		_tabs.set_tab_title(1, _tr("tab_recipes", "Caderno de Receitas"))
		_tabs.set_tab_title(2, _tr("tab_options", "Opções"))
	if _btn_resume != null:
		_btn_resume.text = _tr("ui_resume", "Continuar")
	if _btn_title != null:
		_btn_title.text = _tr("ui_back_title", "Voltar ao Título")
	_sync_controls_from_settings()


func _tr(key: String, fallback: String) -> String:
	if DataDB != null:
		return DataDB.tr_ui(key, fallback)
	return fallback
