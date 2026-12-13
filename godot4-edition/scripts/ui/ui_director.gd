class_name UIDirector
extends Control

signal request_start_stage(stage_id: int)
signal request_retry_stage()
signal request_fresh_restart()
signal request_return_title()
signal request_quit_app()
signal request_toggle_fullscreen()

# All texture aliases map strictly to verified keys in data/game_metadata.json["assets"]
const UI_TEX_ALIASES: Dictionary = {
	"coin_gold": "ui_coin_hud",
	"shield_orb": "icon_shield",
	"icon_wings": "icon_wing",
	"sword_pickup": "icon_sword",
	"bullet_up": "s3_shop_bullet",
	"hud_wall_phase": "s3_shop_phase",
	"clock_item": "clock_gold"
}

const CHAPTER_META: Array = [
	{ "ch": 1, "act": 1, "zh": "第01章 · 本能误导课", "en": "CH.01 · Instinct Subversion", "theme_zh": "方向诱导 · 四态云 · 毒雾钥匙 · 假旗", "theme_en": "Direction · Clouds · Spore Key · Fake Flags", "cg_lv": 10, "icon": "hint_ill_reverse" },
	{ "ch": 2, "act": 1, "zh": "第02章 · 道具背锅局", "en": "CH.02 · Props Take the Blame", "theme_zh": "分类护盾 · 回声管 · 配重币 · 影长飞翼", "theme_en": "Shield Tag · Pipe Echo · Coin Weight · Shadow Wings", "cg_lv": 20, "icon": "hint_ill_alchemy" },
	{ "ch": 3, "act": 1, "zh": "第03章 · 状态与物理异常", "en": "CH.03 · State & Physics Anomaly", "theme_zh": "双窗解毒 · 材质重力 · 仇恨链 · 三钟", "theme_en": "Dual Cure · Material Gravity · Aggro · Tri-Clock", "cg_lv": 30, "icon": "hint_ill_mirror" },
	{ "ch": 4, "act": 1, "zh": "第04章 · 习惯反噬研究所", "en": "CH.04 · Habit Backlash Lab", "theme_zh": "三段下砸 · 护盾缓存 · 悖论门 · 追击战", "theme_en": "Ground Pound · Shield Cache · Paradox · Chase", "cg_lv": 40, "icon": "hint_ill_paradox" },
	{ "ch": 5, "act": 1, "zh": "第05章 · 作者恶意终考", "en": "CH.05 · Author's Final Exam", "theme_zh": "动态规则 · 黑屏听声 · 八假旗 · 让出胜利", "theme_en": "Rule Swap · Audio Dark · 8 Flags · Yield Win", "cg_lv": 50, "icon": "hint_ill_boss" },
	{ "ch": 6, "act": 2, "zh": "第06章 · 系统入侵与信号风暴", "en": "CH.06 · System Intrusion & Storm", "theme_zh": "Meta按钮 · 害羞砖 · 404弹窗 · 信号核心", "theme_en": "Meta UI · Shy Brick · 404 Popups · Signal Core", "cg_lv": 60, "icon": "hint_ill_signal" },
	{ "ch": 7, "act": 2, "zh": "第07章 · 机械城黑心工厂", "en": "CH.07 · Mecha Black-Heart Plant", "theme_zh": "VIP履带 · 核弹白鸽 · 叉车 · 机械统御者", "theme_en": "VIP Belt · Peace Dove · Forklift · Mecha Overlord", "cg_lv": 70, "icon": "s2_boss_mecha" },
	{ "ch": 8, "act": 2, "zh": "第08章 · 裂界与双层空间", "en": "CH.08 · Fracture & Dual-Layer", "theme_zh": "前景背景切层 · 双残影 · 玻璃栈道 · 裂界核心", "theme_en": "FG/BG Shift · Dual Echo · Glass · Fracture Core", "cg_lv": 80, "icon": "hint_ill_fracture" },
	{ "ch": 9, "act": 2, "zh": "第09章 · 时间线犯罪现场", "en": "CH.09 · Timeline Crime Scene", "theme_zh": "幽灵专列 · 假暂停 · 悬停剑波 · 时间统御者", "theme_en": "Ghost Train · Fake Pause · Sword Wave · Chrono", "cg_lv": 90, "icon": "s2_boss_chrono" },
	{ "ch": 10, "act": 2, "zh": "第10章 · 根源覆写与 NULL", "en": "CH.10 · Root Overwrite & NULL", "theme_zh": "读写管理权限 · 热修补丁 · 主动收剑 · NULL", "theme_en": "R/W/Admin Perm · Patches · Sheathe · NULL", "cg_lv": 100, "icon": "s2_boss_null" },
	{ "ch": 11, "act": 3, "zh": "第11章 · 晴空生态：田园无善意", "en": "CH.11 · Arcadia: No Kind Meadow", "theme_zh": "四色云海 · 五绿管 · 氮气瓢虫 · 绵羊云王", "theme_en": "4-State Clouds · 5 Pipes · Ladybug · Cloud-Ram", "cg_lv": 110, "icon": "s3_boss_110" },
	{ "ch": 12, "act": 3, "zh": "第12章 · 飞瀑水渠与压力工程", "en": "CH.12 · Aqueduct Pressure Works", "theme_zh": "上吸下喷 · 镜面拧阀 · 鼹鼠扳手 · 九头巨管王", "theme_en": "Suction/Jet · Mirror Valve · Mole · Hydra-Pipe", "cg_lv": 120, "icon": "s3_boss_120" },
	{ "ch": 13, "act": 3, "zh": "第13章 · 翠竹忍林与替身战争", "en": "CH.13 · Bamboo Ninja & Decoy War", "theme_zh": "忍狸木桩 · 拨动日晷 · 慢放刀客 · 九尾宗师", "theme_en": "Tanuki Log · Sundial · Slow Blade · Nine-Tail", "cg_lv": 130, "icon": "s3_boss_130" },
	{ "ch": 14, "act": 3, "zh": "第14章 · 苍穹云海与飞行战", "en": "CH.14 · Sky Sea & Aerial Combat", "theme_zh": "墨镜烈日 · 折叠飞翼 · 磁极渡轮 · 雷云魔神", "theme_en": "Blazing Sun · Fold Wings · Ferry · Thunder Demon", "cg_lv": 140, "icon": "s3_boss_140" },
	{ "ch": 15, "act": 3, "zh": "第15章 · 曜金圣殿与终章", "en": "CH.15 · Solaris Sanctuary Finale", "theme_zh": "圣殿四艺 · 倒悬金塔 · 五阶破甲 · SOLARIS", "theme_en": "Four Arts · Inverted Spire · 5-Phase SOLARIS", "cg_lv": 150, "icon": "s3_boss_150" }
]

var save: SaveManager
var shop: ShopSystem
var engine: Variant
var audio: ChiptunePlayer
var textures: Dictionary = {}
var tex_loader: Callable = Callable()
var meta: Dictionary = {}
var font_main: Font = null
var is_mobile_platform: bool = true

var in_game: bool = false
var standby_mode: bool = false
var active_modal: String = ""

var selected_sector: int = 1
var selected_chapter: int = 1
var hall_view_mode: String = "stages" # "chapters" (15-chapter cards) or "stages" (10-stage grid)
var options_tab: String = "config"
var ach_filter: String = "all"
var lore_cat: String = "intro"
var reset_confirm_armed: bool = false

var max_hint_tier_this_attempt: int = 0

var cg_slides: Array = []
var cg_index: int = 0
var cg_after_stage_id: int = 0
var cg_before_stage_id: int = 0

var anim_time: float = 0.0
var clear_medal_anim_t: float = 0.0
var clear_earned_stars: int = 5
var clear_star_chime_idx: int = 0

var banner_timer: float = 0.0
var banner_text: String = ""
var banner_color: Color = Color("#00f5ff")

var toast_timer: float = 0.0
var toast_text: String = ""
var toast_icon_key: String = "ui_hint"
var toast_color: Color = Color("#00f5ff")
var toast_is_modal_ui: bool = false
var saved_gameplay_toast: Dictionary = {}

var ach_toast_timer: float = 0.0
var ach_toast_title: String = ""
var ach_toast_icon: String = "ach_trophy"

# Accessibility Visual Audio Subtitle Entries
var active_subtitles: Array = []

# Dynamic Safe-Area Insets
var safe_left: float = 34.0
var safe_right: float = 34.0
var safe_top: float = 20.0
var safe_bottom: float = 20.0

# Root Views
var title_view: Control
var title_bg_view: TitleBgView
var title_safe_frame: Control
var title_logo_tex: TextureRect
var title_logo_base_y: float = 0.0
var btn_title_lang: Button
var lbl_title_lang: Label
var btn_start_img: TextureButton
var btn_opts_img: TextureButton
var btn_exit_img: TextureButton
var btn_title_chapters: Button
var btn_title_gallery: Button

# HUD Views
var hud_view: Control
var hud_tl_vbox: VBoxContainer
var hud_tl_hbox: HBoxContainer
var hud_stage_title_lbl: Label
var hud_bars_canvas: Control
var hud_tr_hbox: HBoxContainer
var btn_hud_grid: Button
var hud_buff_box: HBoxContainer
var hud_chip_pool: Array = []
var last_hud_sig: String = ""
var special_banner_panel: PanelContainer
var special_banner_lbl: Label
var fx_toast_panel: PanelContainer
var fx_toast_icon: TextureRect
var fx_toast_lbl: Label
var ach_toast_panel: PanelContainer
var ach_toast_icon_rect: TextureRect
var ach_toast_lbl: Label
var subtitle_overlay_canvas: Control
var btn_hud_next: Button
var btn_hud_reset: Button
var btn_hud_hint: Button
var btn_hud_shop: Button
var btn_hud_gear: Button
var hud_shop_hbox: GridContainer
var hud_shop_slots: Dictionary = {}
var last_shop_bar_sig: String = ""
var hud_touch_indices: Dictionary = {}
var _hud_touch_handled_frame: int = -99
var _pad_lbl_pill_sb: StyleBoxFlat = null

# High-Speed Multi-Touch & Vector Gamepad State
var touch_overlay: Control
var pad_buttons: Array = []
var dpad_left_rect: Rect2 = Rect2()
var dpad_right_rect: Rect2 = Rect2()
var dpad_down_rect: Rect2 = Rect2()
var dpad_zone_rect: Rect2 = Rect2()
var action_zone_rect: Rect2 = Rect2()
var last_pad_sig: String = ""

var touch_roles: Dictionary = {}
var touch_starts: Dictionary = {}
var touch_min_y: Dictionary = {}
var touch_currs: Dictionary = {}
var touch_prev_lr: Dictionary = {}
var swipe_down_hold_timer: float = 0.0

var touch_state: Dictionary = {
	"left": false,
	"right": false,
	"down": false,
	"jump": false,
	"shoot": false,
	"slash": false,
	"sheathe": false,
	"interact": false,
	"bomb": false,
	"layer": false,
	"gold": false
}
var prev_touch_state: Dictionary = {
	"left": false,
	"right": false,
	"down": false,
	"jump": false,
	"shoot": false,
	"slash": false,
	"sheathe": false,
	"interact": false,
	"bomb": false,
	"layer": false,
	"gold": false
}
var touch_latched_press: Dictionary = {
	"left": false, "right": false, "down": false, "jump": false,
	"shoot": false, "slash": false, "sheathe": false, "interact": false,
	"bomb": false, "layer": false, "gold": false
}
var touch_latched_release: Dictionary = {
	"left": false, "right": false, "down": false, "jump": false,
	"shoot": false, "slash": false, "sheathe": false, "interact": false,
	"bomb": false, "layer": false, "gold": false
}
var mouse_pad_pressed: bool = false
var mouse_pad_role: String = ""
var mouse_pad_start: Vector2 = Vector2.ZERO
var mouse_pad_min_y: float = 0.0
var mouse_pad_pos: Vector2 = Vector2.ZERO

# Single-Channel Subpixel Kinetic Scroll Controller (`SmoothScrollBox`)
var active_sliders: Array[HSlider] = []
var opt_scroll_clip: Control
var opt_body_vbox: VBoxContainer
var opt_scroll_y: float = 0.0

var hall_chapters_clip: Control
var hall_chapters_vbox: VBoxContainer
var hall_chapters_scroll_y: float = 0.0

var hint_scroll_clip: Control
var hint_steps_vbox: VBoxContainer
var hint_scroll_y: float = 0.0

var scroll_pointer_down: bool = false
var scroll_press_pos: Vector2 = Vector2.ZERO
var scroll_last_y: float = 0.0
var scroll_is_dragging: bool = false
var scroll_velocity_y: float = 0.0

var hall_pointer_down: bool = false
var hall_swipe_start: Vector2 = Vector2.ZERO
var hall_swipe_consumed: bool = false

# Exclusive Modal Layer
var modal_backdrop: ColorRect
var hall_panel: PanelContainer
var hall_title_lbl: Label
var hall_prog_lbl: Label
var hall_medal_sum_lbl: Label
var hall_mode_toggle_btn: Button
var hall_cg_shortcut_btn: Button
var hall_home_btn: Button
var hall_sector_btns: Array[Button] = []
var hall_chapter_box: HBoxContainer
var hall_sub_lbl: Label
var hall_grid: GridContainer

var options_panel: PanelContainer
var opt_header_lbl: Label
var opt_tab_btns: Dictionary = {}
var btn_opt_close_x: Button

var death_panel: PanelContainer
var death_banner_rect: TextureRect
var death_cause_lbl: Label
var death_taunt_lbl: Label
var death_obs_tip_lbl: Label
var death_stat_lbl: Label
var btn_death_retry: Button
var btn_death_hint: Button
var btn_death_fresh: Button
var btn_death_hall: Button

var hint_panel: PanelContainer
var hint_title_lbl: Label
var hint_quote_lbl: Label
var hint_tier_btns: Dictionary = {}
var hint_medal_note_lbl: Label
var hint_blueprint: HintBlueprintView
var hint_illust_rect: TextureRect
var btn_hint_xray: Button
var btn_hint_resume: Button

var clear_panel: PanelContainer
var clear_root_c: Control
var clear_title_lbl: Label
var clear_sub_lbl: Label
var clear_medals_canvas: Control
var clear_medals_data: Dictionary = {}
var clear_stars_box: HBoxContainer
var clear_stats_lbl: Label
var btn_clear_replay: Button
var btn_clear_hall: Button
var btn_clear_next: Button

var cg_panel: PanelContainer
var cg_badge_lbl: Label
var cg_art_rect: TextureRect
var cg_ep_lbl: Label
var cg_cap_lbl: Label
var cg_page_lbl: Label
var btn_cg_skip: Button
var btn_cg_prev: Button
var btn_cg_next: Button

var exit_panel: PanelContainer
var exit_title_lbl: Label
var exit_desc_lbl: Label
var btn_exit_standby: Button
var btn_exit_quit: Button
var btn_exit_cancel: Button

var standby_veil: Button
var _last_modal_layout_sig: String = ""
var _verifying_scroll_bounds: Dictionary = {}

# ==============================================================================
# SAFE ENGINE / WORLDSTATE / SAVE INTROSPECTION HELPERS
# ==============================================================================
func _eng_get(prop_name: String, fallback: Variant) -> Variant:
	if engine == null:
		return fallback
	if typeof(engine) == TYPE_OBJECT:
		var val: Variant = (engine as Object).get(prop_name)
		if val != null:
			return val
	elif typeof(engine) == TYPE_DICTIONARY:
		return (engine as Dictionary).get(prop_name, fallback)
	return fallback

func _eng_set_if_has(prop_name: String, value: Variant) -> void:
	if engine == null or typeof(engine) != TYPE_OBJECT:
		return
	var obj: Object = engine as Object
	for p_info_v in obj.get_property_list():
		var p_info: Dictionary = p_info_v
		if str(p_info.get("name", "")) == prop_name:
			obj.set(prop_name, value)
			return

func _eng_call(method_name: String, args: Array = [], fallback: Variant = null) -> Variant:
	if engine != null and typeof(engine) == TYPE_OBJECT and (engine as Object).has_method(method_name):
		return (engine as Object).callv(method_name, args)
	return fallback

func _ws_get(prop_name: String, fallback: Variant) -> Variant:
	var ws: Variant = _eng_get("world_state", null)
	if ws != null and typeof(ws) == TYPE_OBJECT:
		var v: Variant = (ws as Object).get(prop_name)
		if v != null:
			return v
	return _eng_get(prop_name, fallback)

func _player_dict() -> Dictionary:
	var p: Variant = _eng_get("player", {})
	if typeof(p) == TYPE_DICTIONARY:
		return p
	return {}

func _cur_lv_id() -> int:
	return int(_eng_get("lv_id", 1))

func _cur_lv_data() -> Dictionary:
	var d: Variant = _eng_get("lv_data", {})
	return d if typeof(d) == TYPE_DICTIONARY else {}

func _levels_map() -> Dictionary:
	var m: Variant = _eng_get("levels_by_id", {})
	return m if typeof(m) == TYPE_DICTIONARY else {}

func _is_dual_layer_stage() -> bool:
	var res: Variant = _eng_call("is_dual_layer_active", [], null)
	if res != null:
		return bool(res)
	var lv: Dictionary = _cur_lv_data()
	var props: Dictionary = lv.get("props", {})
	return bool(props.get("dualLayer", false))

func _is_sword_enabled() -> bool:
	var res: Variant = _eng_call("is_magic_sword_enabled", [], null)
	if res != null:
		return bool(res)
	var p: Dictionary = _player_dict()
	return save.magic_sword_unlocked or save.is_stage_cleared(50) or _cur_lv_id() >= 51 or bool(p.get("sword_up", false))

func _is_player_sheathed(p: Dictionary) -> bool:
	return bool(p.get("sheathed", p.get("sword_sheathed", _eng_get("sword_sheathed", false))))

func setup(
	p_save: SaveManager,
	p_shop: ShopSystem,
	p_engine: Variant,
	p_audio: ChiptunePlayer,
	p_textures: Dictionary,
	p_meta: Dictionary,
	p_font: Font,
	p_is_mobile: bool
) -> void:
	save = p_save
	shop = p_shop
	engine = p_engine
	audio = p_audio
	textures = p_textures
	meta = p_meta
	font_main = p_font
	is_mobile_platform = p_is_mobile

	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if font_main != null:
		theme = _build_base_theme(font_main)

	if audio != null:
		audio.visual_subtitles_enabled = save.visual_captions_on
		if not audio.visual_audio_cue.is_connected(_on_audio_visual_cue):
			audio.visual_audio_cue.connect(_on_audio_visual_cue)

	_build_title_view()
	_build_hud_view()
	_build_touch_overlay()
	_build_modals()
	_build_standby_veil()

	if not resized.is_connected(_on_self_resized):
		resized.connect(_on_self_resized)

	sync_safe_area_and_layout()
	refresh_language_and_assets()
	show_title_screen()

func _tr(zh_txt: String, en_txt: String) -> String:
	return en_txt if save.lang == "en" else zh_txt

func _ui_safe_ring(c: Control, center: Vector2, radius: float, col: Color, width: float = 1.6) -> void:
	if c == null or radius <= 0.5:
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
	c.draw_multiline(pts, col, maxf(1.0, width))

func _tex(key: String) -> Texture2D:
	if textures.has(key):
		return textures[key]
	if UI_TEX_ALIASES.has(key) and textures.has(str(UI_TEX_ALIASES[key])):
		return textures[str(UI_TEX_ALIASES[key])]
	if tex_loader.is_valid():
		var loaded_v: Variant = tex_loader.call(key)
		if loaded_v is Texture2D:
			return loaded_v as Texture2D
	return null

func _format_time_sec(sec: float) -> String:
	if sec <= 0.0 or sec >= 99999.0:
		return "--:--"
	var mins: int = int(floorf(sec / 60.0))
	var rem: float = sec - float(mins) * 60.0
	return "%02d:%04.1f" % [mins, rem]

func _on_self_resized() -> void:
	sync_safe_area_and_layout()

func sync_safe_area_and_layout() -> void:
	var raw_sz: Vector2 = size if (size.x > 100.0 and size.y > 100.0) else get_viewport_rect().size
	var vw: float = raw_sz.x if raw_sz.x > 100.0 else 960.0
	var vh: float = raw_sz.y if raw_sz.y > 100.0 else 540.0

	var min_h_pad: float = 34.0 if (is_mobile_platform or vw > 980.0) else (14.0 if vw < 860.0 else 20.0)
	var min_top_pad: float = 18.0 if is_mobile_platform else 12.0
	var min_bot_pad: float = 20.0 if is_mobile_platform else 18.0

	var hw_left: float = 0.0
	var hw_right: float = 0.0
	var hw_top: float = 0.0
	var hw_bot: float = 0.0

	var scr_sz: Vector2i = DisplayServer.screen_get_size() if is_mobile_platform else DisplayServer.window_get_size()
	var win_sz: Vector2i = scr_sz if (scr_sz.x > 100 and scr_sz.y > 100) else DisplayServer.window_get_size()
	var safe_r: Rect2i = DisplayServer.get_display_safe_area()
	if win_sz.x > 100 and win_sz.y > 100 and safe_r.size.x > 100 and safe_r.size.y > 100:
		var sx: float = vw / float(win_sz.x)
		var sy: float = vh / float(win_sz.y)
		hw_left = clampf(float(safe_r.position.x) * sx, 0.0, 96.0)
		hw_top = clampf(float(safe_r.position.y) * sy, 0.0, 56.0)
		hw_right = clampf(float(win_sz.x - (safe_r.position.x + safe_r.size.x)) * sx, 0.0, 96.0)
		hw_bot = clampf(float(win_sz.y - (safe_r.position.y + safe_r.size.y)) * sy, 0.0, 48.0)

	safe_left = maxf(min_h_pad, hw_left + 10.0)
	safe_right = maxf(min_h_pad, hw_right + 10.0)
	safe_top = maxf(min_top_pad, hw_top + 6.0)
	safe_bottom = maxf(min_bot_pad, hw_bot + 6.0)

	if title_safe_frame != null:
		title_safe_frame.pivot_offset = Vector2(480.0, 270.0)
		var t_sc: float = minf(1.0, minf(vw / 960.0, vh / 540.0))
		title_safe_frame.scale = Vector2(t_sc, t_sc)

	if hud_tl_vbox != null:
		hud_tl_vbox.position = Vector2(safe_left, safe_top)
		hud_tl_vbox.visible = in_game
	if hud_shop_hbox != null:
		hud_shop_hbox.position = Vector2(safe_left, safe_top + 24.0)
	if hud_tr_hbox != null:
		hud_tr_hbox.offset_left = -(safe_right + 268.0)
		hud_tr_hbox.offset_right = -safe_right
		hud_tr_hbox.offset_top = safe_top
		hud_tr_hbox.offset_bottom = safe_top + 46.0

	last_pad_sig = ""
	if touch_overlay != null:
		touch_overlay.queue_redraw()
	_sync_hint_button_lock_visual()
	_relayout_responsive_modals(true)

func _make_9slice_style(tex_key: String, ml: float, mr: float, mt: float, mb: float, pad_h: float, pad_v: float, mod_col: Color = Color.WHITE) -> StyleBox:
	var t: Texture2D = _tex(tex_key)
	if t == null:
		var fb: StyleBoxFlat = StyleBoxFlat.new()
		fb.bg_color = Color(0.06, 0.09, 0.18, 0.94)
		fb.content_margin_left = pad_h
		fb.content_margin_right = pad_h
		fb.content_margin_top = pad_v
		fb.content_margin_bottom = pad_v
		return fb
	var sb: StyleBoxTexture = StyleBoxTexture.new()
	sb.texture = t
	sb.texture_margin_left = ml
	sb.texture_margin_right = mr
	sb.texture_margin_top = mt
	sb.texture_margin_bottom = mb
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	sb.modulate_color = mod_col
	return sb

func _make_skin_btn_style(skin_key: String = "ui_btn_skin_cyan", pad_h: int = 14, pad_v: int = 6, mod_col: Color = Color.WHITE, compact: bool = true) -> StyleBox:
	var mlr: float = 18.0 if compact else 28.0
	var mtb: float = 12.0 if compact else 16.0
	return _make_9slice_style(skin_key, mlr, mlr, mtb, mtb, maxf(14.0, float(pad_h)), maxf(5.0, float(pad_v)), mod_col)

func _make_compact_btn_style(skin_key: String = "ui_btn_skin_cyan", pad_h: int = 14, pad_v: int = 6, mod_col: Color = Color.WHITE) -> StyleBox:
	return _make_9slice_style(skin_key, 18.0, 18.0, 12.0, 12.0, maxf(14.0, float(pad_h)), maxf(5.0, float(pad_v)), mod_col)

func _make_card_plate_style(pad_h: int = 18, pad_v: int = 14, mod_col: Color = Color.WHITE) -> StyleBox:
	return _make_9slice_style("ui_card_plate", 24.0, 24.0, 24.0, 24.0, maxf(18.0, float(pad_h)), maxf(14.0, float(pad_v)), mod_col)

func _apply_skin_button(b: Button, skin_key: String = "ui_btn_skin_cyan", pad_h: int = 14, pad_v: int = 6, mod_col: Color = Color.WHITE) -> void:
	if b == null:
		return
	b.add_theme_stylebox_override("normal", _make_skin_btn_style(skin_key, pad_h, pad_v, mod_col))
	b.add_theme_stylebox_override("hover", _make_skin_btn_style(skin_key, pad_h, pad_v, Color(mod_col.r * 1.15, mod_col.g * 1.15, mod_col.b * 1.18, mod_col.a)))
	b.add_theme_stylebox_override("pressed", _make_skin_btn_style(skin_key, pad_h, pad_v, Color(mod_col.r * 0.90, mod_col.g * 0.90, mod_col.b * 0.94, mod_col.a)))
	b.add_theme_stylebox_override("disabled", _make_skin_btn_style(skin_key, pad_h, pad_v, Color(0.46, 0.50, 0.58, 0.72)))

func _build_base_theme(f: Font) -> Theme:
	var th: Theme = Theme.new()
	th.default_font = f
	th.default_font_size = 14
	var sb_btn: StyleBox = _make_compact_btn_style("ui_btn_skin_cyan", 14, 6, Color.WHITE)
	var sb_hov: StyleBox = _make_compact_btn_style("ui_btn_skin_cyan", 14, 6, Color(1.16, 1.16, 1.20, 1.0))
	var sb_prs: StyleBox = _make_compact_btn_style("ui_btn_skin_gold", 14, 6, Color(1.04, 1.02, 0.98, 1.0))
	var sb_dis: StyleBox = _make_compact_btn_style("ui_btn_skin_cyan", 14, 6, Color(0.46, 0.50, 0.58, 0.70))
	th.set_stylebox("normal", "Button", sb_btn)
	th.set_stylebox("hover", "Button", sb_hov)
	th.set_stylebox("pressed", "Button", sb_prs)
	th.set_stylebox("disabled", "Button", sb_dis)
	th.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	th.set_font_size("font_size", "Button", 13)
	th.set_color("font_color", "Button", Color("#f8fafc"))
	th.set_color("font_hover_color", "Button", Color("#fef9c3"))
	th.set_color("font_pressed_color", "Button", Color("#fde047"))
	th.set_color("font_disabled_color", "Button", Color(0.62, 0.68, 0.78, 0.72))
	th.set_color("font_outline_color", "Button", Color("#030712"))
	th.set_constant("outline_size", "Button", 3)
	th.set_color("font_color", "Label", Color("#f1f5f9"))
	th.set_color("font_outline_color", "Label", Color("#030712"))
	th.set_constant("outline_size", "Label", 2)
	return th

func _make_flat_box(bg: Color, border: Color, bw: int = 2, radius: int = 8, pad_h: int = 10, pad_v: int = 6) -> StyleBox:
	if bw <= 0 and border.a <= 0.05:
		var sb_raw: StyleBoxFlat = StyleBoxFlat.new()
		sb_raw.bg_color = bg
		sb_raw.set_border_width_all(0)
		sb_raw.set_corner_radius_all(radius)
		return sb_raw
	# Route every legacy flat box call automatically to our native 9-slice sculpted textures!
	var is_btn_shape: bool = (pad_v <= 6 and radius <= 9)
	if border.r > 0.85 and border.g > 0.72 and border.b < 0.45:
		return _make_skin_btn_style("ui_btn_skin_gold", pad_h, pad_v, Color.WHITE) if is_btn_shape else _make_card_plate_style(pad_h, pad_v, Color(1.12, 1.04, 0.86, 0.98))
	if border.g > 0.75 and border.r < 0.45 and border.b < 0.65:
		return _make_skin_btn_style("ui_btn_skin_green", pad_h, pad_v, Color.WHITE) if is_btn_shape else _make_card_plate_style(pad_h, pad_v, Color(0.88, 1.12, 0.96, 0.98))
	if border.r > 0.88 and border.g < 0.50:
		return _make_skin_btn_style("ui_btn_skin_gold", pad_h, pad_v, Color(1.18, 0.52, 0.58, 1.0)) if is_btn_shape else _make_card_plate_style(pad_h, pad_v, Color(1.15, 0.78, 0.84, 0.98))
	if border.a < 0.72 or (border.r < 0.42 and border.g < 0.50 and border.b < 0.65):
		return _make_skin_btn_style("ui_btn_skin_cyan", pad_h, pad_v, Color(0.64, 0.68, 0.78, 0.88)) if is_btn_shape else _make_card_plate_style(pad_h, pad_v, Color(0.82, 0.86, 0.94, 0.92))
	return _make_skin_btn_style("ui_btn_skin_cyan", pad_h, pad_v, Color.WHITE) if is_btn_shape else _make_card_plate_style(pad_h, pad_v, Color.WHITE)

func _make_icon_slot_button(icon_key: String, sz: float = 50.0, border_col: Color = Color("#fde047"), badge_txt: String = "") -> Button:
	var b: Button = Button.new()
	b.custom_minimum_size = Vector2(sz, sz)
	b.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	if icon_key == "ui_btn_x" and badge_txt == "":
		var sb_x_n: StyleBox = _make_9slice_style("ui_btn_close_x", 16.0, 16.0, 16.0, 16.0, 4.0, 4.0, Color.WHITE)
		var sb_x_h: StyleBox = _make_9slice_style("ui_btn_close_x", 16.0, 16.0, 16.0, 16.0, 4.0, 4.0, Color(1.18, 1.15, 1.15, 1.0))
		b.add_theme_stylebox_override("normal", sb_x_n)
		b.add_theme_stylebox_override("hover", sb_x_h)
		b.add_theme_stylebox_override("pressed", sb_x_h)
		return b
	var sb_n: StyleBox = _make_9slice_style("ui_slot_square", 20.0, 20.0, 20.0, 20.0, 4.0, 4.0, Color.WHITE)
	var sb_h: StyleBox = _make_9slice_style("ui_slot_square", 20.0, 20.0, 20.0, 20.0, 4.0, 4.0, Color(1.16, 1.16, 1.18, 1.0))
	b.add_theme_stylebox_override("normal", sb_n)
	b.add_theme_stylebox_override("hover", sb_h)
	b.add_theme_stylebox_override("pressed", sb_h)
	var tr: TextureRect = TextureRect.new()
	tr.name = "IconRect"
	tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var side_pad: float = 6.0 if sz <= 42.0 else 7.0
	var top_pad: float = (6.0 if sz <= 42.0 else 7.0) if badge_txt == "" else (4.0 if sz <= 42.0 else 5.0)
	var bot_pad: float = (6.0 if sz <= 42.0 else 7.0) if badge_txt == "" else (12.0 if sz <= 42.0 else 14.0)
	tr.offset_left = side_pad
	tr.offset_top = top_pad
	tr.offset_right = -side_pad
	tr.offset_bottom = -bot_pad
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.texture = _tex(icon_key)
	b.add_child(tr)
	var bl: Label = Label.new()
	bl.name = "BadgeLbl"
	bl.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bl.offset_left = 1.0
	bl.offset_right = -1.0
	bl.offset_top = -15.0 if sz <= 42.0 else -16.0
	bl.offset_bottom = -2.0
	bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bl.add_theme_font_size_override("font_size", 10)
	bl.add_theme_color_override("font_color", border_col.lightened(0.28))
	bl.add_theme_color_override("font_outline_color", Color("#020617"))
	bl.add_theme_constant_override("outline_size", 3)
	bl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bl.text = badge_txt
	bl.visible = (badge_txt != "")
	b.add_child(bl)
	return b

