class_name DialogueRunner
extends Node

const DATA_PATH := "res://data/porto_alvorada_pt_br.json"

var _dialogues: Dictionary = {}


func _ready() -> void:
	_load_dialogues()


func _load_dialogues() -> void:
	if not FileAccess.file_exists(DATA_PATH):
		push_warning("DialogueRunner: missing data file at %s" % DATA_PATH)
		return
	var file := FileAccess.open(DATA_PATH, FileAccess.READ)
	if file == null:
		push_warning("DialogueRunner: failed to open %s" % DATA_PATH)
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		_dialogues = parsed
	else:
		push_warning("DialogueRunner: invalid JSON in %s" % DATA_PATH)


func get_dialogue(npc_id: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var raw: Variant = _dialogues.get(npc_id, [])
	if raw is Array:
		for item in raw:
			if item is Dictionary:
				result.append(item)
	return result
