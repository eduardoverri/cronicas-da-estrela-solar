class_name Interactable3D
extends Area3D

signal interacted(interact_id: String)
signal focus_changed(is_focused: bool)

@export var interact_id: String = ""
@export var prompt_key: String = "prompt_interact"
@export var prompt_fallback: String = "Examinar"
@export var interact_radius: float = 2.4
@export var indicator_height: float = 2.2
@export var indicator_color: Color = Color(0.984, 0.749, 0.141, 1.0)
@export var enabled: bool = true:
	set(value):
		enabled = value
		monitoring = value
		monitorable = value
		if is_instance_valid(_indicator_root):
			_indicator_root.visible = value

var _indicator_root: Node3D
var _diamond_mesh: MeshInstance3D
var _ring_mesh: MeshInstance3D
var _is_focused: bool = false
var _bob_time: float = 0.0


func _ready() -> void:
	collision_layer = 8
	collision_mask = 1
	monitoring = enabled
	monitorable = enabled

	var col := get_node_or_null("CollisionShape3D") as CollisionShape3D
	if col == null:
		col = CollisionShape3D.new()
		col.name = "CollisionShape3D"
		var sphere := SphereShape3D.new()
		sphere.radius = interact_radius
		col.shape = sphere
		add_child(col)

	_build_indicator()


func _build_indicator() -> void:
	_indicator_root = Node3D.new()
	_indicator_root.name = "IndicatorRoot"
	_indicator_root.position = Vector3(0.0, indicator_height, 0.0)
	_indicator_root.visible = enabled
	add_child(_indicator_root)

	_diamond_mesh = MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.24, 0.24, 0.24)
	_diamond_mesh.mesh = box
	_diamond_mesh.rotation_degrees = Vector3(45.0, 45.0, 0.0)

	var mat := StandardMaterial3D.new()
	mat.albedo_color = indicator_color
	mat.emission_enabled = true
	mat.emission = indicator_color
	mat.emission_energy_multiplier = 1.6
	mat.roughness = 0.3
	_diamond_mesh.material_override = mat
	_indicator_root.add_child(_diamond_mesh)

	_ring_mesh = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.55
	torus.outer_radius = 0.65
	_ring_mesh.mesh = torus
	_ring_mesh.position = Vector3(0.0, -indicator_height + 0.06, 0.0)
	var ring_mat := StandardMaterial3D.new()
	ring_mat.albedo_color = Color(0.22, 0.74, 0.97, 0.85)
	ring_mat.emission_enabled = true
	ring_mat.emission = Color(0.22, 0.74, 0.97, 1.0)
	ring_mat.emission_energy_multiplier = 1.2
	ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_ring_mesh.material_override = ring_mat
	_ring_mesh.visible = false
	_indicator_root.add_child(_ring_mesh)


func _process(delta: float) -> void:
	if not enabled or not is_instance_valid(_indicator_root):
		return
	_bob_time += delta
	var bob := sin(_bob_time * 3.0) * 0.12
	if is_instance_valid(_diamond_mesh):
		_diamond_mesh.position.y = bob
		_diamond_mesh.rotate_y(delta * 1.8)
	if is_instance_valid(_ring_mesh) and _is_focused:
		var pulse := 1.0 + sin(_bob_time * 5.0) * 0.08
		_ring_mesh.scale = Vector3(pulse, 1.0, pulse)


func set_focused(active: bool) -> void:
	if _is_focused == active:
		return
	_is_focused = active
	if is_instance_valid(_ring_mesh):
		_ring_mesh.visible = active
	if is_instance_valid(_diamond_mesh):
		_diamond_mesh.scale = Vector3.ONE * (1.35 if active else 1.0)
	focus_changed.emit(active)


func trigger() -> void:
	if not enabled:
		return
	interacted.emit(interact_id)


func get_prompt_text() -> String:
	if DataDB != null and not prompt_key.is_empty():
		return DataDB.tr_ui(prompt_key, prompt_fallback)
	return prompt_fallback