# ==============================================================================
# 1. TITLE SCREEN (Locked 960x540 16:9 UI Frame + Chapter / Gallery Quick Pills)
# ==============================================================================
func _build_title_view() -> void:
	title_view = Control.new()
	title_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	title_view.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(title_view)

	title_bg_view = TitleBgView.new()
	title_bg_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	title_bg_view.setup(textures)
	title_view.add_child(title_bg_view)

	title_safe_frame = Control.new()
	title_safe_frame.anchor_left = 0.5
	title_safe_frame.anchor_right = 0.5
	title_safe_frame.anchor_top = 0.5
	title_safe_frame.anchor_bottom = 0.5
	title_safe_frame.offset_left = -480.0
	title_safe_frame.offset_right = 480.0
	title_safe_frame.offset_top = -270.0
	title_safe_frame.offset_bottom = 270.0
	title_safe_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_view.add_child(title_safe_frame)

	# Clean Minimalist Title Screen: ONLY Logo + Start / Options / Exit (Language, 15-Chapter Overview & CG Gallery live strictly inside Options!)
	var left_col: Control = Control.new()
	left_col.position = Vector2(22.0, 22.0)
	left_col.size = Vector2(396.0, 496.0)
	left_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_safe_frame.add_child(left_col)

	title_logo_tex = TextureRect.new()
	title_logo_tex.position = Vector2(10.0, 0.0)
	title_logo_tex.size = Vector2(372.0, 226.0)
	title_logo_base_y = 0.0
	title_logo_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	title_logo_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	title_logo_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	title_logo_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left_col.add_child(title_logo_tex)

	var menu_vbox: VBoxContainer = VBoxContainer.new()
	menu_vbox.position = Vector2(72.0, 232.0)
	menu_vbox.size = Vector2(252.0, 222.0)
	menu_vbox.add_theme_constant_override("separation", 10)
	left_col.add_child(menu_vbox)

	btn_start_img = _make_arcade_img_btn("btn_start_zh", Vector2(248.0, 64.0))
	btn_start_img.pressed.connect(func() -> void:
		audio.play_named("coin", 1.05)
		hall_view_mode = "stages"
		open_level_select_from_title()
	)
	menu_vbox.add_child(btn_start_img)

	btn_opts_img = _make_arcade_img_btn("btn_opts_zh", Vector2(248.0, 64.0))
	btn_opts_img.pressed.connect(func() -> void:
		open_options_modal("config")
	)
	menu_vbox.add_child(btn_opts_img)

	btn_exit_img = _make_arcade_img_btn("btn_exit_zh", Vector2(248.0, 64.0))
	btn_exit_img.pressed.connect(func() -> void:
		audio.play_named("block", 0.95)
		open_exit_modal()
	)
	menu_vbox.add_child(btn_exit_img)
	var ver_lbl: Label = Label.new()
	ver_lbl.position = Vector2(64.0, 458.0)
	ver_lbl.size = Vector2(268.0, 22.0)
	ver_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var app_ver: String = str(ProjectSettings.get_setting("application/config/version", "5.7.0")).strip_edges()
	if app_ver == "":
		app_ver = "5.7.0"
	ver_lbl.text = "v%s · HI-BIT PIXEL EDITION" % app_ver
	ver_lbl.add_theme_font_size_override("font_size", 11)
	ver_lbl.add_theme_color_override("font_color", Color(0.96, 0.86, 0.56, 0.88))
	left_col.add_child(ver_lbl)

func _make_arcade_img_btn(tex_key: String, min_sz: Vector2) -> TextureButton:
	var tb: TextureButton = TextureButton.new()
	tb.focus_mode = Control.FOCUS_NONE
	tb.custom_minimum_size = min_sz
	tb.ignore_texture_size = true
	tb.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	tb.texture_normal = _tex(tex_key)
	tb.mouse_entered.connect(func() -> void: tb.modulate = Color(1.12, 1.12, 1.15, 1.0))
	tb.mouse_exited.connect(func() -> void: tb.modulate = Color.WHITE)
	tb.button_down.connect(func() -> void: tb.scale = Vector2(0.96, 0.96); tb.pivot_offset = tb.size * 0.5)
	tb.button_up.connect(func() -> void: tb.scale = Vector2.ONE)
	return tb

# ==============================================================================
# 2. IN-GAME HUD (Stage Title, Dual Poison/Cure Bars, Wing/Sun Gauges, Shield Tag,
#    Gravity/Mirror, Layer/Perm, Sheathe Badge, Carried Item, Boss Armor+HP, Subtitles)
# ==============================================================================
func _build_hud_view() -> void:
	hud_view = Control.new()
	hud_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hud_view)

	hud_tl_vbox = VBoxContainer.new()
	hud_tl_vbox.position = Vector2(safe_left, safe_top)
	hud_tl_vbox.add_theme_constant_override("separation", 2)
	hud_tl_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_view.add_child(hud_tl_vbox)

	hud_tl_hbox = HBoxContainer.new()
	hud_tl_hbox.add_theme_constant_override("separation", 6)
	hud_tl_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_tl_vbox.add_child(hud_tl_hbox)

	btn_hud_grid = _make_icon_slot_button("ui_grid", 44.0, Color("#00f5ff"), "选关")
	btn_hud_grid.pressed.connect(func() -> void:
		if Engine.get_process_frames() == _hud_touch_handled_frame:
			return
		_on_hud_grid_pressed()
	)
	btn_hud_grid.visible = false
	hud_tl_hbox.add_child(btn_hud_grid)

	var brief_pill: PanelContainer = PanelContainer.new()
	brief_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	brief_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var brief_sb: StyleBoxFlat = StyleBoxFlat.new()
	brief_sb.bg_color = Color(0.02, 0.05, 0.16, 0.84)
	brief_sb.border_color = Color(0.18, 0.82, 0.98, 0.65)
	brief_sb.set_border_width_all(1)
	brief_sb.set_corner_radius_all(6)
	brief_sb.content_margin_left = 7.0
	brief_sb.content_margin_right = 7.0
	brief_sb.content_margin_top = 2.0
	brief_sb.content_margin_bottom = 2.0
	brief_pill.add_theme_stylebox_override("panel", brief_sb)
	hud_tl_hbox.add_child(brief_pill)

	var brief_row: HBoxContainer = HBoxContainer.new()
	brief_row.add_theme_constant_override("separation", 6)
	brief_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	brief_pill.add_child(brief_row)

	hud_stage_title_lbl = Label.new()
	hud_stage_title_lbl.add_theme_font_size_override("font_size", 11)
	hud_stage_title_lbl.add_theme_color_override("font_color", Color("#67e8f9"))
	hud_stage_title_lbl.add_theme_color_override("font_outline_color", Color("#020617"))
	hud_stage_title_lbl.add_theme_constant_override("outline_size", 3)
	hud_stage_title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	brief_row.add_child(hud_stage_title_lbl)

	hud_buff_box = HBoxContainer.new()
	hud_buff_box.add_theme_constant_override("separation", 6)
	hud_buff_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	brief_row.add_child(hud_buff_box)

	hud_chip_pool.clear()
	for _i in range(4):
		var pc: PanelContainer = PanelContainer.new()
		pc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		pc.visible = false
		var hb: HBoxContainer = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 3)
		hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var tr: TextureRect = TextureRect.new()
		tr.custom_minimum_size = Vector2(14.0, 14.0)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(tr)
		var lb: Label = Label.new()
		lb.add_theme_font_size_override("font_size", 11)
		lb.add_theme_color_override("font_color", Color("#fde047"))
		lb.add_theme_color_override("font_outline_color", Color("#020617"))
		lb.add_theme_constant_override("outline_size", 3)
		lb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(lb)
		pc.add_child(hb)
		hud_buff_box.add_child(pc)
		hud_chip_pool.append({ "panel": pc, "icon": tr, "label": lb, "border_hex": "" })

	# Dynamic Status Bars Canvas (kept hidden in compact HUD)
	hud_bars_canvas = Control.new()
	hud_bars_canvas.custom_minimum_size = Vector2(0.0, 0.0)
	hud_bars_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_bars_canvas.draw.connect(_draw_hud_status_bars)
	hud_bars_canvas.visible = false
	hud_tl_vbox.add_child(hud_bars_canvas)
	hud_tl_vbox.visible = false

	# Top-Left Active Purchased Consumable Item HUD Grid (40x40 slots, max 4 columns = 178px wide, placed at y = safe_top + 24px!)
	hud_shop_hbox = GridContainer.new()
	hud_shop_hbox.columns = 4
	hud_shop_hbox.position = Vector2(safe_left, safe_top + 24.0)
	hud_shop_hbox.add_theme_constant_override("h_separation", 6)
	hud_shop_hbox.add_theme_constant_override("v_separation", 6)
	hud_shop_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_shop_hbox.visible = false
	hud_view.add_child(hud_shop_hbox)
	_build_hud_shop_item_slots()

	hud_tr_hbox = HBoxContainer.new()
	hud_tr_hbox.anchor_left = 1.0
	hud_tr_hbox.anchor_right = 1.0
	hud_tr_hbox.offset_left = -(safe_right + 268.0)
	hud_tr_hbox.offset_right = -safe_right
	hud_tr_hbox.offset_top = safe_top
	hud_tr_hbox.offset_bottom = safe_top + 46.0
	hud_tr_hbox.alignment = BoxContainer.ALIGNMENT_END
	hud_tr_hbox.add_theme_constant_override("separation", 8)
	hud_tr_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_view.add_child(hud_tr_hbox)

	btn_hud_next = _make_icon_slot_button("ui_next_lv", 44.0, Color("#38bdf8"), "下关")
	btn_hud_next.visible = false
	btn_hud_next.pressed.connect(func() -> void:
		if Engine.get_process_frames() == _hud_touch_handled_frame:
			return
		_on_hud_next_pressed()
	)
	hud_tr_hbox.add_child(btn_hud_next)

	btn_hud_shop = _make_icon_slot_button("ui_coin_hud", 44.0, Color("#fbbf24"), "商城")
	btn_hud_shop.pressed.connect(func() -> void:
		if Engine.get_process_frames() == _hud_touch_handled_frame:
			return
		_on_hud_shop_pressed()
	)
	hud_tr_hbox.add_child(btn_hud_shop)

	btn_hud_reset = _make_icon_slot_button("ui_restart", 44.0, Color("#4ade80"), "重开")
	btn_hud_reset.pressed.connect(func() -> void:
		if Engine.get_process_frames() == _hud_touch_handled_frame:
			return
		_on_hud_reset_pressed()
	)
	hud_tr_hbox.add_child(btn_hud_reset)

	btn_hud_hint = _make_icon_slot_button("ui_hint", 44.0, Color("#fde047"), "提示")
	btn_hud_hint.pressed.connect(func() -> void:
		if Engine.get_process_frames() == _hud_touch_handled_frame:
			return
		_on_hud_hint_pressed()
	)
	hud_tr_hbox.add_child(btn_hud_hint)

	btn_hud_gear = _make_icon_slot_button("ui_gear", 44.0, Color("#c084fc"), "设置")
	btn_hud_gear.pressed.connect(func() -> void:
		if Engine.get_process_frames() == _hud_touch_handled_frame:
			return
		_on_hud_gear_pressed()
	)
	hud_tr_hbox.add_child(btn_hud_gear)

	var center_vbox: VBoxContainer = VBoxContainer.new()
	center_vbox.anchor_left = 0.5
	center_vbox.anchor_right = 0.5
	center_vbox.offset_left = -360.0
	center_vbox.offset_right = 360.0
	center_vbox.offset_top = 14.0
	center_vbox.offset_bottom = 140.0
	center_vbox.alignment = BoxContainer.ALIGNMENT_BEGIN
	center_vbox.add_theme_constant_override("separation", 5)
	center_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_view.add_child(center_vbox)

	special_banner_panel = PanelContainer.new()
	special_banner_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	special_banner_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	special_banner_panel.add_theme_stylebox_override("panel", _make_flat_box(Color(0.03, 0.06, 0.20, 0.88), Color("#00f5ff"), 1, 14, 14, 4))
	special_banner_lbl = Label.new()
	special_banner_lbl.add_theme_font_size_override("font_size", 13)
	special_banner_lbl.add_theme_color_override("font_color", Color("#ecfeff"))
	special_banner_panel.add_child(special_banner_lbl)
	special_banner_panel.visible = false
	center_vbox.add_child(special_banner_panel)

	fx_toast_panel = PanelContainer.new()
	fx_toast_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	fx_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx_toast_panel.add_theme_stylebox_override("panel", _make_flat_box(Color(0.04, 0.08, 0.24, 0.92), Color("#fde047"), 2, 14, 12, 4))
	var toast_hb: HBoxContainer = HBoxContainer.new()
	toast_hb.add_theme_constant_override("separation", 6)
	toast_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx_toast_icon = TextureRect.new()
	fx_toast_icon.custom_minimum_size = Vector2(18.0, 18.0)
	fx_toast_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fx_toast_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fx_toast_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_hb.add_child(fx_toast_icon)
	fx_toast_lbl = Label.new()
	fx_toast_lbl.add_theme_font_size_override("font_size", 13)
	toast_hb.add_child(fx_toast_lbl)
	fx_toast_panel.add_child(toast_hb)
	fx_toast_panel.visible = false
	center_vbox.add_child(fx_toast_panel)

	ach_toast_panel = PanelContainer.new()
	ach_toast_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ach_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ach_toast_panel.add_theme_stylebox_override("panel", _make_flat_box(Color(0.08, 0.05, 0.24, 0.94), Color("#fde047"), 2, 14, 14, 5))
	var ach_hb: HBoxContainer = HBoxContainer.new()
	ach_hb.add_theme_constant_override("separation", 8)
	ach_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ach_toast_icon_rect = TextureRect.new()
	ach_toast_icon_rect.custom_minimum_size = Vector2(20.0, 20.0)
	ach_toast_icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ach_toast_icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ach_toast_icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ach_hb.add_child(ach_toast_icon_rect)
	ach_toast_lbl = Label.new()
	ach_toast_lbl.add_theme_font_size_override("font_size", 13)
	ach_toast_lbl.add_theme_color_override("font_color", Color("#fde047"))
	ach_hb.add_child(ach_toast_lbl)
	ach_toast_panel.add_child(ach_hb)
	ach_toast_panel.visible = false
	center_vbox.add_child(ach_toast_panel)

	# Accessibility Audio-Visual Subtitle Floating Overlay (Master GDD 10 & 11.3)
	subtitle_overlay_canvas = Control.new()
	subtitle_overlay_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	subtitle_overlay_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	subtitle_overlay_canvas.draw.connect(_draw_visual_subtitles)
	hud_view.add_child(subtitle_overlay_canvas)

func _on_audio_visual_cue(cue: Dictionary) -> void:
	if not save.visual_captions_on or not in_game:
		return
	push_visual_subtitle(
		str(cue.get("zh", "")),
		str(cue.get("en", "")),
		str(cue.get("icon", "ui_audio")),
		str(cue.get("color", "#00f5ff")),
		str(cue.get("wave", "chime")),
		1.85,
		str(cue.get("sfx", ""))
	)

func push_visual_subtitle(
	zh_txt: String,
	en_txt: String,
	icon_key: String = "ui_audio",
	color_hex: String = "#00f5ff",
	wave_type: String = "chime",
	dur: float = 1.80,
	tag: String = ""
) -> void:
	if not save.visual_captions_on:
		return
	if tag != "":
		for ex_v in active_subtitles:
			var ex: Dictionary = ex_v
			if str(ex.get("tag", "")) == tag:
				ex["zh"] = zh_txt
				ex["en"] = en_txt
				ex["icon"] = icon_key
				ex["color"] = color_hex
				ex["wave"] = wave_type
				ex["life"] = maxf(float(ex.get("life", 0.0)), dur)
				ex["max_life"] = maxf(float(ex.get("max_life", 0.2)), dur)
				if subtitle_overlay_canvas != null:
					subtitle_overlay_canvas.queue_redraw()
				return
	active_subtitles.append({
		"zh": zh_txt,
		"en": en_txt,
		"icon": icon_key,
		"color": color_hex,
		"wave": wave_type,
		"life": dur,
		"max_life": dur,
		"tag": tag
	})
	while active_subtitles.size() > 1:
		active_subtitles.pop_front()
	if subtitle_overlay_canvas != null:
		subtitle_overlay_canvas.queue_redraw()

func _draw_visual_subtitles() -> void:
	if not save.visual_captions_on or active_subtitles.is_empty() or font_main == null:
		return
	var vp_sub: Vector2 = size if (size.x > 100.0 and size.y > 100.0) else get_viewport_rect().size
	var vw: float = vp_sub.x if vp_sub.x > 100.0 else 960.0
	var vh: float = vp_sub.y if vp_sub.y > 100.0 else 540.0
	var pad_sc_sub: float = clampf(save.pad_scale, 0.70, 1.45)
	# Positioned cleanly above virtual controls, dynamically scaling with pad_scale & avoiding button rects!
	var base_y: float = vh - maxf(24.0, safe_bottom) - ((104.0 * pad_sc_sub + 18.0) if is_touch_pad_visible() else 36.0)
	if is_touch_pad_visible():
		var sub_l: float = vw * 0.5 - 240.0
		var sub_r: float = vw * 0.5 + 240.0
		for pb_v in pad_buttons:
			var pbr: Rect2 = (pb_v as Dictionary).get("rect", Rect2())
			if pbr.end.x > sub_l and pbr.position.x < sub_r:
				base_y = minf(base_y, pbr.position.y - 34.0)
	for i in range(active_subtitles.size()):
		var sub: Dictionary = active_subtitles[active_subtitles.size() - 1 - i]
		var life_r: float = clampf(float(sub.get("life", 0.0)) / maxf(0.15, float(sub.get("max_life", 1.8))), 0.0, 1.0)
		var alpha: float = clampf(life_r * 3.2, 0.0, 1.0)
		var txt: String = str(sub.get("en" if save.lang == "en" else "zh", ""))
		if txt == "":
			continue
		var col: Color = Color(str(sub.get("color", "#00f5ff")))
		var box_w: float = clampf(float(txt.length()) * 13.5 + 84.0, 240.0, 480.0)
		var box_h: float = 28.0
		var bx: float = (vw - box_w) * 0.5
		var by: float = base_y - float(i) * 33.0
		subtitle_overlay_canvas.draw_rect(Rect2(bx, by, box_w, box_h), Color(0.02, 0.05, 0.16, 0.88 * alpha), true)
		subtitle_overlay_canvas.draw_rect(Rect2(bx, by, box_w, box_h), Color(col.r, col.g, col.b, 0.92 * alpha), false, 1.6)

		var ic_tex: Texture2D = _tex(str(sub.get("icon", "ui_audio")))
		if ic_tex != null:
			subtitle_overlay_canvas.draw_texture_rect(ic_tex, Rect2(bx + 7.0, by + 4.0, 20.0, 20.0), false, Color(1.0, 1.0, 1.0, alpha))

		# Animated 4-bar equalizer sound-wave icon
		var wave_x0: float = bx + 31.0
		for wb in range(4):
			var wh: float = 4.0 + 12.0 * absf(sin(anim_time * (9.0 + float(wb) * 2.3) + float(i)))
			subtitle_overlay_canvas.draw_rect(
				Rect2(wave_x0 + float(wb) * 4.5, by + 14.0 - wh * 0.5, 3.0, wh),
				Color(col.r, col.g, col.b, alpha),
				true
			)

		subtitle_overlay_canvas.draw_string(
			font_main,
			Vector2(bx + 54.0, by + 19.0),
			txt,
			HORIZONTAL_ALIGNMENT_LEFT,
			box_w - 62.0,
			12,
			Color(1.0, 1.0, 1.0, alpha)
		)

func _draw_hud_status_bars() -> void:
	if hud_bars_canvas != null:
		hud_bars_canvas.visible = false
	return

func _on_hud_grid_pressed() -> void:
	open_level_select_modal()
	audio.play_ui_sfx("block", 1.04)

func _on_hud_next_pressed() -> void:
	var nxt: int = _cur_lv_id() + 1
	if nxt <= 150 and save.is_stage_unlocked(nxt):
		audio.play_named("coin", 1.08)
		request_start_stage.emit(nxt)
	else:
		audio.play_named("fake_buzz", 1.0)
		push_toast(_tr("需先通关当前关卡才能解锁下一关！", "Clear this stage first to unlock the next!"), "ui_next_lv", "#fb7185")

func _on_hud_reset_pressed() -> void:
	audio.play_named("block", 1.08)
	request_retry_stage.emit()

func _get_stage_max_deaths_ui() -> int:
	var lv_id: int = _cur_lv_id()
	var att_d: int = int(_eng_get("attempt_deaths", 0))
	var tot_d: int = int(_eng_get("total_lv_deaths", 0))
	if save != null and save.has_method("get_stage_max_deaths"):
		return save.get_stage_max_deaths(lv_id, att_d, tot_d)
	return maxi(att_d, tot_d)

func _is_stage_hint_unlocked_ui() -> bool:
	return _get_stage_max_deaths_ui() >= 5

func _sync_hint_button_lock_visual() -> void:
	if btn_hud_hint == null:
		return
	var max_d: int = _get_stage_max_deaths_ui()
	var unlocked_h: bool = max_d >= 5
	var is_en: bool = (save.lang == "en")
	if unlocked_h:
		_set_btn_badge(btn_hud_hint, "提示" if not is_en else "HINT")
		btn_hud_hint.add_theme_stylebox_override("normal", _make_9slice_style("ui_slot_square", 20.0, 20.0, 20.0, 20.0, 4.0, 4.0, Color(1.08, 1.04, 0.92, 1.0)))
		btn_hud_hint.modulate = Color.WHITE
	else:
		_set_btn_badge(btn_hud_hint, "%d/5" % clampi(max_d, 0, 5))
		btn_hud_hint.add_theme_stylebox_override("normal", _make_9slice_style("ui_slot_square", 20.0, 20.0, 20.0, 20.0, 4.0, 4.0, Color(0.68, 0.72, 0.80, 0.92)))
		btn_hud_hint.modulate = Color(0.86, 0.90, 0.96, 0.95)

func _on_hud_hint_pressed() -> void:
	var max_d: int = _get_stage_max_deaths_ui()
	if max_d < 5:
		var need_d: int = maxi(1, 5 - max_d)
		audio.play_named("fake_buzz", 1.0)
		push_toast(
			_tr("本关死亡满 5 次解锁提示（当前 %d/5，再失误 %d 次解锁）" % [max_d, need_d], "Die 5 times on this stage to unlock Hint (%d/5, %d more)" % [max_d, need_d]),
			"ui_hint",
			"#fde047"
		)
		return
	open_hint_modal()
	audio.play_ui_sfx("hint_popup", 1.02)

func _build_hud_shop_item_slots() -> void:
	hud_shop_slots.clear()
	if hud_shop_hbox == null or shop == null:
		return
	for ch in hud_shop_hbox.get_children():
		hud_shop_hbox.remove_child(ch)
		ch.queue_free()
	var item_order: Array[String] = [
		"aegis_shield", "bomb_pack", "wall_phase", "sky_wings",
		"golden_body", "bullet_plus", "sword_plus", "map_lens"
	]
	for iid in item_order:
		var cat_it: Dictionary = shop.get_catalog_item(iid)
		var ic_key: String = str(cat_it.get("icon", "ui_coin_hud"))
		var b: Button = _make_icon_slot_button(ic_key, 40.0, Color("#fde047"), "")
		b.visible = false
		var bar_bg: ColorRect = ColorRect.new()
		bar_bg.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
		bar_bg.offset_left = 4.0
		bar_bg.offset_right = -4.0
		bar_bg.offset_top = 3.0
		bar_bg.offset_bottom = 6.0
		bar_bg.color = Color(0.02, 0.06, 0.14, 0.85)
		bar_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar_bg.visible = false
		b.add_child(bar_bg)
		var bar_fill: ColorRect = ColorRect.new()
		bar_fill.position = Vector2(4.0, 3.0)
		bar_fill.size = Vector2(32.0, 3.0)
		bar_fill.color = Color("#00f5ff")
		bar_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar_fill.visible = false
		b.add_child(bar_fill)
		var bind_id: String = iid
		b.pressed.connect(func() -> void:
			if Engine.get_process_frames() == _hud_touch_handled_frame:
				return
			_on_hud_item_slot_pressed(bind_id)
		)
		hud_shop_hbox.add_child(b)
		hud_shop_slots[iid] = {
			"btn": b,
			"bar_bg": bar_bg,
			"bar_fill": bar_fill
		}

func _on_hud_shop_pressed() -> void:
	if active_modal == "options" and options_tab == "shop":
		dismiss_active_modal()
	else:
		open_options_modal("shop")

func _on_hud_item_slot_pressed(iid: String) -> void:
	if shop == null or not in_game:
		return
	var p_now: Dictionary = _player_dict()
	if p_now.is_empty() or bool(p_now.get("dead", false)):
		return
	if iid == "bomb_pack" and int(p_now.get("bombs", 0)) > 0:
		touch_latched_press["bomb"] = true
		audio.play_named("shoot", 1.05)
		refresh_hud()
		return
	var res: Dictionary = shop.consume_for_current_stage(iid, p_now, true)
	if bool(res.get("ok", false)):
		var cat_d: Dictionary = shop.get_catalog_item(iid)
		var nm_s: String = str(cat_d.get("enShort" if save.lang == "en" else "zhShort", iid))
		audio.play_named("shield_up", 1.12)
		if bool(res.get("timed", false)):
			push_toast(_tr("⚡ 已激活一次性计时道具【%s】· 持续 5.0 秒！" % nm_s, "⚡ %s ACTIVE FOR 5.0s!" % nm_s), str(cat_d.get("icon", "ui_hint")), "#00f5ff")
		else:
			push_toast(_tr("★ 已启用一次性道具【%s】！" % nm_s, "★ %s DEPLOYED!" % nm_s), str(cat_d.get("icon", "ui_hint")), "#4ade80")
		_eng_set_if_has("hud_dirty", true)
		refresh_hud()
	else:
		audio.play_named("block", 0.95)

func _sync_hud_shop_bar() -> void:
	if hud_shop_hbox == null or shop == null:
		return
	if hud_shop_slots.is_empty():
		_build_hud_shop_item_slots()
	var p: Dictionary = _player_dict()
	var any_vis: bool = false
	for iid_v in hud_shop_slots.keys():
		var iid: String = str(iid_v)
		var slot: Dictionary = hud_shop_slots[iid]
		var b: Button = slot["btn"]
		var bar_bg: ColorRect = slot["bar_bg"]
		var bar_fill: ColorRect = slot["bar_fill"]
		var stock: int = shop.get_stock(iid)
		var rem_t: float = shop.get_item_timer(iid)
		var is_timed: bool = shop.is_timed_item(iid)
		var show_slot: bool = false
		var badge_s: String = ""
		var active_glow: bool = false
		if iid == "aegis_shield":
			var sh_on: bool = (not p.is_empty()) and bool(p.get("shield", false)) and bool(p.get("from_shop_shield", false))
			if sh_on:
				show_slot = true
				active_glow = true
				badge_s = ("ON+%d" % stock) if stock > 0 else (_tr("护体", "ON"))
			elif stock > 0:
				show_slot = true
				badge_s = "x%d" % stock
		elif iid == "bomb_pack":
			var b_armed: int = int(p.get("bombs", 0)) if not p.is_empty() else 0
			var has_shop_b: bool = b_armed > 0 and bool(p.get("shop_bomb_pending", false))
			if has_shop_b:
				show_slot = true
				active_glow = true
				badge_s = ("%d+%d" % [b_armed, stock]) if stock > 0 else ("%d" % b_armed)
			elif stock > 0:
				show_slot = true
				badge_s = "x%d" % stock
		else:
			if rem_t > 0.02:
				show_slot = true
				active_glow = true
				badge_s = "%.1fs" % rem_t
			elif stock > 0:
				show_slot = true
				badge_s = "x%d" % stock
		b.visible = show_slot
		if show_slot:
			any_vis = true
			_set_btn_badge(b, badge_s)
			if is_timed and rem_t > 0.02:
				bar_bg.visible = true
				bar_fill.visible = true
				var ratio: float = clampf(rem_t / ShopSystem.TIMED_ITEM_DURATION, 0.0, 1.0)
				bar_fill.size.x = roundf(32.0 * ratio)
				bar_fill.color = Color("#fb7185") if rem_t < 1.5 else Color("#00f5ff")
			else:
				bar_bg.visible = false
				bar_fill.visible = false
			b.modulate = Color(1.16, 1.14, 0.96, 1.0) if active_glow else Color.WHITE
	hud_shop_hbox.position = Vector2(safe_left, safe_top + 24.0)
	hud_shop_hbox.visible = in_game and any_vis
	hud_shop_hbox.reset_size()

func _on_hud_gear_pressed() -> void:
	open_options_modal("config")

