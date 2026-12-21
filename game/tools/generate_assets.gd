extends SceneTree

const SPRITES_DIR := "res://assets/sprites"
const PORTRAITS_DIR := "res://assets/portraits"
const TEXTURES_DIR := "res://assets/textures"
const VFX_DIR := "res://assets/vfx"
const AUDIO_DIR := "res://assets/audio"

const SAMPLE_RATE := 22050


func _initialize() -> void:
	_ensure_dirs()
	var png_count := 0
	var wav_count := 0

	png_count += _generate_all_sprites()
	png_count += _generate_all_portraits()
	png_count += _generate_all_textures()
	png_count += _generate_all_vfx()
	wav_count += _generate_all_audio()

	print("Generated %d PNGs and %d WAVs successfully." % [png_count, wav_count])
	quit(0)


func _ensure_dirs() -> void:
	for d in [SPRITES_DIR, PORTRAITS_DIR, TEXTURES_DIR, VFX_DIR, AUDIO_DIR]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(d))


# ---------------------------------------------------------------------------
# COLOR & PIXEL HELPERS (Albedo clamped [10..244], faceted Y+ normal)
# ---------------------------------------------------------------------------

func _clamp_albedo(c: Color) -> Color:
	var lo := 10.0 / 255.0
	var hi := 244.0 / 255.0
	return Color(
		clampf(c.r, lo, hi),
		clampf(c.g, lo, hi),
		clampf(c.b, lo, hi),
		c.a
	)


func _set_px(img: Image, x: int, y: int, c: Color, clamp_col: bool = true) -> void:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
		return
	img.set_pixel(x, y, _clamp_albedo(c) if clamp_col else c)


func _fill_rect(img: Image, x0: int, y0: int, w: int, h: int, c: Color, clamp_col: bool = true) -> void:
	var col := _clamp_albedo(c) if clamp_col else c
	for y in range(y0, y0 + h):
		if y < 0 or y >= img.get_height():
			continue
		for x in range(x0, x0 + w):
			if x < 0 or x >= img.get_width():
				continue
			img.set_pixel(x, y, col)


func _fill_circle(img: Image, cx: int, cy: int, r: int, c: Color, clamp_col: bool = true) -> void:
	var col := _clamp_albedo(c) if clamp_col else c
	var r2 := r * r
	for y in range(cy - r, cy + r + 1):
		if y < 0 or y >= img.get_height():
			continue
		for x in range(cx - r, cx + r + 1):
			if x < 0 or x >= img.get_width():
				continue
			var dx := x - cx
			var dy := y - cy
			if dx * dx + dy * dy <= r2:
				img.set_pixel(x, y, col)


func _draw_line(img: Image, x0: int, y0: int, x1: int, y1: int, c: Color, thickness: int = 1, clamp_col: bool = true) -> void:
	var steps := maxi(1, maxi(absi(x1 - x0), absi(y1 - y0)))
	for i in range(steps + 1):
		var t := float(i) / float(steps)
		var px := int(round(lerpf(float(x0), float(x1), t)))
		var py := int(round(lerpf(float(y0), float(y1), t)))
		if thickness <= 1:
			_set_px(img, px, py, c, clamp_col)
		else:
			_fill_circle(img, px, py, thickness / 2, c, clamp_col)


func _apply_sel_out(img: Image, cell_w: int, cell_h: int, frames: int) -> void:
	var copy := img.duplicate() as Image
	for f in frames:
		var ox := f * cell_w
		for y in range(2, cell_h - 2):
			for x in range(ox + 2, ox + cell_w - 2):
				var cur := copy.get_pixel(x, y)
				if cur.a > 0.1:
					continue
				var neighbor := Color(0, 0, 0, 0)
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var nc := copy.get_pixel(x + d.x, y + d.y)
					if nc.a > 0.5:
						neighbor = nc
						break
				if neighbor.a > 0.5:
					var outline := _clamp_albedo(Color(neighbor.r * 0.28, neighbor.g * 0.26, neighbor.b * 0.34, 1.0))
					img.set_pixel(x, y, outline)


func _build_faceted_normal_from_sprite(albedo: Image) -> Image:
	var w := albedo.get_width()
	var h := albedo.get_height()
	var nrm := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in w:
			var c := albedo.get_pixel(x, y)
			if c.a < 0.1:
				nrm.set_pixel(x, y, Color(0.5, 0.5, 1.0, 1.0))
				continue
			var lx := albedo.get_pixel(maxi(0, x - 1), y)
			var rx := albedo.get_pixel(mini(w - 1, x + 1), y)
			var uy := albedo.get_pixel(x, maxi(0, y - 1))
			var dy := albedo.get_pixel(x, mini(h - 1, y + 1))

			var hl := lx.get_luminance() * lx.a
			var hr := rx.get_luminance() * rx.a
			var hu := uy.get_luminance() * uy.a
			var hd := dy.get_luminance() * dy.a

			var dx_val := clampf((hl - hr) * 1.4, -0.65, 0.65)
			var dy_val := clampf((hd - hu) * 1.4, -0.65, 0.65) # Y+ OpenGL
			var v := Vector3(dx_val, dy_val, 1.0).normalized()
			nrm.set_pixel(x, y, Color(v.x * 0.5 + 0.5, v.y * 0.5 + 0.5, v.z * 0.5 + 0.5, 1.0))
	return nrm


