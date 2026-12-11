class_name HintBlueprintView
extends Control

signal tier_changed(new_tier: int, full_hint_used: bool)

const TIER_LIGHT: int = 1
const TIER_MEDIUM: int = 2
const TIER_FULL: int = 3

const CIRCLED_NUMS: Array[String] = ["①", "②", "③", "④", "⑤", "⑥", "⑦", "⑧"]

const PITFALL_NAMES_ZH: Dictionary = {
	"C": "常识/道具反转",
	"I": "信息/路牌欺诈",
	"P": "物理/材质异常",
	"S": "状态/资源窗口",
	"T": "时间/残影记忆",
	"A": "敌人AI/仇恨利用",
	"M": "Meta/系统规则"
}

const PITFALL_NAMES_EN: Dictionary = {
	"C": "Common-Sense Subversion",
	"I": "Info / UI Deception",
	"P": "Physics / Material Anomaly",
	"S": "State / Resource Window",
	"T": "Time / Echo Memory",
	"A": "AI / Aggro Manipulation",
	"M": "Meta / System Rule"
}

var lv_data: Dictionary = {}
var textures: Dictionary = {}
var font: Font = null
var current_tier: int = TIER_LIGHT
var current_lang: String = "zh"
var full_hint_used_by_stage: Dictionary = {}

var pan_norm: float = 0.0
var dragging: bool = false
var drag_touch_idx: int = -1
var drag_start_x: float = 0.0
var drag_start_pan: float = 0.0
var anim_t: float = 0.0
var card_style: StyleBoxTexture = null

func setup(p_textures: Dictionary, p_font: Font) -> void:
	textures = p_textures
	font = p_font
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	clip_contents = true
	custom_minimum_size = Vector2(340.0, 138.0)
	mouse_filter = Control.MOUSE_FILTER_STOP
	if textures.has("ui_card_plate"):
		card_style = StyleBoxTexture.new()
		card_style.texture = textures["ui_card_plate"]
		card_style.texture_margin_left = 28.0
		card_style.texture_margin_right = 28.0
		card_style.texture_margin_top = 28.0
		card_style.texture_margin_bottom = 28.0
		card_style.content_margin_left = 18.0
		card_style.content_margin_right = 18.0
		card_style.content_margin_top = 14.0
		card_style.content_margin_bottom = 14.0

func set_lang(lang: String) -> void:
	var norm_l: String = "en" if lang == "en" else "zh"
	if current_lang != norm_l:
		current_lang = norm_l
		queue_redraw()

func set_stage(p_lv: Dictionary, keep_tier_if_same: bool = false) -> void:
	var prev_id: int = int(lv_data.get("id", -1))
	var next_id: int = int(p_lv.get("id", 0))
	lv_data = p_lv
	pan_norm = 0.0
	if not keep_tier_if_same or prev_id != next_id:
		if has_used_full_hint(next_id):
			current_tier = TIER_FULL
		else:
			current_tier = TIER_LIGHT
	queue_redraw()

func set_tier(p_tier: int, stage_id_override: int = -1) -> void:
	var clamped: int = clampi(p_tier, TIER_LIGHT, TIER_FULL)
	current_tier = clamped
	var sid: int = stage_id_override if stage_id_override > 0 else int(lv_data.get("id", 0))
	if clamped == TIER_FULL and sid > 0:
		full_hint_used_by_stage[str(sid)] = true
	queue_redraw()
	tier_changed.emit(current_tier, has_used_full_hint(sid))

func get_tier() -> int:
	return current_tier

func has_used_full_hint(stage_id: int) -> bool:
	return bool(full_hint_used_by_stage.get(str(stage_id), false))

func mark_full_hint_used(stage_id: int) -> void:
	if stage_id > 0:
		full_hint_used_by_stage[str(stage_id)] = true

func reset_stage_hint_usage(stage_id: int) -> void:
	full_hint_used_by_stage.erase(str(stage_id))
	if int(lv_data.get("id", 0)) == stage_id:
		current_tier = TIER_LIGHT
		queue_redraw()