func refresh_hud() -> void:
	var p: Dictionary = _player_dict()
	if not in_game or p.is_empty():
		if hud_tl_vbox != null:
			hud_tl_vbox.visible = false
		return

	var lv_id: int = _cur_lv_id()
	if hud_tl_vbox != null:
		hud_tl_vbox.position = Vector2(safe_left, safe_top)
		hud_tl_vbox.visible = true
	if btn_hud_next != null:
		btn_hud_next.visible = (lv_id < 150 and save.is_stage_cleared(lv_id))
	if hud_stage_title_lbl != null:
		var assist_tag: String = _tr("·辅", "·AST") if save.assist_mode else ""
		hud_stage_title_lbl.text = "LV.%03d%s" % [lv_id, assist_tag]

	# Compact single-line brief strictly bounded to x < 290px (never approaches Boss HP bar at x = 310..650!)
	var items: Array = []
	var t_left: float = float(_eng_get("timer_left", -1.0))
	if t_left >= 0.0:
		items.append(["clock_item", "%.1fs" % maxf(0.0, t_left), "#fb7185"])

	var coin_weight: int = int(p.get("carried_coins", p.get("coin_weight", 0)))
	var coin_lbl: String = ("%d(%+dkg)" % [save.coins, coin_weight]) if coin_weight > 0 else ("%dG" % save.coins)
	items.append(["coin_gold", coin_lbl, "#fde047"])

	var perm_s: String = str(_ws_get("root_permission", "NONE")).to_upper()
	if perm_s != "" and perm_s != "NONE":
		var perm_col: String = "#4ade80" if perm_s == "READ" else ("#fde047" if perm_s == "WRITE" else "#fb7185")
		items.append(["s2_root_term", perm_s, perm_col])
	elif _is_dual_layer_stage():
		var act_l: int = int(_eng_get("active_layer", _ws_get("active_layer", 0)))
		items.append(["s2_ui_layer_btn", "BG" if act_l == 1 else "FG", "#c084fc" if act_l == 1 else "#00f5ff"])
	elif _is_player_sheathed(p):
		items.append(["icon_sword", _tr("收剑", "SHTH"), "#4ade80"])

	var sig: String = str(items) + "|" + hud_stage_title_lbl.text
	if sig != last_hud_sig:
		last_hud_sig = sig
		for i in range(hud_chip_pool.size()):
			var slot: Dictionary = hud_chip_pool[i]
			var pc: PanelContainer = slot["panel"]
			if i < items.size():
				var spec: Array = items[i]
				var ic_k: String = str(spec[0])
				var tx_s: String = str(spec[1])
				var c_hex: String = str(spec[2])
				(slot["icon"] as TextureRect).texture = _tex(ic_k)
				var lb: Label = slot["label"]
				lb.text = tx_s
				lb.add_theme_color_override("font_color", Color(c_hex))
				lb.visible = (tx_s != "")
				pc.visible = true
			else:
				pc.visible = false
		if hud_tl_vbox != null:
			hud_tl_vbox.reset_size()

	_sync_hud_shop_bar()

# ==============================================================================
# 3. DUAL-END ANDROID TOUCH + PC KEYBOARD GAMEPAD (Sheathe `H`, Interact `F`, Layer `E`)
# ==============================================================================
func _build_touch_overlay() -> void:
	touch_overlay = Control.new()
	touch_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	touch_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	touch_overlay.draw.connect(_draw_touch_overlay)
	add_child(touch_overlay)

func is_touch_pad_visible() -> bool:
	if not in_game or active_modal != "" or standby_mode:
		return false
	if save.pad_mode == "hide":
		return false
	if save.pad_mode == "always":
		return true
	return is_mobile_platform

func _ensure_pad_geometry(force: bool = false) -> void:
	var p: Dictionary = _player_dict()
	if not is_touch_pad_visible() or p.is_empty():
		pad_buttons.clear()
		last_pad_sig = ""
		return

	var vp_pad: Vector2 = size if (size.x > 100.0 and size.y > 100.0) else get_viewport_rect().size
	var vw: float = vp_pad.x if vp_pad.x > 100.0 else 960.0
	var vh: float = vp_pad.y if vp_pad.y > 100.0 else 540.0
	var has_sword: bool = _is_sword_enabled() or (_cur_lv_id() in [50, 62, 99, 100, 129, 135, 148, 150])
	var sheathed_now: bool = _is_player_sheathed(p)
	var has_layer: bool = _is_dual_layer_stage()
	var b_cnt: int = int(p.get("bombs", 0))
	var g_on: bool = int(p.get("gold_charges", 0)) > 0 or float(p.get("golden_timer", 0.0)) > 0.0
	var g_lbl: String = ("%.0f" % float(p["golden_timer"])) if float(p.get("golden_timer", 0.0)) > 0.0 else "G"
	var act_l: int = int(_eng_get("active_layer", _ws_get("active_layer", 0)))
	var l_lbl: String = "B" if act_l == 1 else "A"
	var sh_lbl: String = _tr("拔剑" if sheathed_now else "收剑", "DRAW" if sheathed_now else "SHTH")

	var sig: String = "%.0f_%.0f_%.0f_%.0f_%.2f_%s_%s_%s_%s_%d_%s_%s_%s_%s" % [
		vw, vh, safe_left, safe_right, save.pad_scale, str(save.pad_swap),
		str(has_sword), str(sheathed_now), str(has_layer), b_cnt, str(g_on), g_lbl, l_lbl, save.lang
	]
	if not force and sig == last_pad_sig and not pad_buttons.is_empty():
		return
	last_pad_sig = sig
	pad_buttons.clear()

	var pad_l: float = maxf(20.0, safe_left)
	var pad_r: float = maxf(20.0, safe_right)
	var min_top_y: float = safe_top + 118.0
	var base_y: float = vh - maxf(16.0, safe_bottom)

	# Scale safely so D-pad + Action clusters never collide horizontally or breach safe_top + 118px vertically!
	var raw_sc: float = clampf(save.pad_scale, 0.70, 1.45)
	var need_4col: bool = has_sword and ((1 if has_layer else 0) + (1 if b_cnt > 0 else 0) + (1 if g_on else 0) >= 3)
	var unit_total_w: float = 258.0 + (284.0 if need_4col else 222.0) + 28.0
	var max_sc_w: float = maxf(0.65, (vw - pad_l - pad_r) / unit_total_w)
	var max_sc_h: float = maxf(0.65, (base_y - min_top_y) / 148.0)
	var sc: float = minf(raw_sc, minf(max_sc_w, max_sc_h))
	var swap: bool = save.pad_swap

	var dpad_w: float = 80.0 * sc
	var dpad_h: float = 62.0 * sc
	var down_sz: float = 62.0 * sc
	var jump_sz: float = 84.0 * sc
	var act_sz: float = 64.0 * sc
	var sub_sz: float = 54.0 * sc

	var move_on_left: bool = not swap
	var dpad_total_w: float = dpad_w * 2.0 + down_sz + 32.0 * sc
	var left_x0: float = pad_l if move_on_left else maxf(pad_l, vw - pad_r - dpad_total_w)

	dpad_left_rect = Rect2(left_x0, base_y - dpad_h, dpad_w, dpad_h)
	dpad_right_rect = Rect2(left_x0 + dpad_w + 8.0 * sc, base_y - dpad_h, dpad_w, dpad_h)
	dpad_down_rect = Rect2(left_x0 + dpad_w * 2.0 + 32.0 * sc, base_y - down_sz, down_sz, down_sz)
	var dpad_lr_w: float = dpad_w * 2.0 + 8.0 * sc
	dpad_zone_rect = Rect2(left_x0 - 14.0 * sc, base_y - dpad_h - 18.0 * sc, dpad_lr_w + 28.0 * sc, dpad_h + 34.0 * sc)

	pad_buttons.append({ "action": "left", "tex": "ui_btn_left", "rect": dpad_left_rect, "label": "", "cluster": "dpad" })
	pad_buttons.append({ "action": "right", "tex": "ui_btn_right", "rect": dpad_right_rect, "label": "", "cluster": "dpad" })
	pad_buttons.append({ "action": "down", "tex": "ui_pipe_down", "rect": dpad_down_rect, "label": "", "cluster": "dpad" })

	var sub_specs: Array = []
	if has_layer:
		sub_specs.append({ "action": "layer", "tex": "ui_btn_layer_touch", "label": l_lbl })
	if b_cnt > 0:
		sub_specs.append({ "action": "bomb", "tex": "ui_btn_bomb", "label": str(b_cnt) })
	if g_on:
		sub_specs.append({ "action": "gold", "tex": "ui_btn_gold", "label": g_lbl })

	var jy: float = maxf(min_top_y, base_y - jump_sz)
	var sy: float = maxf(min_top_y, base_y - act_sz)
	var iy: float = maxf(min_top_y, base_y - sub_sz)
	var row2_act_y: float = maxf(min_top_y, sy - act_sz - 8.0 * sc)
	var row2_jump_sub_y: float = maxf(min_top_y, jy - sub_sz - 8.0 * sc)
	var row2_sub_y: float = maxf(min_top_y, iy - sub_sz - 8.0 * sc)

	if not swap:
		# Standard layout: Action cluster anchored cleanly inside right edge `vw - pad_r`, compact 2-row grid!
		var jx: float = vw - pad_r - jump_sz
		var sx: float = jx - act_sz - 10.0 * sc
		var ix: float = maxf(dpad_down_rect.end.x + 14.0, sx - sub_sz - 8.0 * sc)
		pad_buttons.append({ "action": "jump", "tex": "ui_btn_jump", "rect": Rect2(jx, jy, jump_sz, jump_sz), "label": "", "cluster": "action" })
		pad_buttons.append({ "action": "shoot", "tex": "ui_btn_bullet", "rect": Rect2(sx, sy, act_sz, act_sz), "label": "", "cluster": "action" })
		var slots_std: Array[Vector2] = [Vector2(jx + (jump_sz - sub_sz) * 0.5, row2_jump_sub_y)]
		if has_sword:
			pad_buttons.append({ "action": "slash", "tex": "ui_btn_melee", "rect": Rect2(sx, row2_act_y, act_sz, act_sz), "label": "", "cluster": "action" })
			pad_buttons.append({ "action": "sheathe", "tex": "ui_btn_sheathe", "rect": Rect2(ix, iy, sub_sz, sub_sz), "label": sh_lbl, "cluster": "action", "highlight": sheathed_now })
			slots_std.append(Vector2(ix, row2_sub_y))
			var gx_left: float = maxf(pad_l, maxf(dpad_down_rect.end.x + 12.0, ix - sub_sz - 8.0 * sc))
			slots_std.append(Vector2(gx_left, iy))
		else:
			slots_std.append(Vector2(ix, iy))
			slots_std.append(Vector2(ix, row2_sub_y))
		for si_s in range(sub_specs.size()):
			var sp_d: Dictionary = sub_specs[si_s]
			var pos_s: Vector2 = slots_std[mini(si_s, slots_std.size() - 1)]
			pad_buttons.append({ "action": sp_d["action"], "tex": sp_d["tex"], "rect": Rect2(pos_s.x, pos_s.y, sub_sz, sub_sz), "label": sp_d["label"], "cluster": "action" })
	else:
		# Swapped left-hand Action layout: strictly `x >= pad_l` and compact 2-row horizontal grid (`y >= safe_top + 118px`)!
		var jx_l: float = pad_l
		var sx_l: float = jx_l + jump_sz + 10.0 * sc
		var ix_l: float = sx_l + act_sz + 8.0 * sc
		pad_buttons.append({ "action": "jump", "tex": "ui_btn_jump", "rect": Rect2(jx_l, jy, jump_sz, jump_sz), "label": "", "cluster": "action" })
		pad_buttons.append({ "action": "shoot", "tex": "ui_btn_bullet", "rect": Rect2(sx_l, sy, act_sz, act_sz), "label": "", "cluster": "action" })
		var slots_swp: Array[Vector2] = [Vector2(jx_l + (jump_sz - sub_sz) * 0.5, row2_jump_sub_y)]
		if has_sword:
			pad_buttons.append({ "action": "slash", "tex": "ui_btn_melee", "rect": Rect2(sx_l, row2_act_y, act_sz, act_sz), "label": "", "cluster": "action" })
			pad_buttons.append({ "action": "sheathe", "tex": "ui_btn_sheathe", "rect": Rect2(ix_l, iy, sub_sz, sub_sz), "label": sh_lbl, "cluster": "action", "highlight": sheathed_now })
			slots_swp.append(Vector2(ix_l, row2_sub_y))
			var gx_right: float = minf(left_x0 - sub_sz - 12.0, ix_l + sub_sz + 8.0 * sc)
			slots_swp.append(Vector2(maxf(pad_l, gx_right), iy))
		else:
			slots_swp.append(Vector2(ix_l, iy))
			slots_swp.append(Vector2(ix_l, row2_sub_y))
		for si_w in range(sub_specs.size()):
			var sp_w: Dictionary = sub_specs[si_w]
			var pos_w: Vector2 = slots_swp[mini(si_w, slots_swp.size() - 1)]
			pad_buttons.append({ "action": sp_w["action"], "tex": sp_w["tex"], "rect": Rect2(maxf(pad_l, pos_w.x), maxf(min_top_y, pos_w.y), sub_sz, sub_sz), "label": sp_w["label"], "cluster": "action" })

	var act_bounds: Rect2 = Rect2()
	var has_act_b: bool = false
	for pb_chk_v in pad_buttons:
		var pb_chk: Dictionary = pb_chk_v
		if str(pb_chk.get("cluster", "")) == "action":
			var pr_b: Rect2 = pb_chk["rect"]
			act_bounds = pr_b if not has_act_b else act_bounds.merge(pr_b)
			has_act_b = true
	if has_act_b:
		action_zone_rect = act_bounds.grow(16.0 * sc)
		action_zone_rect.position.y = maxf(min_top_y - 8.0, action_zone_rect.position.y)
	else:
		action_zone_rect = Rect2()

func _point_hits_any_slider(pt: Vector2) -> bool:
	for sl in active_sliders:
		if is_instance_valid(sl) and sl.is_visible_in_tree():
			if sl.get_global_rect().grow(10.0).has_point(pt):
				return true
	return false

func _find_hit_hud_button_pair(pt: Vector2) -> Array:
	if not in_game or active_modal != "" or standby_mode:
		return []
	var pairs: Array = [
		[btn_hud_grid, Callable(self, "_on_hud_grid_pressed")],
		[btn_hud_next, Callable(self, "_on_hud_next_pressed")],
		[btn_hud_shop, Callable(self, "_on_hud_shop_pressed")],
		[btn_hud_reset, Callable(self, "_on_hud_reset_pressed")],
		[btn_hud_hint, Callable(self, "_on_hud_hint_pressed")],
		[btn_hud_gear, Callable(self, "_on_hud_gear_pressed")]
	]
	for iid_k in hud_shop_slots.keys():
		var sl_d: Dictionary = hud_shop_slots[iid_k]
		var sb: Button = sl_d.get("btn", null)
		var bind_k: String = str(iid_k)
		pairs.append([sb, func() -> void: _on_hud_item_slot_pressed(bind_k)])
	var best_pair: Array = []
	var best_dist: float = 999999.0
	for pr in pairs:
		var b: Button = pr[0]
		if b != null and b.is_visible_in_tree():
			var gr: Rect2 = b.get_global_rect()
			if gr.grow(3.0).has_point(pt):
				var d: float = pt.distance_to(gr.get_center())
				if d < best_dist:
					best_dist = d
					best_pair = pr
	return best_pair

func _point_hits_any_hud_button(pt: Vector2) -> bool:
	return not _find_hit_hud_button_pair(pt).is_empty()

func _try_secondary_finger_hud_tap(pt: Vector2) -> bool:
	var hit_p: Array = _find_hit_hud_button_pair(pt)
	if not hit_p.is_empty():
		_hud_touch_handled_frame = Engine.get_process_frames()
		var cb: Callable = hit_p[1]
		cb.call()
		return true
	return false

func _get_active_scroll_pair() -> Array:
	if active_modal == "options" and opt_scroll_clip != null and opt_body_vbox != null:
		return [opt_scroll_clip, opt_body_vbox, "options"]
	if active_modal == "hint" and hint_scroll_clip != null and hint_steps_vbox != null:
		return [hint_scroll_clip, hint_steps_vbox, "hint"]
	if active_modal == "hall" and hall_view_mode == "chapters" and hall_chapters_clip != null and hall_chapters_vbox != null:
		return [hall_chapters_clip, hall_chapters_vbox, "chapters"]
	return []

func _get_max_scroll_for(clip: Control, vbox: VBoxContainer) -> float:
	if clip == null or vbox == null:
		return 0.0
	var content_h: float = maxf(vbox.size.y, vbox.get_combined_minimum_size().y)
	var view_h: float = maxf(80.0, clip.size.y)
	return maxf(0.0, content_h - view_h + 18.0)

func _apply_smooth_scroll(target_kind: String, new_y: float) -> void:
	if target_kind == "options":
		var max_s: float = _get_max_scroll_for(opt_scroll_clip, opt_body_vbox)
		opt_scroll_y = clampf(new_y, 0.0, max_s)
		if opt_body_vbox != null:
			opt_body_vbox.position = Vector2(0.0, -opt_scroll_y)
		if opt_scroll_clip != null:
			opt_scroll_clip.queue_redraw()
	elif target_kind == "chapters":
		var max_c: float = _get_max_scroll_for(hall_chapters_clip, hall_chapters_vbox)
		hall_chapters_scroll_y = clampf(new_y, 0.0, max_c)
		if hall_chapters_vbox != null:
			hall_chapters_vbox.position = Vector2(0.0, -hall_chapters_scroll_y)
		if hall_chapters_clip != null:
			hall_chapters_clip.queue_redraw()
	else:
		var max_h: float = _get_max_scroll_for(hint_scroll_clip, hint_steps_vbox)
		hint_scroll_y = clampf(new_y, 0.0, max_h)
		if hint_steps_vbox != null:
			hint_steps_vbox.position = Vector2(0.0, -hint_scroll_y)
		if hint_scroll_clip != null:
			hint_scroll_clip.queue_redraw()

func _get_cur_scroll_val(kind: String) -> float:
	if kind == "options":
		return opt_scroll_y
	if kind == "chapters":
		return hall_chapters_scroll_y
	return hint_scroll_y

func handle_priority_input(event: InputEvent) -> bool:
	if standby_mode:
		if (event is InputEventMouseButton and (event as InputEventMouseButton).pressed) or (event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed):
			exit_standby_mode()
			return true
		return false

	if active_modal != "":
		if not touch_currs.is_empty():
			clear_touch_inputs()

		if active_modal == "hint" and hint_blueprint != null and hint_blueprint.handle_touch_pan(event):
			return true

		var spair: Array = _get_active_scroll_pair()
		if not spair.is_empty():
			var clip_c: Control = spair[0]
			var s_kind: String = str(spair[2])
			var cur_sy: float = _get_cur_scroll_val(s_kind)
			var clip_r: Rect2 = clip_c.get_global_rect()
			if clip_r.size.x < 40.0 or clip_r.size.y < 40.0:
				var owner_p: PanelContainer = options_panel if s_kind == "options" else (hall_panel if s_kind == "chapters" else hint_panel)
				if owner_p != null:
					clip_r = owner_p.get_global_rect()

			if event is InputEventMouseButton:
				var mb: InputEventMouseButton = event as InputEventMouseButton
				if clip_r.has_point(mb.position):
					if mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
						scroll_velocity_y = 0.0
						_apply_smooth_scroll(s_kind, cur_sy + 48.0)
						return true
					elif mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
						scroll_velocity_y = 0.0
						_apply_smooth_scroll(s_kind, cur_sy - 48.0)
						return true
				if mb.button_index == MOUSE_BUTTON_LEFT:
					if mb.pressed:
						if clip_r.has_point(mb.position) and not _point_hits_any_slider(mb.position):
							scroll_pointer_down = true
							scroll_press_pos = mb.position
							scroll_last_y = mb.position.y
							scroll_is_dragging = false
							scroll_velocity_y = 0.0
							return false
					elif scroll_pointer_down:
						var was_dragging: bool = scroll_is_dragging
						scroll_pointer_down = false
						scroll_is_dragging = false
						if was_dragging:
							mb.position = Vector2(-9999.0, -9999.0)
							mb.global_position = Vector2(-9999.0, -9999.0)
						return false
			elif event is InputEventMouseMotion and scroll_pointer_down:
				var mm: InputEventMouseMotion = event as InputEventMouseMotion
				var total_dy: float = mm.position.y - scroll_press_pos.y
				if not scroll_is_dragging and absf(total_dy) > 6.0:
					scroll_is_dragging = true
					var f_own: Control = get_viewport().gui_get_focus_owner()
					if f_own != null:
						f_own.release_focus()
				if scroll_is_dragging:
					var dy_step: float = mm.position.y - scroll_last_y
					scroll_last_y = mm.position.y
					_apply_smooth_scroll(s_kind, cur_sy - dy_step)
					scroll_velocity_y = lerpf(scroll_velocity_y, -dy_step * 58.0, 0.55)
					return true
			elif event is InputEventScreenDrag and scroll_is_dragging:
				return true

		if active_modal == "hall" and hall_view_mode == "stages" and hall_panel != null and hall_panel.is_visible_in_tree():
			var h_rect: Rect2 = hall_grid.get_global_rect().grow(14.0)
			if event is InputEventMouseButton:
				var mb_h: InputEventMouseButton = event as InputEventMouseButton
				if mb_h.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb_h.pressed and h_rect.has_point(mb_h.position):
					_step_hall_chapter(1)
					return true
				elif mb_h.button_index == MOUSE_BUTTON_WHEEL_UP and mb_h.pressed and h_rect.has_point(mb_h.position):
					_step_hall_chapter(-1)
					return true
				elif mb_h.button_index == MOUSE_BUTTON_LEFT:
					if mb_h.pressed and h_rect.has_point(mb_h.position):
						hall_pointer_down = true
						hall_swipe_start = mb_h.position
						hall_swipe_consumed = false
					elif not mb_h.pressed and hall_pointer_down:
						var sw_done: bool = hall_swipe_consumed
						hall_pointer_down = false
						hall_swipe_consumed = false
						if sw_done:
							mb_h.position = Vector2(-9999.0, -9999.0)
							mb_h.global_position = Vector2(-9999.0, -9999.0)
						return false
			elif event is InputEventMouseMotion and hall_pointer_down and not hall_swipe_consumed:
				var mm_h: InputEventMouseMotion = event as InputEventMouseMotion
				var diff: Vector2 = mm_h.position - hall_swipe_start
				if absf(diff.x) > 46.0 or absf(diff.y) > 46.0:
					var step_ch: int = (-1 if diff.x > 0.0 else 1) if absf(diff.x) >= absf(diff.y) else (-1 if diff.y > 0.0 else 1)
					hall_swipe_consumed = true
					_step_hall_chapter(step_ch)
					return true

		return false

	if in_game and active_modal == "" and not standby_mode:
		if event is InputEventScreenTouch:
			var st_hud: InputEventScreenTouch = event as InputEventScreenTouch
			if st_hud.pressed:
				if _try_secondary_finger_hud_tap(st_hud.position):
					hud_touch_indices[st_hud.index] = true
					return true
			elif hud_touch_indices.has(st_hud.index):
				hud_touch_indices.erase(st_hud.index)
				return true
		elif event is InputEventScreenDrag:
			var sd_hud: InputEventScreenDrag = event as InputEventScreenDrag
			if hud_touch_indices.has(sd_hud.index):
				return true

	if in_game and active_modal == "" and not standby_mode and is_touch_pad_visible():
		if event is InputEventScreenTouch or event is InputEventScreenDrag:
			if handle_unhandled_gameplay_input(event):
				return true

	return false

func handle_unhandled_gameplay_input(event: InputEvent) -> bool:
	if not in_game or active_modal != "" or standby_mode:
		return false

	if not is_touch_pad_visible():
		if not touch_currs.is_empty():
			clear_touch_inputs()
		return false

	_ensure_pad_geometry()
	var consumed: bool = false

	if event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event as InputEventScreenTouch
		if hud_touch_indices.has(st.index):
			if not st.pressed:
				hud_touch_indices.erase(st.index)
			return true
		if st.pressed:
			if _point_hits_any_hud_button(st.position):
				return false
			var role: String = _classify_touch_zone(st.position)
			touch_roles[st.index] = role
			touch_starts[st.index] = st.position
			touch_min_y[st.index] = st.position.y
			touch_currs[st.index] = st.position
			consumed = true
		else:
			if touch_currs.has(st.index):
				touch_currs.erase(st.index)
				touch_roles.erase(st.index)
				touch_starts.erase(st.index)
				touch_min_y.erase(st.index)
				touch_prev_lr.erase(st.index)
				consumed = true
		_recompute_touch_actions()
		touch_overlay.queue_redraw()
	elif event is InputEventScreenDrag:
		var sd: InputEventScreenDrag = event as InputEventScreenDrag
		if hud_touch_indices.has(sd.index):
			return true
		if not touch_currs.has(sd.index):
			if _point_hits_any_hud_button(sd.position):
				return false
			touch_roles[sd.index] = _classify_touch_zone(sd.position)
			touch_starts[sd.index] = sd.position
			touch_min_y[sd.index] = sd.position.y
		touch_currs[sd.index] = sd.position
		var prev_min: float = float(touch_min_y.get(sd.index, sd.position.y))
		if sd.position.y < prev_min:
			touch_min_y[sd.index] = sd.position.y
		consumed = true
		_recompute_touch_actions()
		touch_overlay.queue_redraw()
	elif (not is_mobile_platform) and save.pad_mode == "always" and event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				if _point_hits_any_hud_button(mb.position):
					return false
				var mrole: String = _classify_touch_zone(mb.position)
				if mrole != "canvas":
					mouse_pad_pressed = true
					mouse_pad_role = mrole
					mouse_pad_start = mb.position
					mouse_pad_min_y = mb.position.y
					mouse_pad_pos = mb.position
					consumed = true
			elif mouse_pad_pressed:
				mouse_pad_pressed = false
				mouse_pad_role = ""
				consumed = true
			_recompute_touch_actions()
			if _touch_visual_dirty:
				touch_overlay.queue_redraw()
	elif (not is_mobile_platform) and save.pad_mode == "always" and event is InputEventMouseMotion and mouse_pad_pressed:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		mouse_pad_pos = mm.position
		if mm.position.y < mouse_pad_min_y:
			mouse_pad_min_y = mm.position.y
		_recompute_touch_actions()
		touch_overlay.queue_redraw()

	return consumed

func _step_hall_chapter(delta_ch: int) -> void:
	var target_ch: int = clampi(selected_chapter + delta_ch, 1, 15)
	if target_ch == selected_chapter:
		return
	var target_sec: int = clampi(int(ceil(float(target_ch) / 5.0)), 1, 3)
	if target_sec == 2 and not save.is_stage_cleared(50) and not save.is_stage_unlocked(51):
		audio.play_named("fake_buzz", 1.0)
		push_toast(_tr("通关第 50 关后解锁第二篇章「根源系统篇」！", "Clear Stage 50 to unlock Act II!"), "ui_grid", "#fb7185")
		return
	if target_sec == 3 and not save.is_stage_cleared(100) and not save.is_stage_unlocked(101):
		audio.play_named("fake_buzz", 1.0)
		push_toast(_tr("通关第 100 关后解锁第三篇章「晴空幻境篇」！", "Clear Stage 100 to unlock Act III!"), "ui_grid", "#fb7185")
		return
	audio.play_named("block", 1.08)
	selected_sector = target_sec
	selected_chapter = target_ch
	_refresh_hall_contents()

func _classify_touch_zone(pt: Vector2) -> String:
	var pad_grow: float = 14.0 * clampf(save.sensitivity, 0.5, 1.5)
	if dpad_down_rect.grow(10.0).has_point(pt) and pt.x >= dpad_right_rect.position.x + dpad_right_rect.size.x + 10.0:
		return "dpad_down"
	if dpad_zone_rect.grow(pad_grow).has_point(pt):
		return "dpad"
	if action_zone_rect.grow(pad_grow).has_point(pt):
		return "action"
	return "canvas"

func _apply_dpad_finger(idx_key: Variant, cur_p: Vector2, _start_p: Vector2, _min_y_val: float) -> void:
	# Fingers that started on Left/Right STAY 100% locked to Left/Right steering — zero crouch hijack!
	var mid_x: float = (dpad_left_rect.get_center().x + dpad_right_rect.get_center().x) * 0.5
	var prev_dir: String = str(touch_prev_lr.get(idx_key, ""))
	var chosen: String = ""
	if cur_p.x < mid_x - 3.0:
		chosen = "left"
	elif cur_p.x > mid_x + 3.0:
		chosen = "right"
	elif prev_dir != "":
		chosen = prev_dir
	else:
		chosen = "left" if cur_p.x < mid_x else "right"
	touch_prev_lr[idx_key] = chosen
	touch_state[chosen] = true

func _apply_action_finger(pt: Vector2) -> void:
	var pad_grow: float = 14.0 * clampf(save.sensitivity, 0.5, 1.5)
	var best_act: String = ""
	var best_dist: float = 999999.0
	for b_var in pad_buttons:
		var b: Dictionary = b_var
		if str(b.get("cluster", "")) != "action":
			continue
		var r: Rect2 = b["rect"]
		if r.grow(pad_grow).has_point(pt):
			var d: float = pt.distance_to(r.get_center())
			if d < best_dist:
				best_dist = d
				best_act = str(b["action"])
	if best_act != "":
		touch_state[best_act] = true

var _touch_before_buf: Dictionary = {}
var _touch_visual_dirty: bool = false

func _recompute_touch_actions() -> void:
	for k in touch_state.keys():
		_touch_before_buf[k] = touch_state[k]
		touch_state[k] = false
	for idx_k in touch_currs.keys():
		var role: String = str(touch_roles.get(idx_k, "canvas"))
		var cur_p: Vector2 = touch_currs[idx_k]
		var start_p: Vector2 = touch_starts.get(idx_k, cur_p)
		var min_yv: float = float(touch_min_y.get(idx_k, start_p.y))
		if role == "dpad_down":
			if dpad_down_rect.grow(24.0).has_point(cur_p):
				touch_state["down"] = true
		elif role == "dpad":
			_apply_dpad_finger(idx_k, cur_p, start_p, min_yv)
		elif role == "action":
			_apply_action_finger(cur_p)

	if mouse_pad_pressed:
		if mouse_pad_role == "dpad_down":
			if dpad_down_rect.grow(24.0).has_point(mouse_pad_pos):
				touch_state["down"] = true
		elif mouse_pad_role == "dpad":
			_apply_dpad_finger("mouse", mouse_pad_pos, mouse_pad_start, mouse_pad_min_y)
		elif mouse_pad_role == "action":
			_apply_action_finger(mouse_pad_pos)

	_touch_visual_dirty = false
	for k_edge in touch_state.keys():
		var was_on: bool = bool(_touch_before_buf.get(k_edge, false))
		var now_on: bool = bool(touch_state.get(k_edge, false))
		if now_on != was_on:
			_touch_visual_dirty = true
		if now_on and not was_on:
			touch_latched_press[k_edge] = true
		elif (not now_on) and was_on:
			touch_latched_release[k_edge] = true

func _point_hits_action_btn(pt: Vector2) -> bool:
	for b_var in pad_buttons:
		var b: Dictionary = b_var
		if str(b.get("cluster", "")) == "action" and (b["rect"] as Rect2).grow(8.0).has_point(pt):
			return true
	return false

func clear_touch_inputs() -> void:
	hud_touch_indices.clear()
	touch_roles.clear()
	touch_starts.clear()
	touch_min_y.clear()
	touch_currs.clear()
	touch_prev_lr.clear()
	swipe_down_hold_timer = 0.0
	mouse_pad_pressed = false
	mouse_pad_role = ""
	for k in touch_state.keys():
		touch_state[k] = false
		prev_touch_state[k] = false
		touch_latched_press[k] = false
		touch_latched_release[k] = false
	if touch_overlay != null:
		touch_overlay.queue_redraw()