func _save_png(img: Image, res_path: String) -> int:
	img.save_png(ProjectSettings.globalize_path(res_path))
	return 1


# ---------------------------------------------------------------------------
# 1. SPRITESHEETS (30 PNGs)
# ---------------------------------------------------------------------------

func _generate_all_sprites() -> int:
	var count := 0
	var specs := {
		"kael": {
			"height": 51, "width": 16, "primary": Color("#1E3A6D"), "secondary": Color("#F4EFE6"),
			"pants": Color("#2C303A"), "hair": Color("#3B241C"), "skin": Color("#E8B896"),
			"accent": Color("#F5B73B"), "emit": Color("#5CF2FF"), "weapon": "sword",
		},
		"bram": {
			"height": 57, "width": 22, "primary": Color("#4A525D"), "secondary": Color("#D9CBB8"),
			"pants": Color("#3E312B"), "hair": Color("#6E3224"), "skin": Color("#D69B72"),
			"accent": Color("#B84A2E"), "emit": Color("#FF7A1A"), "weapon": "hammer",
		},
		"lina": {
			"height": 48, "width": 15, "primary": Color("#E89B2D"), "secondary": Color("#2CA6A4"),
			"pants": Color("#2B2A2F"), "hair": Color("#C84B28"), "skin": Color("#F2C6A7"),
			"accent": Color("#C98A42"), "emit": Color("#FFE64D"), "weapon": "cannon",
		},
		"teo": {
			"height": 53, "width": 16, "primary": Color("#2F6B5E"), "secondary": Color("#EDEAE2"),
			"pants": Color("#1E242E"), "hair": Color("#181E29"), "skin": Color("#EED0BA"),
			"accent": Color("#7A4B2A"), "emit": Color("#3CE8B5"), "weapon": "daggers",
		},
		"rei_regulo": {
			"height": 58, "width": 19, "primary": Color("#1E3A6D"), "secondary": Color("#F4EFE6"),
			"pants": Color("#1E242E"), "hair": Color("#4A3528"), "skin": Color("#E0AF8E"),
			"accent": Color("#F5B73B"), "emit": Color("#FDE047"), "weapon": "watch",
		},
		"mestre_dario": {
			"height": 54, "width": 20, "primary": Color("#8C7355"), "secondary": Color("#D9CBB8"),
			"pants": Color("#4A3B2C"), "hair": Color("#D8DCE3"), "skin": Color("#DDA680"),
			"accent": Color("#C98A42"), "emit": Color("#38BDF8"), "weapon": "wrench",
		},
		"capita_nyx": {
			"height": 54, "width": 16, "primary": Color("#A7B2BF"), "secondary": Color("#22262E"),
			"pants": Color("#181B20"), "hair": Color("#DCE3EC"), "skin": Color("#E8C4B4"),
			"accent": Color("#9D6BFF"), "emit": Color("#9D6BFF"), "weapon": "nodachi",
		},
		"soldado_cinza": {
			"height": 54, "width": 18, "primary": Color("#475569"), "secondary": Color("#27272A"),
			"pants": Color("#18181B"), "hair": Color("#334155"), "skin": Color("#94A3B8"),
			"accent": Color("#EF4444"), "emit": Color("#EF4444"), "weapon": "rifle",
		},
	}

	for id in specs.keys():
		count += _build_humanoid_sheet(id, specs[id])

	count += _build_crab_sheet("caranguejo_blindado")
	count += _build_blindado_mk1_sheet("blindado_mk1")
	return count


