class_name DialogueBoxUI
extends Control

signal sequence_finished(seq_id: String)
signal line_advanced(index: int)

const TYPE_CHARS_PER_SEC := 48.0

var _box_panel: PanelContainer
var _portrait_rect: TextureRect
var _speaker_label: Label
var _radio_badge: PanelContainer
var _radio_badge_label: Label
var _body_label: RichTextLabel
var _advance_label: Label

var _lines: Array = []
var _seq_id: String = ""
var _line_index: int = -1
var _full_text: String = ""
var _visible_chars_f: float = 0.0
var _typing: bool = false
var _blip_accum: float = 0.0
var _pulse_time: float = 0.0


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
	var anchor_root := Control.new()
	anchor_root.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	anchor_root.offset_top = -236
	anchor_root.offset_bottom = -20
	anchor_root.offset_left = 80
	anchor_root.offset_right = -80
	anchor_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(anchor_root)

	# Chamfered holographic dialogue box
	_box_panel = PanelContainer.new()
	_box_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_box_panel.offset_left = 136
	_box_panel.offset_top = 44
	_box_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_box_panel.add_theme_stylebox_override(
		"panel",
		UIThemeBuilder.build_holo_panel_style(UIThemeBuilder.BORDER_GOLD, UIThemeBuilder.BG_HOLO, 10, 2)
	)
	anchor_root.add_child(_box_panel)

	var text_margin := MarginContainer.new()
	text_margin.add_theme_constant_override("margin_left", 118)
	text_margin.add_theme_constant_override("margin_right", 20)
	text_margin.add_theme_constant_override("margin_top", 10)
	text_margin.add_theme_constant_override("margin_bottom", 10)
	_box_panel.add_child(text_margin)

	var content_vbox := VBoxContainer.new()
	content_vbox.add_theme_constant_override("separation", 6)
	text_margin.add_child(content_vbox)

	var header_row := HBoxContainer.new()
	header_row.add_theme_constant_override("separation", 12)
	content_vbox.add_child(header_row)

	var speaker_pill := PanelContainer.new()
	speaker_pill.add_theme_stylebox_override(
		"panel",
		UIThemeBuilder.build_holo_panel_style(UIThemeBuilder.BORDER_CYAN, Color(0.08, 0.14, 0.25, 0.95), 6, 1)
	)
	header_row.add_child(speaker_pill)

	_speaker_label = Label.new()
	_speaker_label.add_theme_color_override("font_color", UIThemeBuilder.TEXT_GOLD)
	speaker_pill.add_child(_speaker_label)

	_radio_badge = PanelContainer.new()
	_radio_badge.visible = false
	_radio_badge.add_theme_stylebox_override(
		"panel",
		UIThemeBuilder.build_holo_panel_style(UIThemeBuilder.DANGER_RED, Color(0.24, 0.06, 0.10, 0.92), 5, 1)
	)
	header_row.add_child(_radio_badge)

	_radio_badge_label = Label.new()
	_radio_badge_label.text = "[RÁDIO CRISTAL]"
	_radio_badge_label.add_theme_color_override("font_color", Color("#FCA5A5"))
	_radio_badge.add_child(_radio_badge_label)

	_body_label = RichTextLabel.new()
	_body_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body_label.bbcode_enabled = false
	_body_label.fit_content = false
	_body_label.scroll_active = false
	_body_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content_vbox.add_child(_body_label)

	_advance_label = Label.new()
	_advance_label.text = "▼ [E / Espaço / Clique]"
	_advance_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_advance_label.add_theme_color_override("font_color", UIThemeBuilder.TEXT_GOLD)
	content_vbox.add_child(_advance_label)

	# 256x256 Portrait overlapping the left side of the chamfered box (Mockup 06)
	var portrait_frame := PanelContainer.new()
	portrait_frame.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	portrait_frame.offset_left = 0
	portrait_frame.offset_top = -236
	portrait_frame.offset_right = 236
	portrait_frame.offset_bottom = 0
	portrait_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait_frame.add_theme_stylebox_override(
		"panel",
		UIThemeBuilder.build_holo_panel_style(UIThemeBuilder.BORDER_GOLD, Color(0.05, 0.08, 0.14, 0.92), 10, 2)
	)
	anchor_root.add_child(portrait_frame)

	_portrait_rect = TextureRect.new()
	_portrait_rect.custom_minimum_size = Vector2(212, 212)
	_portrait_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait_frame.add_child(_portrait_rect)