func get_progressive_hints(lang: String = "zh") -> Dictionary:
	var is_en: bool = (lang == "en")
	var norm_l: String = "en" if is_en else "zh"
	if current_lang != norm_l:
		current_lang = norm_l
		queue_redraw()

	var has_en_tiers: bool = typeof(lv_data.get("hint_tiers_en", null)) == TYPE_DICTIONARY
	var en_tiers_d: Dictionary = (lv_data["hint_tiers_en"] as Dictionary) if has_en_tiers else {}
	var base_tiers_d: Dictionary = (lv_data["hint_tiers"] as Dictionary) if typeof(lv_data.get("hint_tiers", null)) == TYPE_DICTIONARY else {}

	var light_txt: String = ""
	var medium_txt: String = ""
	var full_steps: Array = []

	if is_en:
		# Strictly read English fields ONLY — never fall back to Chinese `hint_tiers["light"/"medium"/"full"]`!
		if has_en_tiers:
			light_txt = str(en_tiers_d.get("light_en", en_tiers_d.get("light", ""))).strip_edges()
			medium_txt = str(en_tiers_d.get("medium_en", en_tiers_d.get("medium", ""))).strip_edges()
			var raw_en_full: Variant = en_tiers_d.get("full_en", en_tiers_d.get("full", []))
			if typeof(raw_en_full) == TYPE_ARRAY:
				full_steps = (raw_en_full as Array).duplicate()
		if light_txt == "":
			light_txt = str(base_tiers_d.get("light_en", "")).strip_edges()
		if medium_txt == "":
			medium_txt = str(base_tiers_d.get("medium_en", "")).strip_edges()
		if full_steps.is_empty():
			var raw_full_en: Variant = base_tiers_d.get("full_en", [])
			if typeof(raw_full_en) == TYPE_ARRAY and not (raw_full_en as Array).is_empty():
				full_steps = (raw_full_en as Array).duplicate()
		if full_steps.is_empty():
			var legacy_en: Variant = lv_data.get("hintStepsEn", [])
			if typeof(legacy_en) == TYPE_ARRAY:
				full_steps = (legacy_en as Array).duplicate()
	else:
		light_txt = str(base_tiers_d.get("light", "")).strip_edges()
		medium_txt = str(base_tiers_d.get("medium", "")).strip_edges()
		var raw_zh_full: Variant = base_tiers_d.get("full", [])
		if typeof(raw_zh_full) == TYPE_ARRAY:
			full_steps = (raw_zh_full as Array).duplicate()
		if full_steps.is_empty():
			var legacy_zh: Variant = lv_data.get("hintSteps", [])
			if typeof(legacy_zh) == TYPE_ARRAY:
				full_steps = (legacy_zh as Array).duplicate()

	var p_types: Array = lv_data.get("pitfallTypes", [])
	var p_tags: Array[String] = []
	for pt_v in p_types:
		var code: String = str(pt_v)
		if is_en and PITFALL_NAMES_EN.has(code):
			p_tags.append(str(PITFALL_NAMES_EN[code]))
		elif (not is_en) and PITFALL_NAMES_ZH.has(code):
			p_tags.append(str(PITFALL_NAMES_ZH[code]))

	var sub_s: String = str(lv_data.get("subtitleEn", "") if is_en else lv_data.get("subtitle", "")).strip_edges()
	var quote_s: String = str(lv_data.get("trollQuoteEn", "") if is_en else lv_data.get("trollQuote", "")).strip_edges()

	if light_txt == "":
		if is_en:
			var focus_en: String = (", ".join(p_tags)) if not p_tags.is_empty() else "suspicious stage props, shadows, and sound cues"
			if sub_s != "":
				light_txt = "%s — Observe carefully without rushing: pay attention to %s (marked by pulsing golden rings above) before acting." % [sub_s, focus_en]
			else:
				light_txt = "Observe carefully without rushing: pay attention to %s. Look at pulsing golden rings for key objects before acting." % focus_en
		else:
			var focus_zh: String = ("、".join(p_tags)) if not p_tags.is_empty() else "起点的墙体粒子、机关阴影与声音差异"
			light_txt = "先停步观察而非盲冲：留意本关的【%s】（见上方沙盘金环标注处），先用试探射击或短跳验证反应。" % focus_zh

	if medium_txt == "":
		if sub_s != "" and quote_s != "":
			medium_txt = _tr_local(is_en, "隐藏规则解析：", "Hidden Rule: ") + sub_s + " — " + quote_s
		elif sub_s != "":
			medium_txt = _tr_local(is_en, "隐藏规则解析：", "Hidden Rule: ") + sub_s
		elif quote_s != "":
			medium_txt = (_tr_local(is_en, "隐藏规则解析：", "Hidden Rule: ") if is_en else "") + quote_s
		elif not full_steps.is_empty():
			medium_txt = str(full_steps[0])
		else:
			medium_txt = _tr_local(is_en, "陷阱遵循确定性因果规则：利用前一次失败暴露的材质、朝向或状态变化反制机关。", "Every trap follows deterministic rules: use the state, shadow, or sound revealed on failure to turn the mechanism to your advantage.")

	var formatted_full: Array[String] = []
	for i in range(full_steps.size()):
		var raw_line: String = str(full_steps[i]).strip_edges()
		var has_circled: bool = false
		for cn in CIRCLED_NUMS:
			if raw_line.begins_with(cn):
				has_circled = true
				break
		if has_circled:
			formatted_full.append(raw_line)
		else:
			var clean_line: String = raw_line
			if clean_line.length() >= 3 and clean_line[0].is_valid_int():
				if (clean_line[1] == "." or clean_line[1] == ")") and clean_line[2] == " ":
					clean_line = clean_line.substr(3).strip_edges()
				elif clean_line.length() >= 4 and clean_line[1].is_valid_int() and (clean_line[2] == "." or clean_line[2] == ")") and clean_line[3] == " ":
					clean_line = clean_line.substr(4).strip_edges()
			var badge_n: String = CIRCLED_NUMS[i] if i < CIRCLED_NUMS.size() else ("(%d)" % (i + 1))
			formatted_full.append("%s %s" % [badge_n, clean_line])

	return {
		"light": light_txt,
		"medium": medium_txt,
		"full": formatted_full,
		"pitfall_tags": p_tags
	}