func _build_humanoid_sheet(id: String, s: Dictionary) -> int:
	var cw := 64
	var ch := 64
	var frames := 6
	var albedo := Image.create(cw * frames, ch, false, Image.FORMAT_RGBA8)
	var emission := Image.create(cw * frames, ch, false, Image.FORMAT_RGBA8)
	emission.fill(Color(0, 0, 0, 1))

	var h := int(s["height"])
	var w := int(s["width"])
	var base_y := 61 # 2px bottom padding -> soles at y=61

	for f in frames:
		var ox := f * cw
		var cx := ox + 32
		var bob := 1 if (f == 1 or f == 3) else 0
		var lean := 2 if (f == 2 or f == 3 or f == 4) else 0
		var sit_drop := 8 if (f == 5 and id in ["kael", "bram", "lina", "teo"]) else 0
		var foot_y := base_y - sit_drop

		# Legs
		var leg_spread := 5 if (f == 2 or f == 4) else (2 if f == 3 else 3)
		_fill_rect(albedo, cx - leg_spread - 2, foot_y - 16 + bob, 4, 16 - bob, s["pants"])
		_fill_rect(albedo, cx + leg_spread - 2, foot_y - 16 + bob, 4, 16 - bob, s["pants"])
		# Boots
		_fill_rect(albedo, cx - leg_spread - 3, foot_y - 3, 6, 4, s["accent"])
		_fill_rect(albedo, cx + leg_spread - 2, foot_y - 3, 6, 4, s["accent"])

		# Torso
		var torso_h := int(h * 0.34)
		var torso_y := foot_y - 15 - torso_h + bob
		_fill_rect(albedo, cx - w / 2 + lean, torso_y, w, torso_h, s["primary"])
		_fill_rect(albedo, cx - w / 4 + lean, torso_y + 2, w / 2, torso_h - 4, s["secondary"])
		# Obi / belt
		_fill_rect(albedo, cx - w / 2 + lean, torso_y + torso_h - 4, w, 3, s["accent"])

		# Head
		var head_y := torso_y - 11
		_fill_circle(albedo, cx + lean, head_y, 7, s["skin"])
		# Hair
		_fill_rect(albedo, cx - 7 + lean, head_y - 8, 14, 6, s["hair"])
		if id == "lina":
			_fill_circle(albedo, cx - 8 + lean, head_y - 5, 3, s["hair"])
			_fill_circle(albedo, cx + 8 + lean, head_y - 5, 3, s["hair"])
			_fill_rect(albedo, cx - 5 + lean, head_y - 5, 10, 3, s["secondary"]) # goggles
		elif id == "teo":
			_fill_rect(albedo, cx - 4 + lean, head_y - 2, 8, 2, Color("#E2E8F0")) # glasses
		elif id == "kael":
			_fill_rect(albedo, cx - 2 + lean, head_y - 10, 4, 3, s["hair"])
			_fill_rect(albedo, cx + 1 + lean, head_y - 8, 3, 2, s["accent"])
		elif id == "soldado_cinza":
			_fill_rect(albedo, cx - 5 + lean, head_y - 3, 10, 3, s["accent"])
			_fill_rect(emission, cx - 4 + lean, head_y - 2, 8, 2, s["emit"], false)

		# Weapon
		var arm_x := cx + w / 2 + lean + 2
		var arm_y := torso_y + 5
		if f == 4:
			arm_x += 6
			arm_y -= 3
		elif f == 5:
			arm_y -= 5

		match str(s["weapon"]):
			"sword", "nodachi":
				var sw_len := 22 if str(s["weapon"]) == "sword" else 26
				_draw_line(albedo, arm_x - 2, arm_y + 2, arm_x + sw_len / 2, arm_y - sw_len + 6, Color("#D7E6F5"), 2)
				_draw_line(emission, arm_x, arm_y, arm_x + sw_len / 2, arm_y - sw_len + 6, s["emit"], 1, false)
				_fill_rect(albedo, arm_x - 3, arm_y + 1, 4, 3, s["accent"])
			"hammer":
				_draw_line(albedo, arm_x - 4, arm_y + 8, arm_x + 8, arm_y - 12, Color("#78350F"), 2)
				_fill_rect(albedo, arm_x + 3, arm_y - 18, 10, 14, Color("#4A525D"))
				_fill_rect(emission, arm_x + 6, arm_y - 15, 4, 8, s["emit"], false)
			"cannon":
				_fill_rect(albedo, arm_x - 4, arm_y - 3, 16, 6, Color("#C98A42"))
				_fill_rect(emission, arm_x + 4, arm_y - 2, 5, 4, s["emit"], false)
			"daggers":
				_draw_line(albedo, cx - w / 2 - 4, arm_y, cx - w / 2 - 11, arm_y + 9, Color("#CBD5E1"), 2)
				_draw_line(albedo, arm_x, arm_y, arm_x + 9, arm_y + 8, Color("#CBD5E1"), 2)
				_set_px(emission, cx - w / 2 - 11, arm_y + 11, s["emit"], false)
				_set_px(emission, arm_x + 9, arm_y + 10, s["emit"], false)
			"watch":
				_fill_circle(emission, cx + 3, torso_y + 7, 2, s["emit"], false)
			"wrench":
				_draw_line(albedo, arm_x - 2, arm_y + 4, arm_x + 9, arm_y - 8, Color("#94A3B8"), 2)
			"rifle":
				_fill_rect(albedo, arm_x - 3, arm_y - 1, 14, 4, Color("#334155"))

	_apply_sel_out(albedo, cw, ch, frames)
	var normal := _build_faceted_normal_from_sprite(albedo)
	var c := 0
	c += _save_png(albedo, "%s/%s_sheet.png" % [SPRITES_DIR, id])
	c += _save_png(normal, "%s/%s_sheet_normal.png" % [SPRITES_DIR, id])
	c += _save_png(emission, "%s/%s_sheet_emission.png" % [SPRITES_DIR, id])
	return c


