extends Node2D

const PATH_BG_SKY_OCEAN := "res://assets/porto_alvorada/bg/bg_sky_ocean.png"
const PATH_BG_CLOUDS := "res://assets/porto_alvorada/bg/bg_clouds.png"
const PATH_GROUND := "res://assets/porto_alvorada/ground/ground_porto_alvorada.png"
const PATH_TORII := "res://assets/porto_alvorada/props/prop_torii_solar.png"
const PATH_MURETA := "res://assets/porto_alvorada/props/prop_mureta_pedra.png"
const PATH_GRIFO := "res://assets/porto_alvorada/props/prop_grifo_azul.png"
const PATH_FG_SAKURA := "res://assets/porto_alvorada/fg/fg_sakura_branches.png"

@onready var sky_sprite: Sprite2D = $BackgroundParallax/SkyLayer/SkySprite
@onready var clouds_sprite: Sprite2D = $BackgroundParallax/CloudsLayer/CloudsSprite
@onready var plaza_ground_sprite: Sprite2D = $GroundLayer/PlazaGroundSprite

@onready var torii_esquerda: Sprite2D = $WorldYSort/ToriiEsquerda
@onready var torii_direita: Sprite2D = $WorldYSort/ToriiDireita
@onready var mureta_frontal: Sprite2D = $WorldYSort/MuretaFrontal
@onready var grifo_azul: Sprite2D = $WorldYSort/GrifoAzul

@onready var rei_regulo_npc: Node2D = $WorldYSort/ReiReguloNPC
@onready var bram_npc: Node2D = $WorldYSort/BramNPC
@onready var lina_npc: Node2D = $WorldYSort/LinaNPC
@onready var teo_npc: Node2D = $WorldYSort/TeoNPC
@onready var kael_player: CharacterBody2D = $WorldYSort/KaelPlayer

@onready var sakura_branches: Sprite2D = $ForegroundLayer/SakuraBranches
@onready var sakura_petals_vfx: GPUParticles2D = $ForegroundLayer/SakuraPetalsVFX
@onready var solar_watch_light: PointLight2D = $AtmosphereLayer/SolarWatchLight

@onready var dialogue_runner: DialogueRunner = $DialogueRunner
@onready var dialogue_box: Control = $HUDLayer/HUDRoot/DialogueBox
@onready var controls_hint: Control = $HUDLayer/HUDRoot/ControlsHint


func _ready() -> void:
	_load_environment_textures()
	_setup_atmosphere_and_vfx()
	_connect_npcs()
	_setup_party_followers()
	GameState.hud_visibility_changed.connect(_on_hud_visibility_changed)
	print("PortoAlvorada: scene ready")


func _setup_party_followers() -> void:
	var configs := [
		[bram_npc, 95.0],
		[lina_npc, 180.0],
		[teo_npc, 265.0],
	]
	for cfg in configs:
		var npc: Node2D = cfg[0]
		var dist: float = cfg[1]
		if npc != null and npc.has_method("set_follow_target"):
			npc.follow_enabled = true
			npc.follow_distance = dist
			npc.set_follow_target(kael_player)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_hud"):
		get_viewport().set_input_as_handled()
		GameState.toggle_hud()


func _on_hud_visibility_changed(is_visible: bool) -> void:
	controls_hint.visible = is_visible


func _connect_npcs() -> void:
	for npc in [rei_regulo_npc, bram_npc, lina_npc, teo_npc]:
		if npc != null and npc.has_signal("interacted"):
			npc.interacted.connect(_on_npc_interacted)


func _on_npc_interacted(npc_id: String) -> void:
	if GameState.is_dialogue_active:
		return
	var lines := dialogue_runner.get_dialogue(npc_id)
	if not lines.is_empty():
		dialogue_box.start_dialogue(npc_id, lines)


