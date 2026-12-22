# res://tests/test_porto_alvorada.gd
# C:\Users\eduar\AppData\Local\Programs\Godot48\godot_console.exe --headless --path game --script res://tests/test_porto_alvorada.gd
extends SceneTree

var passed: int = 0
var failed: int = 0

const ALL_14_ASSETS: Array[String] = [
	"res://assets/porto_alvorada/bg/bg_sky_ocean.png",
	"res://assets/porto_alvorada/bg/bg_clouds.png",
	"res://assets/porto_alvorada/ground/ground_porto_alvorada.png",
	"res://assets/porto_alvorada/props/prop_torii_solar.png",
	"res://assets/porto_alvorada/props/prop_mureta_pedra.png",
	"res://assets/porto_alvorada/props/prop_grifo_azul.png",
	"res://assets/porto_alvorada/fg/fg_sakura_branches.png",
	"res://assets/porto_alvorada/characters/char_kael_idle.png",
	"res://assets/porto_alvorada/characters/char_kael_walk_sheet.png",
	"res://assets/porto_alvorada/characters/char_bram_idle.png",
	"res://assets/porto_alvorada/characters/char_lina_idle.png",
	"res://assets/porto_alvorada/characters/char_teo_idle.png",
	"res://assets/porto_alvorada/characters/char_rei_regulo_idle.png",
	"res://assets/porto_alvorada/portraits/portrait_rei_regulo.png",
	"res://assets/porto_alvorada/portraits/portrait_kael.png",
]