func _build_crab_sheet(id: String) -> int:
	var cw := 64
	var ch := 64
	var frames := 6
	var albedo := Image.create(cw * frames, ch, false, Image.FORMAT_RGBA8)
	var emission := Image.create(cw * frames, ch, false, Image.FORMAT_RGBA8)
	emission.fill(Color(0, 0, 0, 1))

	for f in frames:
		var cx := f * cw + 32
		var by := 60 - (1 if f % 2 == 1 else 0)
		# Armored shell
		_fill_circle(albedo, cx, by - 16, 15, Color("#3B4754"))
		_fill_circle(albedo, cx, by - 18, 12, Color("#64748B"))
		_fill_rect(albedo, cx - 10, by - 22, 20, 4, Color("#C88A3B"))
		# Claws
		var claw_off := 4 if f == 4 else 0
		_fill_circle(albedo, cx - 18 - claw_off, by - 18, 6, Color("#B45309"))
		_fill_circle(albedo, cx + 18 + claw_off, by - 18, 6, Color("#B45309"))
		# Red eyes
		_fill_rect(albedo, cx - 6, by - 14, 4, 3, Color("#EF4444"))
		_fill_rect(albedo, cx + 2, by - 14, 4, 3, Color("#EF4444"))
		_fill_rect(emission, cx - 6, by - 14, 4, 3, Color("#EF4444"), false)
		_fill_rect(emission, cx + 2, by - 14, 4, 3, Color("#EF4444"), false)
		# Legs
		for l in [-12, -6, 6, 12]:
			_draw_line(albedo, cx + l, by - 8, cx + l + (2 if l > 0 else -2), by, Color("#334155"), 2)

	_apply_sel_out(albedo, cw, ch, frames)
	var normal := _build_faceted_normal_from_sprite(albedo)
	var c := 0
	c += _save_png(albedo, "%s/%s_sheet.png" % [SPRITES_DIR, id])
	c += _save_png(normal, "%s/%s_sheet_normal.png" % [SPRITES_DIR, id])
	c += _save_png(emission, "%s/%s_sheet_emission.png" % [SPRITES_DIR, id])
	return c


func _build_blindado_mk1_sheet(id: String) -> int:
	var cw := 96
	var ch := 96
	var frames := 6
	var albedo := Image.create(cw * frames, ch, false, Image.FORMAT_RGBA8)
	var emission := Image.create(cw * frames, ch, false, Image.FORMAT_RGBA8)
	emission.fill(Color(0, 0, 0, 1))

	for f in frames:
		var cx := f * cw + 48
		var by := 92 - (2 if f == 1 or f == 3 else 0)
		var punch := 8 if f == 4 else 0

		# Heavy treads
		_fill_rect(albedo, cx - 32, by - 14, 24, 14, Color("#1E2028"))
		_fill_rect(albedo, cx + 8, by - 14, 24, 14, Color("#1E2028"))
		_fill_rect(albedo, cx - 30, by - 11, 20, 8, Color("#3F4450"))
		_fill_rect(albedo, cx + 10, by - 11, 20, 8, Color("#3F4450"))

		# Brutalist legs & waist
		_fill_rect(albedo, cx - 22, by - 28, 44, 15, Color("#374151"))
		_fill_rect(albedo, cx - 14, by - 32, 28, 8, Color("#1F2937"))

		# Massive chest & shoulder pauldrons
		_fill_rect(albedo, cx - 28, by - 64, 56, 34, Color("#4B5563"))
		_fill_rect(albedo, cx - 22, by - 58, 44, 22, Color("#6B7280"))
		_fill_rect(albedo, cx - 36, by - 68, 16, 22, Color("#374151"))
		_fill_rect(albedo, cx + 20, by - 68, 16, 22, Color("#374151"))

		# Heavy arms
		_fill_rect(albedo, cx - 40 - punch, by - 48, 14, 26, Color("#374151"))
		_fill_rect(albedo, cx + 26 + punch, by - 48, 14, 26, Color("#374151"))

		# Head + #EF4444 mono-visor
		_fill_rect(albedo, cx - 14, by - 76, 28, 14, Color("#27272A"))
		_fill_rect(albedo, cx - 10, by - 70, 20, 4, Color("#EF4444"))
		_fill_rect(emission, cx - 10, by - 70, 20, 4, Color("#EF4444"), false)
		# Chest cyan core vents
		_fill_rect(emission, cx - 8, by - 48, 16, 4, Color("#67E8F9"), false)

	_apply_sel_out(albedo, cw, ch, frames)
	var normal := _build_faceted_normal_from_sprite(albedo)
	var c := 0
	c += _save_png(albedo, "%s/%s_sheet.png" % [SPRITES_DIR, id])
	c += _save_png(normal, "%s/%s_sheet_normal.png" % [SPRITES_DIR, id])
	c += _save_png(emission, "%s/%s_sheet_emission.png" % [SPRITES_DIR, id])
	return c


