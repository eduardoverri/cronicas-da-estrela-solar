extends Control

signal sequence_finished(npc_id: String)

@export var chars_per_second: float = 48.0

@onready var box_panel: PanelContainer = $BoxPanel
@onready var nameplate_panel: PanelContainer = $NameplatePanel
@onready var speaker_label: Label = $NameplatePanel/SpeakerLabel
@onready var portrait_frame: PanelContainer = $PortraitFrame
@onready var portrait_rect: TextureRect = $PortraitFrame/PortraitRect
@onready var text_label: Label = $BoxPanel/MarginContainer/TextLabel
@onready var advance_indicator: Label = $BoxPanel/AdvanceIndicator

var _lines: Array[Dictionary] = []
var _current_index: int = 0
var _current_npc_id: String = ""
var _full_text: String = ""
var _visible_chars: float = 0.0
var _is_typing: bool = false
var _pulse_time: float = 0.0


func _ready() -> void:
	_apply_styles()
	visible = false


func _process(delta: float) -> void:
	if not visible:
		return

	if _is_typing:
		_visible_chars += delta * chars_per_second
		var count: int = mini(int(_visible_chars), _full_text.length())
		text_label.visible_characters = count
		if count >= _full_text.length():
			_is_typing = false
			advance_indicator.visible = true
	else:
		_pulse_time += delta * 5.0
		advance_indicator.modulate.a = 0.55 + sin(_pulse_time) * 0.45


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		if _is_typing:
			_is_typing = false
			text_label.visible_characters = -1
			advance_indicator.visible = true
		else:
			_advance_line()


func start_dialogue(npc_id: String, lines: Array[Dictionary]) -> void:
	if lines.is_empty():
		return
	_current_npc_id = npc_id
	_lines = lines
	_current_index = 0
	GameState.begin_dialogue(npc_id)
	visible = true
	_show_current_line()


func _show_current_line() -> void:
	var entry: Dictionary = _lines[_current_index]
	var speaker: String = entry.get("speaker", "")
	var portrait_path: String = entry.get("portrait", "")
	_full_text = entry.get("text", "")

	speaker_label.text = speaker
	var tex := GameState.load_texture_safe(portrait_path)
	if tex != null:
		portrait_rect.texture = tex
		portrait_frame.visible = true
	else:
		portrait_rect.texture = null
		portrait_frame.visible = false

	text_label.text = _full_text
	text_label.visible_characters = 0
	_visible_chars = 0.0
	_is_typing = true
	advance_indicator.visible = false


func _advance_line() -> void:
	_current_index += 1
	if _current_index < _lines.size():
		_show_current_line()
	else:
		visible = false
		var finished_id := _current_npc_id
		_current_npc_id = ""
		_lines.clear()
		GameState.end_dialogue(finished_id)
		sequence_finished.emit(finished_id)


func _apply_styles() -> void:
	var box_style := StyleBoxFlat.new()
	box_style.bg_color = Color(0.070, 0.125, 0.215, 0.94)
	box_style.border_color = Color(0.788, 0.643, 0.365, 1.0)
	box_style.set_border_width_all(3)
	box_style.set_corner_radius_all(8)
	box_style.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
	box_style.shadow_size = 8
	box_panel.add_theme_stylebox_override("panel", box_style)

	var name_style := StyleBoxFlat.new()
	name_style.bg_color = Color(0.11, 0.21, 0.34, 0.98)
	name_style.border_color = Color(0.788, 0.643, 0.365, 1.0)
	name_style.set_border_width_all(2)
	name_style.set_corner_radius_all(5)
	name_style.content_margin_left = 18
	name_style.content_margin_right = 18
	name_style.content_margin_top = 4
	name_style.content_margin_bottom = 4
	nameplate_panel.add_theme_stylebox_override("panel", name_style)

	var portrait_style := StyleBoxFlat.new()
	portrait_style.bg_color = Color(0.06, 0.10, 0.18, 0.0)
	portrait_style.set_border_width_all(0)
	portrait_frame.add_theme_stylebox_override("panel", portrait_style)