func _load_environment_textures() -> void:
	# Background sky & ocean
	var sky_tex := GameState.load_texture_safe(PATH_BG_SKY_OCEAN)
	if sky_tex != null:
		sky_sprite.texture = sky_tex
		var scale_x: float = 2400.0 / float(sky_tex.get_width())
		var scale_y: float = 1080.0 / float(sky_tex.get_height())
		var s: float = maxf(scale_x, scale_y)
		sky_sprite.scale = Vector2(s, s)
	else:
		sky_sprite.texture = _make_gradient_rect(2400, 1080, Color(0.55, 0.78, 0.96), Color(0.22, 0.62, 0.76))

	# Clouds
	var clouds_tex := GameState.load_texture_safe(PATH_BG_CLOUDS)
	if clouds_tex != null:
		clouds_sprite.texture = clouds_tex

	# Ground
	var ground_tex := GameState.load_texture_safe(PATH_GROUND)
	if ground_tex != null:
		plaza_ground_sprite.texture = ground_tex
		var gs_x: float = 2400.0 / float(ground_tex.get_width())
		var gs_y: float = 1350.0 / float(ground_tex.get_height())
		var gs: float = maxf(gs_x, gs_y)
		plaza_ground_sprite.scale = Vector2(gs, gs)
		GameState.map_bounds = Rect2(
			-float(ground_tex.get_width()) * gs * 0.5,
			-float(ground_tex.get_height()) * gs * 0.5,
			float(ground_tex.get_width()) * gs,
			float(ground_tex.get_height()) * gs
		)
	else:
		plaza_ground_sprite.texture = _make_gradient_rect(2400, 1350, Color(0.76, 0.73, 0.64), Color(0.56, 0.54, 0.48))

	# Y-Sorted Props (Bottom-Center pivot)
	_apply_bottom_center_prop(torii_esquerda, PATH_TORII, 500.0)
	_apply_bottom_center_prop(torii_direita, PATH_TORII, 360.0)
	_apply_bottom_center_prop(mureta_frontal, PATH_MURETA, 175.0)
	_apply_bottom_center_prop(grifo_azul, PATH_GRIFO, 240.0)

	# Foreground Sakura Branches
	var fg_tex := GameState.load_texture_safe(PATH_FG_SAKURA)
	if fg_tex != null:
		sakura_branches.texture = fg_tex
		var fg_s: float = maxf(1920.0 / float(fg_tex.get_width()), 1080.0 / float(fg_tex.get_height()))
		sakura_branches.scale = Vector2(fg_s, fg_s)


func _apply_bottom_center_prop(sprite: Sprite2D, path: String, target_height: float) -> void:
	var tex := GameState.load_texture_safe(path)
	if tex == null:
		return
	sprite.texture = tex
	sprite.centered = true
	var h: float = float(tex.get_height())
	sprite.offset = Vector2(0.0, -h * 0.5)
	if h > 0.0 and target_height > 0.0:
		var s: float = target_height / h
		sprite.scale = Vector2(s, s)


func _setup_atmosphere_and_vfx() -> void:
	# Solar pocket watch soft golden glow
	var light_grad := Gradient.new()
	light_grad.colors = PackedColorArray([Color(1.0, 0.88, 0.48, 0.9), Color(1.0, 0.80, 0.35, 0.0)])
	light_grad.offsets = PackedFloat32Array([0.0, 1.0])
	var light_tex := GradientTexture2D.new()
	light_tex.gradient = light_grad
	light_tex.fill = GradientTexture2D.FILL_RADIAL
	light_tex.fill_from = Vector2(0.5, 0.5)
	light_tex.fill_to = Vector2(0.95, 0.5)
	light_tex.width = 256
	light_tex.height = 256
	solar_watch_light.texture = light_tex

	# Sakura petals particle texture
	var img := Image.create(12, 8, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in range(8):
		for x in range(12):
			var nx: float = (float(x) / 12.0 - 0.5) * 2.0
			var ny: float = (float(y) / 8.0 - 0.5) * 2.0
			if nx * nx + ny * ny <= 0.85:
				img.set_pixel(x, y, Color(1.0, 0.78, 0.86, 0.92))
	sakura_petals_vfx.texture = ImageTexture.create_from_image(img)


func _make_gradient_rect(w: int, h: int, top_col: Color, bot_col: Color) -> GradientTexture2D:
	var grad := Gradient.new()
	grad.colors = PackedColorArray([top_col, bot_col])
	grad.offsets = PackedFloat32Array([0.0, 1.0])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill_from = Vector2(0.5, 0.0)
	tex.fill_to = Vector2(0.5, 1.0)
	tex.width = w
	tex.height = h
	return tex