# ---------------------------------------------------------------------------
# 2. PORTRAITS (35 PNGs - 256x256 Samurai Champloo style)
# ---------------------------------------------------------------------------

func _generate_all_portraits() -> int:
	var count := 0
	var chars := {
		"kael": {"coat": Color("#1E3A6D"), "shirt": Color("#F4EFE6"), "hair": Color("#3B241C"), "skin": Color("#E8B896"), "accent": Color("#F5B73B"), "eye": Color("#FFB830")},
		"bram": {"coat": Color("#4A525D"), "shirt": Color("#D9CBB8"), "hair": Color("#6E3224"), "skin": Color("#D69B72"), "accent": Color("#B84A2E"), "eye": Color("#451A03")},
		"lina": {"coat": Color("#E89B2D"), "shirt": Color("#2CA6A4"), "hair": Color("#C84B28"), "skin": Color("#F2C6A7"), "accent": Color("#C98A42"), "eye": Color("#2CA6A4")},
		"teo": {"coat": Color("#2F6B5E"), "shirt": Color("#EDEAE2"), "hair": Color("#181E29"), "skin": Color("#EED0BA"), "accent": Color("#8C9BAE"), "eye": Color("#1E293B")},
		"rei_regulo": {"coat": Color("#1E3A6D"), "shirt": Color("#F4EFE6"), "hair": Color("#4A3528"), "skin": Color("#E0AF8E"), "accent": Color("#F5B73B"), "eye": Color("#FFB830")},
		"mestre_dario": {"coat": Color("#8C7355"), "shirt": Color("#D9CBB8"), "hair": Color("#D8DCE3"), "skin": Color("#DDA680"), "accent": Color("#C98A42"), "eye": Color("#38BDF8")},
		"capita_nyx": {"coat": Color("#A7B2BF"), "shirt": Color("#22262E"), "hair": Color("#DCE3EC"), "skin": Color("#E8C4B4"), "accent": Color("#9D6BFF"), "eye": Color("#9D6BFF")},
	}
	var moods := ["neutral", "determined", "smile", "emotional", "comic"]
	var ink := Color("#241917")

	for cid in chars.keys():
		var p: Dictionary = chars[cid]
		for mood in moods:
			var img := Image.create(256, 256, false, Image.FORMAT_RGBA8)
			# Shoulders 3/4 dynamic tilt
			for y in range(158, 256):
				var tilt := int((y - 158) * 0.12)
				_fill_rect(img, 46 - tilt, y, 164 + tilt, 1, p["coat"])
			_fill_rect(img, 96, 162, 64, 94, p["shirt"])
			_draw_line(img, 46, 162, 102, 240, ink, 4)
			_draw_line(img, 210, 158, 156, 240, ink, 4)

			# Back hair silhouette behind head
			_fill_circle(img, 128, 72, 50, p["hair"])
			if cid == "lina":
				_fill_circle(img, 74, 72, 18, p["hair"])
				_fill_circle(img, 182, 72, 18, p["hair"])

			# Neck & Head (drawn OVER back hair so face/eyes are never covered)
			_fill_rect(img, 110, 134, 36, 36, p["skin"])
			_fill_circle(img, 128, 104, 44, p["skin"])
			# Cel-shade jaw shadow
			_fill_circle(img, 134, 112, 36, Color(p["skin"].r * 0.84, p["skin"].g * 0.80, p["skin"].b * 0.78))
			_fill_circle(img, 124, 98, 38, p["skin"])

			# Front bangs & Accessories (strictly above eyes at y <= 84)
			_fill_rect(img, 84, 48, 88, 34, p["hair"])
			if cid == "lina":
				_fill_rect(img, 90, 54, 32, 18, p["accent"])
				_fill_rect(img, 134, 54, 32, 18, p["accent"])
				_fill_rect(img, 94, 58, 24, 10, p["shirt"])
				_fill_rect(img, 138, 58, 24, 10, p["shirt"])
			elif cid == "teo":
				_fill_rect(img, 94, 94, 28, 14, Color("#E2E8F0") if mood == "determined" else Color("#CBD5E1"))
				_fill_rect(img, 134, 94, 28, 14, Color("#E2E8F0") if mood == "determined" else Color("#CBD5E1"))
				_draw_line(img, 94, 94, 162, 94, ink, 2)
			elif cid == "rei_regulo" or cid == "mestre_dario":
				_fill_rect(img, 104, 128, 48, 18, p["hair"]) # beard

			# Eyes & Brows by mood
			var eye_y := 100
			if mood == "comic":
				_draw_line(img, 96, eye_y, 118, eye_y - 6, ink, 4)
				_draw_line(img, 138, eye_y - 6, 160, eye_y, ink, 4)
			elif mood == "smile":
				_draw_line(img, 98, eye_y, 118, eye_y, ink, 4)
				_draw_line(img, 138, eye_y, 158, eye_y, ink, 4)
			else:
				_fill_rect(img, 98, eye_y - 4, 18, 10, Color("#F4EFE6"))
				_fill_rect(img, 140, eye_y - 4, 18, 10, Color("#F4EFE6"))
				_fill_circle(img, 108, eye_y + 1, 4, p["eye"])
				_fill_circle(img, 148, eye_y + 1, 4, p["eye"])

			var brow_tilt := 6 if mood == "determined" else (-4 if mood == "emotional" else 0)
			_draw_line(img, 94, eye_y - 12 - brow_tilt, 120, eye_y - 10 + brow_tilt, ink, 4)
			_draw_line(img, 136, eye_y - 10 + brow_tilt, 162, eye_y - 12 - brow_tilt, ink, 4)

			# Mouth
			if mood == "smile":
				_draw_line(img, 114, 126, 128, 133, ink, 3)
				_draw_line(img, 128, 133, 144, 124, ink, 3)
			elif mood == "comic":
				_fill_circle(img, 128, 128, 9, Color("#991B1B"))
			elif mood == "determined":
				_draw_line(img, 114, 128, 142, 126, ink, 4)
			else:
				_draw_line(img, 118, 128, 138, 128, ink, 3)

			# Sumi-e rim highlight
			_draw_line(img, 84, 86, 92, 132, p["accent"], 2)

			count += _save_png(img, "%s/%s_%s.png" % [PORTRAITS_DIR, cid, mood])
	return count


