class_name TitleBgView
extends Control

var textures: Dictionary = {}
var t_sec: float = 0.0
var stars: Array = []
var clouds: Array = []
var embers: Array = []
var motes: Array = []

func setup(p_textures: Dictionary) -> void:
	textures = p_textures
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_init_particles()

func _init_particles() -> void:
	stars.clear()
	var palette: Array[Color] = [
		Color("#ffffff"), Color("#bae6fd"), Color("#fde68a"),
		Color("#7dd3fc"), Color("#fef3c7")
	]
	for idx in range(68):
		var is_meteor: bool = idx >= 64
		stars.append({
			"x": float((idx * 97) % 1920) - 480.0,
			"y": float((idx * 43) % 290),
			"vx": -200.0 - float((idx % 4) * 24) if is_meteor else 0.0,
			"vy": 88.0 + float((idx % 3) * 20) if is_meteor else 0.0,
			"cross": (idx % 5) == 0,
			"phase": float(idx) * 0.49,
			"col": palette[idx % palette.size()],
			"meteor": is_meteor
		})

	clouds = [
		{ "key": "cloud_safe", "x": -220.0, "y": 54.0, "w": 116.0, "h": 48.0, "vx": 6.0, "alpha": 0.12 },
		{ "key": "cloud_safe", "x": 160.0, "y": 42.0, "w": 124.0, "h": 52.0, "vx": 7.2, "alpha": 0.13 },
		{ "key": "cloud_safe", "x": 620.0, "y": 64.0, "w": 108.0, "h": 44.0, "vx": 5.5, "alpha": 0.11 }
	]

	embers.clear()
	for i in range(20):
		embers.append({
			"ox": float((i % 9) - 4) * 5.0,
			"y_off": float(i * 5.2),
			"spd": 20.0 + float((i % 5) * 7.0),
			"big": (i % 3) == 0
		})

	motes.clear()
	for i in range(18):
		motes.append({
			"x": 450.0 + float((i * 41) % 440),
			"y": 140.0 + float((i * 31) % 250),
			"vy": -10.0 - float((i % 4) * 4.0),
			"ph": float(i) * 0.68,
			"gold": (i % 2) == 0
		})

func step_anim(dt: float) -> void:
	t_sec += dt
	for st_var in stars:
		var st: Dictionary = st_var
		if bool(st["meteor"]):
			st["x"] = float(st["x"]) + float(st["vx"]) * dt
			st["y"] = float(st["y"]) + float(st["vy"]) * dt
			if float(st["x"]) < -480.0 or float(st["y"]) > 340.0:
				st["x"] = 1080.0 + randf() * 320.0
				st["y"] = -20.0 - randf() * 90.0
	for cl_var in clouds:
		var cl: Dictionary = cl_var
		cl["x"] = float(cl["x"]) + float(cl["vx"]) * dt
		if float(cl["x"]) > 1460.0:
			cl["x"] = -480.0 - float(cl["w"])
	for em_var in embers:
		var em: Dictionary = em_var
		em["y_off"] = fposmod(float(em["y_off"]) + float(em["spd"]) * dt, 104.0)
	for mt_var in motes:
		var mt: Dictionary = mt_var
		var ny: float = float(mt["y"]) + float(mt["vy"]) * dt
		if ny < 110.0:
			ny = 395.0
		mt["y"] = ny
	queue_redraw()

func _snap_px(v: float, px_unit: float) -> float:
	return floorf(v / px_unit) * px_unit

func _draw_pixel_sparkle(pos: Vector2, px_u: float, col: Color, is_cross: bool) -> void:
	var x0: float = _snap_px(pos.x, px_u)
	var y0: float = _snap_px(pos.y, px_u)
	draw_rect(Rect2(x0, y0, px_u, px_u), col, true)
	if is_cross:
		var arm_c: Color = Color(col.r, col.g, col.b, col.a * 0.65)
		draw_rect(Rect2(x0 - px_u, y0, px_u, px_u), arm_c, true)
		draw_rect(Rect2(x0 + px_u, y0, px_u, px_u), arm_c, true)
		draw_rect(Rect2(x0, y0 - px_u, px_u, px_u), arm_c, true)
		draw_rect(Rect2(x0, y0 + px_u, px_u, px_u), arm_c, true)

