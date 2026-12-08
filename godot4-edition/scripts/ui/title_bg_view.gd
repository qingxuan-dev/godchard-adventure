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
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_init_particles()

func _init_particles() -> void:
	stars.clear()
	var palette: Array[Color] = [
		Color("#ffffff"), Color("#bae6fd"), Color("#fde68a"),
		Color("#7dd3fc"), Color("#fef3c7")
	]
	for idx in range(76):
		var is_meteor: bool = idx >= 71
		stars.append({
			"x": float((idx * 97) % 1920) - 480.0,
			"y": float((idx * 43) % 310),
			"vx": -210.0 - float((idx % 4) * 28) if is_meteor else 0.0,
			"vy": 92.0 + float((idx % 3) * 22) if is_meteor else 0.0,
			"sz": 2.0 if (idx % 3 == 0) else 1.3,
			"phase": float(idx) * 0.47,
			"col": palette[idx % palette.size()],
			"meteor": is_meteor
		})

	clouds = [
		{ "key": "cloud_safe", "x": -220.0, "y": 54.0, "w": 118.0, "h": 50.0, "vx": 6.5, "alpha": 0.09 },
		{ "key": "cloud_safe", "x": 140.0, "y": 44.0, "w": 124.0, "h": 52.0, "vx": 7.8, "alpha": 0.10 },
		{ "key": "cloud_safe", "x": 580.0, "y": 68.0, "w": 106.0, "h": 44.0, "vx": 5.8, "alpha": 0.08 },
		{ "key": "cloud_safe", "x": 980.0, "y": 42.0, "w": 128.0, "h": 54.0, "vx": 8.4, "alpha": 0.09 }
	]

	embers.clear()
	for i in range(22):
		embers.append({
			"ox": float((i % 9) - 4) * 5.4,
			"y_off": float(i * 4.6),
			"spd": 22.0 + float((i % 5) * 7.5),
			"sz": 1.8 + float(i % 2) * 0.9
		})

	motes.clear()
	for i in range(18):
		motes.append({
			"x": 450.0 + float((i * 41) % 440),
			"y": 140.0 + float((i * 31) % 250),
			"vy": -11.0 - float((i % 4) * 4.2),
			"ph": float(i) * 0.68,
			"r": 1.6 + float(i % 3) * 0.8,
			"gold": (i % 2) == 0
		})

func step_anim(dt: float) -> void:
	t_sec += dt
	for st_var in stars:
		var st: Dictionary = st_var
		if bool(st["meteor"]):
			st["x"] = float(st["x"]) + float(st["vx"]) * dt
			st["y"] = float(st["y"]) + float(st["vy"]) * dt
			if float(st["x"]) < -480.0 or float(st["y"]) > 360.0:
				st["x"] = 1080.0 + randf() * 340.0
				st["y"] = -20.0 - randf() * 110.0
	for cl_var in clouds:
		var cl: Dictionary = cl_var
		cl["x"] = float(cl["x"]) + float(cl["vx"]) * dt
		if float(cl["x"]) > 1460.0:
			cl["x"] = -480.0 - float(cl["w"])
	for em_var in embers:
		var em: Dictionary = em_var
		em["y_off"] = fposmod(float(em["y_off"]) + float(em["spd"]) * dt, 108.0)
	for mt_var in motes:
		var mt: Dictionary = mt_var
		var ny: float = float(mt["y"]) + float(mt["vy"]) * dt
		if ny < 110.0:
			ny = 395.0
		mt["y"] = ny
	queue_redraw()