# ---------------------------------------------------------------------------
# 3. 3D MODULAR PBR TEXTURES (40 PNGs)
# ---------------------------------------------------------------------------

func _generate_all_textures() -> int:
	var count := 0
	var mats := {
		"asphalt_solar": {"size": 64, "base": Color("#333B48"), "var": Color("#475569"), "rough": 0.78, "metal": 0.0, "emit": Color("#38BDF8")},
		"cobble_alvorada": {"size": 64, "base": Color("#D6D3CD"), "var": Color("#B8B2A8"), "rough": 0.80, "metal": 0.0, "emit": Color.BLACK},
		"cliff_rubro": {"size": 64, "base": Color("#B84A2E"), "var": Color("#8C3520"), "rough": 0.84, "metal": 0.0, "emit": Color.BLACK},
		"wood_workshop": {"size": 64, "base": Color("#7A4B2A"), "var": Color("#5C371E"), "rough": 0.88, "metal": 0.0, "emit": Color.BLACK},
		"aerobronze_trim": {"size": 64, "base": Color("#C88A3B"), "var": Color("#9A6524"), "rough": 0.33, "metal": 1.0, "emit": Color("#FFE066")},
		"imperial_steel": {"size": 64, "base": Color("#2E333D"), "var": Color("#1E2229"), "rough": 0.42, "metal": 0.95, "emit": Color("#67E8F9")},
		"grass_coastal": {"size": 64, "base": Color("#22A055"), "var": Color("#167A40"), "rough": 0.94, "metal": 0.0, "emit": Color.BLACK},
		"sand_reef": {"size": 64, "base": Color("#E2C799"), "var": Color("#C9AA78"), "rough": 0.88, "metal": 0.0, "emit": Color.BLACK},
		"marco_stone": {"size": 128, "base": Color("#B8B4AC"), "var": Color("#8E8A82"), "rough": 0.82, "metal": 0.0, "emit": Color("#FBBF24")},
		"water_foam_noise": {"size": 64, "base": Color("#7A8B99"), "var": Color("#DCE8EC"), "rough": 0.20, "metal": 0.0, "emit": Color.BLACK},
	}

	for mid in mats.keys():
		var m: Dictionary = mats[mid]
		var sz := int(m["size"])
		var albedo := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
		var orm := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
		var emi := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
		emi.fill(Color(0, 0, 0, 1))

		for y in sz:
			for x in sz:
				var checker := ((x / 8) + (y / 8)) % 2 == 0
				var edge := (x % 16 == 0) or (y % 16 == 0)
				var c: Color = m["base"] if checker else m["var"]
				if mid == "water_foam_noise":
					var v := 0.5 + 0.5 * sin(float(x) * 0.295) * cos(float(y) * 0.295)
					c = m["base"].lerp(m["var"], v)
				elif edge and mid in ["cobble_alvorada", "imperial_steel", "marco_stone"]:
					c = c.darkened(0.18)

				_set_px(albedo, x, y, c)
				var ao := 0.72 if edge else 1.0
				var rough := float(m["rough"])
				var metal := float(m["metal"])
				orm.set_pixel(x, y, Color(ao, rough, metal, 1.0))

				if m["emit"] != Color.BLACK and ((x % 32 == 15 and y % 16 < 10) or (mid == "marco_stone" and abs(x - 64) + abs(y - 64) == 36)):
					emi.set_pixel(x, y, m["emit"])

		var normal := _build_faceted_normal_from_sprite(albedo)
		count += _save_png(albedo, "%s/%s_albedo.png" % [TEXTURES_DIR, mid])
		count += _save_png(normal, "%s/%s_normal.png" % [TEXTURES_DIR, mid])
		count += _save_png(orm, "%s/%s_orm.png" % [TEXTURES_DIR, mid])
		count += _save_png(emi, "%s/%s_emission.png" % [TEXTURES_DIR, mid])

	return count


