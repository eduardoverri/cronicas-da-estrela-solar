extends Node2D

signal interacted(npc_id: String)

@export var npc_id: String = ""
@export var display_name: String = ""
@export var texture_path: String = ""
@export var flip_h: bool = false
@export var has_solid_body: bool = true
@export var fallback_color: Color = Color(0.85, 0.72, 0.35)
@export var follow_enabled: bool = false
@export var follow_distance: float = 95.0
@export var follow_speed: float = 305.0

@onready var contact_shadow: Sprite2D = $ContactShadow
@onready var sprite: Sprite2D = $Sprite2D
@onready var foot_body: StaticBody2D = $FootBody
@onready var foot_collider: CollisionShape2D = $FootBody/CollisionShape2D
@onready var prompt_bubble: PanelContainer = $PromptBubble

var _player_nearby: bool = false
var _bob_time: float = 0.0
var _prompt_base_y: float = -230.0
var _follow_target: Node2D = null
var _follow_active: bool = false


func _ready() -> void:
	_setup_shadow()
	_load_sprite()
	_setup_prompt_style()
	foot_collider.disabled = (not has_solid_body) or follow_enabled
	prompt_bubble.visible = false
	GameState.dialogue_started.connect(_on_dialogue_state_changed.bind(true))
	GameState.dialogue_ended.connect(_on_dialogue_state_changed.bind(false))


func set_follow_target(target: Node2D) -> void:
	_follow_target = target
	_follow_active = false


func _process(delta: float) -> void:
	_bob_time += delta * 3.0
	var is_walking_follow: bool = false

	if follow_enabled and _follow_target != null and not GameState.is_dialogue_active:
		var dist_to_player: float = global_position.distance_to(_follow_target.global_position)
		if dist_to_player > follow_distance + 20.0:
			_follow_active = true
		if _follow_active:
			var goal: Vector2 = _follow_target.global_position
			if _follow_target.has_method("get_trail_position"):
				goal = _follow_target.get_trail_position(follow_distance)
			var to_goal: Vector2 = goal - global_position
			if to_goal.length() > 8.0:
				is_walking_follow = true
				var step: Vector2 = to_goal.normalized() * minf(follow_speed * delta, to_goal.length())
				global_position += step
				if absf(step.x) > 0.2:
					sprite.flip_h = step.x < 0.0

	if is_walking_follow:
		sprite.position.y = absf(sin(_bob_time * 3.5)) * -5.0
		sprite.scale = Vector2(1.0 + sin(_bob_time * 7.0) * 0.02, 1.0 - sin(_bob_time * 7.0) * 0.02)
	else:
		sprite.position.y = 0.0
		var breath: float = sin(_bob_time * 0.8) * 0.012
		sprite.scale = Vector2(1.0 - breath * 0.3, 1.0 + breath)

	if prompt_bubble.visible:
		prompt_bubble.position.y = _prompt_base_y + sin(_bob_time * 1.8) * 4.0


func set_player_nearby(nearby: bool) -> void:
	_player_nearby = nearby
	_refresh_prompt_visibility()


func trigger_interact() -> void:
	if not npc_id.is_empty():
		interacted.emit(npc_id)


func _refresh_prompt_visibility() -> void:
	prompt_bubble.visible = _player_nearby and not GameState.is_dialogue_active


func _on_dialogue_state_changed(_id: String, _active: bool) -> void:
	_refresh_prompt_visibility()


func _load_sprite() -> void:
	var tex := GameState.load_texture_safe(texture_path)
	if tex == null:
		tex = _create_placeholder_texture(fallback_color, 88, 200)
	sprite.texture = tex
	sprite.centered = true
	sprite.flip_h = flip_h
	var h: float = float(tex.get_height())
	sprite.offset = Vector2(0.0, -h * 0.5)
	_prompt_base_y = -h - 46.0
	prompt_bubble.position = Vector2(-24.0, _prompt_base_y)


func _setup_shadow() -> void:
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(0.05, 0.07, 0.14, 0.40), Color(0.05, 0.07, 0.14, 0.0)])
	grad.offsets = PackedFloat32Array([0.0, 1.0])
	var grad_tex := GradientTexture2D.new()
	grad_tex.gradient = grad
	grad_tex.fill = GradientTexture2D.FILL_RADIAL
	grad_tex.fill_from = Vector2(0.5, 0.5)
	grad_tex.fill_to = Vector2(0.95, 0.5)
	grad_tex.width = 96
	grad_tex.height = 48
	contact_shadow.texture = grad_tex
	contact_shadow.scale = Vector2(0.85, 0.55)
	contact_shadow.position = Vector2(0.0, -2.0)


func _setup_prompt_style() -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.14, 0.24, 0.92)
	style.border_color = Color(0.82, 0.67, 0.36, 1.0)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	prompt_bubble.add_theme_stylebox_override("panel", style)


func _create_placeholder_texture(color: Color, w: int, h: int) -> ImageTexture:
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in range(h):
		for x in range(w):
			var nx := (float(x) / float(w) - 0.5) * 2.0
			var ny := (float(y) / float(h) - 0.5) * 2.0
			if nx * nx * 1.4 + ny * ny * 0.9 <= 0.85:
				img.set_pixel(x, y, color)
	return ImageTexture.create_from_image(img)
