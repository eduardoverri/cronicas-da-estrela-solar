class_name UIThemeBuilder
extends RefCounted

const BG_HOLO := Color(0.059, 0.090, 0.165, 0.85)       # #0F172A @ 85%
const BG_HOLO_DARK := Color(0.035, 0.055, 0.110, 0.94)
const BG_HOLO_ALT := Color(0.094, 0.145, 0.255, 0.88)
const BORDER_GOLD := Color(0.984, 0.749, 0.141, 1.0)    # #FBBF24
const BORDER_CYAN := Color(0.220, 0.741, 0.973, 1.0)    # #38BDF8
const TEXT_LIGHT := Color(0.973, 0.980, 0.988, 1.0)     # #F8FAFC
const TEXT_MUTED := Color(0.796, 0.835, 0.882, 1.0)     # #CBD5E1
const TEXT_GOLD := Color(0.992, 0.878, 0.278, 1.0)      # #FDE047
const DANGER_RED := Color(0.937, 0.267, 0.267, 1.0)     # #EF4444
const HP_GREEN := Color(0.133, 0.773, 0.369, 1.0)       # #22C55E
const SP_CYAN := Color(0.220, 0.741, 0.973, 1.0)        # #38BDF8

const WARM_AMBER := Color(0.961, 0.620, 0.043, 1.0)     # #F59E0B
const WARM_WOOD := Color(0.271, 0.102, 0.012, 0.92)     # #451A03
const WARM_WOOD_HOVER := Color(0.420, 0.165, 0.035, 0.95)
const WARM_PARCHMENT := Color(0.996, 0.953, 0.780, 0.96)# #FEF3C7
const WARM_PARCHMENT_TEXT := Color(0.161, 0.114, 0.102, 1.0) # #291D1A

static var _portrait_cache: Dictionary = {}
static var _polaroid_cache: Dictionary = {}


static func get_text_scale() -> float:
	var ml := Engine.get_main_loop()
	if ml is SceneTree:
		var gs := (ml as SceneTree).root.get_node_or_null("GameState")
		if gs != null:
			return clampf(float(gs.get("settings").get("text_scale", 1.0)), 0.8, 2.0)
	return 1.0


