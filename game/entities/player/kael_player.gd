extends CharacterBody2D

signal interact_requested(npc: Node)

@export var move_speed: float = 320.0
@export var texture_path: String = "res://assets/porto_alvorada/characters/char_kael_idle.png"
@export var walk_sheet_path: String = "res://assets/porto_alvorada/characters/char_kael_walk_sheet.png"
@export var walk_fps: float = 9.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var contact_shadow: Sprite2D = $ContactShadow
@onready var interaction_ray: Area2D = $InteractionRay
@onready var diorama_camera: Camera2D = $DioramaCamera

var _nearby_npcs: Array[Node] = []
var _anim_time: float = 0.0
var _walk_frame_timer: float = 0.0
var _walk_frame_idx: int = 0
var _base_sprite_pos: Vector2 = Vector2.ZERO
var _idle_texture: Texture2D = null
var _walk_frames: Array[Texture2D] = []
var _trail: Array[Vector2] = []


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	_setup_shadow()
	_load_sprite_texture()
	_configure_camera_limits()
	interaction_ray.area_entered.connect(_on_interaction_area_entered)
	interaction_ray.area_exited.connect(_on_interaction_area_exited)
	GameState.player_position = global_position
	_trail.clear()
	_trail.append(global_position)


func _physics_process(delta: float) -> void:
	if GameState.is_dialogue_active:
		velocity = Vector2.ZERO
		_update_procedural_animation(delta, false)
		return

	var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = input_dir * move_speed
	move_and_slide()

	GameState.player_position = global_position
	_record_trail()

	if absf(input_dir.x) > 0.05:
		sprite.flip_h = input_dir.x < 0.0

	_update_procedural_animation(delta, input_dir.length() > 0.05)


func get_trail_position(distance_px: float) -> Vector2:
	if _trail.is_empty():
		return global_position
	var accumulated: float = 0.0
	for i in range(_trail.size() - 1, 0, -1):
		var seg_len: float = _trail[i].distance_to(_trail[i - 1])
		if accumulated + seg_len >= distance_px and seg_len > 0.001:
			var t: float = (distance_px - accumulated) / seg_len
			return _trail[i].lerp(_trail[i - 1], t)
		accumulated += seg_len
	return _trail[0]


func _record_trail() -> void:
	if _trail.is_empty():
		_trail.append(global_position)
		return
	if _trail[_trail.size() - 1].distance_to(global_position) >= 8.0:
		_trail.append(global_position)
		if _trail.size() > 240:
			_trail.remove_at(0)


func _unhandled_input(event: InputEvent) -> void:
	if GameState.is_dialogue_active:
		return
	if event.is_action_pressed("interact"):
		var target := _get_closest_npc()
		if target != null:
			get_viewport().set_input_as_handled()
			interact_requested.emit(target)
			if target.has_method("trigger_interact"):
				target.trigger_interact()


func _update_procedural_animation(delta: float, is_moving: bool) -> void:
	if is_moving:
		_anim_time += delta * 12.0
		if not _walk_frames.is_empty():
			_walk_frame_timer += delta
			var frame_dur: float = 1.0 / maxf(walk_fps, 1.0)
			if _walk_frame_timer >= frame_dur:
				_walk_frame_timer -= frame_dur
				_walk_frame_idx = (_walk_frame_idx + 1) % _walk_frames.size()
			var wf := _walk_frames[_walk_frame_idx]
			if sprite.texture != wf:
				sprite.texture = wf
				sprite.offset = Vector2(0.0, -float(wf.get_height()) * 0.5)
			sprite.position = _base_sprite_pos
			sprite.scale = Vector2.ONE
		else:
			var bob: float = absf(sin(_anim_time)) * -6.0
			sprite.position = _base_sprite_pos + Vector2(0.0, bob)
			sprite.scale = Vector2(1.0 + sin(_anim_time * 2.0) * 0.02, 1.0 - sin(_anim_time * 2.0) * 0.02)
	else:
		_walk_frame_timer = 0.0
		_walk_frame_idx = 0
		if _idle_texture != null and sprite.texture != _idle_texture:
			sprite.texture = _idle_texture
			sprite.offset = Vector2(0.0, -float(_idle_texture.get_height()) * 0.5)
		_anim_time += delta * 2.6
		var breath: float = sin(_anim_time) * 0.015
		sprite.position = _base_sprite_pos
		sprite.scale = Vector2(1.0 - breath * 0.4, 1.0 + breath)


func _load_sprite_texture() -> void:
	var tex := GameState.load_texture_safe(texture_path)
	if tex == null:
		tex = _create_placeholder_texture(Color(0.20, 0.44, 0.86), 88, 200)
	_idle_texture = tex
	sprite.texture = tex
	sprite.centered = true
	sprite.offset = Vector2(0.0, -float(tex.get_height()) * 0.5)
	_base_sprite_pos = Vector2.ZERO

	_walk_frames.clear()
	var sheet := GameState.load_texture_safe(walk_sheet_path)
	if sheet != null and sheet.get_width() >= 400:
		var cell_w: int = sheet.get_width() / 4
		var cell_h: int = sheet.get_height()
		for i in range(4):
			var atlas := AtlasTexture.new()
			atlas.atlas = sheet
			atlas.region = Rect2(i * cell_w, 0, cell_w, cell_h)
			_walk_frames.append(atlas)


func _setup_shadow() -> void:
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(0.05, 0.07, 0.14, 0.42), Color(0.05, 0.07, 0.14, 0.0)])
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


func _configure_camera_limits() -> void:
	var bounds := GameState.map_bounds
	diorama_camera.limit_left = int(bounds.position.x)
	diorama_camera.limit_top = int(bounds.position.y)
	diorama_camera.limit_right = int(bounds.position.x + bounds.size.x)
	diorama_camera.limit_bottom = int(bounds.position.y + bounds.size.y)


func _on_interaction_area_entered(area: Area2D) -> void:
	var owner_node := area.get_parent()
	if owner_node != null and owner_node.has_method("set_player_nearby"):
		if not _nearby_npcs.has(owner_node):
			_nearby_npcs.append(owner_node)
		owner_node.set_player_nearby(true)


func _on_interaction_area_exited(area: Area2D) -> void:
	var owner_node := area.get_parent()
	if owner_node != null and owner_node.has_method("set_player_nearby"):
		_nearby_npcs.erase(owner_node)
		owner_node.set_player_nearby(false)


func _get_closest_npc() -> Node:
	var best: Node = null
	var best_dist: float = INF
	for npc in _nearby_npcs:
		if is_instance_valid(npc) and npc is Node2D:
			var dist := global_position.distance_squared_to((npc as Node2D).global_position)
			if dist < best_dist:
				best_dist = dist
				best = npc
	return best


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