func _tr_local(is_en: bool, zh_s: String, en_s: String) -> String:
	return en_s if is_en else zh_s

func reset_pan() -> void:
	pan_norm = 0.0
	queue_redraw()

func step_anim(dt: float) -> void:
	anim_t += dt
	if visible:
		queue_redraw()

func handle_touch_pan(event: InputEvent) -> bool:
	if not is_visible_in_tree():
		return false
	var gr: Rect2 = get_global_rect()
	if event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event as InputEventScreenTouch
		if st.pressed and gr.has_point(st.position):
			drag_touch_idx = st.index
			drag_start_x = st.position.x
			drag_start_pan = pan_norm
			return true
		elif not st.pressed and st.index == drag_touch_idx:
			drag_touch_idx = -1
			return true
	elif event is InputEventScreenDrag:
		var sd: InputEventScreenDrag = event as InputEventScreenDrag
		if sd.index == drag_touch_idx:
			var dx: float = sd.position.x - drag_start_x
			pan_norm = clampf(drag_start_pan - dx / maxf(120.0, size.x * 0.75), 0.0, 1.0)
			queue_redraw()
			return true
	return false

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				dragging = true
				drag_start_x = mb.position.x
				drag_start_pan = pan_norm
			else:
				dragging = false
	elif event is InputEventMouseMotion and dragging:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		var dx: float = mm.position.x - drag_start_x
		pan_norm = clampf(drag_start_pan - dx / maxf(120.0, size.x * 0.75), 0.0, 1.0)
		queue_redraw()

func _is_cloud_safe_bp(o: Dictionary) -> bool:
	var sub: String = str(o.get("subType", ""))
	if sub != "":
		return sub == "solid" or sub == "bounce"
	var ot: String = str(o.get("t", ""))
	if ot == "cloud":
		return not bool(o.get("knife", false)) and not bool(o.get("poison", false))
	return str(o.get("mode", "")) == "safe_plat"

func _is_real_goal_bp(o: Dictionary) -> bool:
	var ot: String = str(o.get("t", ""))
	if bool(o.get("fake", false)):
		return false
	if ot == "flag":
		return true
	if ot == "s3_mimic_flag":
		return str(o.get("mode", "")) == "tame_goal"
	if ot == "mimic_flag":
		return str(o.get("mode", "")) == "sword_tame"
	return false