func _draw() -> void:
	var vw: float = maxf(960.0, size.x)
	var vh: float = maxf(540.0, size.y)
	draw_rect(Rect2(0.0, 0.0, vw, vh), Color("#050918"), true)

	var scale_y: float = vh / 540.0
	var core_w: float = 960.0 * scale_y
	var stage_ox: float = floorf((vw - core_w) * 0.5)

	if textures.has("title_bg_ultrawide"):
		var uw_tex: Texture2D = textures["title_bg_ultrawide"]
		var uw_w: float = 1920.0 * scale_y
		var uw_x: float = stage_ox - 480.0 * scale_y
		draw_texture_rect(uw_tex, Rect2(uw_x, 0.0, uw_w, vh), false)
	elif textures.has("title_bg_wide"):
		var bg_tex: Texture2D = textures["title_bg_wide"]
		draw_texture_rect(bg_tex, Rect2(stage_ox, 0.0, core_w, vh), false)

	# Soft moonlight corona aligned to the painted full moon (stage_ox + 872, 150)
	var moon_pos: Vector2 = Vector2(stage_ox + 872.0 * scale_y, 150.0 * scale_y)
	var moon_r: float = (84.0 + sin(t_sec * 1.7) * 5.5) * scale_y
	draw_circle(moon_pos, moon_r, Color(0.74, 0.90, 1.0, 0.055))
	draw_circle(moon_pos, moon_r * 0.66, Color(0.90, 0.97, 1.0, 0.075))

	# Soft twinkling stars & occasional shooting star
	for st_var in stars:
		var st: Dictionary = st_var
		var sx: float = stage_ox + float(st["x"]) * scale_y
		var sy: float = float(st["y"]) * scale_y
		var sc: Color = st["col"]
		if bool(st["meteor"]):
			draw_line(Vector2(sx, sy), Vector2(sx + 38.0 * scale_y, sy - 18.0 * scale_y), Color(sc.r, sc.g, sc.b, 0.36), 1.8 * scale_y)
			draw_circle(Vector2(sx, sy), 1.8 * scale_y, Color(1.0, 1.0, 1.0, 0.85))
		else:
			var tw: float = 0.25 + 0.65 * absf(sin(t_sec * 2.7 + float(st["phase"])))
			draw_circle(Vector2(sx, sy), float(st["sz"]) * 0.72 * scale_y, Color(sc.r, sc.g, sc.b, tw * 0.68))

	# Subtle high-altitude mist clouds
	for cl_var in clouds:
		var cl: Dictionary = cl_var
		var ck: String = str(cl["key"])
		if textures.has(ck):
			var cy_bob: float = float(cl["y"]) + sin(t_sec * 1.5 + float(cl["x"]) * 0.01) * 3.5
			draw_texture_rect(
				textures[ck],
				Rect2(stage_ox + float(cl["x"]) * scale_y, cy_bob * scale_y, float(cl["w"]) * scale_y, float(cl["h"]) * scale_y),
				false,
				Color(0.72, 0.84, 1.0, float(cl["alpha"]))
			)

	# Soft glowing magic motes around Godchard (zero wireframe rectangles!)
	for mt_var in motes:
		var mt: Dictionary = mt_var
		var mx: float = stage_ox + (float(mt["x"]) + sin(t_sec * 1.9 + float(mt["ph"])) * 9.0) * scale_y
		var my: float = float(mt["y"]) * scale_y
		var ma: float = 0.22 + 0.42 * absf(sin(t_sec * 2.5 + float(mt["ph"])))
		var mr: float = float(mt["r"]) * scale_y
		var mc: Color = Color(1.0, 0.86, 0.38, ma) if bool(mt["gold"]) else Color(0.38, 0.94, 1.0, ma)
		draw_circle(Vector2(mx, my), mr * 1.8, Color(mc.r, mc.g, mc.b, ma * 0.25))
		draw_circle(Vector2(mx, my), mr, mc)

	# Golden clockwork alchemy orb warm breathing glow aligned at (stage_ox + 791, 278)
	var orb_pos: Vector2 = Vector2(stage_ox + 791.0 * scale_y, 278.0 * scale_y)
	var glow_r: float = (34.0 + sin(t_sec * 3.8) * 6.5) * scale_y
	draw_circle(orb_pos, glow_r, Color(0.99, 0.76, 0.18, 0.13))
	draw_circle(orb_pos, glow_r * 0.56, Color(1.0, 0.92, 0.52, 0.20))

	# Traveling cyan rune-blade glint along Godchard's drawn magic sword
	var glint_t: float = fposmod(t_sec * 0.48, 1.0)
	if glint_t < 0.38:
		var gp: float = glint_t / 0.38
		var p_blade0: Vector2 = Vector2(stage_ox + 618.0 * scale_y, 244.0 * scale_y)
		var p_blade1: Vector2 = Vector2(stage_ox + 474.0 * scale_y, 326.0 * scale_y)
		var g_pt: Vector2 = p_blade0.lerp(p_blade1, gp)
		var ga: float = (1.0 - absf(gp - 0.5) * 2.0) * 0.58
		draw_circle(g_pt, 10.0 * scale_y, Color(0.35, 0.96, 1.0, ga * 0.35))
		draw_circle(g_pt, 4.2 * scale_y, Color(0.88, 0.99, 1.0, ga))

	for em_var in embers:
		var em: Dictionary = em_var
		var y_off: float = float(em["y_off"])
		var ex: float = orb_pos.x + (float(em["ox"]) + sin(t_sec * 2.8 + float(em["ox"])) * 5.5) * scale_y
		var ey: float = orb_pos.y - y_off * scale_y
		var ea: float = clampf(1.0 - y_off / 108.0, 0.0, 1.0) * 0.78
		draw_circle(Vector2(ex, ey), float(em["sz"]) * 0.65 * scale_y, Color(1.0, 0.88, 0.36, ea))