func _initialize() -> void:
	await run_tests()
	print("Results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func assert_true(cond: bool, label: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		push_error("FAIL %s: expected true, got false" % label)


func assert_eq(actual, expected, label: String) -> void:
	if actual == expected:
		passed += 1
	else:
		failed += 1
		push_error("FAIL %s: expected %s, got %s" % [label, str(expected), str(actual)])


func run_tests() -> void:
	await process_frame

	# 1. Verify all 14 assets load as non-null Texture2D
	for path: String in ALL_14_ASSETS:
		var exists := ResourceLoader.exists(path)
		assert_true(exists, "asset_exists:%s" % path)
		var tex := ResourceLoader.load(path)
		assert_true(tex != null and tex is Texture2D, "asset_loads_texture2d:%s" % path)

	# 2. Verify all portrait/avatar paths in porto_alvorada_pt_br.json load cleanly
	var json_file := FileAccess.open("res://data/porto_alvorada_pt_br.json", FileAccess.READ)
	assert_true(json_file != null, "json_open:porto_alvorada_pt_br.json")
	if json_file != null:
		var parsed = JSON.parse_string(json_file.get_as_text())
		json_file.close()
		assert_true(parsed is Dictionary, "json_valid_dict")
		if parsed is Dictionary:
			assert_true(parsed.has("rei_regulo"), "json_has_rei_regulo")
			for npc_key in parsed.keys():
				var lines = parsed[npc_key]
				if lines is Array:
					for i in range(lines.size()):
						var entry = lines[i]
						if entry is Dictionary and entry.has("portrait"):
							var p_path: String = entry["portrait"]
							var p_tex := ResourceLoader.load(p_path)
							assert_true(p_tex != null and p_tex is Texture2D, "json_portrait:%s[%d]" % [npc_key, i])

	# 3. Instantiate PortoAlvorada.tscn and add to SceneTree
	var packed := ResourceLoader.load("res://scenes/porto_alvorada/PortoAlvorada.tscn") as PackedScene
	assert_true(packed != null, "scene_load:PortoAlvorada.tscn")
	if packed == null:
		return

	var scene := packed.instantiate()
	assert_true(scene != null, "scene_instantiate:PortoAlvorada")
	if scene == null:
		return

	root.add_child(scene)
	await process_frame
	await process_frame

	# 4. Verify WorldYSort.y_sort_enabled == true
	var world_ysort := scene.get_node_or_null("WorldYSort") as Node2D
	assert_true(world_ysort != null, "node_exists:WorldYSort")
	if world_ysort != null:
		assert_eq(world_ysort.y_sort_enabled, true, "WorldYSort.y_sort_enabled")

	# 5. Verify scene sprite textures are non-null
	var sprite_paths: Array[String] = [
		"BackgroundParallax/SkyLayer/SkySprite",
		"BackgroundParallax/CloudsLayer/CloudsSprite",
		"GroundLayer/PlazaGroundSprite",
		"WorldYSort/ToriiEsquerda",
		"WorldYSort/ToriiDireita",
		"WorldYSort/MuretaFrontal",
		"WorldYSort/GrifoAzul",
		"ForegroundLayer/SakuraBranches",
		"WorldYSort/ReiReguloNPC/Sprite2D",
		"WorldYSort/BramNPC/Sprite2D",
		"WorldYSort/LinaNPC/Sprite2D",
		"WorldYSort/TeoNPC/Sprite2D",
		"WorldYSort/KaelPlayer/Sprite2D",
	]
	for node_path: String in sprite_paths:
		var sp := scene.get_node_or_null(node_path) as Sprite2D
		assert_true(sp != null, "sprite_node_exists:%s" % node_path)
		if sp != null:
			assert_true(sp.texture != null, "sprite_texture_non_null:%s" % node_path)

	# 6. Test KaelPlayer movement toward ReiReguloNPC
	var kael := scene.get_node_or_null("WorldYSort/KaelPlayer") as CharacterBody2D
	var rei := scene.get_node_or_null("WorldYSort/ReiReguloNPC") as Node2D
	var dialogue_box := scene.get_node_or_null("HUDLayer/HUDRoot/DialogueBox") as Control
	assert_true(kael != null, "node_exists:KaelPlayer")
	assert_true(rei != null, "node_exists:ReiReguloNPC")
	assert_true(dialogue_box != null, "node_exists:DialogueBox")

	if kael != null and rei != null and dialogue_box != null:
		var initial_pos: Vector2 = kael.position
		var bram := scene.get_node_or_null("WorldYSort/BramNPC") as Node2D
		var bram_initial: Vector2 = bram.position if bram != null else Vector2.ZERO
		assert_eq(dialogue_box.visible, false, "dialogue_box_initially_hidden")

		# Move left toward ReiReguloNPC (-220, 200) from (-75, 215)
		Input.action_press("move_left")
		for _i in range(22):
			await physics_frame
		assert_true(kael.sprite.texture is AtlasTexture, "kael_uses_walk_frame_when_moving")
		Input.action_release("move_left")
		await physics_frame

		assert_true(kael.position.x < initial_pos.x - 40.0, "kael_moved_left")
		assert_eq(kael.sprite.flip_h, true, "kael_flipped_left")
		if bram != null:
			assert_true(bram.position.distance_to(bram_initial) > 5.0, "bram_follows_kael")

		# Trigger interaction with ReiReguloNPC via interact action
		var ev := InputEventAction.new()
		ev.action = "interact"
		ev.pressed = true
		Input.parse_input_event(ev)
		await process_frame
		await process_frame

		var ev_rel := InputEventAction.new()
		ev_rel.action = "interact"
		ev_rel.pressed = false
		Input.parse_input_event(ev_rel)

		# Fallback check: if area overlap hasn't triggered yet in headless, trigger directly?
		# No, let's check if interact worked directly from proximity!
		assert_eq(dialogue_box.visible, true, "dialogue_box_opened_on_interact")
		var game_state := root.get_node_or_null("GameState")
		if game_state != null:
			assert_eq(game_state.is_dialogue_active, true, "game_state_dialogue_active")

		var speaker_label := dialogue_box.get_node_or_null("NameplatePanel/SpeakerLabel") as Label
		var text_label := dialogue_box.get_node_or_null("BoxPanel/MarginContainer/TextLabel") as Label
		var portrait_rect := dialogue_box.get_node_or_null("PortraitFrame/PortraitRect") as TextureRect
		assert_true(speaker_label != null and speaker_label.text == "Rei Régulo", "dialogue_speaker_rei_regulo")
		assert_true(text_label != null and text_label.text.contains("Festival da Partida"), "dialogue_canonical_text")
		assert_true(portrait_rect != null and portrait_rect.texture != null, "dialogue_portrait_loaded")

	# Clean up to avoid leaked resources on exit
	scene.queue_free()
	await process_frame
	await process_frame