static func build_holo_panel_style(
	border_color: Color = BORDER_GOLD,
	bg_color: Color = BG_HOLO,
	chamfer: int = 8,
	border_w: int = 2
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_color
	sb.border_color = border_color
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(chamfer)
	sb.corner_detail = 1
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	sb.shadow_color = Color(0.02, 0.04, 0.08, 0.55)
	sb.shadow_size = 4
	return sb


static func build_warm_panel_style(
	border_color: Color = WARM_AMBER,
	bg_color: Color = WARM_WOOD,
	chamfer: int = 6
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_color
	sb.border_color = border_color
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(chamfer)
	sb.corner_detail = 1
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	return sb


static func build_parchment_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = WARM_PARCHMENT
	sb.border_color = Color(0.706, 0.325, 0.035, 1.0)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(4)
	sb.corner_detail = 1
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	return sb


static func build_theme(text_scale: float = 1.0, warm: bool = false) -> Theme:
	var theme := Theme.new()
	var base_size := int(round(16.0 * clampf(text_scale, 0.85, 1.75)))
	theme.default_font_size = base_size

	var border_primary := WARM_AMBER if warm else BORDER_GOLD
	var bg_primary := WARM_WOOD if warm else BG_HOLO
	var bg_hover := WARM_WOOD_HOVER if warm else BG_HOLO_ALT

	var btn_normal := build_holo_panel_style(border_primary, bg_primary, 6, 2)
	var btn_hover := build_holo_panel_style(BORDER_CYAN if not warm else TEXT_GOLD, bg_hover, 6, 2)
	var btn_pressed := build_holo_panel_style(TEXT_GOLD, Color(0.14, 0.22, 0.36, 0.95) if not warm else Color(0.55, 0.22, 0.04, 0.98), 6, 3)
	var btn_focus := build_holo_panel_style(BORDER_CYAN if not warm else TEXT_GOLD, bg_hover, 6, 3)
	var btn_disabled := build_holo_panel_style(Color(0.35, 0.40, 0.48, 0.6), Color(0.06, 0.09, 0.14, 0.55), 6, 1)

	theme.set_stylebox("normal", "Button", btn_normal)
	theme.set_stylebox("hover", "Button", btn_hover)
	theme.set_stylebox("pressed", "Button", btn_pressed)
	theme.set_stylebox("focus", "Button", btn_focus)
	theme.set_stylebox("disabled", "Button", btn_disabled)
	theme.set_color("font_color", "Button", TEXT_LIGHT)
	theme.set_color("font_hover_color", "Button", TEXT_GOLD)
	theme.set_color("font_focus_color", "Button", TEXT_GOLD)
	theme.set_color("font_pressed_color", "Button", BORDER_CYAN)
	theme.set_color("font_disabled_color", "Button", Color(0.55, 0.60, 0.68, 0.7))
	theme.set_font_size("font_size", "Button", base_size)

	var panel_sb := build_warm_panel_style() if warm else build_holo_panel_style(border_primary, bg_primary, 8, 2)
	theme.set_stylebox("panel", "PanelContainer", panel_sb)

	theme.set_color("font_color", "Label", TEXT_LIGHT)
	theme.set_font_size("font_size", "Label", base_size)
	theme.set_color("default_color", "RichTextLabel", TEXT_LIGHT)
	theme.set_font_size("normal_font_size", "RichTextLabel", base_size)

	var bar_bg := StyleBoxFlat.new()
	bar_bg.bg_color = Color(0.06, 0.09, 0.15, 0.90)
	bar_bg.border_color = Color(0.28, 0.36, 0.48, 0.85)
	bar_bg.set_border_width_all(1)
	bar_bg.set_corner_radius_all(3)
	bar_bg.corner_detail = 1
	var bar_fill := StyleBoxFlat.new()
	bar_fill.bg_color = HP_GREEN if not warm else WARM_AMBER
	bar_fill.set_corner_radius_all(2)
	bar_fill.corner_detail = 1
	theme.set_stylebox("background", "ProgressBar", bar_bg)
	theme.set_stylebox("fill", "ProgressBar", bar_fill)

	var tab_panel := build_holo_panel_style(BORDER_CYAN, BG_HOLO_DARK, 8, 2)
	theme.set_stylebox("panel", "TabContainer", tab_panel)
	theme.set_stylebox("tab_selected", "TabContainer", btn_focus)
	theme.set_stylebox("tab_unselected", "TabContainer", btn_normal)
	theme.set_stylebox("tab_hovered", "TabContainer", btn_hover)
	theme.set_color("font_selected_color", "TabContainer", TEXT_GOLD)
	theme.set_color("font_unselected_color", "TabContainer", TEXT_MUTED)
	theme.set_font_size("font_size", "TabContainer", base_size)

	return theme


static func load_portrait(char_id: String, mood: String = "neutral") -> Texture2D:
	var clean_id := char_id.strip_edges().to_lower()
	var clean_mood := mood.strip_edges().to_lower()
	for suffix in ["_neutral", "_determined", "_smile", "_emotional", "_comic"]:
		if clean_id.ends_with(suffix):
			clean_mood = suffix.substr(1)
			clean_id = clean_id.substr(0, clean_id.length() - suffix.length())
			break
	match clean_id:
		"regulo":
			clean_id = "rei_regulo"
		"dario":
			clean_id = "mestre_dario"
		"nyx":
			clean_id = "capita_nyx"
	if clean_mood.is_empty():
		clean_mood = "neutral"
	var cache_key := "%s_%s" % [clean_id, clean_mood]
	if _portrait_cache.has(cache_key):
		return _portrait_cache[cache_key]

	var candidates: Array[String] = [
		"res://assets/portraits/%s_%s.png" % [clean_id, clean_mood],
		"res://assets/portraits/%s_neutral.png" % clean_id,
	]
	for path in candidates:
		if ResourceLoader.exists(path):
			var tex := load(path) as Texture2D
			if tex != null:
				_portrait_cache[cache_key] = tex
				return tex
		if FileAccess.file_exists(path):
			var img := Image.load_from_file(ProjectSettings.globalize_path(path))
			if img != null and not img.is_empty():
				var tex := ImageTexture.create_from_image(img)
				_portrait_cache[cache_key] = tex
				return tex

	var fallback := _build_procedural_portrait(clean_id, clean_mood)
	_portrait_cache[cache_key] = fallback
	return fallback


static func _build_procedural_portrait(char_id: String, mood: String) -> ImageTexture:
	var palette := {
		"kael": [Color("#1D4ED8"), Color("#38BDF8"), Color("#F5D0A9")],
		"bram": [Color("#B45309"), Color("#F59E0B"), Color("#E6B88A")],
		"lina": [Color("#EA580C"), Color("#FDE047"), Color("#FAD6B4")],
		"teo": [Color("#0F766E"), Color("#67E8F9"), Color("#F5D6B8")],
		"rei_regulo": [Color("#1E3A8A"), Color("#FBBF24"), Color("#EAC096")],
		"mestre_dario": [Color("#78350F"), Color("#D97706"), Color("#DFB48E")],
		"capita_nyx": [Color("#334155"), Color("#EF4444"), Color("#E2E8F0")],
	}
	var colors: Array = palette.get(char_id, [Color("#334155"), Color("#FBBF24"), Color("#F0C8A0")])
	var primary: Color = colors[0]
	var accent: Color = colors[1]
	var skin: Color = colors[2]

	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.06, 0.09, 0.16, 0.95))
	# Rim glow
	for y in range(64):
		for x in range(64):
			if x < 2 or x >= 62 or y < 2 or y >= 62:
				img.set_pixel(x, y, accent)
	# Shoulders
	for y in range(42, 62):
		for x in range(14, 50):
			img.set_pixel(x, y, primary)
	# Head
	for y in range(16, 42):
		for x in range(20, 44):
			img.set_pixel(x, y, skin)
	# Hair / brow
	for y in range(10, 22):
		for x in range(18, 46):
			img.set_pixel(x, y, primary.darkened(0.35))
	# Eyes
	var eye_col := Color("#101B33") if mood != "determined" else accent
	for x in [26, 27, 36, 37]:
		img.set_pixel(x, 28, eye_col)
		img.set_pixel(x, 29, eye_col)
	return ImageTexture.create_from_image(img)