# ---------------------------------------------------------------------------
# 4. VFX FLIPBOOKS (3 PNGs)
# ---------------------------------------------------------------------------

func _generate_all_vfx() -> int:
	var count := 0

	# slash_astral.png (384x64)
	var slash := Image.create(384, 64, false, Image.FORMAT_RGBA8)
	for f in 6:
		var ox := f * 64
		var sweep := f * 8
		_draw_line(slash, ox + 10, 52 - sweep / 2, ox + 52, 12 + sweep / 2, Color("#5CF2FF"), 4, false)
		_draw_line(slash, ox + 14, 48 - sweep / 2, ox + 48, 16 + sweep / 2, Color("#FDE047"), 2, false)
	count += _save_png(slash, "%s/slash_astral.png" % VFX_DIR)

	# campfire_flame.png (384x64)
	var flame := Image.create(384, 64, false, Image.FORMAT_RGBA8)
	for f in 6:
		var cx := f * 64 + 32
		var wobble := (f % 3 - 1) * 3
		_fill_circle(flame, cx, 46, 12, Color("#EA580C"), false)
		_fill_circle(flame, cx + wobble, 36, 9, Color("#F59E0B"), false)
		_fill_circle(flame, cx - wobble, 28, 5, Color("#FEF08A"), false)
	count += _save_png(flame, "%s/campfire_flame.png" % VFX_DIR)

	# lightning_pillar.png (384x128)
	var bolt := Image.create(384, 128, false, Image.FORMAT_RGBA8)
	for f in 6:
		var cx := f * 64 + 32
		var zig := (6 if f % 2 == 0 else -6)
		_draw_line(bolt, cx, 4, cx + zig, 44, Color("#38BDF8"), 6, false)
		_draw_line(bolt, cx + zig, 44, cx - zig, 84, Color("#38BDF8"), 6, false)
		_draw_line(bolt, cx - zig, 84, cx, 122, Color("#E0F2FE"), 4, false)
	count += _save_png(bolt, "%s/lightning_pillar.png" % VFX_DIR)

	return count


# ---------------------------------------------------------------------------
# 5. AUDIO WAVs (26 WAVs - 22050 Hz PCM 16-bit mono)
# ---------------------------------------------------------------------------