func consume_touch_edges() -> Dictionary:
	var jp: bool = bool(touch_latched_press.get("jump", false)) or (bool(touch_state["jump"]) and not bool(prev_touch_state["jump"]))
	var jr: bool = (not jp) and (bool(touch_latched_release.get("jump", false)) or ((not bool(touch_state["jump"])) and bool(prev_touch_state["jump"])))
	var out: Dictionary = {
		"left": bool(touch_state["left"]),
		"right": bool(touch_state["right"]),
		"down": bool(touch_state["down"]) or bool(touch_latched_press.get("down", false)),
		"down_pressed": bool(touch_latched_press.get("down", false)) or (bool(touch_state["down"]) and not bool(prev_touch_state["down"])),
		"jump_held": bool(touch_state["jump"]) or jp,
		"jump_pressed": jp,
		"jump_released": jr,
		"shoot_pressed": bool(touch_latched_press.get("shoot", false)) or (bool(touch_state["shoot"]) and not bool(prev_touch_state["shoot"])),
		"slash_pressed": bool(touch_latched_press.get("slash", false)) or (bool(touch_state["slash"]) and not bool(prev_touch_state["slash"])),
		"sheathe_pressed": bool(touch_latched_press.get("sheathe", false)) or (bool(touch_state["sheathe"]) and not bool(prev_touch_state["sheathe"])),
		"interact_pressed": bool(touch_latched_press.get("interact", false)) or (bool(touch_state["interact"]) and not bool(prev_touch_state["interact"])),
		"interact_held": bool(touch_state["interact"]) or bool(touch_latched_press.get("interact", false)),
		"bomb_pressed": bool(touch_latched_press.get("bomb", false)) or (bool(touch_state["bomb"]) and not bool(prev_touch_state["bomb"])),
		"layer_pressed": bool(touch_latched_press.get("layer", false)) or (bool(touch_state["layer"]) and not bool(prev_touch_state["layer"])),
		"gold_pressed": bool(touch_latched_press.get("gold", false)) or (bool(touch_state["gold"]) and not bool(prev_touch_state["gold"]))
	}
	for k in touch_state.keys():
		prev_touch_state[k] = touch_state[k]
		touch_latched_press[k] = false
		touch_latched_release[k] = false
		touch_latched_release[k] = false

	return out

func _draw_touch_overlay() -> void:
	if not is_touch_pad_visible():
		return
	_ensure_pad_geometry()
	var alpha_base: float = clampf(save.pad_opacity, 0.25, 1.0)
	for b_var in pad_buttons:
		var b: Dictionary = b_var
		var act: String = str(b["action"])
		var r: Rect2 = b["rect"]
		var pressed_now: bool = bool(touch_state.get(act, false))
		var hl_active: bool = bool(b.get("highlight", false))
		var draw_r: Rect2 = r.grow(3.0) if pressed_now else r
		if pressed_now or hl_active:
			var glow_c: Color = Color(0.29, 0.87, 0.50, 0.26) if hl_active else Color(0.0, 0.96, 1.0, 0.26)
			touch_overlay.draw_circle(draw_r.get_center(), minf(draw_r.size.x, draw_r.size.y) * 0.50, glow_c)
			_ui_safe_ring(touch_overlay, draw_r.get_center(), minf(draw_r.size.x, draw_r.size.y) * 0.50, Color(glow_c.r, glow_c.g, glow_c.b, 0.78), 2.2)
		var tint: Color = Color(1.18, 1.18, 1.06, 1.0) if pressed_now else Color(1.0, 1.0, 1.0, alpha_base)
		var tex: Texture2D = _tex(str(b["tex"]))
		if tex != null:
			touch_overlay.draw_texture_rect(tex, draw_r, false, tint)
		var lbl_s: String = str(b.get("label", ""))
		if lbl_s != "" and font_main != null:
			if _pad_lbl_pill_sb == null:
				_pad_lbl_pill_sb = StyleBoxFlat.new()
				_pad_lbl_pill_sb.set_corner_radius_all(6)
				_pad_lbl_pill_sb.set_border_width_all(1)
			_pad_lbl_pill_sb.bg_color = Color(0.01, 0.03, 0.10, 0.84 * alpha_base)
			_pad_lbl_pill_sb.border_color = Color(0.29, 0.87, 0.50, 0.65 * alpha_base) if hl_active else Color(0.99, 0.88, 0.28, 0.52 * alpha_base)
			var tw_pad: float = font_main.get_string_size(lbl_s, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
			var cap_w: float = clampf(tw_pad + 10.0, 20.0, maxf(24.0, draw_r.size.x * 0.64))
			var cap_x: float = roundf(draw_r.position.x + (draw_r.size.x - cap_w) * 0.5)
			var cap_y: float = roundf(draw_r.position.y + draw_r.size.y - 15.0)
			touch_overlay.draw_style_box(_pad_lbl_pill_sb, Rect2(cap_x, cap_y, cap_w, 13.0))
			touch_overlay.draw_string(
				font_main,
				Vector2(cap_x, cap_y + 10.0),
				lbl_s,
				HORIZONTAL_ALIGNMENT_CENTER,
				cap_w,
				10,
				Color("#4ade80") if hl_active else Color("#fde047")
			)

# ==============================================================================
# 4. EXCLUSIVE MODALS (15-Chapter Cards + 10-Stage Grid + 4-Medal Icons + Settings/Assist)
# ==============================================================================
func _build_modals() -> void:
	modal_backdrop = ColorRect.new()
	modal_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal_backdrop.color = Color(0.01, 0.02, 0.09, 0.90)
	modal_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	modal_backdrop.visible = false
	add_child(modal_backdrop)

	_build_hall_modal()
	_build_options_modal()
	_build_death_modal()
	_build_hint_modal()
	_build_clear_modal()
	_build_cg_modal()
	_build_exit_modal()

func _center_card(w: float, h: float, border_col: Color) -> PanelContainer:
	var pc: PanelContainer = PanelContainer.new()
	var eff_w: float = w + 28.0
	var eff_h: float = h + 24.0
	pc.anchor_left = 0.5
	pc.anchor_right = 0.5
	pc.anchor_top = 0.5
	pc.anchor_bottom = 0.5
	pc.offset_left = -eff_w * 0.5
	pc.offset_right = eff_w * 0.5
	pc.offset_top = -eff_h * 0.5
	pc.offset_bottom = eff_h * 0.5
	var use_crimson: bool = (border_col.r > 0.88 and border_col.g < 0.55)
	var modal_tex: String = "ui_modal_crimson" if use_crimson else "ui_modal_royal"
	pc.add_theme_stylebox_override("panel", _make_9slice_style(modal_tex, 86.0, 86.0, 70.0, 70.0, 42.0, 30.0, Color.WHITE))
	pc.visible = false
	modal_backdrop.add_child(pc)
	return pc

func _set_modal_panel_bounds(pc: PanelContainer, outer_w: float, outer_h: float, cx_shift: float = 0.0, cy_shift: float = 0.0) -> void:
	if pc == null:
		return
	var hw: float = roundf(outer_w * 0.5)
	var hh: float = roundf(outer_h * 0.5)
	pc.anchor_left = 0.5
	pc.anchor_right = 0.5
	pc.anchor_top = 0.5
	pc.anchor_bottom = 0.5
	pc.offset_left = cx_shift - hw
	pc.offset_right = cx_shift + hw
	pc.offset_top = cy_shift - hh
	pc.offset_bottom = cy_shift + hh
	pc.reset_size()
	pc.offset_left = cx_shift - hw
	pc.offset_right = cx_shift + hw
	pc.offset_top = cy_shift - hh
	pc.offset_bottom = cy_shift + hh
	pc.size = Vector2(hw * 2.0, hh * 2.0)

func _calc_scroll_target_width(clip: Control, panel: PanelContainer) -> float:
	if clip != null and clip.size.x > 50.0:
		return maxf(240.0, roundf(clip.size.x - 18.0))
	var pw: float = 884.0
	if panel != null:
		var span_w: float = panel.offset_right - panel.offset_left
		if panel.size.x > 100.0:
			pw = panel.size.x
		elif span_w > 100.0:
			pw = span_w
	return maxf(240.0, roundf(pw - 84.0 - 18.0))

func _sync_scroll_vbox_geometry(clip: Control, vbox: VBoxContainer, panel: PanelContainer, kind: String, schedule_verify: bool = true) -> void:
	if clip == null or vbox == null:
		return
	vbox.custom_minimum_size.x = 0.0
	var target_w: float = _calc_scroll_target_width(clip, panel)
	vbox.custom_minimum_size.x = target_w
	vbox.size.x = target_w
	var min_sz: Vector2 = vbox.get_combined_minimum_size()
	vbox.size = Vector2(target_w, maxf(80.0, min_sz.y))
	_apply_smooth_scroll(kind, _get_cur_scroll_val(kind))
	if schedule_verify and not bool(_verifying_scroll_bounds.get(kind, false)):
		_verifying_scroll_bounds[kind] = true
		call_deferred("_verify_scroll_vbox_next_frame", kind)

func _verify_scroll_vbox_next_frame(kind: String) -> void:
	_verifying_scroll_bounds[kind] = false
	if kind == "options":
		_sync_scroll_vbox_geometry(opt_scroll_clip, opt_body_vbox, options_panel, "options", false)
	elif kind == "chapters":
		_sync_scroll_vbox_geometry(hall_chapters_clip, hall_chapters_vbox, hall_panel, "chapters", false)
	elif kind == "hint":
		_sync_scroll_vbox_geometry(hint_scroll_clip, hint_steps_vbox, hint_panel, "hint", false)

func _relayout_responsive_modals(refresh_open_content: bool = true) -> void:
	if modal_backdrop == null:
		return
	var vp_sz: Vector2 = size if (size.x > 100.0 and size.y > 100.0) else get_viewport_rect().size
	var vw: float = vp_sz.x if vp_sz.x > 100.0 else 960.0
	var vh: float = vp_sz.y if vp_sz.y > 100.0 else 540.0
	var avail_w: float = maxf(320.0, vw - safe_left - safe_right - 12.0)
	var avail_h: float = maxf(280.0, vh - safe_top - safe_bottom - 8.0)
	var cx_shift: float = roundf((safe_left - safe_right) * 0.5)
	var cy_shift: float = roundf((safe_top - safe_bottom) * 0.5)

	var max_lg_w: float = maxf(320.0, minf(1060.0, vw - 10.0))
	var min_lg_w: float = minf(680.0, max_lg_w)
	var lg_w: float = clampf(avail_w, min_lg_w, max_lg_w)
	var max_lg_h: float = maxf(280.0, minf(524.0, vh - 8.0))
	var min_lg_h: float = minf(430.0, max_lg_h)
	var lg_h: float = clampf(avail_h, min_lg_h, max_lg_h)
	_set_modal_panel_bounds(hall_panel, lg_w, lg_h, cx_shift, cy_shift)
	_set_modal_panel_bounds(options_panel, lg_w, lg_h, cx_shift, cy_shift)
	_set_modal_panel_bounds(hint_panel, lg_w, lg_h, cx_shift, cy_shift)
	_set_modal_panel_bounds(cg_panel, lg_w, lg_h, cx_shift, cy_shift)

	var death_w: float = minf(668.0, avail_w)
	var death_h: float = minf(408.0, avail_h)
	_set_modal_panel_bounds(death_panel, death_w, death_h, cx_shift, cy_shift)

	var clear_w: float = minf(668.0, avail_w)
	var clear_h: float = minf(416.0, avail_h)
	_set_modal_panel_bounds(clear_panel, clear_w, clear_h, cx_shift, cy_shift)
	if clear_root_c != null:
		clear_root_c.custom_minimum_size = Vector2(maxf(460.0, clear_w - 8.0), maxf(320.0, clear_h - 8.0))

	var exit_w: float = minf(504.0, avail_w)
	var exit_h: float = minf(284.0, avail_h)
	_set_modal_panel_bounds(exit_panel, exit_w, exit_h, cx_shift, cy_shift)

	var layout_sig: String = "%.0f_%.0f" % [lg_w, lg_h]
	var width_changed: bool = (_last_modal_layout_sig != "" and _last_modal_layout_sig != layout_sig)
	_last_modal_layout_sig = layout_sig

	if not refresh_open_content:
		return
	if active_modal == "options":
		if width_changed and options_tab in ["lore", "ach", "config", "assist"]:
			_refresh_options_contents()
		else:
			call_deferred("_sync_opt_vbox_layout")
	elif active_modal == "hall":
		if hall_view_mode == "chapters":
			if width_changed:
				_refresh_hall_contents()
			else:
				call_deferred("_sync_hall_chapters_layout")
	elif active_modal == "hint":
		call_deferred("_sync_hint_vbox_layout")
	call_deferred("_relayout_responsive_modals", false)

func _draw_custom_scrollbar(clip: Control, vbox: VBoxContainer, cur_y: float, bar_col: Color) -> void:
	if clip == null or vbox == null:
		return
	var max_s: float = _get_max_scroll_for(clip, vbox)
	if max_s <= 2.0:
		return
	var view_h: float = maxf(60.0, clip.size.y)
	var content_h: float = view_h + max_s
	var track_x: float = clip.size.x - 6.0
	clip.draw_rect(Rect2(track_x, 2.0, 4.0, view_h - 4.0), Color(0.08, 0.14, 0.30, 0.65), true)
	var thumb_h: float = clampf((view_h / content_h) * (view_h - 4.0), 26.0, view_h - 8.0)
	var ratio: float = clampf(cur_y / max_s, 0.0, 1.0)
	var thumb_y: float = 2.0 + ratio * (view_h - 4.0 - thumb_h)
	clip.draw_rect(Rect2(track_x, thumb_y, 4.0, thumb_h), bar_col, true)

#Draws a crisp 4-tier medal badge (Copper / Silver / Gold / Anti-Troll) onto a Control
func _draw_medal_pip(c: Control, center: Vector2, rad: float, tier_key: String, earned: bool) -> void:
	var fill_c: Color = Color(0.14, 0.18, 0.28, 0.55)
	var rim_c: Color = Color(0.35, 0.42, 0.55, 0.45)
	if earned:
		if tier_key == "copper":
			fill_c = Color("#b45309")
			rim_c = Color("#fb923c")
		elif tier_key == "silver":
			fill_c = Color("#475569")
			rim_c = Color("#e2e8f0")
		elif tier_key == "gold":
			fill_c = Color("#ca8a04")
			rim_c = Color("#fde047")
		elif tier_key == "anti_troll":
			fill_c = Color("#7e22ce")
			rim_c = Color("#00f5ff")
	c.draw_circle(center, rad, fill_c)
	_ui_safe_ring(c, center, rad, rim_c, 1.6 if earned else 1.0)
	if earned and tier_key == "anti_troll":
		c.draw_circle(center, rad * 0.42, Color("#fde047"))

# --- 4A. STAGE & 15-CHAPTER SELECT HALL ---
func _build_hall_modal() -> void:
	hall_panel = _center_card(884.0, 496.0, Color("#00f5ff"))
	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	hall_panel.add_child(vb)

	var hdr: HBoxContainer = HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 6)
	vb.add_child(hdr)

	var grid_ic: TextureRect = TextureRect.new()
	grid_ic.custom_minimum_size = Vector2(24.0, 24.0)
	grid_ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	grid_ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	grid_ic.texture = _tex("ui_grid")
	hdr.add_child(grid_ic)

	hall_title_lbl = Label.new()
	hall_title_lbl.clip_text = false
	hall_title_lbl.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	hall_title_lbl.custom_minimum_size = Vector2(156.0, 0.0)
	hall_title_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hall_title_lbl.add_theme_font_size_override("font_size", 17)
	hall_title_lbl.add_theme_color_override("font_color", Color("#ecfeff"))
	hdr.add_child(hall_title_lbl)

	var prog_pill: PanelContainer = PanelContainer.new()
	prog_pill.add_theme_stylebox_override("panel", _make_flat_box(Color("#052e26"), Color("#4ade80"), 1, 10, 8, 2))
	hall_prog_lbl = Label.new()
	hall_prog_lbl.add_theme_font_size_override("font_size", 12)
	hall_prog_lbl.add_theme_color_override("font_color", Color("#4ade80"))
	prog_pill.add_child(hall_prog_lbl)
	hdr.add_child(prog_pill)

	hall_medal_sum_lbl = Label.new()
	hall_medal_sum_lbl.add_theme_font_size_override("font_size", 12)
	hall_medal_sum_lbl.add_theme_color_override("font_color", Color("#fde047"))
	hdr.add_child(hall_medal_sum_lbl)

	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(spacer)

	hall_mode_toggle_btn = Button.new()
	hall_mode_toggle_btn.custom_minimum_size = Vector2(132.0, 32.0)
	hall_mode_toggle_btn.add_theme_font_size_override("font_size", 12)
	hall_mode_toggle_btn.pressed.connect(func() -> void:
		audio.play_named("coin", 1.06)
		hall_view_mode = "chapters" if hall_view_mode == "stages" else "stages"
		scroll_velocity_y = 0.0
		_apply_smooth_scroll("chapters", 0.0)
		_refresh_hall_contents()
	)
	hdr.add_child(hall_mode_toggle_btn)

	hall_cg_shortcut_btn = Button.new()
	hall_cg_shortcut_btn.custom_minimum_size = Vector2(104.0, 32.0)
	hall_cg_shortcut_btn.add_theme_font_size_override("font_size", 12)
	hall_cg_shortcut_btn.pressed.connect(func() -> void:
		_open_chapter_cg_or_gallery(selected_chapter)
	)
	hdr.add_child(hall_cg_shortcut_btn)

	hall_home_btn = Button.new()
	hall_home_btn.custom_minimum_size = Vector2(68.0, 32.0)
	hall_home_btn.add_theme_font_size_override("font_size", 12)
	hall_home_btn.pressed.connect(func() -> void:
		audio.play_named("block", 1.0)
		close_all_modals(false)
		request_return_title.emit()
	)
	hdr.add_child(hall_home_btn)

	var close_b: Button = _make_icon_slot_button("ui_btn_x", 36.0, Color("#fb7185"))
	close_b.pressed.connect(func() -> void:
		audio.play_named("block", 0.96)
		_close_hall_or_return()
	)
	hdr.add_child(close_b)

	var sec_row: HBoxContainer = HBoxContainer.new()
	sec_row.add_theme_constant_override("separation", 8)
	vb.add_child(sec_row)
	hall_sector_btns.clear()
	for s_idx in range(1, 4):
		var sb: Button = Button.new()
		sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sb.custom_minimum_size = Vector2(0.0, 30.0)
		sb.clip_text = false
		sb.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
		sb.add_theme_font_size_override("font_size", 11)
		var captured_s: int = s_idx
		sb.pressed.connect(func() -> void: _on_select_sector(captured_s))
		sec_row.add_child(sb)
		hall_sector_btns.append(sb)

	hall_chapter_box = HBoxContainer.new()
	hall_chapter_box.add_theme_constant_override("separation", 6)
	vb.add_child(hall_chapter_box)

	hall_sub_lbl = Label.new()
	hall_sub_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hall_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hall_sub_lbl.custom_minimum_size = Vector2(360.0, 0.0)
	hall_sub_lbl.max_lines_visible = 2
	hall_sub_lbl.add_theme_font_size_override("font_size", 12)
	hall_sub_lbl.add_theme_color_override("font_color", Color("#94a3b8"))
	vb.add_child(hall_sub_lbl)

	# 10-Stage Grid View
	hall_grid = GridContainer.new()
	hall_grid.columns = 5
	hall_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hall_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hall_grid.add_theme_constant_override("h_separation", 8)
	hall_grid.add_theme_constant_override("v_separation", 8)
	vb.add_child(hall_grid)

	# 15-Chapter Theme Cards SmoothScrollBox View
	hall_chapters_clip = Control.new()
	hall_chapters_clip.clip_contents = true
	hall_chapters_clip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hall_chapters_clip.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hall_chapters_clip.mouse_filter = Control.MOUSE_FILTER_PASS
	hall_chapters_clip.visible = false
	hall_chapters_clip.resized.connect(func() -> void:
		_sync_hall_chapters_layout()
	)
	hall_chapters_clip.draw.connect(func() -> void:
		_draw_custom_scrollbar(hall_chapters_clip, hall_chapters_vbox, hall_chapters_scroll_y, Color("#00f5ff"))
	)
	vb.add_child(hall_chapters_clip)

	hall_chapters_vbox = VBoxContainer.new()
	hall_chapters_vbox.position = Vector2.ZERO
	hall_chapters_vbox.size = Vector2(830.0, 340.0)
	hall_chapters_vbox.add_theme_constant_override("separation", 8)
	hall_chapters_vbox.mouse_filter = Control.MOUSE_FILTER_PASS
	hall_chapters_clip.add_child(hall_chapters_vbox)

func _open_chapter_cg_or_gallery(ch_idx: int) -> void:
	var cgs_map: Dictionary = meta.get("milestoneCgs", {})
	if ch_idx == 1 and not save.is_stage_cleared(10):
		var pro_slides: Array = cgs_map.get("0", meta.get("loreDatasets", {}).get("intro", []))
		if not pro_slides.is_empty():
			audio.play_named("coin", 1.08)
			open_cg_modal(pro_slides, 0, 0)
			return
	var cg_lv: int = ch_idx * 10
	var slides: Array = cgs_map.get(str(cg_lv), [])
	if not slides.is_empty() and (save.is_stage_cleared(cg_lv) or bool(save.seen_cgs.get(str((slides[0] as Dictionary).get("id", "")), false))):
		audio.play_named("coin", 1.08)
		open_cg_modal(slides, 0, 0)
	else:
		var pro_fallback: Array = cgs_map.get("0", meta.get("loreDatasets", {}).get("intro", []))
		if ch_idx == 1 and not pro_fallback.is_empty():
			audio.play_named("coin", 1.08)
			open_cg_modal(pro_fallback, 0, 0)
		else:
			audio.play_named("block", 1.04)
			open_options_modal("lore")

func _on_select_sector(sec: int) -> void:
	if sec == 2 and not save.is_stage_cleared(50) and not save.is_stage_unlocked(51):
		audio.play_named("fake_buzz", 1.0)
		push_toast(_tr("通关第 50 关后解锁第二篇章「根源系统篇」！", "Clear Stage 50 to unlock Act II!"), "ui_grid", "#fb7185")
		return
	if sec == 3 and not save.is_stage_cleared(100) and not save.is_stage_unlocked(101):
		audio.play_named("fake_buzz", 1.0)
		push_toast(_tr("通关第 100 关后解锁第三篇章「晴空幻境篇」！", "Clear Stage 100 to unlock Act III!"), "ui_grid", "#fb7185")
		return
	audio.play_named("coin", 1.06)
	selected_sector = sec
	var front_lv: int = save.get_highest_frontier_level(sec)
	selected_chapter = clampi(int(ceil(float(front_lv) / 10.0)), (sec - 1) * 5 + 1, sec * 5)
	_apply_smooth_scroll("chapters", 0.0)
	_refresh_hall_contents()

func _sync_hall_chapters_layout() -> void:
	_sync_scroll_vbox_geometry(hall_chapters_clip, hall_chapters_vbox, hall_panel, "chapters", true)

func _refresh_hall_contents() -> void:
	hall_title_lbl.text = _tr("15章总览" if hall_view_mode == "chapters" else "选择关卡", "15 CHAPTERS" if hall_view_mode == "chapters" else "STAGE SELECT")
	hall_prog_lbl.text = "%d / 150" % save.get_cleared_count(150)

	var tot_stars_earned: int = 0
	for s_lv in range(1, 151):
		if save.is_stage_cleared(s_lv):
			tot_stars_earned += clampi(int(save.best_stars.get(str(s_lv), 1)), 1, 5)
	hall_medal_sum_lbl.text = _tr("★ %d / 750 星" % tot_stars_earned, "★ %d / 750 STARS" % tot_stars_earned)

	hall_mode_toggle_btn.text = _tr("▦ 10关面板" if hall_view_mode == "chapters" else "❖ 15章卡片", "▦ 10-STAGE GRID" if hall_view_mode == "chapters" else "❖ 15 CHAPTERS")
	var cur_cg_lv: int = selected_chapter * 10
	if selected_chapter == 1 and not save.is_stage_cleared(10):
		hall_cg_shortcut_btn.text = _tr("▶ 序章CG", "▶ PROLOGUE")
		hall_cg_shortcut_btn.visible = (hall_view_mode == "stages")
	else:
		hall_cg_shortcut_btn.text = _tr("▶ 本章CG", "▶ CH CG")
		hall_cg_shortcut_btn.visible = (hall_view_mode == "stages") and (selected_chapter == 1 or save.is_stage_cleared(cur_cg_lv))
	hall_mode_toggle_btn.visible = true
	hall_home_btn.text = _tr("主页", "HOME")
	hall_home_btn.visible = in_game

	var sec_titles_zh: Array[String] = [
		"I. 经典反套路篇 (001–050)",
		"II. 根源系统篇 (051–100)",
		"III. 晴空幻境篇 (101–150)"
	]
	var sec_titles_en: Array[String] = [
		"I. CLASSIC SUBVERSION (001–050)",
		"II. ROOT SYSTEM (051–100)",
		"III. ARCADIA (101–150)"
	]
	var sec_cols: Array[Color] = [Color("#00f5ff"), Color("#c084fc"), Color("#38bdf8")]
	var hall_w_est: float = hall_panel.size.x if (hall_panel != null and hall_panel.size.x > 300.0) else 880.0
	var sec_btn_avail_w: float = maxf(140.0, (hall_w_est - 84.0 - 16.0) / 3.0 - 28.0)

	for i in range(3):
		var s_num: int = i + 1
		var btn: Button = hall_sector_btns[i]
		var locked_sec: bool = (s_num == 2 and not save.is_stage_cleared(50) and not save.is_stage_unlocked(51)) or (s_num == 3 and not save.is_stage_cleared(100) and not save.is_stage_unlocked(101))
		var prefix: String = (_tr("[锁] ", "[LOCK] ")) if locked_sec else ""
		var sec_lbl_s: String = prefix + (sec_titles_en[i] if save.lang == "en" else sec_titles_zh[i])
		btn.text = sec_lbl_s
		var sec_fsz: int = 11 if save.lang == "en" else 12
		if font_main != null:
			while sec_fsz > 9 and font_main.get_string_size(sec_lbl_s, HORIZONTAL_ALIGNMENT_LEFT, -1, sec_fsz).x > sec_btn_avail_w:
				sec_fsz -= 1
		btn.add_theme_font_size_override("font_size", sec_fsz)
		var active_s: bool = (selected_sector == s_num)
		var col: Color = sec_cols[i]
		btn.add_theme_stylebox_override(
			"normal",
			_make_flat_box(Color(col.r * 0.22, col.g * 0.22, col.b * 0.30, 0.95) if active_s else Color("#0a1334"), col if active_s else Color(0.25, 0.35, 0.55, 0.65), 2 if active_s else 1, 8, 8, 3)
		)

	hall_chapter_box.visible = (hall_view_mode == "stages")
	hall_grid.visible = (hall_view_mode == "stages")
	hall_chapters_clip.visible = (hall_view_mode == "chapters")

	if hall_view_mode == "chapters":
		hall_sub_lbl.text = _tr(
			"上下顺滑滑动浏览全部 15 章主题卡片 · 点击任意章节进入 10 关选关或回看章节 CG",
			"Swipe vertically to browse all 15 Chapter Theme Cards · Tap a chapter to enter stages or watch CG"
		)
		for old_card in hall_chapters_vbox.get_children():
			hall_chapters_vbox.remove_child(old_card)
			old_card.queue_free()

		var ch_grid: GridContainer = GridContainer.new()
		ch_grid.columns = 3
		ch_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ch_grid.mouse_filter = Control.MOUSE_FILTER_PASS
		ch_grid.add_theme_constant_override("h_separation", 8)
		ch_grid.add_theme_constant_override("v_separation", 8)
		hall_chapters_vbox.add_child(ch_grid)

		for cm_v in CHAPTER_META:
			var cm: Dictionary = cm_v
			ch_grid.add_child(_build_chapter_theme_card(cm))

		if hall_panel != null:
			hall_panel.reset_size()
		_relayout_responsive_modals(false)
		call_deferred("_sync_hall_chapters_layout")
		return

	for ch_old in hall_chapter_box.get_children():
		hall_chapter_box.remove_child(ch_old)
		ch_old.queue_free()

	var ch_start: int = (selected_sector - 1) * 5 + 1
	for ch_i in range(ch_start, ch_start + 5):
		var cb: Button = Button.new()
		cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cb.custom_minimum_size = Vector2(0.0, 26.0)
		cb.clip_text = false
		cb.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
		cb.add_theme_font_size_override("font_size", 11 if save.lang == "en" else 12)
		var lv_a: int = (ch_i - 1) * 10 + 1
		var lv_b: int = ch_i * 10
		var ch_locked: bool = not save.is_stage_unlocked(lv_a)
		var ch_clr_cnt: int = 0
		for k_lv in range(lv_a, lv_b + 1):
			if save.is_stage_cleared(k_lv):
				ch_clr_cnt += 1
		cb.text = ("%sCH.%02d (%d/10)" % [(_tr("[锁]", "[LOCK]") + " ") if ch_locked else "", ch_i, ch_clr_cnt])
		var is_cur_ch: bool = (ch_i == selected_chapter)
		var c_col: Color = sec_cols[selected_sector - 1]
		cb.add_theme_stylebox_override(
			"normal",
			_make_flat_box(Color("#162c64") if is_cur_ch else Color("#09112c"), c_col if is_cur_ch else Color(0.22, 0.30, 0.48, 0.55), 2 if is_cur_ch else 1, 6, 6, 2)
		)
		var cap_ch: int = ch_i
		cb.pressed.connect(func() -> void:
			audio.play_named("block", 1.08)
			selected_chapter = cap_ch
			_refresh_hall_contents()
		)
		hall_chapter_box.add_child(cb)

	var cmeta: Dictionary = CHAPTER_META[clampi(selected_chapter - 1, 0, 14)]
	var ch_title_s: String = str(cmeta.get("en" if save.lang == "en" else "zh", ""))
	var ch_theme_s: String = str(cmeta.get("theme_en" if save.lang == "en" else "theme_zh", ""))
	hall_sub_lbl.text = "%s  —  %s   ·  %s" % [ch_title_s, ch_theme_s, _tr("左右滑动翻章", "Swipe for chapters")]

	for old_c in hall_grid.get_children():
		hall_grid.remove_child(old_c)
		old_c.queue_free()

	var first_lv: int = (selected_chapter - 1) * 10 + 1
	var frontier_lv: int = save.get_highest_frontier_level(0)
	for lv_num in range(first_lv, first_lv + 10):
		hall_grid.add_child(_build_cyber_stage_card(lv_num, lv_num == frontier_lv))

	if hall_panel != null:
		hall_panel.reset_size()
	_relayout_responsive_modals(false)

