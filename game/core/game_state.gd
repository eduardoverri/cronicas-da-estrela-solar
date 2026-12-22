extends Node

signal dialogue_started(npc_id: String)
signal dialogue_ended(npc_id: String)
signal solar_watch_received
signal hud_visibility_changed(is_visible: bool)

var is_dialogue_active: bool = false
var has_solar_watch: bool = false
var hud_visible: bool = true
var player_position: Vector2 = Vector2.ZERO
var map_bounds: Rect2 = Rect2(-1200.0, -675.0, 2400.0, 1350.0)

var party_members: Array[Dictionary] = [
	{
		"id": "kael",
		"name": "Kael",
		"hp": 180,
		"max_hp": 180,
		"sp": 65,
		"max_sp": 65,
		"color": Color(0.22, 0.45, 0.85),
		"avatar": "res://assets/porto_alvorada/portraits/portrait_kael.png",
	},
	{
		"id": "bram",
		"name": "Bram",
		"hp": 240,
		"max_hp": 240,
		"sp": 40,
		"max_sp": 40,
		"color": Color(0.75, 0.48, 0.25),
		"avatar": "res://assets/porto_alvorada/characters/char_bram_idle.png",
	},
	{
		"id": "lina",
		"name": "Lina",
		"hp": 140,
		"max_hp": 140,
		"sp": 85,
		"max_sp": 85,
		"color": Color(0.88, 0.58, 0.24),
		"avatar": "res://assets/porto_alvorada/characters/char_lina_idle.png",
	},
	{
		"id": "teo",
		"name": "Téo",
		"hp": 155,
		"max_hp": 155,
		"sp": 75,
		"max_sp": 75,
		"color": Color(0.20, 0.62, 0.58),
		"avatar": "res://assets/porto_alvorada/characters/char_teo_idle.png",
	},
]


func load_texture_safe(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if ResourceLoader.exists(path):
		var res := ResourceLoader.load(path)
		if res is Texture2D:
			return res
	return null


func begin_dialogue(npc_id: String) -> void:
	is_dialogue_active = true
	dialogue_started.emit(npc_id)


func end_dialogue(npc_id: String) -> void:
	is_dialogue_active = false
	if npc_id == "rei_regulo" and not has_solar_watch:
		has_solar_watch = true
		solar_watch_received.emit()
	dialogue_ended.emit(npc_id)


func toggle_hud() -> void:
	hud_visible = not hud_visible
	hud_visibility_changed.emit(hud_visible)