func _draw() -> void:
	var vw: float = maxf(960.0, size.x)
	var vh: float = maxf(540.0, size.y)
	draw_rect(Rect2(0.0, 0.0, vw, vh), Color("#050918"), true)

	var scale_y: float = vh / 540.0
	var px_u: float = maxf(2.0, roundf(2.0 * scale_y))
	var core_w: float = 960.0 * scale_y
	var stage_ox: float = floorf((vw - core_w) * 0.5)

	if textures.has("title_bg_ultrawide"):
		var uw_tex: Texture2D = textures["title_bg_ultrawide"]
		var uw_w: float = roundf(1920.0 * scale_y)
		var uw_x: float = floorf(stage_ox - 480.0 * scale_y)
		draw_texture_rect(uw_tex, Rect2(uw_x, 0.0, uw_w, vh), false)
	elif textures.has("title_bg_wide"):
		var bg_tex: Texture2D = textures["title_bg_wide"]
		draw_texture_rect(bg_tex, Rect2(stage_ox, 0.0, core_w, vh), false)

	# Crisp 2x2 stepped pixel-art twinkling stars & pixel meteor trails
	for st_var in stars:
		var st: Dictionary = st_var
		var sx: float = stage_ox + float(st["x"]) * scale_y
		var sy: float = float(st["y"]) * scale_y
		var sc: Color = st["col"]
		if bool(st["meteor"]):
			for ti in range(6):
				var tf: float = float(ti)
				var ta: float = (1.0 - tf / 6.0) * 0.78
				var mx_t: float = _snap_px(sx + tf * 6.0 * scale_y, px_u)
				var my_t: float = _snap_px(sy - tf * 3.0 * scale_y, px_u)
				draw_rect(Rect2(mx_t, my_t, px_u, px_u), Color(sc.r, sc.g, sc.b, ta), true)
		else:
			var tw_step: int = int(floorf((0.25 + 0.75 * absf(sin(t_sec * 2.6 + float(st["phase"])))) * 4.0))
			if tw_step >= 1:
				var tw_a: float = float(tw_step) * 0.22
				_draw_pixel_sparkle(Vector2(sx, sy), px_u, Color(sc.r, sc.g, sc.b, tw_a), bool(st["cross"]) and tw_step >= 3)

	# Pixel clouds drifting across moonlit sky
	for cl_var in clouds:
		var cl: Dictionary = cl_var
		var ck: String = str(cl["key"])
		if textures.has(ck):
			var cy_bob: float = _snap_px((float(cl["y"]) + sin(t_sec * 1.4 + float(cl["x"]) * 0.01) * 3.0) * scale_y, px_u)
			var cx_p: float = _snap_px(stage_ox + float(cl["x"]) * scale_y, px_u)
			draw_texture_rect(
				textures[ck],
				Rect2(cx_p, cy_bob, roundf(float(cl["w"]) * scale_y), roundf(float(cl["h"]) * scale_y)),
				false,
				Color(0.72, 0.86, 1.0, float(cl["alpha"]))
			)

	# Stepped pixel-art rune motes around Godchard
	for mt_var in motes:
		var mt: Dictionary = mt_var
		var mx: float = stage_ox + (float(mt["x"]) + sin(t_sec * 1.8 + float(mt["ph"])) * 8.0) * scale_y
		var my: float = float(mt["y"]) * scale_y
		var ma: float = 0.30 + 0.55 * absf(sin(t_sec * 2.4 + float(mt["ph"])))
		var mc: Color = Color(1.0, 0.86, 0.32, ma) if bool(mt["gold"]) else Color(0.28, 0.96, 1.0, ma)
		_draw_pixel_sparkle(Vector2(mx, my), px_u, mc, ma > 0.68)

	# Stepped pixel-art blade glint & rising pixel embers
	var glint_t: float = fposmod(t_sec * 0.46, 1.0)
	if glint_t < 0.36:
		var gp: float = glint_t / 0.36
		var p_blade0: Vector2 = Vector2(stage_ox + 618.0 * scale_y, 244.0 * scale_y)
		var p_blade1: Vector2 = Vector2(stage_ox + 474.0 * scale_y, 326.0 * scale_y)
		var g_pt: Vector2 = p_blade0.lerp(p_blade1, gp)
		var ga: float = (1.0 - absf(gp - 0.5) * 2.0) * 0.85
		_draw_pixel_sparkle(g_pt, px_u, Color(0.86, 0.99, 1.0, ga), true)

	var orb_pos: Vector2 = Vector2(stage_ox + 790.0 * scale_y, 278.0 * scale_y)
	for em_var in embers:
		var em: Dictionary = em_var
		var y_off: float = float(em["y_off"])
		var ex: float = _snap_px(orb_pos.x + (float(em["ox"]) + sin(t_sec * 2.6 + float(em["ox"])) * 5.0) * scale_y, px_u)
		var ey: float = _snap_px(orb_pos.y - y_off * scale_y, px_u)
		var ea: float = clampf(1.0 - y_off / 104.0, 0.0, 1.0) * 0.85
		var esz: float = px_u * 2.0 if bool(em["big"]) else px_u
		draw_rect(Rect2(ex, ey, esz, esz), Color(1.0, 0.88, 0.34, ea), true)