func _build_chapter_theme_card(cm: Dictionary) -> Control:
	var ch_n: int = int(cm.get("ch", 1))
	var act_n: int = int(cm.get("act", 1))
	var lv_a: int = (ch_n - 1) * 10 + 1
	var lv_b: int = ch_n * 10
	var ch_unlocked: bool = save.is_stage_unlocked(lv_a)
	var clr_cnt: int = 0
	var ch_stars: int = 0
	for k in range(lv_a, lv_b + 1):
		if save.is_stage_cleared(k):
			clr_cnt += 1
			ch_stars += clampi(int(save.best_stars.get(str(k), 1)), 1, 5)

	var act_cols: Array[Color] = [Color("#00f5ff"), Color("#c084fc"), Color("#38bdf8")]
	var b_col: Color = act_cols[clampi(act_n - 1, 0, 2)] if ch_unlocked else Color("#334155")
	var avail_ch_w: float = _calc_scroll_target_width(hall_chapters_clip, hall_panel)
	var ch_col_w: float = clampf((avail_ch_w - 24.0) / 3.0, 180.0, 326.0)
	var card: PanelContainer = PanelContainer.new()
	card.custom_minimum_size = Vector2(maxf(160.0, ch_col_w - 8.0), 0.0)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.mouse_filter = Control.MOUSE_FILTER_PASS
	card.add_theme_stylebox_override("panel", _make_flat_box(Color("#0b1538") if ch_unlocked else Color("#070d20"), b_col, 2 if ch_n == selected_chapter else 1, 8, 10, 8))

	var vb: VBoxContainer = VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.mouse_filter = Control.MOUSE_FILTER_PASS
	vb.add_theme_constant_override("separation", 4)
	card.add_child(vb)

	var top_hb: HBoxContainer = HBoxContainer.new()
	top_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hb.mouse_filter = Control.MOUSE_FILTER_PASS
	top_hb.add_theme_constant_override("separation", 6)
	var ic: TextureRect = TextureRect.new()
	ic.custom_minimum_size = Vector2(30.0, 30.0)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.texture = _tex(str(cm.get("icon", "ui_grid")))
	ic.modulate = Color.WHITE if ch_unlocked else Color(0.4, 0.45, 0.55, 0.7)
	top_hb.add_child(ic)

	var ttl: Label = Label.new()
	ttl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ttl.custom_minimum_size = Vector2(80.0, 0.0)
	ttl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ttl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ttl.text = str(cm.get("en" if save.lang == "en" else "zh", ""))
	ttl.add_theme_font_size_override("font_size", 12)
	ttl.add_theme_color_override("font_color", Color("#fde047") if clr_cnt == 10 else (Color("#ecfeff") if ch_unlocked else Color("#64748b")))
	top_hb.add_child(ttl)
	vb.add_child(top_hb)

	var th_lbl: Label = Label.new()
	th_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	th_lbl.custom_minimum_size = Vector2(80.0, 0.0)
	th_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	th_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	th_lbl.text = str(cm.get("theme_en" if save.lang == "en" else "theme_zh", "")) if ch_unlocked else _tr("需先通关第 %03d 关解锁" % (lv_a - 1), "Clear LV.%03d to unlock" % (lv_a - 1))
	th_lbl.add_theme_font_size_override("font_size", 11)
	th_lbl.add_theme_color_override("font_color", Color("#94a3b8") if ch_unlocked else Color("#475569"))
	vb.add_child(th_lbl)

	var bot_hb: HBoxContainer = HBoxContainer.new()
	bot_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bot_hb.mouse_filter = Control.MOUSE_FILTER_PASS
	bot_hb.add_theme_constant_override("separation", 5)
	var prog_l: Label = Label.new()
	prog_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prog_l.custom_minimum_size = Vector2(60.0, 0.0)
	prog_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	prog_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prog_l.text = _tr("进度 %d/10 · ★ %d/50" % [clr_cnt, ch_stars], "%d/10 · ★ %d/50" % [clr_cnt, ch_stars])
	prog_l.add_theme_font_size_override("font_size", 11)
	prog_l.add_theme_color_override("font_color", Color("#4ade80") if clr_cnt > 0 else Color("#64748b"))
	bot_hb.add_child(prog_l)

	var enter_b: Button = Button.new()
	enter_b.mouse_filter = Control.MOUSE_FILTER_PASS
	enter_b.custom_minimum_size = Vector2(56.0, 26.0)
	enter_b.add_theme_font_size_override("font_size", 12)
	enter_b.text = _tr("选关", "OPEN")
	enter_b.disabled = not ch_unlocked
	enter_b.pressed.connect(func() -> void:
		if scroll_is_dragging:
			return
		audio.play_named("coin", 1.06)
		selected_chapter = ch_n
		selected_sector = act_n
		hall_view_mode = "stages"
		_refresh_hall_contents()
	)
	bot_hb.add_child(enter_b)

	var cg_lv: int = int(cm.get("cg_lv", ch_n * 10))
	var cg_ok: bool = save.is_stage_cleared(cg_lv)
	var cg_b: Button = Button.new()
	cg_b.mouse_filter = Control.MOUSE_FILTER_PASS
	cg_b.custom_minimum_size = Vector2(42.0, 26.0)
	cg_b.add_theme_font_size_override("font_size", 12)
	cg_b.text = "CG"
	cg_b.disabled = not cg_ok
	cg_b.pressed.connect(func() -> void:
		if scroll_is_dragging:
			return
		_open_chapter_cg_or_gallery(ch_n)
	)
	bot_hb.add_child(cg_b)
	vb.add_child(bot_hb)
	return card

func _count_wrapped_lines(txt: String, fsz: int, max_w: float) -> int:
	if font_main == null or txt == "":
		return 1
	var words: PackedStringArray = txt.split(" ", false)
	if words.is_empty():
		return 1
	var lines_cnt: int = 1
	var cur_line: String = ""
	for w_s in words:
		var cand: String = w_s if cur_line == "" else (cur_line + " " + w_s)
		if font_main.get_string_size(cand, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x <= max_w:
			cur_line = cand
		else:
			if cur_line != "":
				lines_cnt += 1
			cur_line = w_s
	return lines_cnt

func _build_cyber_stage_card(lv_num: int, is_frontier: bool) -> Control:
	var unlocked: bool = save.is_stage_unlocked(lv_num)
	var cleared_lv: bool = save.is_stage_cleared(lv_num)
	var lv_info: Dictionary = _levels_map().get(lv_num, {})
	var st_name: String = str(lv_info.get("nameEn" if save.lang == "en" else "name", ""))
	var best_t: float = float(save.best_time_by_lv.get(str(lv_num), -1.0)) if ("best_time_by_lv" in save) else -1.0
	var has_shard: bool = bool(save.shards.get(str(lv_num), false))
	var medals: Dictionary = save.get_stage_medals(lv_num) if save.has_method("get_stage_medals") else {
		"copper": cleared_lv,
		"silver": int(save.best_stars.get(str(lv_num), 0)) >= 3,
		"gold": int(save.best_stars.get(str(lv_num), 0)) >= 5,
		"anti_troll": false
	}

	var btn: Button = Button.new()
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(114.0, 112.0)
	btn.mouse_filter = Control.MOUSE_FILTER_PASS
	var card_mod: Color = Color(1.12, 1.04, 0.86, 0.98) if is_frontier else (Color(0.88, 1.12, 0.96, 0.98) if cleared_lv else (Color.WHITE if unlocked else Color(0.72, 0.76, 0.86, 0.88)))
	btn.add_theme_stylebox_override("normal", _make_9slice_style("ui_card_plate", 24.0, 24.0, 24.0, 24.0, 6.0, 6.0, card_mod))
	btn.add_theme_stylebox_override("hover", _make_9slice_style("ui_card_plate", 24.0, 24.0, 24.0, 24.0, 6.0, 6.0, Color(1.18, 1.14, 0.96, 1.0)))

	# Prioritize redrawn `level_btn_1..30` frames (which already contain crisp baked numbers 1..30!)
	var use_numbered_frame: bool = unlocked and lv_num >= 1 and lv_num <= 30 and textures.has("level_btn_%d" % lv_num)
	var plate: TextureRect = TextureRect.new()
	plate.anchor_left = 0.0
	plate.anchor_right = 1.0
	plate.anchor_top = 0.0
	plate.anchor_bottom = 0.0
	plate.offset_left = 6.0
	plate.offset_top = 5.0
	plate.offset_right = -6.0
	plate.offset_bottom = 55.0
	plate.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	plate.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED if use_numbered_frame else TextureRect.STRETCH_SCALE
	plate.texture = _tex(("level_btn_%d" % lv_num) if use_numbered_frame else "ui_level_plate")
	plate.modulate = Color.WHITE if unlocked else Color(0.42, 0.46, 0.58, 0.88)
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(plate)

	if not use_numbered_frame:
		var num_lbl: Label = Label.new()
		num_lbl.anchor_left = 0.0
		num_lbl.anchor_right = 1.0
		num_lbl.offset_top = 11.0
		num_lbl.offset_bottom = 49.0
		num_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		num_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		num_lbl.clip_text = false
		num_lbl.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
		num_lbl.text = ("%03d" % lv_num) if unlocked else ("%s %03d" % [_tr("[锁]", "[LOCK]"), lv_num])
		num_lbl.add_theme_font_size_override("font_size", 19 if unlocked else (13 if save.lang == "en" else 15))
		num_lbl.add_theme_color_override("font_color", Color("#fde047") if is_frontier else (Color("#ecfeff") if unlocked else Color("#64748b")))
		num_lbl.add_theme_color_override("font_outline_color", Color("#020617"))
		num_lbl.add_theme_constant_override("outline_size", 4)
		num_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(num_lbl)

	if cleared_lv:
		var chk: TextureRect = TextureRect.new()
		chk.anchor_left = 1.0
		chk.anchor_right = 1.0
		chk.offset_left = -22.0
		chk.offset_right = -7.0
		chk.offset_top = 6.0
		chk.offset_bottom = 21.0
		chk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		chk.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		chk.texture = _tex("badge_clear" if textures.has("badge_clear") else "ui_btn_check")
		chk.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(chk)

	if has_shard:
		var sh_ic: TextureRect = TextureRect.new()
		sh_ic.offset_left = 8.0
		sh_ic.offset_top = 6.0
		sh_ic.offset_right = 23.0
		sh_ic.offset_bottom = 21.0
		sh_ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sh_ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sh_ic.texture = _tex("s2_mem_shard")
		sh_ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(sh_ic)

	var disp_st_name: String = st_name if unlocked else _tr("未解锁", "LOCKED")
	var card_fsz: int = 11
	if unlocked and save.lang == "en" and font_main != null:
		var hall_pw: float = hall_panel.size.x if (hall_panel != null and hall_panel.size.x > 300.0) else 880.0
		var card_txt_w: float = maxf(118.0, (hall_pw - 84.0 - 32.0) / 5.0 - 12.0)
		if _count_wrapped_lines(disp_st_name, card_fsz, card_txt_w) > 2:
			card_fsz = 10
		if _count_wrapped_lines(disp_st_name, card_fsz, card_txt_w) > 2:
			card_fsz = 9
		if _count_wrapped_lines(disp_st_name, card_fsz, card_txt_w) > 2 and ":" in disp_st_name:
			var c_parts: PackedStringArray = disp_st_name.split(":", false, 1)
			if c_parts.size() >= 2:
				disp_st_name = c_parts[1].strip_edges() if c_parts[0].strip_edges().to_upper() == "BOSS" else c_parts[0].strip_edges()
				card_fsz = 11
				if _count_wrapped_lines(disp_st_name, card_fsz, card_txt_w) > 2:
					card_fsz = 10
				if _count_wrapped_lines(disp_st_name, card_fsz, card_txt_w) > 2:
					card_fsz = 9

	var name_lbl: Label = Label.new()
	name_lbl.anchor_left = 0.0
	name_lbl.anchor_right = 1.0
	name_lbl.anchor_top = 0.0
	name_lbl.anchor_bottom = 1.0
	name_lbl.offset_left = 5.0
	name_lbl.offset_right = -5.0
	name_lbl.offset_top = 53.0
	name_lbl.offset_bottom = -20.0
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_lbl.max_lines_visible = 3
	name_lbl.clip_text = false
	name_lbl.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	name_lbl.add_theme_constant_override("line_spacing", -1)
	name_lbl.text = disp_st_name
	name_lbl.add_theme_font_size_override("font_size", card_fsz)
	name_lbl.add_theme_color_override("font_color", Color("#e2e8f0") if unlocked else Color("#475569"))
	name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(name_lbl)

	# Bottom Row: Compact Classic 5-Star Rating anchored cleanly above bottom frame!
	var earned_stars: int = clampi(int(save.best_stars.get(str(lv_num), 1 if cleared_lv else 0)), 0, 5) if cleared_lv else 0
	var stars_hb: HBoxContainer = HBoxContainer.new()
	stars_hb.anchor_left = 0.0
	stars_hb.anchor_right = 1.0
	stars_hb.anchor_top = 1.0
	stars_hb.anchor_bottom = 1.0
	stars_hb.offset_left = 5.0
	stars_hb.offset_right = -5.0
	stars_hb.offset_top = -20.0
	stars_hb.offset_bottom = -5.0
	stars_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	stars_hb.add_theme_constant_override("separation", 2)
	stars_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for si_c in range(5):
		var st_ic: TextureRect = TextureRect.new()
		st_ic.custom_minimum_size = Vector2(14.0, 14.0)
		st_ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		st_ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		st_ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		st_ic.texture = _tex("star_gold" if si_c < earned_stars else "star_empty")
		st_ic.modulate = Color.WHITE if unlocked else Color(0.38, 0.42, 0.54, 0.65)
		stars_hb.add_child(st_ic)
	btn.add_child(stars_hb)

	btn.pressed.connect(func() -> void:
		if hall_swipe_consumed:
			return
		if not save.is_stage_unlocked(lv_num):
			audio.play_named("fake_buzz", 1.0)
			push_toast(_tr("请按顺序通关前置关卡解锁第 %03d 关！" % lv_num, "Clear previous stages first to unlock Stage %03d!" % lv_num), "ui_grid", "#fb7185")
			return
		audio.play_named("coin", 1.1)
		close_all_modals(false)
		request_start_stage.emit(lv_num)
	)
	return btn

func _close_hall_or_return() -> void:
	dismiss_active_modal()

# --- 4B. SETTINGS, ACCESSIBILITY, SHOP, ACHIEVEMENTS & CG GALLERY MODAL ---
func _build_options_modal() -> void:
	options_panel = _center_card(842.0, 486.0, Color("#c084fc"))
	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	options_panel.add_child(vb)

	var hdr: HBoxContainer = HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	vb.add_child(hdr)

	var gear_ic: TextureRect = TextureRect.new()
	gear_ic.custom_minimum_size = Vector2(26.0, 26.0)
	gear_ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gear_ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	gear_ic.texture = _tex("ui_gear")
	hdr.add_child(gear_ic)

	opt_header_lbl = Label.new()
	opt_header_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	opt_header_lbl.clip_text = true
	opt_header_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	opt_header_lbl.add_theme_font_size_override("font_size", 17)
	opt_header_lbl.add_theme_color_override("font_color", Color("#f5d0fe"))
	hdr.add_child(opt_header_lbl)

	var close_b: Button = _make_icon_slot_button("ui_btn_x", 36.0, Color("#fb7185"))
	btn_opt_close_x = close_b
	close_b.pressed.connect(func() -> void:
		dismiss_active_modal()
	)
	hdr.add_child(close_b)

	var tab_row: HBoxContainer = HBoxContainer.new()
	tab_row.add_theme_constant_override("separation", 6)
	vb.add_child(tab_row)

	var tab_defs: Array = ["config", "assist", "shop", "ach", "lore"]
	for tk_var in tab_defs:
		var tk: String = str(tk_var)
		var tb: Button = Button.new()
		tb.focus_mode = Control.FOCUS_NONE
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.custom_minimum_size = Vector2(0.0, 34.0)
		tb.clip_text = true
		tb.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		tb.add_theme_font_size_override("font_size", 13)
		tb.pressed.connect(func() -> void:
			audio.play_named("block", 1.06)
			options_tab = tk
			reset_confirm_armed = false
			scroll_velocity_y = 0.0
			_apply_smooth_scroll("options", 0.0)
			_refresh_options_contents()
		)
		tab_row.add_child(tb)
		opt_tab_btns[tk] = tb

	opt_scroll_clip = Control.new()
	opt_scroll_clip.clip_contents = true
	opt_scroll_clip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	opt_scroll_clip.size_flags_vertical = Control.SIZE_EXPAND_FILL
	opt_scroll_clip.mouse_filter = Control.MOUSE_FILTER_PASS
	opt_scroll_clip.resized.connect(func() -> void:
		_sync_opt_vbox_layout()
	)
	opt_scroll_clip.draw.connect(func() -> void:
		_draw_custom_scrollbar(opt_scroll_clip, opt_body_vbox, opt_scroll_y, Color("#c084fc"))
	)
	vb.add_child(opt_scroll_clip)

	opt_body_vbox = VBoxContainer.new()
	opt_body_vbox.position = Vector2.ZERO
	opt_body_vbox.size = Vector2(796.0, 350.0)
	opt_body_vbox.add_theme_constant_override("separation", 8)
	opt_body_vbox.mouse_filter = Control.MOUSE_FILTER_PASS
	opt_scroll_clip.add_child(opt_body_vbox)

func _sync_opt_vbox_layout() -> void:
	_sync_scroll_vbox_geometry(opt_scroll_clip, opt_body_vbox, options_panel, "options", true)

func _refresh_options_contents() -> void:
	active_sliders.clear()
	opt_header_lbl.text = _tr("系统终端 · 操控、无障碍与图鉴商城 (支持顺滑滑动)", "SYSTEM TERMINAL · CONTROLS, ACCESSIBILITY & GALLERY")
	var shop_lock_tag: String = "" if shop.is_unlocked() else (" " + _tr("[锁]", "[LOCK]"))
	(opt_tab_btns["config"] as Button).text = _tr("◈ 音量与触控", "◈ CONTROLS")
	(opt_tab_btns["assist"] as Button).text = _tr("♿ 无障碍与辅助", "♿ ACCESSIBILITY")
	(opt_tab_btns["shop"] as Button).text = _tr("◆ 商城%s" % shop_lock_tag, "◆ SHOP%s" % shop_lock_tag)
	(opt_tab_btns["ach"] as Button).text = _tr("★ 成就", "★ ACHIEVEMENTS")
	(opt_tab_btns["lore"] as Button).text = _tr("▶ CG图鉴", "▶ CG GALLERY")

	for tk in opt_tab_btns.keys():
		var b: Button = opt_tab_btns[tk]
		var on: bool = (tk == options_tab)
		b.add_theme_stylebox_override(
			"normal",
			_make_flat_box(Color("#1d1648") if on else Color("#09112c"), Color("#fde047") if on else Color("#334155"), 2 if on else 1, 8, 6, 4)
		)

	for ch in opt_body_vbox.get_children():
		opt_body_vbox.remove_child(ch)
		ch.queue_free()

	if options_tab == "config":
		_populate_config_tab()
	elif options_tab == "assist":
		_populate_accessibility_tab()
	elif options_tab == "shop":
		_populate_shop_tab()
	elif options_tab == "ach":
		_populate_ach_tab()
	else:
		_populate_lore_tab()

	_disable_child_button_focus(opt_body_vbox)
	call_deferred("_sync_opt_vbox_layout")

func _make_setting_row(icon_key: String, title_txt: String) -> HBoxContainer:
	var pc: PanelContainer = PanelContainer.new()
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pc.mouse_filter = Control.MOUSE_FILTER_PASS
	var row_sb: StyleBox = _make_card_plate_style(18, 14, Color(0.82, 0.86, 0.94, 0.92))
	row_sb.content_margin_right = 20.0
	pc.add_theme_stylebox_override("panel", row_sb)
	var hb: HBoxContainer = HBoxContainer.new()
	hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.mouse_filter = Control.MOUSE_FILTER_PASS
	hb.add_theme_constant_override("separation", 8)
	var ic: TextureRect = TextureRect.new()
	ic.custom_minimum_size = Vector2(22.0, 22.0)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.texture = _tex(icon_key)
	hb.add_child(ic)
	var lb: Label = Label.new()
	lb.text = title_txt
	lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lb.custom_minimum_size = Vector2(120.0, 0.0)
	lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lb.add_theme_font_size_override("font_size", 13)
	lb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(lb)
	pc.add_child(hb)
	opt_body_vbox.add_child(pc)
	return hb

func _register_slider(sl: HSlider) -> void:
	var avail_opt_w: float = _calc_scroll_target_width(opt_scroll_clip, options_panel)
	var sl_w: float = clampf((avail_opt_w - 430.0) * 0.42, 132.0, 196.0)
	if avail_opt_w >= 760.0:
		sl_w = maxf(148.0, sl_w)
	sl.focus_mode = Control.FOCUS_NONE
	sl.custom_minimum_size = Vector2(roundf(sl_w), 26.0)
	sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	active_sliders.append(sl)

func _make_slider_pct_label(val_pct: int) -> Label:
	var lb_p: Label = Label.new()
	lb_p.custom_minimum_size = Vector2(50.0, 0.0)
	lb_p.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lb_p.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lb_p.add_theme_font_size_override("font_size", 13)
	lb_p.text = "%d%%" % val_pct
	return lb_p

func _populate_config_tab() -> void:
	if in_game:
		var cur_id_opt: int = _cur_lv_id()
		var cur_lv_opt: Dictionary = _cur_lv_data()
		var cur_nm_opt: String = str(cur_lv_opt.get("nameEn" if save.lang == "en" else "name", ""))
		var nav_row: HBoxContainer = _make_setting_row(
			"ui_grid",
			_tr("当前关卡：LV.%03d · %s  |  金币：%dG" % [cur_id_opt, cur_nm_opt, save.coins], "Current: LV.%03d · %s  |  Coins: %dG" % [cur_id_opt, cur_nm_opt, save.coins])
		)
		var b_sel_lv: Button = Button.new()
		b_sel_lv.mouse_filter = Control.MOUSE_FILTER_PASS
		b_sel_lv.text = _tr("▦ 选关大厅", "▦ Stage Select")
		b_sel_lv.pressed.connect(func() -> void:
			audio.play_named("coin", 1.06)
			hall_view_mode = "stages"
			open_level_select_modal()
		)
		nav_row.add_child(b_sel_lv)
		var b_ret_home: Button = Button.new()
		b_ret_home.mouse_filter = Control.MOUSE_FILTER_PASS
		b_ret_home.text = _tr("⌂ 返回主界面", "⌂ Main Menu")
		b_ret_home.pressed.connect(func() -> void:
			audio.play_named("block", 1.02)
			close_all_modals(false)
			request_return_title.emit()
		)
		nav_row.add_child(b_ret_home)

	# Keybinding Quick Legend Card
	var kb_card: PanelContainer = PanelContainer.new()
	kb_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kb_card.mouse_filter = Control.MOUSE_FILTER_PASS
	kb_card.add_theme_stylebox_override("panel", _make_flat_box(Color("#09163a"), Color("#00f5ff"), 1, 8, 12, 8))
	var kb_lbl: Label = Label.new()
	kb_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kb_lbl.custom_minimum_size = Vector2(160.0, 0.0)
	kb_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	kb_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kb_lbl.add_theme_font_size_override("font_size", 12)
	kb_lbl.add_theme_color_override("font_color", Color("#67e8f9"))
	kb_lbl.text = _tr(
		"操控说明：[←/→ 或 A/D] 左右移动 · [↓ 或 S] 统一下蹲/进管/机关交互/拾取放置 · [JUMP 或 W/Space] 跳跃/二段跳 · [射击 J/Z] 远程子弹 · [破魔剑 U/X] 近战斩击 · [投弹 B/C] 投掷炸弹 · [H] 收剑切换 · [E] 表里切层 · [R] 快速重开",
		"Controls: [Left/Right or A/D] Move · [Down or S] Unified Crouch / Pipe / Interact / Pick-Place · [Jump or W/Space] Jump · [J/Z] Shoot · [U/X] Sword · [B/C] Bomb · [H] Sheathe · [E] Layer · [R] Retry"
	)
	kb_card.add_child(kb_lbl)
	opt_body_vbox.add_child(kb_card)

	var r_lang: HBoxContainer = _make_setting_row("ui_grid", _tr("界面语言 / Language (中文 · EN)", "Language / 界面语言 (EN · 中文)"))
	var b_lang: Button = Button.new()
	b_lang.mouse_filter = Control.MOUSE_FILTER_PASS
	b_lang.text = "简体中文  ⇄  English" if save.lang == "zh" else "English  ⇄  简体中文"
	b_lang.pressed.connect(func() -> void:
		audio.play_named("coin", 1.05)
		save.lang = "en" if save.lang == "zh" else "zh"
		save.persist()
		refresh_language_and_assets()
		_refresh_options_contents()
	)
	r_lang.add_child(b_lang)

	var r_ch15: HBoxContainer = _make_setting_row("ui_grid", _tr("15章选关总览与章节卡片", "15-Chapter Stage Select Overview"))
	var b_ch15: Button = Button.new()
	b_ch15.mouse_filter = Control.MOUSE_FILTER_PASS
	b_ch15.text = _tr("❖ 查看 15 章选关", "❖ Open 15 Chapters")
	b_ch15.pressed.connect(func() -> void:
		audio.play_named("coin", 1.06)
		hall_view_mode = "chapters"
		if in_game:
			open_level_select_modal()
		else:
			open_level_select_from_title()
	)
	r_ch15.add_child(b_ch15)

	var r_cggal: HBoxContainer = _make_setting_row("ach_trophy", _tr("剧情插画与里程碑 CG 图鉴", "Milestone Story CG Gallery"))
	var b_cggal: Button = Button.new()
	b_cggal.mouse_filter = Control.MOUSE_FILTER_PASS
	b_cggal.text = _tr("▶ 查看 CG 图鉴", "▶ Open CG Gallery")
	b_cggal.pressed.connect(func() -> void:
		audio.play_named("coin", 1.06)
		options_tab = "lore"
		scroll_velocity_y = 0.0
		_apply_smooth_scroll("options", 0.0)
		_refresh_options_contents()
	)
	r_cggal.add_child(b_cggal)

	var r_full: HBoxContainer = _make_setting_row("ui_fullscreen", _tr("全屏显示切换 (电脑端 F11)", "Fullscreen Mode (PC F11)"))
	var b_full: Button = Button.new()
	b_full.mouse_filter = Control.MOUSE_FILTER_PASS
	b_full.text = _tr("切换全屏 / 窗口", "Toggle Fullscreen")
	b_full.pressed.connect(func() -> void:
		audio.play_named("block", 1.05)
		request_toggle_fullscreen.emit()
	)
	r_full.add_child(b_full)

	var r_bgm: HBoxContainer = _make_setting_row("ach_trophy", _tr("背景音乐 (BGM)", "Background Music (BGM)"))
	var b_bgm: Button = Button.new()
	b_bgm.mouse_filter = Control.MOUSE_FILTER_PASS
	b_bgm.text = _tr("开启" if save.bgm_on else "静音", "ON" if save.bgm_on else "MUTE")
	b_bgm.pressed.connect(func() -> void:
		save.bgm_on = not save.bgm_on
		save.persist()
		_refresh_options_contents()
	)
	r_bgm.add_child(b_bgm)
	var sl_bgm: HSlider = HSlider.new()
	_register_slider(sl_bgm)
	sl_bgm.min_value = 0.0
	sl_bgm.max_value = 100.0
	sl_bgm.step = 1.0
	sl_bgm.value = roundf(save.bgm_vol * 100.0)
	var lbl_bv: Label = _make_slider_pct_label(int(sl_bgm.value))
	sl_bgm.value_changed.connect(func(v: float) -> void:
		save.bgm_vol = clampf(v / 100.0, 0.0, 1.0)
		lbl_bv.text = "%d%%" % int(v)
		save.persist()
	)
	r_bgm.add_child(sl_bgm)
	r_bgm.add_child(lbl_bv)

	var r_sfx: HBoxContainer = _make_setting_row("ui_audio", _tr("游戏音效 (SFX)", "Sound Effects (SFX)"))
	var b_sfx: Button = Button.new()
	b_sfx.mouse_filter = Control.MOUSE_FILTER_PASS
	b_sfx.text = _tr("开启" if save.sfx_on else "静音", "ON" if save.sfx_on else "MUTE")
	b_sfx.pressed.connect(func() -> void:
		save.sfx_on = not save.sfx_on
		save.persist()
		if save.sfx_on:
			audio.play_named("coin", 1.0)
		_refresh_options_contents()
	)
	r_sfx.add_child(b_sfx)
	var sl_sfx: HSlider = HSlider.new()
	_register_slider(sl_sfx)
	sl_sfx.min_value = 0.0
	sl_sfx.max_value = 100.0
	sl_sfx.step = 1.0
	sl_sfx.value = roundf(save.sfx_vol * 100.0)
	var lbl_sv: Label = _make_slider_pct_label(int(sl_sfx.value))
	sl_sfx.value_changed.connect(func(v: float) -> void:
		save.sfx_vol = clampf(v / 100.0, 0.0, 1.0)
		lbl_sv.text = "%d%%" % int(v)
		save.persist()
	)
	r_sfx.add_child(sl_sfx)
	r_sfx.add_child(lbl_sv)

	var r_pad: HBoxContainer = _make_setting_row("ui_btn_jump", _tr("虚拟按键显示模式", "Touch Gamepad Visibility"))
	var mode_names: Dictionary = {
		"auto": _tr("自动 (安卓显示/电脑隐藏)", "AUTO (Mobile On / PC Off)"),
		"always": _tr("常驻显示", "ALWAYS SHOW"),
		"hide": _tr("隐藏按键", "HIDDEN")
	}
	var b_pad: Button = Button.new()
	b_pad.mouse_filter = Control.MOUSE_FILTER_PASS
	b_pad.text = str(mode_names.get(save.pad_mode, "AUTO"))
	b_pad.pressed.connect(func() -> void:
		if save.pad_mode == "auto":
			save.pad_mode = "always"
		elif save.pad_mode == "always":
			save.pad_mode = "hide"
		else:
			save.pad_mode = "auto"
		save.persist()
		last_pad_sig = ""
		audio.play_named("block", 1.04)
		_refresh_options_contents()
	)
	r_pad.add_child(b_pad)

	var r_swap: HBoxContainer = _make_setting_row("ui_hand_swap", _tr("左右手按键布局互换", "Left/Right Hand Layout Swap"))
	var b_swap: Button = Button.new()
	b_swap.mouse_filter = Control.MOUSE_FILTER_PASS
	b_swap.text = _tr("已开启 (右方向/左动作)" if save.pad_swap else "默认 (左方向/右动作)", "SWAPPED" if save.pad_swap else "STANDARD")
	b_swap.pressed.connect(func() -> void:
		save.pad_swap = not save.pad_swap
		save.persist()
		last_pad_sig = ""
		audio.play_named("block", 1.04)
		_refresh_options_contents()
	)
	r_swap.add_child(b_swap)

	var r_sc: HBoxContainer = _make_setting_row("ui_padscale", _tr("触控按键尺寸缩放", "Gamepad Button Scale"))
	var sl_sc: HSlider = HSlider.new()
	_register_slider(sl_sc)
	sl_sc.min_value = 70.0
	sl_sc.max_value = 145.0
	sl_sc.step = 5.0
	sl_sc.value = roundf(save.pad_scale * 100.0)
	var lb_sc: Label = _make_slider_pct_label(int(sl_sc.value))
	sl_sc.value_changed.connect(func(v: float) -> void:
		save.pad_scale = clampf(v / 100.0, 0.70, 1.45)
		last_pad_sig = ""
		lb_sc.text = "%d%%" % int(v)
		save.persist()
	)
	r_sc.add_child(sl_sc)
	r_sc.add_child(lb_sc)

	var r_op: HBoxContainer = _make_setting_row("ui_opacity", _tr("触控按键不透明度", "Gamepad Opacity"))
	var sl_op: HSlider = HSlider.new()
	_register_slider(sl_op)
	sl_op.min_value = 25.0
	sl_op.max_value = 100.0
	sl_op.step = 5.0
	sl_op.value = roundf(save.pad_opacity * 100.0)
	var lb_op: Label = _make_slider_pct_label(int(sl_op.value))
	sl_op.value_changed.connect(func(v: float) -> void:
		save.pad_opacity = clampf(v / 100.0, 0.25, 1.0)
		lb_op.text = "%d%%" % int(v)
		save.persist()
	)
	r_op.add_child(sl_op)
	r_op.add_child(lb_op)

	var r_sn: HBoxContainer = _make_setting_row("ui_sensitivity", _tr("多指触控与下滑灵敏度", "Multi-Touch & Swipe Sensitivity"))
	var sl_sn: HSlider = HSlider.new()
	_register_slider(sl_sn)
	sl_sn.min_value = 50.0
	sl_sn.max_value = 150.0
	sl_sn.step = 5.0
	sl_sn.value = roundf(save.sensitivity * 100.0)
	var lb_sn: Label = _make_slider_pct_label(int(sl_sn.value))
	sl_sn.value_changed.connect(func(v: float) -> void:
		save.sensitivity = clampf(v / 100.0, 0.50, 1.50)
		lb_sn.text = "%d%%" % int(v)
		save.persist()
	)
	r_sn.add_child(sl_sn)
	r_sn.add_child(lb_sn)

	var r_rst: HBoxContainer = _make_setting_row("ui_skull", _tr("重置通关进度与存档 (保留操控与无障碍偏好)", "Reset Save Progress (Keeps Preferences)"))
	var b_rst: Button = Button.new()
	b_rst.mouse_filter = Control.MOUSE_FILTER_PASS
	b_rst.text = _tr("再次点击确认清空！" if reset_confirm_armed else "重置存档数据", "CLICK AGAIN TO CONFIRM!" if reset_confirm_armed else "Reset Save Data")
	if reset_confirm_armed:
		b_rst.add_theme_stylebox_override("normal", _make_flat_box(Color("#4c0519"), Color("#fb7185"), 2, 6, 10, 6))
	b_rst.pressed.connect(func() -> void:
		if not reset_confirm_armed:
			reset_confirm_armed = true
			audio.play_named("fake_buzz", 1.0)
			_refresh_options_contents()
		else:
			reset_confirm_armed = false
			save.reset_progress_keep_prefs()
			shop.reset_for_new_stage()
			audio.play_named("boom", 1.0)
			push_toast(_tr("存档已重置为第 001 关初始状态！", "Save progress reset to Stage 001!"), "ui_restart", "#fde047")
			close_all_modals(false)
			request_return_title.emit()
	)
	r_rst.add_child(b_rst)

# Master GDD 11.3: Dedicated Accessibility & Difficulty Assist Tab
func _populate_accessibility_tab() -> void:
	var r_cap: HBoxContainer = _make_setting_row("ui_audio", _tr("音频视觉声波字幕 (四态云/管道回声/三钟/日晷等图标替代)", "Audio-Visual Subtitles (Visual Icons for Puzzle Sounds)"))
	var b_cap: Button = Button.new()
	b_cap.mouse_filter = Control.MOUSE_FILTER_PASS
	b_cap.text = _tr("已开启 [OK]" if save.visual_captions_on else "关闭", "ON [OK]" if save.visual_captions_on else "OFF")
	b_cap.pressed.connect(func() -> void:
		save.visual_captions_on = not save.visual_captions_on
		if audio != null:
			audio.visual_subtitles_enabled = save.visual_captions_on
		var eb: Variant = _eng_get("event_bus", null)
		if eb != null and typeof(eb) == TYPE_OBJECT:
			(eb as Object).set("captions_enabled", save.visual_captions_on)
		if not save.visual_captions_on:
			active_subtitles.clear()
		save.persist()
		audio.play_named("mirror_ping", 1.0)
		_refresh_options_contents()
	)
	r_cap.add_child(b_cap)

	var r_cb: HBoxContainer = _make_setting_row("gem_blue", _tr("色盲形状/纹理编码辅助 (危险▲ / 承重◆ / 诱饵✕ / 信号◎)", "Colorblind Shape & Pattern Coding (▲Hazard / ◆Solid / ✕Bait)"))
	var b_cb: Button = Button.new()
	b_cb.mouse_filter = Control.MOUSE_FILTER_PASS
	b_cb.text = _tr("已开启 [OK]" if save.colorblind_mode else "关闭", "ON [OK]" if save.colorblind_mode else "OFF")
	b_cb.pressed.connect(func() -> void:
		save.colorblind_mode = not save.colorblind_mode
		save.persist()
		last_hud_sig = ""
		audio.play_named("coin", 1.05)
		_refresh_options_contents()
	)
	r_cb.add_child(b_cb)

	var r_shk: HBoxContainer = _make_setting_row("ach_springstar", _tr("镜头抖动 / 屏幕震动强度调节", "Camera Shake Intensity"))
	var sl_shk: HSlider = HSlider.new()
	_register_slider(sl_shk)
	sl_shk.min_value = 0.0
	sl_shk.max_value = 100.0
	sl_shk.step = 5.0
	sl_shk.value = roundf(save.screen_shake_scale * 100.0)
	var lb_shk: Label = _make_slider_pct_label(int(sl_shk.value))
	sl_shk.value_changed.connect(func(v: float) -> void:
		save.screen_shake_scale = clampf(v / 100.0, 0.0, 1.0)
		lb_shk.text = "%d%%" % int(v)
		save.persist()
	)
	r_shk.add_child(sl_shk)
	r_shk.add_child(lb_shk)

	var r_fls: HBoxContainer = _make_setting_row("s3_sundial_orb", _tr("屏幕闪白 / 爆破闪光强度调节", "Screen Flash Intensity"))
	var sl_fls: HSlider = HSlider.new()
	_register_slider(sl_fls)
	sl_fls.min_value = 0.0
	sl_fls.max_value = 100.0
	sl_fls.step = 5.0
	sl_fls.value = roundf(save.screen_flash_scale * 100.0)
	var lb_fls: Label = _make_slider_pct_label(int(sl_fls.value))
	sl_fls.value_changed.connect(func(v: float) -> void:
		save.screen_flash_scale = clampf(v / 100.0, 0.0, 1.0)
		lb_fls.text = "%d%%" % int(v)
		save.persist()
	)
	r_fls.add_child(sl_fls)
	r_fls.add_child(lb_fls)

	var r_vib: HBoxContainer = _make_setting_row("icon_shield", _tr("手持设备触觉震动反馈", "Handheld Haptic Vibration"))
	var b_vib: Button = Button.new()
	b_vib.mouse_filter = Control.MOUSE_FILTER_PASS
	b_vib.text = _tr("开启" if save.vibrate_on else "关闭", "ON" if save.vibrate_on else "OFF")
	b_vib.pressed.connect(func() -> void:
		save.vibrate_on = not save.vibrate_on
		save.persist()
		_refresh_options_contents()
	)
	r_vib.add_child(b_vib)

	var r_ast: HBoxContainer = _make_setting_row("icon_wing", _tr("难度辅助模式 (放宽土狼时间/输入缓冲与Boss输出窗口，不改谜题)", "Difficulty Assist (Wider Coyote/Buffer & Boss Window, Keeps Puzzles)"))
	var b_ast: Button = Button.new()
	b_ast.mouse_filter = Control.MOUSE_FILTER_PASS
	b_ast.text = _tr("已开启 [OK]" if save.assist_mode else "关闭 (标准)", "ASSIST [OK]" if save.assist_mode else "STANDARD")
	b_ast.pressed.connect(func() -> void:
		save.assist_mode = not save.assist_mode
		_eng_set_if_has("assist_mode", save.assist_mode)
		save.persist()
		last_hud_sig = ""
		audio.play_named("shield_up", 1.05)
		_refresh_options_contents()
	)
	r_ast.add_child(b_ast)
	var r_jmp: HBoxContainer = _make_setting_row("ui_grid", _tr("换包/重装进度一键恢复", "Quick Progress Restore"))
	for tgt_lv in [8, 50, 80]:
		var b_ul: Button = Button.new()
		b_ul.mouse_filter = Control.MOUSE_FILTER_PASS
		b_ul.text = _tr("解锁%03d关" % tgt_lv, "LV.%03d" % tgt_lv)
		var cap_tgt: int = tgt_lv
		b_ul.pressed.connect(func() -> void:
			if save != null and save.has_method("unlock_up_to_stage"): save.unlock_up_to_stage(cap_tgt)
			audio.play_named("coin", 1.1)
			push_toast(_tr("已解锁至第 %03d 关！" % cap_tgt, "Unlocked LV.%03d!" % cap_tgt), "ui_grid", "#4ade80")
			_refresh_options_contents()
		)
		r_jmp.add_child(b_ul)

func _populate_shop_tab() -> void:
	var top_card: PanelContainer = PanelContainer.new()
	top_card.add_theme_stylebox_override("panel", _make_flat_box(Color("#091538"), Color("#fde047"), 1, 8, 12, 8))
	var top_hb: HBoxContainer = HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 10)
	var c_ic: TextureRect = TextureRect.new()
	c_ic.texture = _tex("ui_coin_hud")
	c_ic.custom_minimum_size = Vector2(24.0, 24.0)
	c_ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	c_ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	top_hb.add_child(c_ic)
	var coin_lb: Label = Label.new()
	coin_lb.text = "%d" % save.coins
	coin_lb.add_theme_font_size_override("font_size", 18)
	coin_lb.add_theme_color_override("font_color", Color("#fde047"))
	top_hb.add_child(coin_lb)
	var rule_lb: Label = Label.new()
	rule_lb.text = _tr("【一次性主动道具】购买后直接显示在局内左上角快捷栏！护盾/炸弹为单次触发消耗品；穿透(5秒无视一切障碍)、飞行(5秒自由飞行)等其余道具均为5秒计时一次性道具！", "[1-Use Active Items] Bought items appear on the top-left gameplay HUD! Shield/Bombs are 1-use event items; Phase, Flight & others are 5.0s timed 1-use items!")
	rule_lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rule_lb.custom_minimum_size = Vector2(120.0, 0.0)
	rule_lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rule_lb.add_theme_font_size_override("font_size", 12)
	rule_lb.add_theme_color_override("font_color", Color("#cbd5e1"))
	top_hb.add_child(rule_lb)
	top_card.add_child(top_hb)
	opt_body_vbox.add_child(top_card)

	if not shop.is_unlocked():
		var lock_box: PanelContainer = PanelContainer.new()
		lock_box.add_theme_stylebox_override("panel", _make_flat_box(Color("#1e1035"), Color("#c084fc"), 1, 10, 14, 14))
		var l_lbl: Label = Label.new()
		l_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l_lbl.text = _tr("◆ 通关第 050 关（第一幕终考）后解锁战术补给商城！", "◆ Clear Stage 050 to unlock the Tactical Consumable Shop!")
		l_lbl.add_theme_font_size_override("font_size", 15)
		l_lbl.add_theme_color_override("font_color", Color("#e9d5ff"))
		lock_box.add_child(l_lbl)
		opt_body_vbox.add_child(lock_box)
		return

	var p_cur: Dictionary = _eng_get("player", {})
	var can_use_now: bool = in_game and (not p_cur.is_empty()) and (not bool(p_cur.get("dead", false)))

	for it_var in shop.catalog:
		var it: Dictionary = it_var
		var iid: String = str(it.get("id", ""))
		var price: int = maxi(25, int(it.get("price", 80)))
		var stock: int = shop.get_stock(iid)
		var used_here: bool = (not shop.can_consume_now(iid, p_cur, in_game)) and ((iid == "aegis_shield" and bool(p_cur.get("shield", false))) or (shop.is_timed_item(iid) and shop.get_item_timer(iid) > 0.05))

		var row_pc: PanelContainer = PanelContainer.new()
		row_pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var shop_row_sb: StyleBox = _make_flat_box(Color("#081332"), Color("#4ade80") if used_here else Color("#1e3a8a"), 1, 8, 10, 8)
		shop_row_sb.content_margin_right = 14.0
		row_pc.add_theme_stylebox_override("panel", shop_row_sb)
		var hb: HBoxContainer = HBoxContainer.new()
		hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_theme_constant_override("separation", 8)

		var ic: TextureRect = TextureRect.new()
		ic.texture = _tex(str(it.get("icon", "ui_coin_hud")))
		ic.custom_minimum_size = Vector2(34.0, 34.0)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		hb.add_child(ic)

		var mid_vb: VBoxContainer = VBoxContainer.new()
		mid_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var nm_lb: Label = Label.new()
		var base_nm: String = str(it.get("enName" if save.lang == "en" else "zhName", iid))
		nm_lb.text = "%s   [%s: %d]" % [base_nm, _tr("库存", "Stock"), stock]
		nm_lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nm_lb.custom_minimum_size = Vector2(100.0, 0.0)
		nm_lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nm_lb.add_theme_font_size_override("font_size", 13)
		nm_lb.add_theme_color_override("font_color", Color("#4ade80") if stock > 0 else Color("#f8fafc"))
		mid_vb.add_child(nm_lb)

		var ds_lb: Label = Label.new()
		ds_lb.text = str(it.get("enDesc" if save.lang == "en" else "zhDesc", ""))
		ds_lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ds_lb.custom_minimum_size = Vector2(100.0, 0.0)
		ds_lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ds_lb.add_theme_font_size_override("font_size", 11)
		ds_lb.add_theme_color_override("font_color", Color("#94a3b8"))
		mid_vb.add_child(ds_lb)
		hb.add_child(mid_vb)

		var buy_btn: Button = Button.new()
		buy_btn.custom_minimum_size = Vector2(96.0, 32.0)
		buy_btn.add_theme_font_size_override("font_size", 12)
		buy_btn.text = _tr("购买+1 (%d)" % price, "BUY +1 (%d)" % price)
		buy_btn.disabled = save.coins < price
		buy_btn.focus_mode = Control.FOCUS_NONE
		buy_btn.pressed.connect(func() -> void:
			var b_res: Dictionary = shop.buy_one(iid)
			if bool(b_res.get("ok", false)):
				audio.play_named("coin", 1.08)
				_eng_set_if_has("hud_dirty", true)
				last_hud_sig = ""
				_refresh_options_contents()
				refresh_hud()
			else:
				audio.play_named("block", 0.95)
		)
		hb.add_child(buy_btn)

		var use_btn: Button = Button.new()
		use_btn.custom_minimum_size = Vector2(102.0, 32.0)
		use_btn.add_theme_font_size_override("font_size", 12)
		if used_here:
			use_btn.text = _tr("本局已用", "USED NOW")
			use_btn.disabled = true
		elif not can_use_now:
			use_btn.text = _tr("进关可用", "IN-STAGE")
			use_btn.disabled = true
		elif stock <= 0:
			use_btn.text = _tr("无库存", "0 STOCK")
			use_btn.disabled = true
		else:
			use_btn.text = _tr("本局用1个", "USE 1 NOW")
			use_btn.add_theme_stylebox_override("normal", _make_flat_box(Color("#064e3b"), Color("#4ade80"), 1, 6, 8, 4))
			use_btn.focus_mode = Control.FOCUS_NONE
			use_btn.pressed.connect(func() -> void:
				var cur_p2: Dictionary = _eng_get("player", {})
				var u_res: Dictionary = shop.consume_for_current_stage(iid, cur_p2, in_game)
				if bool(u_res.get("ok", false)):
					audio.play_named("shield_up", 1.08)
					_eng_set_if_has("hud_dirty", true)
					last_hud_sig = ""
					_refresh_options_contents()
					refresh_hud()
				else:
					audio.play_named("block", 0.95)
			)
		hb.add_child(use_btn)

		row_pc.add_child(hb)
		opt_body_vbox.add_child(row_pc)

