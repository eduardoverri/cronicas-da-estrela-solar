class_name PushMinigameUI
extends Control

var _title_label: Label
var _momentum_bar: ProgressBar
var _progress_bar: ProgressBar
var _hint_label: Label
var _bark_panel: PanelContainer
var _bark_speaker: Label
var _bark_text: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_build_ui()
	_apply_theme_and_locale()
	if DataDB != null:
		DataDB.locale_changed.connect(func(_loc: String) -> void: _apply_theme_and_locale())
	if GameState != null:
		GameState.settings_changed.connect(_apply_theme_and_locale)


func _build_ui() -> void:
	# Top momentum & hill progress HUD
	var top_panel := PanelContainer.new()
	top_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top_panel.offset_left = 280
	top_panel.offset_right = -280
	top_panel.offset_top = 24
	top_panel.offset_bottom = 148
	top_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	top_panel.add_child(vbox)

	_title_label = Label.new()
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_color_override("font_color", UIThemeBuilder.TEXT_GOLD)
	vbox.add_child(_title_label)

	_momentum_bar = ProgressBar.new()
	_momentum_bar.min_value = 0.0
	_momentum_bar.max_value = 100.0
	_momentum_bar.value = 35.0
	_momentum_bar.custom_minimum_size = Vector2(0, 22)
	vbox.add_child(_momentum_bar)

	_progress_bar = ProgressBar.new()
	_progress_bar.min_value = 0.0
	_progress_bar.max_value = 100.0
	_progress_bar.value = 0.0
	_progress_bar.custom_minimum_size = Vector2(0, 14)
	vbox.add_child(_progress_bar)

	_hint_label = Label.new()
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_label.add_theme_color_override("font_color", UIThemeBuilder.BORDER_CYAN)
	vbox.add_child(_hint_label)

	# Speech bark bubble
	_bark_panel = PanelContainer.new()
	_bark_panel.visible = false
	_bark_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_bark_panel.offset_left = 240
	_bark_panel.offset_right = -240
	_bark_panel.offset_top = -124
	_bark_panel.offset_bottom = -34
	_bark_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bark_panel)

	var bark_vbox := VBoxContainer.new()
	bark_vbox.add_theme_constant_override("separation", 4)
	_bark_panel.add_child(bark_vbox)

	_bark_speaker = Label.new()
	_bark_speaker.add_theme_color_override("font_color", UIThemeBuilder.TEXT_GOLD)
	bark_vbox.add_child(_bark_speaker)

	_bark_text = Label.new()
	_bark_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bark_vbox.add_child(_bark_text)


func open_minigame() -> void:
	visible = true
	_bark_panel.visible = false
	_momentum_bar.value = 30.0
	_progress_bar.value = 0.0
	_apply_theme_and_locale()


func close_minigame() -> void:
	visible = false


func update_state(momentum: float, progress: float, bark_speaker: String = "", bark_text: String = "") -> void:
	_momentum_bar.value = clampf(momentum * 100.0 if momentum <= 1.0 else momentum, 0.0, 100.0)
	_progress_bar.value = clampf(progress * 100.0 if progress <= 1.0 else progress, 0.0, 100.0)
	if not bark_text.is_empty():
		_bark_panel.visible = true
		_bark_speaker.text = bark_speaker
		_bark_text.text = bark_text


func _apply_theme_and_locale() -> void:
	var scale := UIThemeBuilder.get_text_scale()
	theme = UIThemeBuilder.build_theme(scale, false)
	if _title_label != null:
		_title_label.text = _tr("ui_push_title", "EMPURRAR O GRIFO AZUL — SUBIDA DA RODOVIA")
	if _hint_label != null:
		_hint_label.text = _tr("ui_push_hint", "Pressione [ESPAÇO] ou [E] no ritmo para manter o embalo!")


func _tr(key: String, fallback: String) -> String:
	if DataDB != null:
		return DataDB.tr_ui(key, fallback)
	return fallback
