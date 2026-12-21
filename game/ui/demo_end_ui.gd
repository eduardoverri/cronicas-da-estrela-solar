class_name DemoEndUI
extends Control

signal return_to_title_pressed
signal quit_pressed

const FEEDBACK_PATH := "user://demo_feedback.json"

var _title_label: Label
var _summary_label: Label
var _rating_btns: Array[Button] = []
var _comment_edit: TextEdit
var _feedback_status: Label
var _btn_submit: Button
var _btn_title: Button
var _btn_quit: Button

var _selected_rating: int = 5


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build_ui()
	_apply_theme_and_locale()
	if DataDB != null:
		DataDB.locale_changed.connect(func(_l: String) -> void: _apply_theme_and_locale())
	if GameState != null:
		GameState.settings_changed.connect(_apply_theme_and_locale)


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.03, 0.05, 0.10, 0.86)
	add_child(bg)

	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.offset_left = -360
	panel.offset_right = 360
	panel.offset_top = -250
	panel.offset_bottom = 250
	add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	panel.add_child(vbox)

	_title_label = Label.new()
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_color_override("font_color", UIThemeBuilder.TEXT_GOLD)
	vbox.add_child(_title_label)

	_summary_label = Label.new()
	_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_summary_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(_summary_label)

	var rate_row := HBoxContainer.new()
	rate_row.alignment = BoxContainer.ALIGNMENT_CENTER
	rate_row.add_theme_constant_override("separation", 8)
	vbox.add_child(rate_row)

	for i in range(1, 6):
		var star := i
		var rb := Button.new()
		rb.text = "%d ★" % star
		rb.pressed.connect(func() -> void:
			_selected_rating = star
			_update_rating_buttons()
		)
		rate_row.add_child(rb)
		_rating_btns.append(rb)

	_comment_edit = TextEdit.new()
	_comment_edit.custom_minimum_size = Vector2(0, 96)
	_comment_edit.placeholder_text = "Comentário opcional sobre a demo..."
	vbox.add_child(_comment_edit)

	_btn_submit = Button.new()
	_btn_submit.pressed.connect(_submit_feedback)
	vbox.add_child(_btn_submit)

	_feedback_status = Label.new()
	_feedback_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_feedback_status.add_theme_color_override("font_color", UIThemeBuilder.BORDER_CYAN)
	vbox.add_child(_feedback_status)

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	footer.add_theme_constant_override("separation", 14)
	vbox.add_child(footer)

	_btn_title = Button.new()
	_btn_title.pressed.connect(func() -> void:
		close_demo_end()
		return_to_title_pressed.emit()
	)
	footer.add_child(_btn_title)

	_btn_quit = Button.new()
	_btn_quit.pressed.connect(func() -> void: quit_pressed.emit())
	footer.add_child(_btn_quit)


func open_demo_end(summary: Dictionary = {}) -> void:
	visible = true
	_selected_rating = 5
	_update_rating_buttons()
	_feedback_status.text = ""
	var sq1 := bool(summary.get("sq1_completed", GameState != null and bool(GameState.get_flag("sq1_completed", false))))
	var cooked := bool(summary.get("campfire_cooked", GameState != null and bool(GameState.get_flag("campfire_cooked", false))))
	var photos := GameState.unlocked_polaroids.size() if GameState != null else 0
	_summary_label.text = "%s\nSQ1 (%s): %s | %s: %s | Polaroides: %d" % [
		_tr("ui_demo_next_chapter", "Continua no Capítulo 2: Cânion Vento Rubro!"),
		_tr("ui_sq1_short", "Primeiro Motor"),
		_tr("ui_yes", "Concluída") if sq1 else _tr("ui_no", "Não realizada"),
		_tr("ui_stew_short", "Ensopado Dourado"),
		_tr("ui_yes", "Sim") if cooked else _tr("ui_no", "Não"),
		photos,
	]
	_btn_submit.grab_focus()


func close_demo_end() -> void:
	visible = false


func _update_rating_buttons() -> void:
	for i in range(_rating_btns.size()):
		var b := _rating_btns[i]
		b.modulate = UIThemeBuilder.TEXT_GOLD if (i + 1) <= _selected_rating else Color(0.65, 0.70, 0.78, 0.85)


func _submit_feedback() -> void:
	var payload := {
		"timestamp": Time.get_datetime_string_from_system(true),
		"rating": _selected_rating,
		"comment": _comment_edit.text.strip_edges(),
		"sq1_completed": GameState != null and bool(GameState.get_flag("sq1_completed", false)),
		"locale": DataDB.current_locale if DataDB != null else "pt_BR",
	}
	var existing: Array = []
	if FileAccess.file_exists(FEEDBACK_PATH):
		var rf := FileAccess.open(FEEDBACK_PATH, FileAccess.READ)
		if rf != null:
			var parsed: Variant = JSON.parse_string(rf.get_as_text())
			rf.close()
			if parsed is Array:
				existing = parsed
	existing.append(payload)
	var json_str := JSON.stringify(existing, "\t")
	var wf := FileAccess.open(FEEDBACK_PATH, FileAccess.WRITE)
	if wf != null:
		wf.store_string(json_str)
		wf.close()
	if DisplayServer.get_name() != "headless":
		DisplayServer.clipboard_set(JSON.stringify(payload))
	_feedback_status.text = _tr("ui_feedback_saved", "Feedback salvo em user://demo_feedback.json e copiado!")


func _apply_theme_and_locale() -> void:
	var scale := UIThemeBuilder.get_text_scale()
	theme = UIThemeBuilder.build_theme(scale, false)
	if _title_label != null:
		_title_label.text = _tr("ui_demo_end_title", "Fim da Demo — Obrigado por jogar!")
		_title_label.add_theme_font_size_override("font_size", int(round(26.0 * scale)))
	if _btn_submit != null:
		_btn_submit.text = _tr("ui_submit_feedback", "Salvar & Copiar Feedback")
	if _btn_title != null:
		_btn_title.text = _tr("ui_back_title", "Voltar ao Título")
	if _btn_quit != null:
		_btn_quit.text = _tr("ui_quit", "Sair")


func _tr(key: String, fallback: String) -> String:
	if DataDB != null:
		return DataDB.tr_ui(key, fallback)
	return fallback