func _populate_ach_tab() -> void:
	var ach_list: Array = meta.get("achievements", [])
	var unlocked_cnt: int = 0
	for a_var in ach_list:
		var a_d: Dictionary = a_var
		if bool(save.achievements.get(str(a_d.get("id", "")), false)):
			unlocked_cnt += 1

	var f_row: HBoxContainer = HBoxContainer.new()
	f_row.mouse_filter = Control.MOUSE_FILTER_PASS
	f_row.add_theme_constant_override("separation", 8)
	var sum_lb: Label = Label.new()
	var earned_bounty: int = 0
	var total_bounty: int = 0
	for ab_v in ach_list:
		var ab_d: Dictionary = ab_v
		var ab_id: String = str(ab_d.get("id", ""))
		var ab_rc: int = int(ab_d.get("rewardCoins", SaveManager.get_ach_reward_coins(ab_id)))
		total_bounty += ab_rc
		if bool(save.achievements.get(ab_id, false)):
			earned_bounty += ab_rc
	sum_lb.text = _tr("已解锁：%d / %d  ·  成就赏金：%d / %d 金币" % [unlocked_cnt, ach_list.size(), earned_bounty, total_bounty], "Unlocked: %d/%d · Bounty: %d/%dG" % [unlocked_cnt, ach_list.size(), earned_bounty, total_bounty])
	sum_lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sum_lb.custom_minimum_size = Vector2(120.0, 0.0)
	sum_lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sum_lb.add_theme_font_size_override("font_size", 13)
	sum_lb.add_theme_color_override("font_color", Color("#fde047"))
	sum_lb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	f_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	f_row.add_child(sum_lb)

	var cats: Array = [["all", "全部", "ALL"], ["prog", "主线", "PROGRESS"], ["star", "星级", "STARS"], ["troll", "反套路", "TROLL"]]
	for c_pair in cats:
		var cid: String = str(c_pair[0])
		var fb: Button = Button.new()
		fb.mouse_filter = Control.MOUSE_FILTER_PASS
		fb.add_theme_font_size_override("font_size", 12)
		fb.text = str(c_pair[2] if save.lang == "en" else c_pair[1])
		fb.pressed.connect(func() -> void:
			ach_filter = cid
			_apply_smooth_scroll("options", 0.0)
			_refresh_options_contents()
		)
		f_row.add_child(fb)
	opt_body_vbox.add_child(f_row)

	var avail_ach_w: float = _calc_scroll_target_width(opt_scroll_clip, options_panel)
	var ach_col_w: float = clampf((avail_ach_w - 24.0) * 0.5, 220.0, 460.0)
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.mouse_filter = Control.MOUSE_FILTER_PASS
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	opt_body_vbox.add_child(grid)

	for a_var in ach_list:
		var a: Dictionary = a_var
		var cat: String = str(a.get("cat", "prog"))
		if ach_filter != "all" and cat != ach_filter and not (ach_filter == "troll" and not (cat in ["prog", "star"])):
			continue
		var aid: String = str(a.get("id", ""))
		var got: bool = bool(save.achievements.get(aid, false))
		var card: PanelContainer = PanelContainer.new()
		card.custom_minimum_size = Vector2(maxf(200.0, ach_col_w - 8.0), 0.0)
		card.mouse_filter = Control.MOUSE_FILTER_PASS
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", _make_flat_box(Color("#0c183c") if got else Color("#070d22"), Color("#fde047") if got else Color("#1e293b"), 1, 8, 10, 8))
		var hb: HBoxContainer = HBoxContainer.new()
		hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.mouse_filter = Control.MOUSE_FILTER_PASS
		hb.add_theme_constant_override("separation", 8)
		var ic: TextureRect = TextureRect.new()
		ic.custom_minimum_size = Vector2(28.0, 28.0)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ic.texture = _tex(str(a.get("icon", "ach_trophy")))
		ic.modulate = Color.WHITE if got else Color(0.35, 0.4, 0.5, 0.65)
		hb.add_child(ic)
		var tvb: VBoxContainer = VBoxContainer.new()
		tvb.mouse_filter = Control.MOUSE_FILTER_PASS
		tvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var rc_card: int = int(a.get("rewardCoins", SaveManager.get_ach_reward_coins(aid)))
		var title_hb: HBoxContainer = HBoxContainer.new()
		title_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var tl: Label = Label.new()
		tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tl.custom_minimum_size = Vector2(80.0, 0.0)
		tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tl.text = str(a.get("enTitle" if save.lang == "en" else "zhTitle", aid))
		tl.add_theme_font_size_override("font_size", 13)
		tl.add_theme_color_override("font_color", Color("#fde047") if got else Color("#94a3b8"))
		title_hb.add_child(tl)
		var rl: Label = Label.new()
		rl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rl.text = _tr("已领 +%dG" % rc_card if got else "赏金 +%dG" % rc_card, "+%dG [OK]" % rc_card if got else "+%dG" % rc_card)
		rl.add_theme_font_size_override("font_size", 11)
		rl.add_theme_color_override("font_color", Color("#4ade80") if got else Color("#fbbf24"))
		title_hb.add_child(rl)
		tvb.add_child(title_hb)
		var dl: Label = Label.new()
		dl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		dl.custom_minimum_size = Vector2(80.0, 0.0)
		dl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.text = str(a.get("enDesc" if save.lang == "en" else "zhDesc", ""))
		dl.add_theme_font_size_override("font_size", 11)
		dl.add_theme_color_override("font_color", Color("#cbd5e1") if got else Color("#475569"))
		tvb.add_child(dl)
		hb.add_child(tvb)
		card.add_child(hb)
		grid.add_child(card)

func _populate_lore_tab() -> void:
	var c_row: HBoxContainer = HBoxContainer.new()
	c_row.mouse_filter = Control.MOUSE_FILTER_PASS
	c_row.add_theme_constant_override("separation", 6)
	var lore_tabs: Array = [
		["intro", "序章漫画 (6)", "PROLOGUE (6)"],
		["chapter", "章节 CG (8)", "CHAPTERS (8)"],
		["finale", "50关终章 (5)", "LV.50 FINALE (5)"],
		["true_finale", "100关根源 (7)", "LV.100 ROOT (7)"],
		["arcadia", "晴空终章 (9)", "S3 ARCADIA (9)"]
	]
	c_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for lt in lore_tabs:
		var lkey: String = str(lt[0])
		var b: Button = Button.new()
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.clip_text = true
		b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		b.add_theme_font_size_override("font_size", 12)
		b.text = str(lt[2] if save.lang == "en" else lt[1])
		var active_l: bool = (lore_cat == lkey)
		b.add_theme_stylebox_override("normal", _make_flat_box(Color("#1d2b64") if active_l else Color("#09112c"), Color("#00f5ff") if active_l else Color("#334155"), 2 if active_l else 1, 6, 6, 4))
		b.pressed.connect(func() -> void:
			lore_cat = lkey
			_apply_smooth_scroll("options", 0.0)
			_refresh_options_contents()
		)
		c_row.add_child(b)
	opt_body_vbox.add_child(c_row)

	var avail_vbox_w: float = _calc_scroll_target_width(opt_scroll_clip, options_panel)
	var col_w: float = clampf((avail_vbox_w - 64.0) * 0.5, 210.0, 380.0)
	var col_h: float = roundf(col_w * 9.0 / 16.0)

	var datasets: Dictionary = meta.get("loreDatasets", {})
	var items: Array = datasets.get(lore_cat, [])
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.mouse_filter = Control.MOUSE_FILTER_PASS
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	opt_body_vbox.add_child(grid)

	for idx in range(items.size()):
		var item: Dictionary = items[idx]
		var req_lv: int = int(item.get("reqLv", 0))
		var unlocked_cg: bool = (req_lv <= 0) or save.is_stage_cleared(req_lv) or bool(save.seen_cgs.get(str(item.get("id", "")), false))
		var card: PanelContainer = PanelContainer.new()
		card.mouse_filter = Control.MOUSE_FILTER_PASS
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", _make_flat_box(Color("#0a1436"), Color("#38bdf8") if unlocked_cg else Color("#1e293b"), 1, 8, 10, 8))
		var vb_i: VBoxContainer = VBoxContainer.new()
		vb_i.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb_i.mouse_filter = Control.MOUSE_FILTER_PASS
		vb_i.add_theme_constant_override("separation", 6)

		var thumb: TextureRect = TextureRect.new()
		thumb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		thumb.custom_minimum_size = Vector2(col_w, col_h)
		thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		thumb.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		thumb.texture = _tex(str(item.get("img", ""))) if unlocked_cg else _tex("ui_level_plate")
		if not unlocked_cg:
			thumb.modulate = Color(0.32, 0.36, 0.48, 0.8)
		vb_i.add_child(thumb)

		var ep_l: Label = Label.new()
		ep_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ep_l.custom_minimum_size = Vector2(100.0, 0.0)
		ep_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ep_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ep_l.text = str(item.get("enEp" if save.lang == "en" else "zhEp", "")) if unlocked_cg else (_tr("%s 通关第 %d 关解锁该 CG" % [_tr("[锁]", "[LOCK]"), req_lv], "%s Clear Stage %d to unlock CG" % [_tr("[锁]", "[LOCK]"), req_lv]))
		ep_l.add_theme_font_size_override("font_size", 13)
		ep_l.add_theme_color_override("font_color", Color("#fde047") if unlocked_cg else Color("#64748b"))
		vb_i.add_child(ep_l)

		if unlocked_cg:
			var view_b: Button = Button.new()
			view_b.mouse_filter = Control.MOUSE_FILTER_PASS
			view_b.text = _tr("全屏赏析画卷", "OPEN IN THEATER")
			var cap_idx: int = idx
			view_b.pressed.connect(func() -> void:
				audio.play_named("coin", 1.06)
				if lore_cat == "intro":
					open_cg_modal(items, 0, 0)
					cg_index = clampi(cap_idx, 0, maxi(0, cg_slides.size() - 1))
					_refresh_cg_slide()
				else:
					open_cg_modal([items[cap_idx]], 0, 0)
			)
			vb_i.add_child(view_b)
		card.add_child(vb_i)
		grid.add_child(card)

# --- 4C. DEATH TAUNT MODAL (With Non-Spoiling Observation Prompt on First Death!) ---
func _build_death_modal() -> void:
	death_panel = _center_card(640.0, 368.0, Color("#fb7185"))
	var vb: VBoxContainer = VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 8)
	death_panel.add_child(vb)

	death_banner_rect = TextureRect.new()
	death_banner_rect.custom_minimum_size = Vector2(260.0, 66.0)
	death_banner_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	death_banner_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	death_banner_rect.texture = _tex("death_taunt_banner")
	vb.add_child(death_banner_rect)

	death_cause_lbl = Label.new()
	death_cause_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	death_cause_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	death_cause_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	death_cause_lbl.custom_minimum_size = Vector2(360.0, 0.0)
	death_cause_lbl.add_theme_font_size_override("font_size", 16)
	death_cause_lbl.add_theme_color_override("font_color", Color("#fb7185"))
	vb.add_child(death_cause_lbl)

	death_taunt_lbl = Label.new()
	death_taunt_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	death_taunt_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	death_taunt_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	death_taunt_lbl.custom_minimum_size = Vector2(240.0, 44.0)
	death_taunt_lbl.add_theme_font_size_override("font_size", 14)
	death_taunt_lbl.add_theme_color_override("font_color", Color("#f1f5f9"))
	vb.add_child(death_taunt_lbl)

	death_obs_tip_lbl = Label.new()
	death_obs_tip_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	death_obs_tip_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	death_obs_tip_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	death_obs_tip_lbl.custom_minimum_size = Vector2(360.0, 0.0)
	death_obs_tip_lbl.max_lines_visible = 2
	death_obs_tip_lbl.add_theme_font_size_override("font_size", 12)
	death_obs_tip_lbl.add_theme_color_override("font_color", Color("#67e8f9"))
	vb.add_child(death_obs_tip_lbl)

	death_stat_lbl = Label.new()
	death_stat_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	death_stat_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	death_stat_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	death_stat_lbl.custom_minimum_size = Vector2(360.0, 0.0)
	death_stat_lbl.add_theme_font_size_override("font_size", 12)
	death_stat_lbl.add_theme_color_override("font_color", Color("#94a3b8"))
	vb.add_child(death_stat_lbl)

	var btn_row: HBoxContainer = HBoxContainer.new()
	btn_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 8)
	vb.add_child(btn_row)

	btn_death_retry = Button.new()
	btn_death_retry.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_death_retry.custom_minimum_size = Vector2(106.0, 38.0)
	btn_death_retry.clip_text = true
	btn_death_retry.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	btn_death_retry.add_theme_font_size_override("font_size", 13)
	btn_death_retry.add_theme_stylebox_override("normal", _make_flat_box(Color("#064e3b"), Color("#4ade80"), 2, 8, 8, 5))
	btn_death_retry.pressed.connect(func() -> void:
		audio.play_named("coin", 1.06)
		close_all_modals(true)
		request_retry_stage.emit()
	)
	btn_row.add_child(btn_death_retry)

	btn_death_hint = Button.new()
	btn_death_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_death_hint.custom_minimum_size = Vector2(114.0, 38.0)
	btn_death_hint.clip_text = true
	btn_death_hint.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	btn_death_hint.add_theme_font_size_override("font_size", 13)
	btn_death_hint.pressed.connect(func() -> void:
		_on_hud_hint_pressed()
	)
	btn_row.add_child(btn_death_hint)

	btn_death_fresh = Button.new()
	btn_death_fresh.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_death_fresh.custom_minimum_size = Vector2(104.0, 38.0)
	btn_death_fresh.clip_text = true
	btn_death_fresh.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	btn_death_fresh.add_theme_font_size_override("font_size", 13)
	btn_death_fresh.text = _tr("↺ 起点重开", "↺ FROM START")
	btn_death_fresh.pressed.connect(func() -> void:
		audio.play_named("block", 1.06)
		close_all_modals(true)
		request_fresh_restart.emit()
	)
	btn_row.add_child(btn_death_fresh)

	btn_death_hall = Button.new()
	btn_death_hall.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_death_hall.custom_minimum_size = Vector2(96.0, 38.0)
	btn_death_hall.clip_text = true
	btn_death_hall.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	btn_death_hall.add_theme_font_size_override("font_size", 13)
	btn_death_hall.pressed.connect(func() -> void:
		audio.play_named("block", 1.04)
		open_level_select_modal()
	)
	btn_row.add_child(btn_death_hall)