func _safe_arc(center: Vector2, radius: float, col: Color, width: float = 1.6) -> void:
	if radius <= 0.5:
		return
	var segs: int = 28
	var pts: PackedVector2Array = PackedVector2Array()
	var prev_p: Vector2 = center + Vector2(radius, 0.0)
	for si in range(1, segs + 1):
		var ang_i: float = TAU * (float(si) / float(segs))
		var cur_p: Vector2 = center + Vector2(cos(ang_i), sin(ang_i)) * radius
		pts.append(prev_p)
		pts.append(cur_p)
		prev_p = cur_p
	draw_multiline(pts, col, maxf(1.0, width))

func _draw_mini_tex(tex_key: String, r: Rect2, mod_col: Color = Color.WHITE, fallback_col: Color = Color(0.28, 0.42, 0.62, 0.9)) -> void:
	if textures.has(tex_key) and textures[tex_key] != null:
		draw_texture_rect(textures[tex_key], r, false, mod_col)
	else:
		draw_rect(r, fallback_col, true)

func _draw() -> void:
	var w: float = maxf(200.0, size.x)
	var h: float = maxf(110.0, size.y)

	# 1. Native 9-slice sculpted slate-brass card frame with generous inner inset clearing metal frame & rivets!
	if card_style != null:
		draw_style_box(card_style, Rect2(0.0, 0.0, w, h))
	else:
		draw_rect(Rect2(0.0, 0.0, w, h), Color("#0b1224"), true)

	var lv_id: int = int(lv_data.get("id", 1))
	var inner_r: Rect2 = Rect2(16.0, 15.0, maxf(24.0, w - 32.0), maxf(24.0, h - 30.0))
	if lv_id >= 101 and textures.has("s3_sky_bg_wide"):
		draw_texture_rect(textures["s3_sky_bg_wide"], inner_r, false, Color(0.42, 0.48, 0.58, 0.55))
	elif textures.has("cyber_skyline_bg_wide"):
		draw_texture_rect(textures["cyber_skyline_bg_wide"], inner_r, false, Color(0.45, 0.50, 0.65, 0.52))

	if lv_data.is_empty():
		return

	var accent_col: Color = Color("#7dd3fc") if current_tier == TIER_LIGHT else (Color("#e9d5ff") if current_tier == TIER_MEDIUM else Color("#fde047"))
	var bounds_d: Dictionary = lv_data.get("bounds", { "minX": -2.0, "maxX": 36.0 })
	var min_gx: float = float(bounds_d.get("minX", -2.0))
	var max_gx: float = float(bounds_d.get("maxX", 36.0))
	var total_span: float = maxf(16.0, max_gx - min_gx)
	var view_span: float = minf(total_span, 34.0)
	var max_off: float = maxf(0.0, total_span - view_span)
	var view_start: float = min_gx + pan_norm * max_off

	var objs: Array = lv_data.get("objs", [])
	var max_gy: float = 8.5
	for o_var in objs:
		if typeof(o_var) != TYPE_DICTIONARY:
			continue
		var o_chk: Dictionary = o_var
		var top_gy: float = float(o_chk.get("y", 0.0)) + float(o_chk.get("h", 1.0))
		if top_gy > max_gy and top_gy < 18.0:
			max_gy = top_gy

	var pad_x: float = 22.0
	var pad_top: float = 36.0
	var pad_bot: float = 22.0
	var scale_x: float = maxf(2.0, (w - pad_x * 2.0) / view_span)
	var scale_y: float = maxf(2.0, (h - pad_top - pad_bot) / (max_gy + 1.4))

	var uuid_screen_map: Dictionary = {}
	var waypoints: Array[Vector2] = []
	var observe_rings: Array[Vector2] = []
	var real_goal: Vector2 = Vector2(w - 34.0, h * 0.5)
	var has_goal: bool = false

	var terrain_tex: String = "s3_stone_brick" if lv_id >= 101 else ("plat_wide" if lv_id >= 51 else "plat_medium")
	var deck_tex: String = "s3_float_grass" if lv_id >= 101 else ("s2_plat_float_deck" if lv_id >= 51 else "plat_float_deck")

	for o_var in objs:
		if typeof(o_var) != TYPE_DICTIONARY:
			continue
		var o: Dictionary = o_var
		var ot: String = str(o.get("t", ""))
		var role_s: String = str(o.get("role", ""))
		var ox_g: float = float(o.get("x", 0.0))
		var oy_g: float = float(o.get("y", 0.0))
		var ow_g: float = float(o.get("w", 1.0))
		var oh_g: float = float(o.get("h", 1.0))
		var bx: float = pad_x + (ox_g - view_start) * scale_x
		var bw: float = maxf(6.0, ow_g * scale_x)
		var bh: float = maxf(6.0, oh_g * scale_y)
		var by: float = clampf(h - pad_bot - (oy_g + oh_g) * scale_y, 16.0, h - 22.0)

		var ouuid: String = str(o.get("uuid", ""))
		if ouuid != "":
			uuid_screen_map[ouuid] = Vector2(bx + bw * 0.5, by + bh * 0.5)

		if bx + bw < 18.0 or bx > w - 18.0:
			continue
		var bx_c: float = clampf(bx, 18.0, w - 18.0)
		var bw_c: float = clampf(bx + bw, 18.0, w - 18.0) - bx_c
		if bw_c < 2.0:
			continue
		bx = bx_c
		bw = bw_c
		bh = minf(bh, maxf(4.0, h - 18.0 - by))

		var r_obj: Rect2 = Rect2(bx, by, bw, bh)
		if ot in [
			"solid", "vanish", "destructible", "s3_tall_pipe", "s3_slide_turf",
			"s3_drop_block", "conveyor", "rail_plat", "polarity_block", "phase_plat",
			"signal_bridge", "shy_brick", "glass_panel", "weight_scale", "ghost_train",
			"paradox_gate", "signal_gate", "timed_gate", "beat_gate", "poison_fog_door"
		]:
			if ot == "destructible":
				_draw_mini_tex("plat_copper_destruct", r_obj, Color(1.1, 0.92, 0.82, 0.95))
				observe_rings.append(r_obj.get_center())
			elif ot == "glass_panel":
				_draw_mini_tex("v2_glass_bulkhead", r_obj, Color(0.85, 0.98, 1.0, 0.92))
				observe_rings.append(r_obj.get_center())
			elif ot == "signal_bridge":
				_draw_mini_tex("v2_holo_bridge", Rect2(bx, by, bw, maxf(6.0, bh)), Color(0.75, 0.98, 1.0, 0.85))
			elif ot in ["paradox_gate", "signal_gate", "timed_gate", "beat_gate", "poison_fog_door"]:
				var gk: String = "v2_poison_fog_door" if ot == "poison_fog_door" else ("s2_beat_gate" if lv_id >= 51 else "laser_gate")
				_draw_mini_tex(gk, r_obj, Color(1.0, 0.88, 1.0, 0.92))
				observe_rings.append(r_obj.get_center())
			elif ot == "s3_tall_pipe":
				_draw_mini_tex("s3_pipe_tall", r_obj)
			elif ot == "weight_scale" or role_s == "weight_scale":
				_draw_mini_tex("v2_weight_scale", r_obj)
				observe_rings.append(Vector2(bx + bw * 0.5, by))
			elif oh_g <= 1.0:
				_draw_mini_tex(deck_tex, r_obj, Color(0.92, 0.95, 1.0, 0.95))
			else:
				_draw_mini_tex(terrain_tex, r_obj, Color(0.88, 0.92, 1.0, 0.95))
		elif ot == "fake_wall" or ot == "fake_plat" or ot == "fake_error":
			observe_rings.append(r_obj.get_center())
			var fk_mod: Color = Color(0.88, 0.92, 1.0, 0.92) if current_tier == TIER_LIGHT else Color(0.92, 0.62, 1.0, 0.52)
			_draw_mini_tex("v2_popup_404" if ot == "fake_error" else terrain_tex, r_obj, fk_mod)
		elif ot == "invis":
			if current_tier >= TIER_MEDIUM:
				var ih: float = maxf(8.0, 0.85 * scale_y)
				var iy: float = clampf(h - pad_bot - (oy_g + 0.85) * scale_y, 18.0, h - 24.0)
				_draw_mini_tex("plat_copper_destruct", Rect2(bx, iy, maxf(10.0, bw), ih), Color(0.65, 0.98, 1.0, 0.72))
				waypoints.append(Vector2(bx + bw * 0.5, iy - 4.0))
			else:
				observe_rings.append(Vector2(bx + bw * 0.5, by))
		elif ot == "qblock":
			var qsz: float = clampf(scale_x * 0.95, 10.0, 16.0)
			var qy: float = clampf(h - pad_bot - (oy_g + 0.95) * scale_y, 18.0, h - 24.0)
			_draw_mini_tex("s3_qblock" if lv_id >= 101 else "qblock", Rect2(bx, qy, qsz, qsz))
		elif ot == "s3_cloud" or ot == "cloud" or ot == "cloud_knife":
			observe_rings.append(r_obj.get_center())
			var safe_c: bool = _is_cloud_safe_bp(o)
			var ck: String = "cloud_safe" if (current_tier == TIER_LIGHT or safe_c) else "cloud_knife"
			_draw_mini_tex(ck, Rect2(bx, by, maxf(14.0, bw), maxf(9.0, bh)))
		elif ot in [
			"checkpoint", "spring", "s3_valve", "s3_sundial", "s3_catapult",
			"signal_node", "polarity_node", "pipe", "portal", "hourglass",
			"mirror", "root_term", "layer_term", "clock", "beat_clock", "spotlight",
			"spore_key", "root_item", "root_slot", "patch_chip", "patch_slot", "signal_battery", "battery_slot"
		]:
			var ic_sz: float = 13.0
			var wy: float = clampf(h - pad_bot - (oy_g + 1.0) * scale_y, 20.0, h - 26.0)
			var pt_c: Vector2 = Vector2(bx + ic_sz * 0.45, wy + ic_sz * 0.45)
			observe_rings.append(pt_c)
			var is_fake_v: bool = bool(o.get("fake", false)) or bool(o.get("s3Fake", false))
			var sp_key: String = "s2_node_on"
			if ot in ["clock", "beat_clock"]:
				sp_key = "clock_gold"
			elif ot == "hourglass":
				sp_key = "time_hourglass"
			elif ot == "spring":
				sp_key = "spring"
			elif ot == "pipe":
				sp_key = "pipe"
			elif ot == "checkpoint":
				sp_key = "checkpoint_on"
			elif ot == "s3_valve":
				sp_key = "s3_valve_red"
			elif ot == "s3_sundial":
				sp_key = "s3_sundial_orb"
			elif ot == "portal":
				sp_key = "s2_portal_a"
			elif ot == "spore_key":
				sp_key = "v2_spore_key"
			elif ot in ["root_item", "signal_battery", "patch_chip"]:
				sp_key = "s2_root_key"
			elif ot in ["root_slot", "battery_slot", "patch_slot"]:
				sp_key = "v2_pad_slot"
			var ic_tint: Color = Color(1.0, 0.52, 0.62, 0.92) if (current_tier >= TIER_MEDIUM and is_fake_v) else Color.WHITE
			_draw_mini_tex(sp_key, Rect2(pt_c.x - ic_sz * 0.5, pt_c.y - ic_sz * 0.5, ic_sz, ic_sz), ic_tint)
			if not is_fake_v:
				waypoints.append(Vector2(pt_c.x, wy))
		elif ot == "flag" or ot == "s3_mimic_flag" or ot == "mimic_flag":
			var fy: float = clampf(h - pad_bot - (oy_g + 1.6) * scale_y, 20.0, h - 28.0)
			var is_real_g: bool = _is_real_goal_bp(o)
			if current_tier == TIER_LIGHT:
				_draw_mini_tex("flag_idle", Rect2(bx - 2.0, fy - 2.0, 14.0, 16.0))
				observe_rings.append(Vector2(bx + 5.0, fy + 6.0))
			elif is_real_g:
				real_goal = Vector2(bx + 6.0, fy + 6.0)
				has_goal = true
				_draw_mini_tex("star_gold", Rect2(bx - 3.0, fy - 3.0, 16.0, 16.0))
			else:
				_draw_mini_tex("s2_mimic_flag", Rect2(bx - 2.0, fy - 2.0, 14.0, 15.0), Color(1.0, 0.55, 0.65, 0.92))
		elif ot in [
			"spikes", "flower", "amanita", "s3_bush", "s3_flower", "s3_ladybug",
			"s3_manju", "s3_mole", "s2_enemy", "enemy", "s3_boss", "s2_boss",
			"enemy_boss", "peace_dove", "s3_sun"
		]:
			var hy: float = clampf(h - pad_bot - (oy_g + 1.0) * scale_y, 20.0, h - 26.0)
			if ot == "spikes":
				_draw_mini_tex("spikes_red", Rect2(bx, hy + 3.0, maxf(8.0, bw), 8.0))
			elif ot in ["enemy", "s2_enemy", "s3_ladybug", "s3_manju", "s3_mole", "s3_boss", "s2_boss", "enemy_boss"]:
				var ek_sp: String = "s3_mon_ladybug" if lv_id >= 101 else ("s2_bot_patrol" if lv_id >= 51 else "enemy_follower")
				_draw_mini_tex(ek_sp, Rect2(bx - 2.0, hy - 3.0, 14.0, 14.0))
				observe_rings.append(Vector2(bx + 5.0, hy + 4.0))
			else:
				_draw_mini_tex("flower_chomp", Rect2(bx - 1.0, hy - 2.0, 12.0, 12.0))

	# Hero miniature avatar at spawn point
	var spawn_d: Dictionary = lv_data.get("spawn", { "x": 2.0, "y": 2.0 })
	var start_pt: Vector2 = Vector2(
		clampf(pad_x + (float(spawn_d.get("x", 2.0)) - view_start) * scale_x + 6.0, 24.0, w - 24.0),
		clampf(h - pad_bot - (float(spawn_d.get("y", 2.0)) + 1.1) * scale_y, 28.0, h - 24.0)
	)
	draw_circle(start_pt, 8.5, Color(0.22, 0.88, 1.0, 0.25))
	_draw_mini_tex("hero_idle1", Rect2(start_pt.x - 8.0, start_pt.y - 10.0, 16.0, 18.0))

	# Tier 1 & Tier 2: Smooth 28-segment golden observation rings around key puzzle mechanisms
	if current_tier <= TIER_MEDIUM:
		var pulse_r: float = 9.5 + sin(anim_t * 4.2) * 2.2
		var shown_rings: int = 0
		for op in observe_rings:
			if op.x >= 20.0 and op.x <= w - 20.0 and op.y >= 26.0 and op.y <= h - 20.0:
				_safe_arc(op, pulse_r, Color(1.0, 0.88, 0.36, 0.72), 1.6)
				shown_rings += 1
				if shown_rings >= 8:
					break

	# Tier 3 Full Hint: Golden dashed route arcs & sculpted numbered medallions ①②③④⑤
	if current_tier == TIER_FULL:
		var route_pts: Array[Vector2] = [start_pt]
		var sol_steps: Variant = lv_data.get("solution_steps", [])
		if typeof(sol_steps) == TYPE_ARRAY and not (sol_steps as Array).is_empty():
			for st_v in (sol_steps as Array):
				if typeof(st_v) == TYPE_DICTIONARY:
					var tgt_u: String = str((st_v as Dictionary).get("target", ""))
					if uuid_screen_map.has(tgt_u):
						var spt: Vector2 = uuid_screen_map[tgt_u]
						if spt.distance_to(route_pts[route_pts.size() - 1]) > 14.0:
							route_pts.append(spt)
							if route_pts.size() >= 6:
								break
		if route_pts.size() <= 1:
			waypoints.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
			for wp in waypoints:
				if wp.distance_to(route_pts[route_pts.size() - 1]) > 22.0 and ((real_goal.x >= start_pt.x and wp.x > start_pt.x and wp.x < real_goal.x) or (real_goal.x < start_pt.x and wp.x < start_pt.x and wp.x > real_goal.x)):
					route_pts.append(wp)
					if route_pts.size() >= 6:
						break
		if has_goal and real_goal.distance_to(route_pts[route_pts.size() - 1]) > 10.0:
			route_pts.append(real_goal)

		var dash_lines: PackedVector2Array = PackedVector2Array()
		for ri in range(1, route_pts.size()):
			var p0: Vector2 = route_pts[ri - 1]
			var p1: Vector2 = route_pts[ri]
			var mid: Vector2 = Vector2((p0.x + p1.x) * 0.5, minf(p0.y, p1.y) - 13.0)
			var segs: int = 9
			for si in range(segs):
				var t0: float = float(si) / float(segs)
				var t1: float = float(si + 0.58) / float(segs)
				var q0: Vector2 = p0.lerp(mid, t0).lerp(mid.lerp(p1, t0), t0)
				var q1: Vector2 = p0.lerp(mid, t1).lerp(mid.lerp(p1, t1), t1)
				if q0.x >= 20.0 and q0.x <= w - 20.0 and q1.x >= 20.0 and q1.x <= w - 20.0 and q0.y >= 20.0 and q0.y <= h - 18.0 and q1.y >= 20.0 and q1.y <= h - 18.0:
					dash_lines.append(q0)
					dash_lines.append(q1)
		if dash_lines.size() >= 2:
			draw_multiline(dash_lines, Color("#fde047"), 2.3)

		for ri2 in range(1, route_pts.size()):
			var p_step: Vector2 = route_pts[ri2]
			if font != null and ri2 - 1 < CIRCLED_NUMS.size() and p_step.x >= 20.0 and p_step.x <= w - 20.0 and p_step.y >= 22.0 and p_step.y <= h - 20.0:
				draw_circle(p_step, 8.2, Color(0.08, 0.06, 0.16, 0.95))
				_safe_arc(p_step, 8.2, Color("#fde047"), 1.6)
				draw_string(font, p_step + Vector2(-6.5, 4.0), CIRCLED_NUMS[ri2 - 1], HORIZONTAL_ALIGNMENT_CENTER, 13.0, 10, Color("#fef08a"))

	# Top-left warm title plaque inside the tactical map (inset past corner rivets & dynamically sized!)
	if font != null:
		var is_en_map: bool = (current_lang == "en")
		var mode_tag: String = ""
		if is_en_map:
			mode_tag = "◆ TACTICAL MAP · KEY CLUES" if current_tier == TIER_LIGHT else ("◆ TACTICAL MAP · HIDDEN RULES" if current_tier == TIER_MEDIUM else "◆ TACTICAL MAP · FULL ROUTE ①②③")
		else:
			mode_tag = "◆ 沙盘微缩 · 关键线索定位" if current_tier == TIER_LIGHT else ("◆ 沙盘微缩 · 隐藏机关解析" if current_tier == TIER_MEDIUM else "◆ 沙盘微缩 · 完整通关路线 ①②③")
		var measured_w: float = font.get_string_size(mode_tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		var base_tag_w: float = 246.0 if is_en_map else 224.0
		var plaque_w: float = clampf(maxf(base_tag_w, measured_w + 28.0), 200.0, maxf(200.0, w - 36.0))
		if textures.has("ui_btn_skin_gold"):
			draw_texture_rect(textures["ui_btn_skin_gold"], Rect2(18.0, 15.0, plaque_w, 20.0), false, Color(0.88, 0.88, 0.94, 0.94))
		else:
			draw_rect(Rect2(18.0, 15.0, plaque_w, 19.0), Color(0.06, 0.09, 0.20, 0.88), true)
		draw_string(font, Vector2(30.0, 29.0), mode_tag, HORIZONTAL_ALIGNMENT_LEFT, plaque_w - 24.0, 10, accent_col)

	if total_span > view_span + 1.0:
		var bar_w: float = maxf(38.0, (view_span / total_span) * (w - 40.0))
		var bar_x: float = 20.0 + pan_norm * (w - 40.0 - bar_w)
		draw_rect(Rect2(20.0, h - 18.0, w - 40.0, 4.0), Color(1.0, 1.0, 1.0, 0.14), true)
		draw_rect(Rect2(bar_x, h - 18.0, bar_w, 4.0), accent_col, true)
