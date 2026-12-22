extends PanelContainer

@onready var map_canvas: Control = $MarginContainer/MapCanvas


func _ready() -> void:
	_apply_panel_style()
	map_canvas.draw.connect(_on_map_canvas_draw)
	GameState.hud_visibility_changed.connect(_on_hud_visibility_changed)


func _process(_delta: float) -> void:
	if visible:
		map_canvas.queue_redraw()


func _on_hud_visibility_changed(is_visible: bool) -> void:
	visible = is_visible


func _apply_panel_style() -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.075, 0.133, 0.227, 0.90)
	style.border_color = Color(0.788, 0.643, 0.365, 1.0)
	style.set_border_width_all(3)
	style.set_corner_radius_all(6)
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	style.shadow_size = 6
	add_theme_stylebox_override("panel", style)


func _on_map_canvas_draw() -> void:
	var rect := Rect2(Vector2.ZERO, map_canvas.size)
	if rect.size.x <= 0.0 or rect.size.y <= 0.0:
		return

	# Base land / plaza
	map_canvas.draw_rect(rect, Color(0.28, 0.48, 0.34, 1.0))

	# Ocean at top-right
	var ocean_poly := PackedVector2Array([
		Vector2(0.0, 0.0),
		Vector2(rect.size.x, 0.0),
		Vector2(rect.size.x, rect.size.y * 0.56),
		Vector2(rect.size.x * 0.64, rect.size.y * 0.38),
		Vector2(rect.size.x * 0.18, rect.size.y * 0.24),
		Vector2(0.0, rect.size.y * 0.32),
	])
	map_canvas.draw_colored_polygon(ocean_poly, Color(0.24, 0.58, 0.72, 1.0))

	# Canal / bridge water on left
	map_canvas.draw_rect(
		Rect2(0.0, rect.size.y * 0.44, rect.size.x * 0.28, rect.size.y * 0.18),
		Color(0.26, 0.62, 0.74, 1.0)
	)
	# Red bridge
	map_canvas.draw_rect(
		Rect2(rect.size.x * 0.05, rect.size.y * 0.48, rect.size.x * 0.22, rect.size.y * 0.10),
		Color(0.78, 0.26, 0.22, 1.0)
	)

	# Central stone plaza circle
	var plaza_center := Vector2(rect.size.x * 0.50, rect.size.y * 0.58)
	map_canvas.draw_circle(plaza_center, rect.size.x * 0.25, Color(0.84, 0.80, 0.70, 1.0))
	map_canvas.draw_arc(plaza_center, rect.size.x * 0.25, 0.0, TAU, 32, Color(0.65, 0.58, 0.46, 1.0), 1.5)

	# Coastal road bottom-right
	var road_poly := PackedVector2Array([
		Vector2(rect.size.x * 0.55, rect.size.y * 0.72),
		Vector2(rect.size.x, rect.size.y * 0.60),
		Vector2(rect.size.x, rect.size.y * 0.92),
		Vector2(rect.size.x * 0.62, rect.size.y),
	])
	map_canvas.draw_colored_polygon(road_poly, Color(0.45, 0.47, 0.50, 1.0))

	# Torii markers
	map_canvas.draw_rect(Rect2(rect.size.x * 0.34, rect.size.y * 0.40, 8, 5), Color(0.88, 0.24, 0.18))
	map_canvas.draw_rect(Rect2(rect.size.x * 0.68, rect.size.y * 0.48, 8, 5), Color(0.88, 0.24, 0.18))

	# Grifo Azul marker
	map_canvas.draw_rect(Rect2(rect.size.x * 0.76, rect.size.y * 0.70, 14, 8), Color(0.16, 0.46, 0.88))

	# Kael real-time marker
	var bounds := GameState.map_bounds
	var norm_x := clampf((GameState.player_position.x - bounds.position.x) / bounds.size.x, 0.04, 0.96)
	var norm_y := clampf((GameState.player_position.y - bounds.position.y) / bounds.size.y, 0.04, 0.96)
	var player_pt := Vector2(norm_x * rect.size.x, norm_y * rect.size.y)

	map_canvas.draw_circle(player_pt, 7.0, Color(0.08, 0.14, 0.24, 0.85))
	var arrow := PackedVector2Array([
		player_pt + Vector2(0, -6),
		player_pt + Vector2(5, 5),
		player_pt + Vector2(0, 2),
		player_pt + Vector2(-5, 5),
	])
	map_canvas.draw_colored_polygon(arrow, Color(0.32, 0.92, 1.0, 1.0))