# --- 4D. 3-TIER PROGRESSIVE HINT & BLUEPRINT MODAL (Light -> Medium -> Full ①②③④⑤) ---
func _build_hint_modal() -> void:
	hint_panel = _center_card(842.0, 492.0, Color("#fde047"))
	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 5)
	hint_panel.add_child(vb)

	var hdr: HBoxContainer = HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8)
	vb.add_child(hdr)

	var masc: TextureRect = TextureRect.new()
	masc.custom_minimum_size = Vector2(28.0, 28.0)
	masc.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	masc.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	masc.texture = _tex("troll_mascot")
	hdr.add_child(masc)

	hint_title_lbl = Label.new()
	hint_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_title_lbl.max_lines_visible = 2
	hint_title_lbl.clip_text = false
	hint_title_lbl.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	hint_title_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint_title_lbl.add_theme_constant_override("line_spacing", -1)
	hint_title_lbl.add_theme_font_size_override("font_size", 14)
	hint_title_lbl.add_theme_color_override("font_color", Color("#fde047"))
	hdr.add_child(hint_title_lbl)

	btn_hint_xray = Button.new()
	btn_hint_xray.custom_minimum_size = Vector2(132.0, 30.0)
	btn_hint_xray.add_theme_font_size_override("font_size", 12)
	btn_hint_xray.pressed.connect(func() -> void:
		var next_x: bool = not bool(_eng_get("xray_level", false))
		_eng_set_if_has("xray_level", next_x)
		if next_x:
			_record_hint_tier_usage(HintBlueprintView.TIER_FULL)
		audio.play_named("coin", 1.1)
		_refresh_hint_contents()
	)
	hdr.add_child(btn_hint_xray)

	var close_hb: Button = _make_icon_slot_button("ui_btn_x", 34.0, Color("#fb7185"))
	close_hb.pressed.connect(func() -> void:
		audio.play_ui_sfx("block", 0.96)
		dismiss_active_modal()
	)
	hdr.add_child(close_hb)

	# 3-Tier Progressive Hint Selector Row (Light -> Medium -> Full)
	var tier_row: HBoxContainer = HBoxContainer.new()
	tier_row.add_theme_constant_override("separation", 8)
	vb.add_child(tier_row)

	hint_tier_btns.clear()
	for t_id in [HintBlueprintView.TIER_LIGHT, HintBlueprintView.TIER_MEDIUM, HintBlueprintView.TIER_FULL]:
		var tb: Button = Button.new()
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.custom_minimum_size = Vector2(0.0, 32.0)
		tb.clip_text = true
		tb.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		tb.add_theme_font_size_override("font_size", 13)
		var cap_tid: int = t_id
		tb.pressed.connect(func() -> void:
			audio.play_named("hint_popup", 0.96 + float(cap_tid) * 0.06)
			hint_blueprint.set_tier(cap_tid, _cur_lv_id())
			_record_hint_tier_usage(cap_tid)
			_apply_smooth_scroll("hint", 0.0)
			_refresh_hint_contents()
		)
		tier_row.add_child(tb)
		hint_tier_btns[t_id] = tb

	hint_medal_note_lbl = Label.new()
	hint_medal_note_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint_medal_note_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_medal_note_lbl.custom_minimum_size = Vector2(360.0, 0.0)
	hint_medal_note_lbl.max_lines_visible = 2
	hint_medal_note_lbl.add_theme_font_size_override("font_size", 11)
	hint_medal_note_lbl.add_theme_color_override("font_color", Color("#94a3b8"))
	vb.add_child(hint_medal_note_lbl)

	var mid_hb: HBoxContainer = HBoxContainer.new()
	mid_hb.add_theme_constant_override("separation", 10)
	vb.add_child(mid_hb)

	hint_blueprint = HintBlueprintView.new()
	hint_blueprint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint_blueprint.setup(textures, font_main)
	mid_hb.add_child(hint_blueprint)

	hint_illust_rect = TextureRect.new()
	hint_illust_rect.custom_minimum_size = Vector2(176.0, 132.0)
	hint_illust_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hint_illust_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mid_hb.add_child(hint_illust_rect)

	hint_quote_lbl = Label.new()
	hint_quote_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint_quote_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_quote_lbl.custom_minimum_size = Vector2(360.0, 0.0)
	hint_quote_lbl.max_lines_visible = 2
	hint_quote_lbl.add_theme_font_size_override("font_size", 12)
	hint_quote_lbl.add_theme_color_override("font_color", Color("#67e8f9"))
	vb.add_child(hint_quote_lbl)

	hint_scroll_clip = Control.new()
	hint_scroll_clip.clip_contents = true
	hint_scroll_clip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint_scroll_clip.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hint_scroll_clip.mouse_filter = Control.MOUSE_FILTER_PASS
	hint_scroll_clip.resized.connect(func() -> void:
		_sync_hint_vbox_layout()
	)
	hint_scroll_clip.draw.connect(func() -> void:
		_draw_custom_scrollbar(hint_scroll_clip, hint_steps_vbox, hint_scroll_y, Color("#fde047"))
	)
	vb.add_child(hint_scroll_clip)

	hint_steps_vbox = VBoxContainer.new()
	hint_steps_vbox.position = Vector2.ZERO
	hint_steps_vbox.size = Vector2(786.0, 128.0)
	hint_steps_vbox.mouse_filter = Control.MOUSE_FILTER_PASS
	hint_steps_vbox.add_theme_constant_override("separation", 5)
	hint_scroll_clip.add_child(hint_steps_vbox)

	btn_hint_resume = Button.new()
	btn_hint_resume.custom_minimum_size = Vector2(230.0, 34.0)
	btn_hint_resume.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn_hint_resume.add_theme_stylebox_override("normal", _make_flat_box(Color("#064e3b"), Color("#4ade80"), 2, 8, 16, 5))
	btn_hint_resume.pressed.connect(func() -> void:
		audio.play_named("coin", 1.08)
		var p: Dictionary = _player_dict()
		var was_dead: bool = (not p.is_empty()) and bool(p.get("dead", false))
		close_all_modals(true)
		if was_dead:
			request_retry_stage.emit()
	)
	vb.add_child(btn_hint_resume)

func _record_hint_tier_usage(tier: int) -> void:
	max_hint_tier_this_attempt = maxi(max_hint_tier_this_attempt, tier)
	if tier >= HintBlueprintView.TIER_FULL:
		hint_blueprint.mark_full_hint_used(_cur_lv_id())
	_eng_set_if_has("hints_used_tier", max_hint_tier_this_attempt)
	_eng_set_if_has("used_full_hint", max_hint_tier_this_attempt >= HintBlueprintView.TIER_FULL)
	_eng_call("set_hint_tier_used", [max_hint_tier_this_attempt])

func _sync_hint_vbox_layout() -> void:
	_sync_scroll_vbox_geometry(hint_scroll_clip, hint_steps_vbox, hint_panel, "hint", true)

func _refresh_hint_contents() -> void:
	var lv: Dictionary = _cur_lv_data()
	var lv_id: int = _cur_lv_id()
	var nm: String = str(lv.get("nameEn" if save.lang == "en" else "name", ""))
	var hint_suffix: String = _tr("三级渐进提示系统", "3-TIER HINTS" if nm.length() > 32 else "3-TIER PROGRESSIVE HINTS")
	var full_htitle: String = "LV.%03d · %s — %s" % [lv_id, nm, hint_suffix]
	hint_title_lbl.text = full_htitle
	var h_fsz: int = 14 if save.lang == "en" else 15
	if font_main != null:
		var hp_w: float = hint_panel.size.x if (hint_panel != null and hint_panel.size.x > 300.0) else 880.0
		var htitle_avail_w: float = maxf(260.0, hp_w - 84.0 - 220.0)
		if font_main.get_string_size(full_htitle, HORIZONTAL_ALIGNMENT_LEFT, -1, h_fsz).x > htitle_avail_w:
			h_fsz = 13
		if _count_wrapped_lines(full_htitle, h_fsz, htitle_avail_w) > 2:
			h_fsz = 12
	hint_title_lbl.add_theme_font_size_override("font_size", h_fsz)

	var xray_on: bool = bool(_eng_get("xray_level", false))
	btn_hint_xray.text = _tr("X-Ray 透视 [OK]" if xray_on else "开启 X-Ray 透视", "X-RAY: ON [OK]" if xray_on else "ENABLE X-RAY")

	var cur_t: int = hint_blueprint.get_tier()
	(hint_tier_btns[1] as Button).text = _tr("① 轻提示 · 观察线索 (不剧透)", "① LIGHT · Observe Clues")
	(hint_tier_btns[2] as Button).text = _tr("② 中提示 · 隐藏规则解析", "② MEDIUM · Hidden Rules")
	(hint_tier_btns[3] as Button).text = _tr("③ 完整提示 · 分步路线 ①②③", "③ FULL · Route ①②③④⑤")

	var t_cols: Dictionary = { 1: Color("#67e8f9"), 2: Color("#c084fc"), 3: Color("#fde047") }
	for tid in [1, 2, 3]:
		var tb: Button = hint_tier_btns[tid]
		var on_t: bool = (tid == cur_t)
		var tc: Color = t_cols[tid]
		tb.add_theme_stylebox_override("normal", _make_flat_box(Color("#182558") if on_t else Color("#09112c"), tc if on_t else Color("#334155"), 2 if on_t else 1, 7, 8, 4))

	var used_full: bool = hint_blueprint.has_used_full_hint(lv_id)
	hint_medal_note_lbl.text = _tr(
		"提示说明：轻提示不影响银章评定；主动展开【③完整提示】本局已记录为使用完整提示（不影响通关与解锁章节，仅影响本局银/金章挑战）" if used_full else "提示说明：轻提示指明观察对象不剧透且保留银章资格；需要时可随时主动展开中提示或完整路线 ①②③④⑤（绝不阻碍通关与解锁）",
		"Full Hint active for this run (never blocks clear/unlock; affects Silver/Gold challenge medal)." if used_full else "Light Hint keeps Silver Medal eligibility; expand Medium or Full Route ①②③④⑤ anytime without blocking clear/unlock."
	)

	hint_blueprint.set_lang(save.lang)
	var hpack: Dictionary = hint_blueprint.get_progressive_hints(save.lang)
	var p_tags: Array = hpack.get("pitfall_tags", [])
	var tag_prefix: String = ("[" + " / ".join(p_tags) + "]  ") if not p_tags.is_empty() else ""
	var sub_disp: String = str(lv.get("subtitleEn", "")).strip_edges() if save.lang == "en" else str(lv.get("subtitle", "")).strip_edges()
	if sub_disp == "" and save.lang == "en":
		sub_disp = str(lv.get("nameEn", "")).strip_edges()
	hint_quote_lbl.text = "◈ " + tag_prefix + sub_disp

	var ill_key: String = str(lv.get("hintIllust", ""))
	if ill_key != "" and textures.has(ill_key) and cur_t >= HintBlueprintView.TIER_MEDIUM:
		hint_illust_rect.texture = _tex(ill_key)
		hint_illust_rect.visible = true
	else:
		hint_illust_rect.visible = false

	for ch in hint_steps_vbox.get_children():
		hint_steps_vbox.remove_child(ch)
		ch.queue_free()

	var l_lbl: Label = Label.new()
	l_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l_lbl.text = _tr("【轻提示 · 观察焦点】", "[LIGHT · OBSERVATION] ") + str(hpack.get("light", ""))
	l_lbl.add_theme_font_size_override("font_size", 13)
	l_lbl.add_theme_color_override("font_color", Color("#67e8f9"))
	hint_steps_vbox.add_child(l_lbl)

	if cur_t >= HintBlueprintView.TIER_MEDIUM:
		var m_lbl: Label = Label.new()
		m_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		m_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		m_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		m_lbl.text = _tr("【中提示 · 规则机制】", "[MEDIUM · HIDDEN RULE] ") + str(hpack.get("medium", ""))
		m_lbl.add_theme_font_size_override("font_size", 13)
		m_lbl.add_theme_color_override("font_color", Color("#e9d5ff"))
		hint_steps_vbox.add_child(m_lbl)

	if cur_t >= HintBlueprintView.TIER_FULL:
		var steps: Array = hpack.get("full", [])
		for i in range(steps.size()):
			var slb: Label = Label.new()
			slb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			slb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			slb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			slb.text = str(steps[i])
			slb.add_theme_font_size_override("font_size", 13)
			slb.add_theme_color_override("font_color", Color("#fef08a"))
			hint_steps_vbox.add_child(slb)

	btn_hint_resume.text = _tr("继续挑战 (可左右拖拽上方蓝图平移查看)", "CONTINUE CHALLENGE (Drag Blueprint to Pan)")
	call_deferred("_sync_hint_vbox_layout")

func _make_tex_btn_style(tex_key: String, mod_col: Color = Color.WHITE) -> StyleBox:
	var t: Texture2D = _tex(tex_key)
	if t == null:
		return _make_flat_box(Color("#091938"), Color("#38bdf8"), 2, 8, 12, 6)
	var sb: StyleBoxTexture = StyleBoxTexture.new()
	sb.texture = t
	sb.texture_margin_left = 34.0
	sb.texture_margin_right = 34.0
	sb.texture_margin_top = 16.0
	sb.texture_margin_bottom = 16.0
	sb.content_margin_left = 14.0
	sb.content_margin_right = 14.0
	sb.content_margin_top = 6.0
	sb.content_margin_bottom = 6.0
	sb.modulate_color = mod_col
	return sb

# --- 4E. ILLUSTRATED PIXEL-ART STAGE CLEAR VICTORY PLAQUE + ANIMATED 5-STAR SHOWCASE ---
func _build_clear_modal() -> void:
	clear_panel = PanelContainer.new()
	clear_panel.anchor_left = 0.5
	clear_panel.anchor_right = 0.5
	clear_panel.anchor_top = 0.5
	clear_panel.anchor_bottom = 0.5
	clear_panel.offset_left = -332.0
	clear_panel.offset_right = 332.0
	clear_panel.offset_top = -206.0
	clear_panel.offset_bottom = 206.0
	var empty_sb: StyleBoxEmpty = StyleBoxEmpty.new()
	clear_panel.add_theme_stylebox_override("panel", empty_sb)
	clear_panel.visible = false
	modal_backdrop.add_child(clear_panel)

	var root_c: Control = Control.new()
	clear_root_c = root_c
	root_c.custom_minimum_size = Vector2(656.0, 404.0)
	root_c.mouse_filter = Control.MOUSE_FILTER_PASS
	clear_panel.add_child(root_c)

	var plaque_bg: TextureRect = TextureRect.new()
	plaque_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	plaque_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	plaque_bg.stretch_mode = TextureRect.STRETCH_SCALE
	plaque_bg.texture = _tex("ui_clear_plaque")
	plaque_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_c.add_child(plaque_bg)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.anchor_left = 0.0
	vb.anchor_right = 1.0
	vb.anchor_top = 0.0
	vb.anchor_bottom = 1.0
	vb.offset_left = 56.0
	vb.offset_right = -56.0
	vb.offset_top = 98.0
	vb.offset_bottom = -38.0
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 5)
	root_c.add_child(vb)

	clear_title_lbl = Label.new()
	clear_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clear_title_lbl.clip_text = true
	clear_title_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	clear_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	clear_title_lbl.add_theme_font_size_override("font_size", 24)
	clear_title_lbl.add_theme_color_override("font_color", Color("#fef08a"))
	clear_title_lbl.add_theme_color_override("font_outline_color", Color("#020617"))
	clear_title_lbl.add_theme_constant_override("outline_size", 5)
	vb.add_child(clear_title_lbl)

	clear_sub_lbl = Label.new()
	clear_sub_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clear_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	clear_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	clear_sub_lbl.custom_minimum_size = Vector2(360.0, 0.0)
	clear_sub_lbl.max_lines_visible = 2
	clear_sub_lbl.add_theme_font_size_override("font_size", 14)
	clear_sub_lbl.add_theme_color_override("font_color", Color("#a5f3fc"))
	clear_sub_lbl.add_theme_color_override("font_outline_color", Color("#020617"))
	clear_sub_lbl.add_theme_constant_override("outline_size", 3)
	vb.add_child(clear_sub_lbl)

	clear_stars_box = HBoxContainer.new()
	clear_stars_box.visible = false
	vb.add_child(clear_stars_box)

	# Animated 5-Star Pop-In + 4-Tier Stage Medal Showcase Canvas
	clear_medals_canvas = Control.new()
	clear_medals_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clear_medals_canvas.custom_minimum_size = Vector2(360.0, 96.0)
	clear_medals_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clear_medals_canvas.draw.connect(_draw_clear_animated_stars)
	vb.add_child(clear_medals_canvas)

	clear_stats_lbl = Label.new()
	clear_stats_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clear_stats_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	clear_stats_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	clear_stats_lbl.custom_minimum_size = Vector2(360.0, 0.0)
	clear_stats_lbl.add_theme_font_size_override("font_size", 13)
	clear_stats_lbl.add_theme_color_override("font_color", Color("#fde047"))
	clear_stats_lbl.add_theme_color_override("font_outline_color", Color("#020617"))
	clear_stats_lbl.add_theme_constant_override("outline_size", 3)
	vb.add_child(clear_stats_lbl)

	var brow: HBoxContainer = HBoxContainer.new()
	brow.alignment = BoxContainer.ALIGNMENT_CENTER
	brow.add_theme_constant_override("separation", 12)
	vb.add_child(brow)

	var sub_norm: StyleBox = _make_tex_btn_style("ui_clear_btn_sub", Color.WHITE)
	var sub_hov: StyleBox = _make_tex_btn_style("ui_clear_btn_sub", Color(1.18, 1.18, 1.22, 1.0))
	var nxt_norm: StyleBox = _make_tex_btn_style("ui_clear_btn_next", Color.WHITE)
	var nxt_hov: StyleBox = _make_tex_btn_style("ui_clear_btn_next", Color(1.18, 1.22, 1.12, 1.0))

	btn_clear_replay = Button.new()
	btn_clear_replay.custom_minimum_size = Vector2(124.0, 44.0)
	btn_clear_replay.add_theme_stylebox_override("normal", sub_norm)
	btn_clear_replay.add_theme_stylebox_override("hover", sub_hov)
	btn_clear_replay.add_theme_stylebox_override("pressed", sub_hov)
	btn_clear_replay.add_theme_color_override("font_color", Color("#e0f2fe"))
	btn_clear_replay.add_theme_color_override("font_outline_color", Color("#020617"))
	btn_clear_replay.add_theme_constant_override("outline_size", 3)
	btn_clear_replay.pressed.connect(func() -> void:
		audio.play_named("block", 1.05)
		close_all_modals(false)
		request_start_stage.emit(_cur_lv_id())
	)
	brow.add_child(btn_clear_replay)

	btn_clear_hall = Button.new()
	btn_clear_hall.custom_minimum_size = Vector2(124.0, 44.0)
	btn_clear_hall.add_theme_stylebox_override("normal", sub_norm)
	btn_clear_hall.add_theme_stylebox_override("hover", sub_hov)
	btn_clear_hall.add_theme_stylebox_override("pressed", sub_hov)
	btn_clear_hall.add_theme_color_override("font_color", Color("#e0f2fe"))
	btn_clear_hall.add_theme_color_override("font_outline_color", Color("#020617"))
	btn_clear_hall.add_theme_constant_override("outline_size", 3)
	btn_clear_hall.pressed.connect(func() -> void:
		audio.play_named("block", 1.05)
		open_level_select_modal()
	)
	brow.add_child(btn_clear_hall)

	btn_clear_next = Button.new()
	btn_clear_next.custom_minimum_size = Vector2(192.0, 44.0)
	btn_clear_next.add_theme_stylebox_override("normal", nxt_norm)
	btn_clear_next.add_theme_stylebox_override("hover", nxt_hov)
	btn_clear_next.add_theme_stylebox_override("pressed", nxt_hov)
	btn_clear_next.add_theme_color_override("font_color", Color("#fef9c3"))
	btn_clear_next.add_theme_color_override("font_outline_color", Color("#022c22"))
	btn_clear_next.add_theme_constant_override("outline_size", 4)
	btn_clear_next.pressed.connect(func() -> void: _on_clear_primary_action())
	brow.add_child(btn_clear_next)

func _draw_clear_animated_stars() -> void:
	var w: float = maxf(360.0, clear_medals_canvas.size.x)
	var h: float = maxf(92.0, clear_medals_canvas.size.y)
	var cy: float = 32.0
	var spacing: float = 70.0
	var start_x: float = w * 0.5 - spacing * 2.0
	var tex_gold: Texture2D = _tex("star_gold")
	var tex_empty: Texture2D = _tex("star_empty")

	for i in range(5):
		var cx: float = start_x + float(i) * spacing
		var center: Vector2 = Vector2(cx, cy)
		var base_sz: float = 48.0
		# 1) Always draw recessed crystal socket underneath
		if tex_empty != null:
			clear_medals_canvas.draw_texture_rect(tex_empty, Rect2(cx - base_sz * 0.5, cy - base_sz * 0.5, base_sz, base_sz), false, Color(1.0, 1.0, 1.0, 0.88))

		if i >= clear_earned_stars:
			continue

		var delay: float = 0.12 + float(i) * 0.15
		var elapsed: float = clear_medal_anim_t - delay
		if elapsed <= 0.0:
			continue

		# Elastic overshoot bounce curve: 0 -> 1.42 -> 0.94 -> 1.0 + gentle float
		var pop_p: float = clampf(elapsed / 0.34, 0.0, 1.0)
		var sc: float = 1.0
		var rot: float = 0.0
		if pop_p < 0.55:
			var k0: float = pop_p / 0.55
			sc = lerpf(0.15, 1.42, sin(k0 * PI * 0.5))
			rot = lerpf(-0.42, 0.08, k0)
		elif pop_p < 0.82:
			var k1: float = (pop_p - 0.55) / 0.27
			sc = lerpf(1.42, 0.94, k1)
			rot = lerpf(0.08, -0.03, k1)
		else:
			var k2: float = (pop_p - 0.82) / 0.18
			sc = lerpf(0.94, 1.0, k2)
			rot = lerpf(-0.03, 0.0, k2)
		var idle_pulse: float = 1.0 + sin(clear_medal_anim_t * 3.8 - float(i) * 0.55) * 0.045 if elapsed > 0.36 else 1.0
		var final_sz: float = base_sz * sc * idle_pulse

		# Expanding golden shockwave ring & 8 flying star-sparks during pop-in!
		if elapsed < 0.52:
			var rp: float = elapsed / 0.52
			var ring_r: float = lerpf(14.0, 48.0, rp)
			_ui_safe_ring(clear_medals_canvas, center, ring_r, Color(1.0, 0.92, 0.38, (1.0 - rp) * 0.85), 2.4)
			for sp_i in range(8):
				var ang: float = float(sp_i) * TAU / 8.0 + float(i) * 0.35
				var dist: float = lerpf(10.0, 44.0, sin(rp * PI * 0.5))
				var sp_pt: Vector2 = center + Vector2(cos(ang), sin(ang)) * dist
				var sp_r: float = (1.0 - rp) * 3.4
				clear_medals_canvas.draw_circle(sp_pt, sp_r, Color(1.0, 0.96, 0.62, 1.0 - rp))

		# Ambient warm golden aura behind earned star
		var shimmer: float = 0.18 + 0.10 * maxf(0.0, sin(clear_medal_anim_t * 3.2 - float(i) * 0.65))
		clear_medals_canvas.draw_circle(center, final_sz * 0.54, Color(1.0, 0.84, 0.22, shimmer))

		if tex_gold != null:
			clear_medals_canvas.draw_set_transform(center, rot, Vector2.ONE)
			clear_medals_canvas.draw_texture_rect(tex_gold, Rect2(-final_sz * 0.5, -final_sz * 0.5, final_sz, final_sz), false, Color(1.06, 1.04, 0.98, 1.0))
			clear_medals_canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 4-Tier Stage Medals Row (Copper / Silver / Gold / Anti-Troll) rendered crisply via _draw_medal_pip!
	var medal_defs: Array = [
		["copper", _tr("铜章", "COPPER"), Color("#fb923c")],
		["silver", _tr("银章", "SILVER"), Color("#e2e8f0")],
		["gold", _tr("金章", "GOLD"), Color("#fde047")],
		["anti_troll", _tr("反套路", "ANTI-TROLL"), Color("#00f5ff")]
	]
	var medal_y: float = h - 15.0
	var slot_w: float = minf(114.0, (w - 30.0) / 4.0)
	var slot_gap: float = 8.0
	var row_w: float = slot_w * 4.0 + slot_gap * 3.0
	var mx0: float = (w - row_w) * 0.5
	for mi in range(medal_defs.size()):
		var mdef: Array = medal_defs[mi]
		var mkey: String = str(mdef[0])
		var mlbl: String = str(mdef[1])
		var mcol: Color = mdef[2]
		var got_m: bool = bool(clear_medals_data.get(mkey, mkey == "copper"))
		var sx_m: float = mx0 + float(mi) * (slot_w + slot_gap)
		var pill_r: Rect2 = Rect2(sx_m, medal_y - 11.0, slot_w, 22.0)
		clear_medals_canvas.draw_rect(pill_r, Color(0.03, 0.07, 0.20, 0.86 if got_m else 0.52), true)
		clear_medals_canvas.draw_rect(pill_r, Color(mcol.r, mcol.g, mcol.b, 0.85) if got_m else Color(0.28, 0.36, 0.48, 0.45), false, 1.2)
		_draw_medal_pip(clear_medals_canvas, Vector2(sx_m + 13.0, medal_y), 7.0, mkey, got_m)
		if font_main != null:
			var tx_col: Color = mcol if got_m else Color(0.45, 0.52, 0.64, 0.72)
			clear_medals_canvas.draw_string(font_main, Vector2(sx_m + 24.0, medal_y + 4.0), mlbl, HORIZONTAL_ALIGNMENT_CENTER, maxf(40.0, slot_w - 28.0), 10 if save.lang == "en" else 11, tx_col)

func _on_clear_primary_action() -> void:
	var cur_lv: int = _cur_lv_id()
	var cgs_map: Dictionary = meta.get("milestoneCgs", {})
	if cgs_map.has(str(cur_lv)):
		var slides: Array = cgs_map[str(cur_lv)]
		if not slides.is_empty():
			audio.play_named("coin", 1.12)
			open_cg_modal(slides, cur_lv)
			return
	if cur_lv < 150:
		audio.play_named("coin", 1.1)
		close_all_modals(false)
		request_start_stage.emit(cur_lv + 1)
	else:
		open_level_select_modal()

# --- 4F. SKIPPABLE CG STORY THEATER MODAL (Master GDD 8.2: Skip Still Unlocks Gallery!) ---
func _build_cg_modal() -> void:
	cg_panel = _center_card(908.0, 524.0, Color("#fde047"))
	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 5)
	cg_panel.add_child(vb)

	var top_hb: HBoxContainer = HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 8)
	cg_badge_lbl = Label.new()
	cg_badge_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cg_badge_lbl.add_theme_font_size_override("font_size", 12)
	cg_badge_lbl.add_theme_color_override("font_color", Color("#fde047"))
	top_hb.add_child(cg_badge_lbl)

	cg_ep_lbl = Label.new()
	cg_ep_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cg_ep_lbl.custom_minimum_size = Vector2(200.0, 28.0)
	cg_ep_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cg_ep_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cg_ep_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cg_ep_lbl.max_lines_visible = 2
	cg_ep_lbl.clip_text = false
	cg_ep_lbl.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	cg_ep_lbl.add_theme_font_size_override("font_size", 14)
	cg_ep_lbl.add_theme_color_override("font_color", Color("#ecfeff"))
	top_hb.add_child(cg_ep_lbl)

	cg_page_lbl = Label.new()
	cg_page_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cg_page_lbl.add_theme_font_size_override("font_size", 13)
	cg_page_lbl.add_theme_color_override("font_color", Color("#67e8f9"))
	top_hb.add_child(cg_page_lbl)

	btn_cg_skip = Button.new()
	btn_cg_skip.custom_minimum_size = Vector2(132.0, 28.0)
	btn_cg_skip.add_theme_font_size_override("font_size", 12)
	btn_cg_skip.pressed.connect(_on_skip_cg_pressed)
	top_hb.add_child(btn_cg_skip)
	vb.add_child(top_hb)

	var art_frame: PanelContainer = PanelContainer.new()
	art_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	art_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var art_sb: StyleBoxFlat = StyleBoxFlat.new()
	art_sb.bg_color = Color("#020617")
	art_sb.border_color = Color("#38bdf8")
	art_sb.set_border_width_all(2)
	art_sb.set_corner_radius_all(6)
	art_sb.content_margin_left = 4.0
	art_sb.content_margin_right = 4.0
	art_sb.content_margin_top = 4.0
	art_sb.content_margin_bottom = 4.0
	art_frame.add_theme_stylebox_override("panel", art_sb)
	cg_art_rect = TextureRect.new()
	cg_art_rect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cg_art_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cg_art_rect.custom_minimum_size = Vector2(280.0, 158.0)
	cg_art_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cg_art_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	cg_art_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art_frame.add_child(cg_art_rect)
	vb.add_child(art_frame)

	var bot_hb: HBoxContainer = HBoxContainer.new()
	bot_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bot_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	bot_hb.add_theme_constant_override("separation", 10)
	cg_cap_lbl = Label.new()
	cg_cap_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cg_cap_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cg_cap_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cg_cap_lbl.custom_minimum_size = Vector2(240.0, 84.0)
	cg_cap_lbl.add_theme_constant_override("line_spacing", -1)
	cg_cap_lbl.add_theme_font_size_override("font_size", 13)
	cg_cap_lbl.add_theme_color_override("font_color", Color("#e2e8f0"))
	bot_hb.add_child(cg_cap_lbl)

	btn_cg_prev = Button.new()
	btn_cg_prev.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn_cg_prev.custom_minimum_size = Vector2(92.0, 34.0)
	btn_cg_prev.pressed.connect(func() -> void:
		if cg_index > 0:
			cg_index -= 1
			audio.play_named("block", 1.05)
			_refresh_cg_slide()
	)
	bot_hb.add_child(btn_cg_prev)

	btn_cg_next = Button.new()
	btn_cg_next.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn_cg_next.custom_minimum_size = Vector2(154.0, 34.0)
	btn_cg_next.add_theme_stylebox_override("normal", _make_flat_box(Color("#064e3b"), Color("#4ade80"), 2, 8, 12, 4))
	btn_cg_next.pressed.connect(func() -> void:
		if cg_index + 1 < cg_slides.size():
			cg_index += 1
			audio.play_named("coin", 1.06)
			_refresh_cg_slide()
		else:
			_finish_cg_theater()
	)
	bot_hb.add_child(btn_cg_next)
	vb.add_child(bot_hb)

func _unlock_all_current_cg_slides() -> void:
	var dirty: bool = false
	for sl_v in cg_slides:
		if typeof(sl_v) == TYPE_DICTIONARY:
			var sl: Dictionary = sl_v
			var cid: String = str(sl.get("id", sl.get("img", "")))
			if cid != "" and not bool(save.seen_cgs.get(cid, false)):
				save.seen_cgs[cid] = true
				dirty = true
	if dirty:
		save.persist()

func _on_skip_cg_pressed() -> void:
	# Master GDD 8.2: Skipping CG still records all slides into Gallery (`跳过仍入图鉴`)!
	_unlock_all_current_cg_slides()
	audio.play_named("coin", 1.1)
	_finish_cg_theater()

func _finish_cg_theater() -> void:
	_unlock_all_current_cg_slides()
	audio.play_named("coin", 1.14)
	var before_lv: int = cg_before_stage_id
	var after_lv: int = cg_after_stage_id
	cg_before_stage_id = 0
	cg_after_stage_id = 0
	close_all_modals(false)
	if before_lv > 0:
		request_start_stage.emit(before_lv)
	elif after_lv > 0 and after_lv < 150:
		request_start_stage.emit(after_lv + 1)
	elif after_lv == 150:
		open_level_select_modal()
	elif not in_game:
		show_title_screen()