func _generate_all_audio() -> int:
	var count := 0
	var bgms := {
		"bgm_title_alvorada": {"dur": 4.8, "notes": [261.63, 329.63, 392.00, 523.25]},
		"bgm_estrada_solar": {"dur": 4.8, "notes": [293.66, 369.99, 440.00, 587.33]},
		"bgm_radio_cristal_classico": {"dur": 4.8, "notes": [329.63, 415.30, 493.88, 659.25]},
		"bgm_imperio_cinza": {"dur": 4.8, "notes": [146.83, 174.61, 207.65, 220.00]},
		"bgm_combate_costa": {"dur": 4.0, "notes": [329.63, 392.00, 493.88, 659.25]},
		"bgm_chefe_blindado_mk1": {"dur": 4.0, "notes": [196.00, 233.08, 293.66, 392.00]},
		"bgm_fogueira_mirante": {"dur": 6.4, "notes": [220.00, 261.63, 329.63, 392.00]},
		"bgm_amanhecer_estrada": {"dur": 4.8, "notes": [261.63, 329.63, 440.00, 523.25]},
	}
	for bid in bgms.keys():
		var b: Dictionary = bgms[bid]
		count += _write_bgm_wav("%s/%s.wav" % [AUDIO_DIR, bid], float(b["dur"]), b["notes"])

	var sfxs := {
		"sfx_ui_move": {"dur": 0.05, "f0": 660.0, "f1": 880.0, "noise": 0.0},
		"sfx_ui_confirm": {"dur": 0.12, "f0": 523.25, "f1": 1046.5, "noise": 0.0},
		"sfx_ui_cancel": {"dur": 0.12, "f0": 440.0, "f1": 220.0, "noise": 0.0},
		"sfx_type_blip": {"dur": 0.045, "f0": 740.0, "f1": 740.0, "noise": 0.0},
		"sfx_battle_stinger": {"dur": 0.42, "f0": 220.0, "f1": 880.0, "noise": 0.2},
		"sfx_sword_astral": {"dur": 0.20, "f0": 980.0, "f1": 320.0, "noise": 0.35},
		"sfx_warp_lightning": {"dur": 0.24, "f0": 1200.0, "f1": 480.0, "noise": 0.25},
		"sfx_shield_slam": {"dur": 0.28, "f0": 160.0, "f1": 55.0, "noise": 0.45},
		"sfx_cannon_solar": {"dur": 0.30, "f0": 340.0, "f1": 90.0, "noise": 0.55},
		"sfx_wind_dagger": {"dur": 0.18, "f0": 820.0, "f1": 1400.0, "noise": 0.30},
		"sfx_combo_relampago": {"dur": 0.62, "f0": 240.0, "f1": 1320.0, "noise": 0.40},
		"sfx_camera_shutter": {"dur": 0.14, "f0": 1600.0, "f1": 400.0, "noise": 0.65},
		"sfx_engine_sputter": {"dur": 0.45, "f0": 110.0, "f1": 65.0, "noise": 0.35},
		"sfx_engine_roar": {"dur": 0.52, "f0": 85.0, "f1": 210.0, "noise": 0.30},
		"sfx_radio_static": {"dur": 0.30, "f0": 440.0, "f1": 440.0, "noise": 0.85},
		"sfx_campfire_cook": {"dur": 0.38, "f0": 320.0, "f1": 520.0, "noise": 0.45},
		"sfx_radar_beep": {"dur": 0.18, "f0": 1174.66, "f1": 1174.66, "noise": 0.0},
		"sfx_push_heave": {"dur": 0.22, "f0": 140.0, "f1": 95.0, "noise": 0.25},
	}
	for sid in sfxs.keys():
		var x: Dictionary = sfxs[sid]
		count += _write_sfx_wav("%s/%s.wav" % [AUDIO_DIR, sid], float(x["dur"]), float(x["f0"]), float(x["f1"]), float(x["noise"]))

	return count


func _write_bgm_wav(res_path: String, dur: float, notes: Array) -> int:
	var total := int(dur * float(SAMPLE_RATE))
	var pcm := PackedByteArray()
	pcm.resize(total * 2)
	var fade := mini(total / 10, int(0.03 * float(SAMPLE_RATE)))
	var step_len := maxi(1, total / 16)

	for i in total:
		var t := float(i) / float(SAMPLE_RATE)
		var note_idx := (i / step_len) % notes.size()
		var freq := float(notes[note_idx])
		var s := sin(TAU * freq * t) * 0.28 + sin(TAU * (freq * 0.5) * t) * 0.18
		var env := 1.0
		if i < fade:
			env = float(i) / float(fade)
		elif i > total - fade:
			env = float(total - i) / float(fade)
		var sample := clampi(int(s * env * 32767.0), -32767, 32767)
		pcm.encode_s16(i * 2, sample)

	return _save_wav_file(res_path, pcm)


func _write_sfx_wav(res_path: String, dur: float, f0: float, f1: float, noise_amt: float) -> int:
	var total := int(dur * float(SAMPLE_RATE))
	var pcm := PackedByteArray()
	pcm.resize(total * 2)
	var seed_val := 1234567

	for i in total:
		var p := float(i) / float(maxi(1, total))
		var t := float(i) / float(SAMPLE_RATE)
		var freq := lerpf(f0, f1, p)
		seed_val = (seed_val * 1103515245 + 12345) & 0x7fffffff
		var n := (float(seed_val % 2000) / 1000.0) - 1.0
		var tone := sin(TAU * freq * t)
		var env := (1.0 - p) * (1.0 - p)
		var s := (tone * (1.0 - noise_amt) + n * noise_amt) * env * 0.45
		var sample := clampi(int(s * 32767.0), -32767, 32767)
		pcm.encode_s16(i * 2, sample)

	return _save_wav_file(res_path, pcm)


func _save_wav_file(res_path: String, pcm_data: PackedByteArray) -> int:
	var f := FileAccess.open(ProjectSettings.globalize_path(res_path), FileAccess.WRITE)
	if f == null:
		return 0
	var data_size := pcm_data.size()
	f.store_buffer("RIFF".to_ascii_buffer())
	f.store_32(36 + data_size)
	f.store_buffer("WAVE".to_ascii_buffer())
	f.store_buffer("fmt ".to_ascii_buffer())
	f.store_32(16)
	f.store_16(1) # PCM
	f.store_16(1) # Mono
	f.store_32(SAMPLE_RATE)
	f.store_32(SAMPLE_RATE * 2)
	f.store_16(2)
	f.store_16(16)
	f.store_buffer("data".to_ascii_buffer())
	f.store_32(data_size)
	f.store_buffer(pcm_data)
	f.close()
	return 1