func play_sequence(seq_id: String) -> void:
	var seq: Array = []
	if DataDB != null:
		seq = DataDB.get_dialogue(seq_id)
	if seq.is_empty():
		sequence_finished.emit(seq_id)
		return
	play_lines(seq, seq_id)


func play_lines(lines: Array, seq_id: String = "") -> void:
	if lines.is_empty():
		sequence_finished.emit(seq_id)
		return
	_lines = lines.duplicate(true)
	_seq_id = seq_id
	_line_index = -1
	visible = true
	_advance_line()


func is_active() -> bool:
	return visible


func skip_or_advance() -> void:
	if not visible:
		return
	if _typing:
		_typing = false
		_body_label.visible_characters = -1
		_advance_label.visible = true
		return
	if AudioManager != null:
		AudioManager.play_sfx("ui_confirm", 0.02)
	_advance_line()


func _advance_line() -> void:
	_line_index += 1
	if _line_index >= _lines.size():
		visible = false
		var finished_id := _seq_id
		_lines.clear()
		_seq_id = ""
		sequence_finished.emit(finished_id)
		return

	var entry: Variant = _lines[_line_index]
	var speaker := "Kael"
	var char_id := "kael"
	var mood := "neutral"
	var text := ""
	var is_radio := false

	if entry is Dictionary:
		var d := entry as Dictionary
		speaker = str(d.get("speaker", d.get("speakerName", "Kael")))
		char_id = str(d.get("portraitId", d.get("speakerId", d.get("id", "kael"))))
		mood = str(d.get("mood", "neutral"))
		text = str(d.get("text", ""))
		is_radio = bool(d.get("isRadio", d.get("is_radio", false)))
	else:
		text = str(entry)

	_speaker_label.text = speaker
	_radio_badge.visible = is_radio
	_portrait_rect.texture = UIThemeBuilder.load_portrait(char_id, mood)
	_full_text = text
	_body_label.text = text
	_body_label.visible_characters = 0
	_visible_chars_f = 0.0
	_blip_accum = 0.0
	_typing = true
	_advance_label.visible = false
	line_advanced.emit(_line_index)


func _process(delta: float) -> void:
	if not visible:
		return
	_pulse_time += delta
	if _typing:
		_visible_chars_f += delta * TYPE_CHARS_PER_SEC
		var target_chars := mini(_full_text.length(), int(_visible_chars_f))
		if target_chars > _body_label.visible_characters:
			_body_label.visible_characters = target_chars
			_blip_accum += delta
			if _blip_accum >= 0.055:
				_blip_accum = 0.0
				if AudioManager != null:
					AudioManager.play_sfx("type_blip", 0.06)
		if target_chars >= _full_text.length():
			_typing = false
			_body_label.visible_characters = -1
			_advance_label.visible = true
	else:
		_advance_label.modulate.a = 0.65 + 0.35 * sin(_pulse_time * 5.0)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		skip_or_advance()
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			get_viewport().set_input_as_handled()
			skip_or_advance()


func _apply_theme_and_locale() -> void:
	var scale := UIThemeBuilder.get_text_scale()
	theme = UIThemeBuilder.build_theme(scale, false)
	if _speaker_label != null:
		_speaker_label.add_theme_font_size_override("font_size", int(round(18.0 * scale)))
	if _body_label != null:
		_body_label.add_theme_font_size_override("normal_font_size", int(round(19.0 * scale)))
	if _radio_badge_label != null:
		_radio_badge_label.text = "[%s]" % _tr("ui_radio_crystal", "RÁDIO CRISTAL")
	if _advance_label != null:
		_advance_label.text = "▼ [%s]" % _tr("ui_advance_hint", "E / Enter / Espaço / Clique")


func _tr(key: String, fallback: String) -> String:
	if DataDB != null:
		return DataDB.tr_ui(key, fallback)
	return fallback
