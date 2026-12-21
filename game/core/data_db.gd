extends Node

signal locale_changed(new_locale: String)

var current_locale: String = "pt_BR"

var _characters: Dictionary = {}
var _character_order: Array[String] = ["kael", "bram", "lina", "teo"]
var _enemies: Dictionary = {}
var _combo_techs: Dictionary = {}
var _combo_order: Array[String] = []
var _items: Dictionary = {}
var _recipes: Dictionary = {}
var _dialogues_by_locale: Dictionary = {}
var _ui_strings: Dictionary = {}
var _loaded: bool = false


func _ready() -> void:
	reload_all()


func reload_all() -> void:
	_characters.clear()
	_enemies.clear()
	_combo_techs.clear()
	_combo_order.clear()
	_items.clear()
	_recipes.clear()
	_dialogues_by_locale.clear()
	_ui_strings.clear()

	var char_data := _load_json_dict("res://data/characters.json")
	if char_data.has("characters") and char_data["characters"] is Dictionary:
		_characters = char_data["characters"]
	elif not char_data.is_empty():
		_characters = char_data

	var enemy_data := _load_json_dict("res://data/enemies.json")
	if enemy_data.has("enemies") and enemy_data["enemies"] is Dictionary:
		_enemies = enemy_data["enemies"]
	elif not enemy_data.is_empty():
		_enemies = enemy_data

	var combo_data := _load_json_dict("res://data/combo_techs.json")
	if combo_data.has("combo_techs") and combo_data["combo_techs"] is Array:
		for entry in combo_data["combo_techs"]:
			if entry is Dictionary and entry.has("id"):
				var cid: String = str(entry["id"])
				_combo_techs[cid] = entry
				_combo_order.append(cid)
	elif combo_data.has("combo_techs") and combo_data["combo_techs"] is Dictionary:
		for cid in combo_data["combo_techs"]:
			var entry: Dictionary = combo_data["combo_techs"][cid]
			entry["id"] = cid
			_combo_techs[cid] = entry
			_combo_order.append(cid)

	var item_data := _load_json_dict("res://data/items_and_recipes.json")
	if item_data.has("items") and item_data["items"] is Dictionary:
		_items = item_data["items"]
	if item_data.has("recipes") and item_data["recipes"] is Dictionary:
		_recipes = item_data["recipes"]

	_dialogues_by_locale["pt_BR"] = _load_json_dict("res://data/dialogues_pt_BR.json")
	_dialogues_by_locale["en"] = _load_json_dict("res://data/dialogues_en.json")
	_ui_strings = _load_json_dict("res://data/ui_strings.json")
	_loaded = true


func set_locale(locale: String) -> void:
	var target := locale if locale in ["pt_BR", "en"] else "pt_BR"
	if target != current_locale:
		current_locale = target
		locale_changed.emit(current_locale)


func get_character(id: String) -> Dictionary:
	if _characters.has(id):
		return (_characters[id] as Dictionary).duplicate(true)
	return {}


func get_all_characters() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for cid in _character_order:
		if _characters.has(cid):
			var d: Dictionary = (_characters[cid] as Dictionary).duplicate(true)
			d["id"] = cid
			out.append(d)
	for cid in _characters.keys():
		if not (cid in _character_order):
			var d: Dictionary = (_characters[cid] as Dictionary).duplicate(true)
			d["id"] = cid
			out.append(d)
	return out


func get_enemy(id: String) -> Dictionary:
	if _enemies.has(id):
		return (_enemies[id] as Dictionary).duplicate(true)
	return {}


func get_combo_tech(id: String) -> Dictionary:
	if _combo_techs.has(id):
		return (_combo_techs[id] as Dictionary).duplicate(true)
	return {}


func get_all_combo_techs() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for cid in _combo_order:
		if _combo_techs.has(cid):
			out.append((_combo_techs[cid] as Dictionary).duplicate(true))
	return out


func get_item(id: String) -> Dictionary:
	if _items.has(id):
		return (_items[id] as Dictionary).duplicate(true)
	return {}


func get_recipe(id: String) -> Dictionary:
	if _recipes.has(id):
		return (_recipes[id] as Dictionary).duplicate(true)
	return {}


func get_dialogue(seq_id: String) -> Array:
	var loc_dict: Dictionary = _dialogues_by_locale.get(current_locale, {})
	if loc_dict.has(seq_id) and loc_dict[seq_id] is Array:
		return (loc_dict[seq_id] as Array).duplicate(true)
	var fallback: Dictionary = _dialogues_by_locale.get("pt_BR", {})
	if fallback.has(seq_id) and fallback[seq_id] is Array:
		return (fallback[seq_id] as Array).duplicate(true)
	return []


func tr_ui(key: String, default_text: String = "") -> String:
	var loc_tbl: Variant = _ui_strings.get(current_locale, {})
	if loc_tbl is Dictionary and (loc_tbl as Dictionary).has(key):
		return str((loc_tbl as Dictionary)[key])
	var fb_tbl: Variant = _ui_strings.get("pt_BR", {})
	if fb_tbl is Dictionary and (fb_tbl as Dictionary).has(key):
		return str((fb_tbl as Dictionary)[key])
	return default_text if not default_text.is_empty() else key


func is_loaded() -> bool:
	return _loaded


func _load_json_dict(res_path: String) -> Dictionary:
	if not FileAccess.file_exists(res_path):
		return {}
	var f := FileAccess.open(res_path, FileAccess.READ)
	if f == null:
		return {}
	var raw := f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(raw)
	if parsed is Dictionary:
		return parsed
	return {}