static func build_polaroid_texture(photo_id: String) -> ImageTexture:
	if _polaroid_cache.has(photo_id):
		return _polaroid_cache[photo_id]

	var w := 320
	var h := 200
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)

	if photo_id == "foto_antiga_regulo_dario":
		# Sepia vintage photograph of young King Regulo & Master Dario beside Grifo Azul chassis
		for y in range(h):
			var sky_t := float(y) / float(h)
			var bg := Color(0.76, 0.65, 0.46).lerp(Color(0.45, 0.34, 0.22), sky_t)
			for x in range(w):
				var grain := sin(float(x * 13 + y * 7)) * 0.02
				img.set_pixel(x, y, Color(bg.r + grain, bg.g + grain, bg.b + grain, 1.0))
		# Workshop roof beam
		_fill_rect(img, 0, 0, w, 26, Color(0.30, 0.21, 0.14))
		# Grifo Azul chassis silhouette
		_fill_rect(img, 48, 118, 224, 52, Color(0.36, 0.28, 0.20))
		_fill_rect(img, 74, 98, 150, 24, Color(0.42, 0.33, 0.24))
		_fill_circle(img, 96, 168, 20, Color(0.20, 0.14, 0.10))
		_fill_circle(img, 224, 168, 20, Color(0.20, 0.14, 0.10))
		# Young Regulo & Dario standing side by side
		_fill_rect(img, 118, 66, 28, 56, Color(0.28, 0.20, 0.14))
		_fill_circle(img, 132, 54, 14, Color(0.68, 0.54, 0.38))
		_fill_rect(img, 168, 70, 30, 52, Color(0.34, 0.24, 0.16))
		_fill_circle(img, 183, 58, 14, Color(0.64, 0.50, 0.36))
	else:
		# campfire_mirante_oath: Night sky, stars, warm campfire, 4 silhouettes, coastal horizon
		for y in range(h):
			var t := float(y) / float(h)
			var col := Color(0.05, 0.09, 0.20).lerp(Color(0.11, 0.18, 0.32), t)
			if y > 135:
				col = Color(0.09, 0.13, 0.20)
			for x in range(w):
				img.set_pixel(x, y, col)
		# Stars
		var star_coords := [[28, 22], [65, 38], [112, 18], [160, 28], [215, 16], [268, 34], [295, 22], [44, 66], [248, 58]]
		for sc in star_coords:
			_fill_circle(img, sc[0], sc[1], 2, Color(0.98, 0.94, 0.72))
		# Campfire warm glow
		_fill_circle(img, 160, 148, 54, Color(0.96, 0.52, 0.12, 0.35), true)
		_fill_circle(img, 160, 152, 24, Color(0.98, 0.74, 0.18, 0.75), true)
		_fill_circle(img, 160, 155, 11, Color(1.0, 0.92, 0.55, 1.0), true)
		# 4 party silhouettes around the campfire
		_fill_rect(img, 78, 108, 24, 48, Color(0.92, 0.35, 0.08))   # Lina
		_fill_circle(img, 90, 96, 12, Color(0.95, 0.80, 0.65))
		_fill_rect(img, 112, 102, 24, 52, Color(0.06, 0.46, 0.43)) # Teo
		_fill_circle(img, 124, 90, 12, Color(0.95, 0.80, 0.65))
		_fill_rect(img, 184, 92, 30, 62, Color(0.70, 0.33, 0.05))  # Bram
		_fill_circle(img, 199, 80, 14, Color(0.90, 0.72, 0.54))
		_fill_rect(img, 222, 100, 24, 54, Color(0.11, 0.31, 0.85)) # Kael
		_fill_circle(img, 234, 88, 12, Color(0.95, 0.80, 0.65))

	var tex := ImageTexture.create_from_image(img)
	_polaroid_cache[photo_id] = tex
	return tex


static func _fill_rect(img: Image, rx: int, ry: int, rw: int, rh: int, col: Color) -> void:
	var w := img.get_width()
	var h := img.get_height()
	for y in range(maxi(0, ry), mini(h, ry + rh)):
		for x in range(maxi(0, rx), mini(w, rx + rw)):
			img.set_pixel(x, y, col)


static func _fill_circle(img: Image, cx: int, cy: int, r: int, col: Color, blend: bool = false) -> void:
	var w := img.get_width()
	var h := img.get_height()
	var r2 := r * r
	for y in range(maxi(0, cy - r), mini(h, cy + r + 1)):
		for x in range(maxi(0, cx - r), mini(w, cx + r + 1)):
			var dx := x - cx
			var dy := y - cy
			if dx * dx + dy * dy <= r2:
				if blend and col.a < 1.0:
					var base := img.get_pixel(x, y)
					img.set_pixel(x, y, base.lerp(Color(col.r, col.g, col.b, 1.0), col.a))
				else:
					img.set_pixel(x, y, col)