func _refresh_cg_slide() -> void:
	if cg_slides.is_empty():
		return
	var sl: Dictionary = cg_slides[cg_index]
	var cid: String = str(sl.get("id", sl.get("img", "")))
	if cid != "":
		save.seen_cgs[cid] = true
		save.persist()
	if (cg_index >= 5 or cid == "story_p6") and save != null:
		if save.unlock_ach("comic_reader"):
			push_ach_toast("comic_reader")
	cg_badge_lbl.text = str(sl.get("enBadge" if save.lang == "en" else "zhBadge", "STORY CG"))
	cg_page_lbl.text = "%d / %d" % [cg_index + 1, cg_slides.size()]
	btn_cg_skip.text = _tr("跳过 (仍入图鉴) »", "SKIP (Saves CG) »")
	cg_art_rect.texture = _tex(str(sl.get("img", "")))
	var ep_txt: String = str(sl.get("enEp" if save.lang == "en" else "zhEp", ""))
	cg_ep_lbl.text = ep_txt
	cg_ep_lbl.add_theme_font_size_override("font_size", 13 if ep_txt.length() > 36 else 14)
	var cap_txt: String = str(sl.get("enCap" if save.lang == "en" else "zhCap", ""))
	cg_cap_lbl.text = cap_txt
	var cap_fsz: int = 14
	if (save.lang == "en" and cap_txt.length() > 140) or (save.lang != "en" and cap_txt.length() > 56):
		cap_fsz = 13
	if save.lang == "en" and cap_txt.length() > 245:
		var cg_pw: float = cg_panel.size.x if (cg_panel != null and cg_panel.size.x > 300.0) else 880.0
		if cg_pw < 840.0:
			cap_fsz = 12
	cg_cap_lbl.add_theme_font_size_override("font_size", cap_fsz)
	btn_cg_prev.visible = cg_slides.size() > 1
	btn_cg_prev.disabled = (cg_index <= 0)
	btn_cg_prev.text = _tr("◀ 上一幕", "◀ PREV")
	if cg_index + 1 < cg_slides.size():
		btn_cg_next.text = _tr("下一幕 ▶", "NEXT PANEL ▶")
	elif cg_before_stage_id > 0:
		btn_cg_next.text = _tr("进入第 %03d 关 ▶" % cg_before_stage_id, "START LV.%03d ▶" % cg_before_stage_id)
	elif cg_after_stage_id > 0 and cg_after_stage_id < 150:
		btn_cg_next.text = _tr("前往第 %03d 关 ▶" % (cg_after_stage_id + 1), "STAGE %03d ▶" % (cg_after_stage_id + 1))
	else:
		btn_cg_next.text = _tr("完成赏析 [OK]", "FINISH [OK]")

# --- 4G. EXIT / STANDBY MODAL ---
func _build_exit_modal() -> void:
	exit_panel = _center_card(468.0, 256.0, Color("#fb7185"))
	var vb: VBoxContainer = VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 14)
	exit_panel.add_child(vb)

	exit_title_lbl = Label.new()
	exit_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	exit_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	exit_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	exit_title_lbl.custom_minimum_size = Vector2(320.0, 0.0)
	exit_title_lbl.add_theme_font_size_override("font_size", 19)
	exit_title_lbl.add_theme_color_override("font_color", Color("#00f5ff"))
	vb.add_child(exit_title_lbl)

	exit_desc_lbl = Label.new()
	exit_desc_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	exit_desc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	exit_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	exit_desc_lbl.custom_minimum_size = Vector2(320.0, 0.0)
	exit_desc_lbl.add_theme_font_size_override("font_size", 13)
	vb.add_child(exit_desc_lbl)

	var brow: HBoxContainer = HBoxContainer.new()
	brow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brow.alignment = BoxContainer.ALIGNMENT_CENTER
	brow.add_theme_constant_override("separation", 8)
	vb.add_child(brow)

	btn_exit_standby = Button.new()
	btn_exit_standby.focus_mode = Control.FOCUS_NONE
	btn_exit_standby.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_exit_standby.custom_minimum_size = Vector2(108.0, 38.0)
	btn_exit_standby.pressed.connect(func() -> void:
		enter_standby_mode()
	)
	brow.add_child(btn_exit_standby)

	btn_exit_quit = Button.new()
	btn_exit_quit.focus_mode = Control.FOCUS_NONE
	btn_exit_quit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_exit_quit.custom_minimum_size = Vector2(108.0, 38.0)
	btn_exit_quit.add_theme_stylebox_override("normal", _make_flat_box(Color("#4c0519"), Color("#fb7185"), 2, 8, 10, 6))
	btn_exit_quit.pressed.connect(func() -> void:
		request_quit_app.emit()
	)
	brow.add_child(btn_exit_quit)

	btn_exit_cancel = Button.new()
	btn_exit_cancel.focus_mode = Control.FOCUS_NONE
	btn_exit_cancel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_exit_cancel.custom_minimum_size = Vector2(96.0, 38.0)
	btn_exit_cancel.pressed.connect(func() -> void:
		audio.play_ui_sfx("block", 1.0)
		dismiss_active_modal()
	)
	brow.add_child(btn_exit_cancel)

func _build_standby_veil() -> void:
	standby_veil = Button.new()
	standby_veil.focus_mode = Control.FOCUS_NONE
	standby_veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	standby_veil.add_theme_stylebox_override("normal", _make_flat_box(Color(0.0, 0.01, 0.04, 0.96), Color.TRANSPARENT, 0, 0, 0, 0))
	standby_veil.add_theme_stylebox_override("hover", _make_flat_box(Color(0.0, 0.01, 0.04, 0.96), Color.TRANSPARENT, 0, 0, 0, 0))
	standby_veil.text = "◈ STANDBY MODE · 轻触屏幕任意位置唤醒哥查德"
	standby_veil.visible = false
	standby_veil.pressed.connect(func() -> void:
		exit_standby_mode()
	)
	add_child(standby_veil)

# ==============================================================================
# 5. PUBLIC NAVIGATION, STATE & FRAME ANIMATION API
# ==============================================================================
func is_modal_open() -> bool:
	return active_modal != "" or standby_mode

func is_audio_hard_paused() -> bool:
	return standby_mode or (active_modal == "options") or (in_game and (active_modal in ["options", "hint", "hall", "exit"]))

func is_audio_ui_silenced() -> bool:
	return standby_mode or (active_modal == "options")

func _sync_audio_pause_now() -> void:
	if audio != null and audio.has_method("set_hard_pause_mode"):
		audio.set_hard_pause_mode(is_audio_hard_paused(), is_audio_ui_silenced())

func _release_gui_focus_safe() -> void:
	if is_inside_tree() and get_viewport() != null:
		var f_own: Control = get_viewport().gui_get_focus_owner()
		if f_own != null:
			f_own.release_focus()

func _disable_child_button_focus(root_n: Node) -> void:
	if root_n == null:
		return
	for ch in root_n.get_children():
		if ch is BaseButton or ch is Slider:
			(ch as Control).focus_mode = Control.FOCUS_NONE
		_disable_child_button_focus(ch)

func enter_standby_mode() -> void:
	close_all_modals(true)
	standby_mode = true
	if standby_veil != null:
		standby_veil.visible = true
	swipe_down_hold_timer = 0.0
	clear_touch_inputs()
	_release_gui_focus_safe()
	_sync_audio_pause_now()

func exit_standby_mode() -> void:
	standby_mode = false
	if standby_veil != null:
		standby_veil.visible = false
	swipe_down_hold_timer = 0.0
	clear_touch_inputs()
	_release_gui_focus_safe()
	_restore_frozen_hud_toasts_after_modal()
	_sync_audio_pause_now()
	if audio != null:
		audio.play_ui_sfx("coin", 1.06)
	if in_game:
		last_hud_sig = ""
		refresh_hud()

func _restore_frozen_hud_toasts_after_modal() -> void:
	if toast_is_modal_ui:
		toast_is_modal_ui = false
		if not saved_gameplay_toast.is_empty():
			toast_text = str(saved_gameplay_toast.get("text", ""))
			toast_icon_key = str(saved_gameplay_toast.get("icon", "ui_hint"))
			toast_color = saved_gameplay_toast.get("color", Color("#00f5ff"))
			toast_timer = float(saved_gameplay_toast.get("timer", 0.0))
			saved_gameplay_toast.clear()
			if toast_timer > 0.0 and fx_toast_panel != null:
				fx_toast_icon.texture = _tex(toast_icon_key)
				fx_toast_lbl.text = toast_text
				fx_toast_lbl.add_theme_color_override("font_color", toast_color)
				fx_toast_panel.offset_top = 60.0 if _has_active_boss_bar() else 12.0
				fx_toast_panel.offset_bottom = fx_toast_panel.offset_top + 32.0
				fx_toast_panel.add_theme_stylebox_override("panel", _make_flat_box(Color(0.04, 0.08, 0.24, 0.90), toast_color, 1, 12, 10, 3))
				fx_toast_panel.visible = true
		else:
			toast_timer = 0.0
			if fx_toast_panel != null:
				fx_toast_panel.visible = false
	if banner_timer > 0.0 and toast_timer <= 0.0 and special_banner_panel != null:
		special_banner_panel.visible = true

func close_all_modals(_clear_pads: bool = true) -> void:
	var was_open: bool = (active_modal != "")
	active_modal = ""
	scroll_pointer_down = false
	scroll_is_dragging = false
	scroll_velocity_y = 0.0
	hall_pointer_down = false
	hall_swipe_consumed = false
	modal_backdrop.visible = false
	hall_panel.visible = false
	options_panel.visible = false
	death_panel.visible = false
	hint_panel.visible = false
	clear_panel.visible = false
	cg_panel.visible = false
	exit_panel.visible = false
	swipe_down_hold_timer = 0.0
	clear_touch_inputs()
	_release_gui_focus_safe()
	_restore_frozen_hud_toasts_after_modal()
	_sync_audio_pause_now()
	if was_open and in_game:
		last_hud_sig = ""
		refresh_hud()

func dismiss_active_modal() -> void:
	if active_modal == "death" or active_modal == "clear":
		return
	if active_modal == "cg":
		_on_skip_cg_pressed()
		return
	var p: Dictionary = _player_dict()
	if in_game and (not p.is_empty()) and bool(p.get("dead", false)):
		_eng_set_if_has("death_modal_delay", -1.0)
		_eng_set_if_has("pending_death_modal_cause", "")
		var dc: String = str(_eng_get("pending_death_cause", "general"))
		open_death_modal(dc if dc != "" else "general")
		return
	var win_p: Variant = _eng_get("pending_win_result", {})
	if in_game and typeof(win_p) == TYPE_DICTIONARY and not (win_p as Dictionary).is_empty():
		var wr: Dictionary = (win_p as Dictionary).duplicate(true)
		(win_p as Dictionary).clear()
		var newly_ach: Array[String] = save.retro_sync_achievements() if save != null else []
		for aid in newly_ach:
			push_ach_toast(aid)
		open_clear_modal(wr)
		return
	close_all_modals(true)

func _open_exclusive(modal_name: String, panel: PanelContainer) -> void:
	close_all_modals(true)
	swipe_down_hold_timer = 0.0
	clear_touch_inputs()
	active_modal = modal_name
	modal_backdrop.visible = true
	panel.visible = true
	_disable_child_button_focus(panel)
	_release_gui_focus_safe()
	_sync_audio_pause_now()
	_relayout_responsive_modals(false)

func show_title_screen() -> void:
	in_game = false
	active_subtitles.clear()
	close_all_modals(true)
	title_view.visible = true
	hud_view.visible = false
	touch_overlay.visible = false
	audio.select_track(true, 1)

func enter_gameplay_hud(stage_id: int) -> void:
	in_game = true
	max_hint_tier_this_attempt = 0
	active_subtitles.clear()
	if hint_blueprint != null:
		hint_blueprint.reset_stage_hint_usage(stage_id)
	close_all_modals(true)
	title_view.visible = false
	hud_view.visible = true
	touch_overlay.visible = true
	sync_safe_area_and_layout()
	last_hud_sig = ""
	last_pad_sig = ""
	if special_banner_panel != null:
		special_banner_panel.visible = false
	banner_timer = 0.0
	refresh_hud()
	touch_overlay.queue_redraw()

func open_level_select_from_title() -> void:
	var target_lv: int = save.last_lv if save.is_stage_unlocked(save.last_lv) else save.get_highest_frontier_level(0)
	selected_chapter = clampi(int(ceil(float(target_lv) / 10.0)), 1, 15)
	selected_sector = clampi(int(ceil(float(selected_chapter) / 5.0)), 1, 3)
	_open_exclusive("hall", hall_panel)
	_refresh_hall_contents()

func open_level_select_modal() -> void:
	var cur_lv: int = _cur_lv_id() if in_game else save.last_lv
	selected_chapter = clampi(int(ceil(float(cur_lv) / 10.0)), 1, 15)
	selected_sector = clampi(int(ceil(float(selected_chapter) / 5.0)), 1, 3)
	_open_exclusive("hall", hall_panel)
	_refresh_hall_contents()

func open_options_modal(tab_key: String = "config") -> void:
	options_tab = tab_key
	reset_confirm_armed = false
	_open_exclusive("options", options_panel)
	_apply_smooth_scroll("options", 0.0)
	_refresh_options_contents()

func open_death_modal(cause_key: String) -> void:
	_open_exclusive("death", death_panel)
	var causes: Dictionary = meta.get("causeLabels", {})
	var c_obj: Dictionary = causes.get(cause_key, causes.get("general", { "zh": "× 死因：初见杀陷阱", "en": "× CAUSE: TROLL TRAP" }))
	death_cause_lbl.text = str(c_obj.get("en" if save.lang == "en" else "zh", ""))

	var taunts_map: Dictionary = meta.get("deathTaunts", {})
	var pool: Array = taunts_map.get(cause_key, taunts_map.get("general", []))
	if pool.is_empty():
		death_taunt_lbl.text = _tr("墨镜赛博猫：「就这？复盘一下刚才触发机关的细节喵！」", "Cyber-Cat: 'Review what triggered that mechanism!'")
	else:
		var pick: Dictionary = pool[randi() % pool.size()]
		death_taunt_lbl.text = str(pick.get("en" if save.lang == "en" else "zh", ""))

	var att_d: int = int(_eng_get("attempt_deaths", 1))
	var max_d: int = maxi(att_d, _get_stage_max_deaths_ui())
	var hint_ok: bool = max_d >= 5
	_sync_hint_button_lock_visual()
	if hint_ok:
		death_obs_tip_lbl.text = _tr(
			"★ 已累计满 5 次失误，本关提示已解锁！点击下方【查看本关提示】获取过关指引",
			"★ 5 Fails Reached — Stage Hint Unlocked! Tap [VIEW HINT] below."
		)
		death_obs_tip_lbl.add_theme_color_override("font_color", Color("#fde047"))
		btn_death_hint.text = _tr("★ 查看本关提示", "★ VIEW HINT")
		btn_death_hint.add_theme_stylebox_override("normal", _make_flat_box(Color("#3b2a08"), Color("#fde047"), 2, 8, 8, 5))
	else:
		var rem_d: int = maxi(1, 5 - max_d)
		death_obs_tip_lbl.text = _tr(
			"◈ 提示解锁进度：%d / 5 次死亡（再失误 %d 次自动解锁本关提示）" % [max_d, rem_d],
			"◈ Hint Unlock: %d / 5 Deaths (%d more to unlock stage hint)" % [max_d, rem_d]
		)
		death_obs_tip_lbl.add_theme_color_override("font_color", Color("#67e8f9"))
		btn_death_hint.text = _tr("◆ 提示 (%d/5解锁)" % max_d, "◆ HINT (%d/5)" % max_d)
		btn_death_hint.add_theme_stylebox_override("normal", _make_flat_box(Color("#0f172a"), Color("#475569"), 1, 8, 8, 5))
	death_stat_lbl.text = _tr("本局失误：%d 次  |  本关累计最高：%d 次" % [att_d, max_d], "Attempt Fails: %d  |  Stage Max: %d" % [att_d, max_d])
	btn_death_retry.text = _tr("↻ 立即重来 (R)", "↻ RETRY (R)")
	if btn_death_fresh != null:
		btn_death_fresh.text = _tr("↺ 起点重开", "↺ FROM START")
	btn_death_hall.text = _tr("▦ 选关大厅", "▦ STAGES")

func open_hint_modal() -> void:
	var lv: Dictionary = _cur_lv_data()
	hint_blueprint.set_stage(lv, true)
	_record_hint_tier_usage( maxi(HintBlueprintView.TIER_LIGHT, hint_blueprint.get_tier()) )
	_open_exclusive("hint", hint_panel)
	_apply_smooth_scroll("hint", 0.0)
	_refresh_hint_contents()

func open_clear_modal(win_res: Dictionary) -> void:
	_open_exclusive("clear", clear_panel)
	clear_medal_anim_t = 0.0

	var lv_id: int = _cur_lv_id()
	var lv: Dictionary = _cur_lv_data()
	var stars_n: int = int(win_res.get("stars", 5))
	var reward_g: int = int(win_res.get("reward", 25))
	var iq_score: int = int(win_res.get("iq", 250))
	var clear_sec: float = float(win_res.get("time_elapsed", _eng_get("time_elapsed", 0.0)))
	var att_d: int = int(_eng_get("attempt_deaths", 0))

	# Resolve 4-tier medals (if StageEngine used legacy 2-arg mark_stage_cleared, evaluate/update cleanly with hint tier & time!)
	var used_full_h: bool = hint_blueprint.has_used_full_hint(lv_id)
	var eff_hint_tier: int = 3 if used_full_h else max_hint_tier_this_attempt
	if win_res.has("medals") and typeof(win_res["medals"]) == TYPE_DICTIONARY:
		clear_medals_data = (win_res["medals"] as Dictionary).duplicate()
	elif save.has_method("evaluate_stage_medals"):
		var has_sh: bool = bool(save.shards.get(str(lv_id), false))
		var anti_t: bool = bool(win_res.get("anti_troll_earned", _eng_get("anti_troll_earned", false)))
		var lv_st_cfg: int = int(lv.get("stars", 3))
		clear_medals_data = save.evaluate_stage_medals(lv_id, att_d, clear_sec, eff_hint_tier, has_sh, anti_t, lv_st_cfg)
		save.persist()
	else:
		clear_medals_data = { "copper": true, "silver": (att_d <= 3 and not used_full_h), "gold": (att_d == 0 and eff_hint_tier == 0), "anti_troll": false }

	clear_title_lbl.text = _tr("第 %03d 关 突破成功！" % lv_id, "STAGE %03d CLEARED!" % lv_id)
	var c_txt: String = str(lv.get("clearTextEn" if save.lang == "en" else "clearText", ""))
	if c_txt == "":
		c_txt = str(lv.get("nameEn" if save.lang == "en" else "name", ""))
	clear_sub_lbl.text = c_txt

	clear_earned_stars = clampi(stars_n, 1, 5)
	clear_star_chime_idx = 0
	clear_stats_lbl.text = _tr(
		"用时 %s   ·   失误 %d 次   ·   赏金 +%dG（累计 %dG）" % [_format_time_sec(clear_sec), att_d, reward_g, save.coins],
		"Time %s   ·   Fails %d   ·   +%dG (Total %dG)" % [_format_time_sec(clear_sec), att_d, reward_g, save.coins]
	)
	btn_clear_replay.text = _tr("重玩本关", "REPLAY")
	btn_clear_hall.text = _tr("选关大厅", "STAGES")

	var cgs_map: Dictionary = meta.get("milestoneCgs", {})
	if cgs_map.has(str(lv_id)):
		var cnt: int = (cgs_map[str(lv_id)] as Array).size()
		btn_clear_next.text = _tr("▶ 观看章节 CG (%d幕) ▶" % cnt, "▶ WATCH CG (%d) ▶" % cnt)
	elif lv_id < 150:
		btn_clear_next.text = _tr("下一关 (LV.%03d) ▶" % (lv_id + 1), "NEXT (LV.%03d) ▶" % (lv_id + 1))
	else:
		btn_clear_next.text = _tr("★ 150关大满贯达成！", "★ ALL 150 CLEARED!")

	clear_medals_canvas.queue_redraw()

func open_cg_modal(slides: Array, after_stage: int = 0, before_stage: int = 0) -> void:
	cg_slides = slides
	cg_index = 0
	cg_after_stage_id = after_stage
	cg_before_stage_id = before_stage
	_open_exclusive("cg", cg_panel)
	_refresh_cg_slide()

func open_exit_modal() -> void:
	_open_exclusive("exit", exit_panel)
	exit_title_lbl.text = _tr("离开哥查德的大冒险？", "LEAVE GODCHARD ADVENTURE?")
	exit_desc_lbl.text = _tr("双槽原子存档已实时保护你的奖章、最佳用时、CG图鉴与金币进度。", "Dual-slot atomic save protects all your medals, best times, CGs, and coins.")
	btn_exit_standby.text = _tr("◈ 静音待机", "◈ STANDBY")
	btn_exit_quit.text = _tr("× 退出应用", "× QUIT APP")
	btn_exit_cancel.text = _tr("返回", "CANCEL")

func _set_btn_badge(b: Button, txt: String) -> void:
	if b == null:
		return
	var has_b: bool = (txt != "")
	var bl: Label = b.get_node_or_null("BadgeLbl") as Label
	if bl != null:
		bl.text = txt
		bl.visible = has_b
	var ir: TextureRect = b.get_node_or_null("IconRect") as TextureRect
	if ir != null:
		var compact_b: bool = b.custom_minimum_size.y <= 42.0
		ir.offset_top = (4.0 if compact_b else 5.0) if has_b else (6.0 if compact_b else 7.0)
		ir.offset_bottom = (-12.0 if compact_b else -14.0) if has_b else (-6.0 if compact_b else -7.0)

func refresh_language_and_assets() -> void:
	var is_en: bool = (save.lang == "en")
	if lbl_title_lang != null:
		lbl_title_lang.text = "中文" if is_en else "EN"
	if btn_title_chapters != null:
		btn_title_chapters.text = "❖ 15 CHAPTERS" if is_en else "❖ 15章选关"
	if btn_title_gallery != null:
		btn_title_gallery.text = "▶ CG GALLERY" if is_en else "▶ CG图鉴"
	title_logo_tex.texture = _tex("logo_title_en" if is_en else "logo_title")
	btn_start_img.texture_normal = _tex("btn_start_en" if is_en else "btn_start_zh")
	btn_opts_img.texture_normal = _tex("btn_opts_en" if is_en else "btn_opts_zh")
	btn_exit_img.texture_normal = _tex("btn_exit_en" if is_en else "btn_exit_zh")
	_set_btn_badge(btn_hud_grid, "MAP" if is_en else "选关")
	_set_btn_badge(btn_hud_next, "NXT" if is_en else "下关")
	if btn_hud_shop != null:
		_set_btn_badge(btn_hud_shop, "SHP" if is_en else "商城")
	_set_btn_badge(btn_hud_reset, "RST" if is_en else "重开")
	_sync_hint_button_lock_visual()
	_set_btn_badge(btn_hud_gear, "CFG" if is_en else "设置")
	standby_veil.text = "◈ STANDBY MODE · Tap Anywhere to Resume" if is_en else "◈ 静音待机中 · 轻触屏幕任意位置唤醒哥查德"
	if btn_death_fresh != null:
		btn_death_fresh.text = _tr("↺ 起点重开", "↺ FROM START")
	if hint_blueprint != null:
		hint_blueprint.set_lang(save.lang)
	last_hud_sig = ""
	last_pad_sig = ""
	if active_modal == "hall":
		_refresh_hall_contents()
	elif active_modal == "options":
		_refresh_options_contents()
	elif active_modal == "hint":
		_refresh_hint_contents()
	elif active_modal == "cg":
		_refresh_cg_slide()

func _has_active_boss_bar() -> bool:
	var bs: Dictionary = _eng_get("boss_state", {})
	return (not bs.is_empty()) and bool(bs.get("active", false))

func show_stage_banner(txt: String, col: Color = Color("#00f5ff"), dur: float = 1.65) -> void:
	if txt == "":
		special_banner_panel.visible = false
		return
	fx_toast_panel.visible = false
	toast_timer = 0.0
	toast_is_modal_ui = false
	saved_gameplay_toast.clear()
	banner_text = txt
	banner_color = col
	banner_timer = minf(dur, 1.75)
	special_banner_lbl.text = txt
	special_banner_panel.offset_top = 60.0 if _has_active_boss_bar() else 12.0
	special_banner_panel.offset_bottom = special_banner_panel.offset_top + 30.0
	special_banner_panel.add_theme_stylebox_override("panel", _make_flat_box(Color(0.03, 0.06, 0.20, 0.86), col, 1, 12, 12, 3))
	special_banner_panel.visible = true

func push_toast(txt: String, icon_key: String = "ui_hint", color_hex: String = "#00f5ff") -> void:
	if txt == "":
		return
	if is_modal_open():
		if toast_timer > 0.0 and (not toast_is_modal_ui) and saved_gameplay_toast.is_empty():
			saved_gameplay_toast = {
				"text": toast_text,
				"icon": toast_icon_key,
				"color": toast_color,
				"timer": toast_timer
			}
		toast_is_modal_ui = true
		special_banner_panel.visible = false
	else:
		toast_is_modal_ui = false
		saved_gameplay_toast.clear()
		special_banner_panel.visible = false
		banner_timer = 0.0
	toast_text = txt
	toast_icon_key = icon_key
	toast_color = Color(color_hex)
	toast_timer = 1.45
	fx_toast_icon.texture = _tex(icon_key)
	fx_toast_lbl.text = txt
	fx_toast_lbl.add_theme_color_override("font_color", toast_color)
	fx_toast_panel.offset_top = 60.0 if _has_active_boss_bar() else 12.0
	fx_toast_panel.offset_bottom = fx_toast_panel.offset_top + 32.0
	fx_toast_panel.add_theme_stylebox_override("panel", _make_flat_box(Color(0.04, 0.08, 0.24, 0.90), toast_color, 1, 12, 10, 3))
	fx_toast_panel.visible = true

func push_ach_toast(ach_id: String) -> void:
	var ach_list: Array = meta.get("achievements", [])
	var title_s: String = ach_id
	var icon_s: String = "ach_trophy"
	for a_var in ach_list:
		var a: Dictionary = a_var
		if str(a.get("id", "")) == ach_id:
			title_s = str(a.get("enTitle" if save.lang == "en" else "zhTitle", ach_id))
			icon_s = str(a.get("icon", "ach_trophy"))
			break
	ach_toast_title = title_s
	ach_toast_icon = icon_s
	ach_toast_timer = 3.2
	ach_toast_icon_rect.texture = _tex(icon_s)
	var rc_toast: int = SaveManager.get_ach_reward_coins(ach_id)
	ach_toast_lbl.text = _tr("★ 解锁成就：%s（赏金 +%d 金币！）" % [title_s, rc_toast], "★ ACHIEVEMENT: %s (+%d COINS!)" % [title_s, rc_toast])
	ach_toast_panel.visible = true

func step_ui(dt: float) -> void:
	var settings_or_standby: bool = standby_mode or (active_modal == "options")
	var freeze_gameplay_hud: bool = settings_or_standby or (in_game and is_modal_open())

	if not freeze_gameplay_hud:
		anim_time += dt
		if title_view.visible:
			title_bg_view.step_anim(dt)
			title_logo_tex.position.y = title_logo_base_y + sin(anim_time * 2.15) * 4.5

	if active_modal == "hint" and (not standby_mode):
		hint_blueprint.step_anim(dt)
	elif active_modal == "clear" and (not standby_mode):
		clear_medal_anim_t += dt
		while clear_star_chime_idx < clear_earned_stars and clear_medal_anim_t >= (0.12 + float(clear_star_chime_idx) * 0.15):
			audio.play_named("coin", 1.00 + float(clear_star_chime_idx) * 0.085)
			clear_star_chime_idx += 1
		if clear_medals_canvas != null:
			clear_medals_canvas.queue_redraw()

	# Subpixel kinetic inertia coasting for SmoothScrollBox (`options`, `hint`, `chapters`)
	var spair: Array = _get_active_scroll_pair()
	if (not standby_mode) and (not spair.is_empty()) and (not scroll_is_dragging) and absf(scroll_velocity_y) > 4.0:
		var s_kind: String = str(spair[2])
		var cur_y_step: float = _get_cur_scroll_val(s_kind)
		_apply_smooth_scroll(s_kind, cur_y_step + scroll_velocity_y * dt)
		scroll_velocity_y *= exp(-6.8 * dt)
		if absf(scroll_velocity_y) <= 4.0:
			scroll_velocity_y = 0.0

	if (not freeze_gameplay_hud) and swipe_down_hold_timer > 0.0:
		swipe_down_hold_timer = maxf(0.0, swipe_down_hold_timer - dt)
		if swipe_down_hold_timer <= 0.0:
			_recompute_touch_actions()
			if touch_overlay != null:
				touch_overlay.queue_redraw()

	if (not freeze_gameplay_hud) and banner_timer > 0.0:
		banner_timer = maxf(0.0, banner_timer - dt)
		if banner_timer <= 0.0:
			special_banner_panel.visible = false

	if toast_timer > 0.0 and ((not freeze_gameplay_hud) or toast_is_modal_ui):
		toast_timer = maxf(0.0, toast_timer - dt)
		if toast_timer <= 0.0:
			fx_toast_panel.visible = false
			if toast_is_modal_ui:
				_restore_frozen_hud_toasts_after_modal()

	if (not settings_or_standby) and ach_toast_timer > 0.0:
		ach_toast_timer = maxf(0.0, ach_toast_timer - dt)
		if ach_toast_timer <= 0.0:
			ach_toast_panel.visible = false

	# Step Accessibility Audio-Visual Subtitles & Sync from EventBus strictly when gameplay is NOT paused!
	if in_game and (not is_modal_open()):
		var eb: Variant = _eng_get("event_bus", null)
		if eb != null and typeof(eb) == TYPE_OBJECT and (eb as Object).has_method("get_active_captions"):
			if (eb as Object).has_method("step_captions"):
				(eb as Object).call("step_captions", dt)
			var eb_caps: Variant = (eb as Object).call("get_active_captions")
			if typeof(eb_caps) == TYPE_ARRAY:
				for ec_v in (eb_caps as Array):
					if typeof(ec_v) == TYPE_DICTIONARY:
						var ec: Dictionary = ec_v
						push_visual_subtitle(
							str(ec.get("zh", "")),
							str(ec.get("en", "")),
							str(ec.get("icon", "ui_audio")),
							str(ec.get("color", "#00f5ff")),
							"chime",
							float(ec.get("life", 1.2)),
							str(ec.get("tag", "eb"))
						)

		if not active_subtitles.is_empty():
			for si in range(active_subtitles.size() - 1, -1, -1):
				var sd: Dictionary = active_subtitles[si]
				sd["life"] = float(sd.get("life", 0.0)) - dt
				if float(sd["life"]) <= 0.0:
					active_subtitles.remove_at(si)
			if subtitle_overlay_canvas != null:
				subtitle_overlay_canvas.queue_redraw()

	if in_game and (not is_modal_open()):
		var p_chk: Dictionary = _player_dict()
		var need_refresh: bool = bool(_eng_get("hud_dirty", false))
		if float(_eng_get("timer_left", -1.0)) >= 0.0:
			need_refresh = true
		if float(p_chk.get("golden_timer", 0.0)) > 0.0 or (shop != null and not shop.active_timers.is_empty()):
			need_refresh = true
		if need_refresh:
			_eng_set_if_has("hud_dirty", false)
			refresh_hud()
		if is_touch_pad_visible():
			_ensure_pad_geometry()
