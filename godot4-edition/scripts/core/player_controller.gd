class_name PlayerController
extends RefCounted

const COYOTE_TIME_BASE: float = 0.130
const COYOTE_TIME_ASSIST: float = 0.175
const JUMP_BUFFER_BASE: float = 0.145
const JUMP_BUFFER_ASSIST: float = 0.185

const GRAVITY_ACCEL: float = 1600.0
const TERMINAL_FALL_VY: float = 825.0
const JUMP_VY_NORMAL: float = -662.0
const JUMP_VY_HEAVY: float = -462.0
const FLIGHT_FLAP_VY: float = -415.0
const GROUND_POUND_VY: float = 820.0

static func create_player_dict(spawn_px: Vector2, props: Dictionary, cp: Dictionary) -> Dictionary:
	var abilities: Array = props.get("abilities", []) if typeof(props.get("abilities", null)) == TYPE_ARRAY else []
	var default_jumps: int = int(props.get("startJumps", 1))
	if "triple_jump" in abilities or "ground_pound" in abilities:
		default_jumps = maxi(default_jumps, 3)
	elif "double_jump" in abilities:
		default_jumps = maxi(default_jumps, 2)
	var cp_jumps: int = int(cp.get("max_jumps", cp.get("start_jumps", default_jumps))) if not cp.is_empty() else default_jumps
	var start_jumps: int = maxi(default_jumps, cp_jumps)
	var start_flight: bool = (
		bool(props.get("startFlight", false))
		or ("flight" in abilities)
		or ("wings" in abilities)
		or (bool(cp.get("has_flight", false)) if not cp.is_empty() else false)
	)
	var start_sword_up: bool = (
		bool(props.get("swordUp", false))
		or (bool(cp.get("sword_up", false)) if not cp.is_empty() else false)
	)
	var start_bombs: int = int(cp.get("bombs", int(props.get("startBombs", 0)))) if (not cp.is_empty() and cp.has("bombs")) else int(props.get("startBombs", 0))
	var start_carried_coins: int = int(cp.get("carried_coins", 0)) if not cp.is_empty() else 0
	var init_grav: float = float(props.get("gravity", 1.0))
	if absf(init_grav) < 0.05:
		init_grav = 1.0

	return {
		"x": spawn_px.x,
		"y": spawn_px.y,
		"w": 26.0,
		"h": 42.0,
		"vx": 0.0,
		"vy": 0.0,
		"facing": 1,
		"grav_dir": -1.0 if init_grav < 0.0 else 1.0,
		"on_ground": false,
		"was_on_ground": false,
		"couching": false,
		"crouching": false,
		"coyote": 0.0,
		"start_jumps": start_jumps,
		"jumps_left": start_jumps,
		"max_jumps": start_jumps,
		"air_jumps_used": 0,
		"jump_hold_t": 0.0,
		"jump_air_t": 0.0,
		"jump_released_early": false,
		"jump_cut_done": false,
		"wall_phase_charges": 0,
		"ground_pounding": false,
		"sheathed": bool(props.get("startSheathed", false)),
		"sword_sheathed": bool(props.get("startSheathed", false)),
		"sheathe_cd": 0.0,
		"feint_slash_count": 0,
		"attack_count_stage": 0,
		"has_flight": start_flight,
		"wings_folded": false,
		"wing_fuel": 100.0,
		"flight_energy": 100.0,
		"max_wing_fuel": 100.0,
		"from_shop_flight": false,
		"shop_flight_timer": 0.0,
		"has_wall_phase": false,
		"phase_walk_timer": 0.0,
		"last_phase_safe_pos": Vector2(spawn_px.x, spawn_px.y),
		"shop_bullet_timer": 0.0,
		"shop_sword_timer": 0.0,
		"from_shop_sword": false,
		"shield": bool(props.get("startShield", false)) or ("shield" in abilities),
		"shield_cache": "",
		"shield_tag": "",
		"from_shop_shield": false,
		"bullet_up": bool(props.get("bulletUp", false)) or ("bullet_up" in abilities) or (bool(cp.get("bullet_up", false)) if not cp.is_empty() else false),
		"from_shop_bullet": false,
		"sword_up": start_sword_up,
		"map_lens": false,
		"bombs": start_bombs,
		"shop_bomb_pending": false,
		"shop_bonus_bombs": 0,
		"battery_locks_bomb": bool(props.get("batteryLocksBomb", false)),
		"carrying_signal_battery": false,
		"carried_coins": start_carried_coins,
		"coin_weight": start_carried_coins,
		"has_spore_key": bool(cp.get("has_spore_key", false)) if not cp.is_empty() else false,
		"has_fake_coin": bool(cp.get("has_fake_coin", false)) if not cp.is_empty() else false,
		"has_receipt": bool(cp.get("has_receipt", false)) if not cp.is_empty() else false,
		"has_debt_tag": bool(cp.get("has_debt_tag", false)) if not cp.is_empty() else false,
		"revive_debt": bool(cp.get("revive_debt", false)) if not cp.is_empty() else false,
		"immortal_charm": false,
		"gold_charges": 0,
		"golden_timer": 0.0,
		"poison_timer": 0.0,
		"poison_max": 5.5,
		"antidote_window": 0.0,
		"antidote_max": 6.0,
		"plant_cure_window": 0.0,
		"antidote_short_window": 0.0,
		"invuln_timer": 1.2 if not cp.is_empty() else 0.0,
		"celebrate_freeze_timer": 0.0,
		"attack_anim": 0.0,
		"melee_cd": 0.0,
		"melee_anim": 0.0,
		"walk_cycle": 0.0,
		"step_dust_timer": 0.0,
		"turn_dust_cd": 0.0,
		"spring_trail_timer": 0.0,
		"afterimage_timer": 0.0,
		"catapult_vx": 0.0,
		"catapult_vx_timer": 0.0,
		"active_belt_vx": 0.0,
		"air_belt_vx": 0.0,
		"on_slope_ramp": false,
		"slope_jump_consumed": false,
		"heat_meter": 0.0,
		"heavy_curse_timer": 0.0,
		"reverse_curse_timer": 0.0,
		"in_curse_mirror": false,
		"in_curse_jump_shot": false,
		"scale_x": 1.0,
		"scale_y": 1.0,
		"scale_vx": 0.0,
		"scale_vy": 0.0,
		"tilt_rad": 0.0,
		"last_action_tag": "idle",
		"dead": false
	}

static func toggle_sheathe(eng: RefCounted, p: Dictionary) -> bool:
	if p.is_empty() or bool(p.get("dead", false)):
		return false
	if float(p.get("sheathe_cd", 0.0)) > 0.0:
		return bool(p.get("sheathed", false))
	p["sheathe_cd"] = 0.18

	# If toggled mid-melee windup/animation, record a half-stopped feint slash (Lv130!)
	if float(p.get("melee_anim", 0.0)) > 0.04:
		p["feint_slash_count"] = int(p.get("feint_slash_count", 0)) + 1
		p["melee_anim"] = 0.0
		p["attack_anim"] = 0.0
		p["last_action_tag"] = "feint_slash"

	var next_sh: bool = not bool(p.get("sheathed", false))
	p["sheathed"] = next_sh
	if next_sh:
		p["last_action_tag"] = "sheathe"
		eng.emit_sfx("sword_sheathe")
		if eng.has_method("fire_logic_event"):
			eng.fire_logic_event("player", "on_sheathe", {})
	else:
		p["last_action_tag"] = "unsheathe"
		eng.emit_sfx("melee_slash")
	eng.hud_dirty = true
	return next_sh

static func trigger_ground_pound(eng: RefCounted, p: Dictionary) -> bool:
	if p.is_empty() or bool(p.get("dead", false)) or bool(p.get("on_ground", false)):
		return false
	if bool(p.get("has_flight", false)) and float(p.get("wing_fuel", 0.0)) > 0.0:
		return false
	if bool(p.get("ground_pounding", false)):
		return false
	p["ground_pounding"] = true
	p["spring_trail_timer"] = 0.0
	p["vx"] = float(p["vx"]) * 0.22
	p["vy"] = GROUND_POUND_VY * float(p["grav_dir"])
	p["last_action_tag"] = "ground_pound"
	eng.spring_impulse_scale(0.74, 1.34)
	eng.emit_sfx("ground_pound")
	eng.add_shock_ring(float(p["x"]) + 14.0, float(p["y"]) + 21.0, Color("#a855f7"), 36.0, 0.24)
	return true

static func on_ground_pound_land(eng: RefCounted, p: Dictionary, landed_solid: Dictionary) -> void:
	if not bool(p.get("ground_pounding", false)):
		return
	p["ground_pounding"] = false
	var foot_x: float = float(p["x"]) + float(p["w"]) * 0.5
	var foot_y: float = (float(p["y"]) + float(p["h"])) if float(p["grav_dir"]) > 0.0 else float(p["y"])
	eng.spring_impulse_scale(1.34, 0.70)
	eng.trigger_shake(6.2, 0.18)
	eng.emit_sfx("ground_pound")
	eng.add_shock_ring(foot_x, foot_y, Color("#a855f7"), 52.0, 0.28)
	eng.spawn_particles(foot_x, foot_y, Color("#c084fc"), 14, 1.05)

	if not landed_solid.is_empty():
		var st: String = str(landed_solid.get("t", ""))
		if st == "s3_drop_block":
			landed_solid["drop_state"] = "fall"
			landed_solid["vy"] = 480.0
		elif st == "destructible" and bool(landed_solid.get("pound_break", false)):
			landed_solid["broken"] = true
			eng.broken_solid_keys[str(landed_solid.get("key", ""))] = true
		var suid: String = str(landed_solid.get("uuid", landed_solid.get("key", "")))
		if suid != "" and eng.has_method("fire_logic_event"):
			eng.fire_logic_event(suid, "on_ground_pound", {})

	# Depress any nearby heavy floor switches / echo pads
	var pound_box: Rect2 = Rect2(foot_x - 36.0, foot_y - 24.0, 72.0, 44.0)
	for e_var in eng.entities:
		var e: Dictionary = e_var
		var et: String = str(e.get("t", ""))
		var er: Rect2 = Rect2(float(e.get("x", 0.0)), float(e.get("y", 0.0)), float(e.get("w", 0.0)), float(e.get("h", 0.0)))
		if er.size.x > 0.0 and GridMath.aabb_overlap(pound_box, er):
			if et in ["echo_pad", "signal_node", "decoy_btn"]:
				var grp: String = str(e.get("group", e.get("padGroup", "")))
				if grp != "":
					eng.signal_groups[grp] = true
				var euid: String = str(e.get("uuid", e.get("key", "")))
				if euid != "" and eng.has_method("fire_logic_event"):
					eng.fire_logic_event(euid, "on_ground_pound", {})

static func interact_place_throw(eng: RefCounted, p: Dictionary, inp: Dictionary) -> bool:
	if p.is_empty() or bool(p.get("dead", false)):
		return false
	var reach_box: Rect2 = Rect2(float(p["x"]) - 20.0, float(p["y"]) - 12.0, float(p["w"]) + 40.0, float(p["h"]) + 24.0)
	var p_body: Rect2 = Rect2(float(p["x"]), float(p["y"]), float(p["w"]), float(p["h"]))

	# 0. Defer to Pipe warp or Shop stall if player is directly overlapping one!
	for pe_var in eng.entities:
		var pe: Dictionary = pe_var
		var pet: String = str(pe.get("t", ""))
		if pet in ["pipe", "shop"]:
			var per: Rect2 = Rect2(float(pe.get("x", 0.0)), float(pe.get("y", 0.0)), float(pe.get("w", 48.0)), float(pe.get("h", 48.0)))
			if GridMath.aabb_overlap(p_body, per):
				return false

	# 0B. Trigger overlapping interactive mechanisms (`layer_term`, `root_term`, `s3_sundial`, `s3_valve`, `crafting`, `sign`, `rotatable mirror`) via `↓` / `[F]`!
	for ie_var in eng.entities:
		var ie: Dictionary = ie_var
		var iet: String = str(ie.get("t", ""))
		var ier: Rect2 = Rect2(float(ie.get("x", 0.0)), float(ie.get("y", 0.0)), float(ie.get("w", 36.0)), float(ie.get("h", 36.0)))
		if not GridMath.aabb_overlap(reach_box, ier):
			continue
		if iet == "layer_term" and float(ie.get("hit_cd", 0.0)) <= 0.0:
			var p_c_lt: Vector2 = p_body.get_center()
			var lt_dist: float = p_c_lt.distance_to(ier.get_center())
			var closer_mirror: bool = false
			for ms_c_v in eng.solids:
				var ms_c: Dictionary = ms_c_v
				if str(ms_c.get("t", "")) == "mirror" and bool(ms_c.get("rotatable", false)):
					var mrc: Rect2 = Rect2(float(ms_c["x"]), float(ms_c["y"]), float(ms_c["w"]), float(ms_c["h"]))
					if GridMath.aabb_overlap(reach_box, mrc) and p_c_lt.distance_to(mrc.get_center()) < lt_dist:
						closer_mirror = true
						break
			if not closer_mirror:
				ie["hit_cd"] = 0.28
				Sector1And2Mechanics.try_shift_dual_layer(eng, true)
				return true
		elif iet == "root_term":
			var pmodes_i: Array = ie.get("permModes", []) if typeof(ie.get("permModes", null)) == TYPE_ARRAY else []
			if not pmodes_i.is_empty():
				var c_idx: int = pmodes_i.find(eng.world_state.root_permission)
				var nxt_p: String = str(pmodes_i[(c_idx + 1) % pmodes_i.size()])
				eng.world_state.set_permission(nxt_p)
				eng.emit_sfx("node_on")
				eng.hud_dirty = true
				return true
			elif not bool(ie.get("activated", false)) and str(ie.get("mode", "")) in ["shoot", "interact", ""]:
				ie["activated"] = true
				if str(ie.get("group", "")) != "":
					eng.signal_groups[str(ie["group"])] = true
				if str(ie.get("countGroup", "")) != "":
					eng.signal_groups[str(ie["countGroup"])] = int(eng.signal_groups.get(str(ie["countGroup"]), 0)) + 1
				eng.emit_sfx("node_on")
				if eng.has_method("fire_logic_event"):
					eng.fire_logic_event(str(ie.get("uuid", "")), "on_interact", {})
				return true
		elif iet == "s3_sundial" and float(ie.get("hit_cd", 0.0)) <= 0.0:
			ie["hit_cd"] = 0.35
			var np_s: String = eng.world_state.advance_sundial_phase(1)
			eng.s3_sundial_phase = (np_s != WorldState.PHASE_DAY)
			eng.emit_sfx("sundial_shift")
			if eng.has_method("fire_logic_event"):
				eng.fire_logic_event(str(ie.get("uuid", "")), "on_activate", {})
			return true
		elif iet == "s3_valve" and not bool(ie.get("spun", false)):
			Sector3Arcadia.activate_valve(eng, ie)
			return true
		elif iet == "crafting" and eng.has_method("interact_crafting_station"):
			eng.interact_crafting_station(ie)
			return true
		elif iet == "sign" and eng.has_method("fire_logic_event"):
			eng.fire_logic_event(str(ie.get("uuid", "")), "on_interact", {})

	for ms_var in eng.solids:
		var ms: Dictionary = ms_var
		if str(ms.get("t", "")) == "mirror" and bool(ms.get("rotatable", false)):
			var mr: Rect2 = Rect2(float(ms["x"]), float(ms["y"]), float(ms["w"]), float(ms["h"]))
			if GridMath.aabb_overlap(reach_box, mr):
				ms["angle"] = fposmod(float(ms.get("angle", 45.0)) + 45.0, 180.0)
				eng.emit_sfx("mirror_ping")
				if eng.boss_sm != null and str(eng.boss_sm.state.get("boss_key", "")) == "lv080_fracture":
					eng.boss_sm.on_puzzle_event(eng, "mirror_inward", {})
				if eng.has_method("fire_logic_event"):
					eng.fire_logic_event(str(ms.get("uuid", "")), "on_interact", {})
				return true

	var moving_horiz: bool = absf(float(p.get("vx", 0.0))) > 55.0 or bool(inp.get("left", false)) or bool(inp.get("right", false))
	var px_front: float = (float(p["x"]) + float(p["w"]) + 8.0) if int(p["facing"]) >= 0 else (float(p["x"]) - 34.0)
	var py_foot: float = float(p["y"]) + float(p["h"]) - 32.0

	# Find nearest unfilled receptacle / weight scale within 56px for forgiving auto-snap placement
	var snap_slot_pos: Vector2 = Vector2(-99999.0, -99999.0)
	var p_mid: Vector2 = Vector2(float(p["x"]) + float(p["w"]) * 0.5, float(p["y"]) + float(p["h"]) * 0.5)
	var best_slot_d: float = 58.0
	for sl_v in eng.entities:
		var sld: Dictionary = sl_v
		if str(sld.get("t", "")) in ["battery_slot", "root_slot", "patch_slot", "return_slot", "echo_pad", "echo_rec_pad"] and not bool(sld.get("filled", false)):
			var sc_pt: Vector2 = Vector2(float(sld["x"]) + float(sld.get("w", 32.0)) * 0.5 - 14.0, float(sld["y"]) + float(sld.get("h", 32.0)) - 30.0)
			var d_sl: float = p_mid.distance_to(sc_pt)
			if d_sl < best_slot_d:
				best_slot_d = d_sl
				snap_slot_pos = sc_pt
	for ws_s in eng.solids:
		var wsd_s: Dictionary = ws_s
		if str(wsd_s.get("t", "")) == "weight_scale" or str(wsd_s.get("role", "")) == "weight_scale":
			var wc_pt: Vector2 = Vector2(clampf(p_mid.x - 14.0, float(wsd_s["x"]) + 4.0, float(wsd_s["x"]) + float(wsd_s["w"]) - 32.0), float(wsd_s["y"]) - 30.0)
			var d_ws: float = p_mid.distance_to(wc_pt)
			if d_ws < best_slot_d:
				best_slot_d = d_ws
				snap_slot_pos = wc_pt

	# 1. If currently carrying a portable entity, place cleanly when still (snapping to nearby slot) or toss forward when moving!
	if not eng.carrying_item.is_empty():
		var item: Dictionary = eng.carrying_item
		item["carried"] = false
		var use_snap: bool = (not moving_horiz) and snap_slot_pos.x > -9000.0
		item["x"] = snap_slot_pos.x if use_snap else (px_front if moving_horiz else (float(p["x"]) + float(p["facing"]) * 12.0))
		item["y"] = snap_slot_pos.y if use_snap else py_foot
		item["thrown_vx"] = (float(p["facing"]) * 285.0) if moving_horiz else 0.0
		item["thrown_vy"] = (-195.0 * float(p["grav_dir"])) if moving_horiz else 0.0
		eng.carrying_item = {}
		p["carrying_signal_battery"] = false
		eng.emit_sfx("block")
		eng.hud_dirty = true
		var iuid: String = str(item.get("uuid", item.get("key", "")))
		if iuid != "" and eng.has_method("fire_logic_event"):
			eng.fire_logic_event(iuid, "on_place", { "thrown": moving_horiz })
		return true

	# 2. Check nearby pickable objects (patch_chip, spore_key, debt_tag, control_orb, signal_battery, root_item)
	for e_var in eng.entities:
		var e: Dictionary = e_var
		var et: String = str(e.get("t", ""))
		if et in ["signal_battery", "root_item", "patch_chip", "spore_key", "debt_tag", "control_orb"]:
			if not bool(e.get("carried", false)) and not bool(e.get("inserted", false)):
				var er: Rect2 = Rect2(float(e.get("x", 0.0)), float(e.get("y", 0.0)), float(e.get("w", 32.0)), float(e.get("h", 32.0)))
				if GridMath.aabb_overlap(reach_box, er):
					e["carried"] = true
					eng.carrying_item = e
					p["carrying_signal_battery"] = (et == "signal_battery")
					eng.emit_sfx("coin")
					eng.hud_dirty = true
					return true

	var p_rect_ia: Rect2 = Rect2(float(p["x"]), float(p["y"]), float(p["w"]), float(p["h"]))
	for st_ia_v in eng.entities:
		var st_ia: Dictionary = st_ia_v
		if str(st_ia.get("t", "")) in ["shop", "return_slot", "crafting"]:
			var sr_ia: Rect2 = Rect2(float(st_ia.get("x", 0.0)), float(st_ia.get("y", 0.0)), float(st_ia.get("w", 36.0)), float(st_ia.get("h", 48.0)))
			if GridMath.aabb_overlap(p_rect_ia, sr_ia):
				return false

	# 3. Unequip / drop active shield ONLY in stages/zones with weight_scale, magnetic flower, or shield-tool puzzles!
	var shield_puzzle_near: bool = eng.has_shield_tool_puzzle() if eng.has_method("has_shield_tool_puzzle") else false
	if not shield_puzzle_near and bool(p.get("shield", false)):
		for ws_v in eng.solids:
			var wsd: Dictionary = ws_v
			if str(wsd.get("t", "")) == "weight_scale" or str(wsd.get("role", "")) == "weight_scale":
				if absf(float(wsd.get("x", 0.0)) - float(p["x"])) < 360.0:
					shield_puzzle_near = true
					break
		if not shield_puzzle_near:
			for mf_v in eng.entities:
				var mfd: Dictionary = mf_v
				if str(mfd.get("sub_type", mfd.get("subType", ""))) == "magnetic" and absf(float(mfd.get("x", 0.0)) - float(p["x"])) < 360.0:
					shield_puzzle_near = true
					break
	var prefer_coin_on_light_scale: bool = false
	if int(p.get("carried_coins", 0)) > 0:
		for ws_l_v in eng.solids:
			var ws_l: Dictionary = ws_l_v
			if str(ws_l.get("t", "")) == "weight_scale" and int(ws_l.get("target_weight", ws_l.get("targetWeight", 2))) == 1:
				if absf((float(ws_l["x"]) + float(ws_l["w"]) * 0.5) - p_mid.x) < 72.0:
					prefer_coin_on_light_scale = true
					break
	if bool(p.get("shield", false)) and shield_puzzle_near and not prefer_coin_on_light_scale:
		p["shield"] = false
		p["shield_cache"] = ""
		var drop_x: float = snap_slot_pos.x if ((not moving_horiz) and snap_slot_pos.x > -9000.0) else px_front
		var drop_y: float = snap_slot_pos.y if ((not moving_horiz) and snap_slot_pos.x > -9000.0) else py_foot
		var dropped_shield: Dictionary = {
			"uuid": "dropped_shield_" + str(Time.get_ticks_msec()),
			"key": "dropped_shield_" + str(Time.get_ticks_msec()),
			"t": "powerup",
			"kind": "shield_weight",
			"weight": 2,
			"magnetic": true,
			"x": drop_x,
			"y": drop_y,
			"w": 32.0,
			"h": 32.0,
			"vx": float(p["facing"]) * 190.0 if moving_horiz else 0.0,
			"vy": -120.0 if moving_horiz else 0.0,
			"layer": eng.active_layer
		}
		eng.entities.append(dropped_shield)
		if eng.has_method("fire_logic_event"):
			eng.fire_logic_event("player", "on_shield_drop", {})
		eng.emit_sfx("shield_parry")
		eng.emit_toast("已主动卸下能量护盾作为配重/磁吸工具！", "SHIELD DROPPED AS TOOL / WEIGHT!", "icon_shield", "#38bdf8")
		eng.hud_dirty = true
		return true

	# 4. Place a carried stage coin onto weight scale / coin slot (Lv013, Lv020, Lv041, Lv138)
	if int(p.get("carried_coins", 0)) > 0:
		p["carried_coins"] = int(p["carried_coins"]) - 1
		var coin_x: float = snap_slot_pos.x if ((not moving_horiz) and snap_slot_pos.x > -9000.0) else px_front
		var coin_y: float = (snap_slot_pos.y + 4.0) if ((not moving_horiz) and snap_slot_pos.x > -9000.0) else (py_foot + 4.0)
		eng.entities.append({
			"uuid": "placed_coin_" + str(Time.get_ticks_msec()),
			"key": "placed_coin_" + str(Time.get_ticks_msec()),
			"t": "coin",
			"placed_weight": true,
			"weight": 1,
			"pickup_cd": 0.65,
			"x": coin_x,
			"y": coin_y,
			"w": 28.0,
			"h": 28.0,
			"layer": eng.active_layer
		})
		eng.emit_sfx("coin")
		eng.hud_dirty = true
		return true

	return false

static func step_movement_and_actions(
	eng: RefCounted,
	p: Dictionary,
	dt: float,
	inp: Dictionary,
	props: Dictionary,
	loop_mul: float
) -> void:
	if p.is_empty() or bool(p.get("dead", false)):
		return

	p["battery_locks_bomb"] = bool(props.get("batteryLocksBomb", false))
	p["carrying_signal_battery"] = (not eng.carrying_item.is_empty() and str(eng.carrying_item.get("t", "")) == "signal_battery")

	if float(p.get("sheathe_cd", 0.0)) > 0.0:
		p["sheathe_cd"] = maxf(0.0, float(p["sheathe_cd"]) - dt)
	if float(p.get("antidote_short_window", 0.0)) > 0.0:
		p["antidote_short_window"] = maxf(0.0, float(p["antidote_short_window"]) - dt)

	# Brief celebration freeze (Lv006 non-lethal 0.9s max, direction reversal breaks out early!)
	if float(p.get("celebrate_freeze_timer", 0.0)) > 0.0:
		p["celebrate_freeze_timer"] = maxf(0.0, float(p["celebrate_freeze_timer"]) - dt)
		var rev_break: bool = (int(p["facing"]) > 0 and bool(inp.get("left", false))) or (int(p["facing"]) < 0 and bool(inp.get("right", false)))
		if rev_break:
			p["celebrate_freeze_timer"] = 0.0
		else:
			p["vx"] = 0.0
			return

	var assist_on: bool = eng.save != null and bool(eng.save.assist_mode)
	var sens: float = clampf(eng.save.sensitivity if eng.save != null else 1.0, 0.5, 1.5)

	if bool(inp.get("sheathe_pressed", false)):
		toggle_sheathe(eng, p)

	if bool(inp.get("interact_pressed", false)):
		if not interact_place_throw(eng, p, inp):
			# Secondary convenience: pressing interact when empty-handed in calm stages toggles sheathe if requested
			if bool(props.get("sheatheStage", false)):
				toggle_sheathe(eng, p)

	var down_held: bool = bool(inp.get("down", false))
	var up_held: bool = bool(inp.get("up", false))
	p["crouching"] = (up_held if float(p["grav_dir"]) < 0.0 else down_held) and bool(p["on_ground"])

	# Cancel mid-slash into feint on sudden crouch (Lv130!)
	if down_held and float(p.get("melee_anim", 0.0)) > 0.06:
		p["feint_slash_count"] = int(p.get("feint_slash_count", 0)) + 1
		p["melee_anim"] = 0.0
		p["last_action_tag"] = "feint_slash"

	# Fold/unfold wings in mid-air via down key (or up key when grav_dir < 0!)
	if bool(p.get("has_flight", false)) and not bool(p["on_ground"]):
		p["wings_folded"] = up_held if float(p["grav_dir"]) < 0.0 else down_held
	else:
		p["wings_folded"] = false

	var move_dir: int = (1 if bool(inp.get("right", false)) else 0) - (1 if bool(inp.get("left", false)) else 0)
	if bool(props.get("mirrorInput", false)):
		move_dir = -move_dir
	if bool(p.get("in_curse_mirror", false)) or float(p.get("reverse_curse_timer", 0.0)) > 0.0:
		move_dir = -move_dir

	var weight_penalty: float = clampf(1.0 - float(int(p.get("carried_coins", 0))) * 0.035, 0.78, 1.0)
	var sens_spd: float = (sens - 1.0) * 14.0
	var max_run_spd: float = (248.0 + sens_spd) * loop_mul * weight_penalty
	var is_turning: bool = move_dir != 0 and absf(float(p["vx"])) > 12.0 and int(signf(float(p["vx"]))) != move_dir
	var is_braking: bool = move_dir == 0
	var ctl_mul: float = clampf(0.84 + 0.32 * sens, 0.85, 1.25)

	var accel: float = 0.0
	if is_turning:
		accel = (6800.0 if bool(p["on_ground"]) else 5400.0) * ctl_mul
	elif is_braking:
		accel = (5450.0 if bool(p["on_ground"]) else 4680.0) * ctl_mul
	else:
		accel = (4180.0 if bool(p["on_ground"]) else 3680.0) * ctl_mul

	var jump_held: bool = bool(inp.get("jump_held", false))
	if not jump_held:
		p["slope_jump_consumed"] = false
	var belt_now: float = float(p.get("active_belt_vx", 0.0))
	if bool(p["on_ground"]):
		p["air_belt_vx"] = belt_now * 0.92
	else:
		p["air_belt_vx"] = move_toward(float(p.get("air_belt_vx", 0.0)), 0.0, 95.0 * dt)
	var eff_belt: float = belt_now if bool(p["on_ground"]) else float(p.get("air_belt_vx", 0.0))
	var apex_boost: float = 1.06 if ((not bool(p["on_ground"])) and absf(float(p["vy"])) <= 82.0) else 1.0
	var target_vx: float = float(move_dir) * max_run_spd * apex_boost + eff_belt
	if float(p["vx"]) < target_vx:
		p["vx"] = minf(target_vx, float(p["vx"]) + (accel + absf(eff_belt) * 6.0) * dt)
	elif float(p["vx"]) > target_vx:
		p["vx"] = maxf(target_vx, float(p["vx"]) - (accel + absf(eff_belt) * 6.0) * dt)

	if move_dir != 0:
		var backwalk_lock: bool = bool(inp.get("lock_facing", false))
		if not backwalk_lock:
			p["facing"] = move_dir
		p["walk_cycle"] = float(p["walk_cycle"]) + dt * (11.6 + sens * 1.4)
		p["last_action_tag"] = "crouch" if bool(p["crouching"]) else "move"
	else:
		p["walk_cycle"] = 0.0
		if bool(p["crouching"]):
			p["last_action_tag"] = "crouch"

	var coyote_win: float = (COYOTE_TIME_ASSIST if assist_on else COYOTE_TIME_BASE) + (sens - 1.0) * 0.02
	if bool(p["on_ground"]):
		p["coyote"] = coyote_win
		p["jumps_left"] = int(p["max_jumps"])
		p["air_jumps_used"] = 0
		p["ground_pounding"] = false
		if not bool(p.get("from_shop_flight", false)):
			p["wing_fuel"] = minf(float(p.get("max_wing_fuel", 100.0)), float(p.get("wing_fuel", 100.0)) + 65.0 * dt)
	else:
		p["coyote"] = maxf(0.0, float(p["coyote"]) - dt)

	# Mid-air manual ground pound (disabled automatically inside trigger_ground_pound when flying!)
	if not bool(p["on_ground"]) and bool(inp.get("ground_pound_pressed", false)):
		trigger_ground_pound(eng, p)

	var shoot_triggered: bool = bool(inp.get("shoot_pressed", false))
	var buf_win: float = JUMP_BUFFER_ASSIST if assist_on else JUMP_BUFFER_BASE
	if bool(inp.get("jump_pressed", false)):
		eng.jump_buffer_timer = buf_win
	elif bool(p["on_ground"]) and bool(p.get("on_slope_ramp", false)) and jump_held and not bool(p.get("slope_jump_consumed", false)):
		eng.jump_buffer_timer = buf_win
	elif eng.jump_buffer_timer > 0.0:
		eng.jump_buffer_timer = maxf(0.0, eng.jump_buffer_timer - dt)

	if eng.jump_buffer_timer > 0.0:
		if bool(p["has_flight"]) and not bool(p.get("wings_folded", false)) and float(p.get("wing_fuel", 100.0)) > 0.5:
			eng.jump_buffer_timer = 0.0
			p["spring_trail_timer"] = 0.0
			p["vy"] = FLIGHT_FLAP_VY * float(p["grav_dir"])
			if bool(p.get("from_shop_flight", false)):
				# Timed 5.0s Flight Consumable: full thrust throughout the 5.0s countdown!
				p["wing_fuel"] = 100.0
			elif bool(props.get("wingShadowFuel", false)) or bool(props.get("limitedWingFuel", false)):
				var drain: float = clampf(960.0 / maxf(24.0, eng.world_state.shadow_length_px), 6.0, 28.0)
				p["wing_fuel"] = maxf(0.0, float(p["wing_fuel"]) - drain)
			p["last_action_tag"] = "fly_flap"
			eng.spring_impulse_scale(0.91, 1.10)
			eng.emit_sfx("jump_air")
			eng.add_shock_ring(float(p["x"]) + 14.0, float(p["y"]) + 42.0, Color("#00f5ff"), 26.0, 0.22)
			eng.spawn_particles(float(p["x"]) + 14.0, float(p["y"]) + 42.0, Color("#00f5ff"), 6, 0.85)
		elif float(p["coyote"]) > 0.0 or int(p["jumps_left"]) > 0:
			var is_air: bool = float(p["coyote"]) <= 0.0
			eng.jump_buffer_timer = 0.0
			var foot_py: float = (float(p["y"]) + float(p["h"])) if float(p["grav_dir"]) > 0.0 else float(p["y"])
			if is_air:
				p["jumps_left"] = int(p["jumps_left"]) - 1
				p["air_jumps_used"] = int(p.get("air_jumps_used", 0)) + 1
				eng.unlock_ach("multi_jumper")

				# Lv031: 3rd jump acts as downward ground pound when down is held or tripleJumpDown prop is active!
				var pound_dir_held: bool = up_held if float(p["grav_dir"]) < 0.0 else down_held
				if (int(p["air_jumps_used"]) >= 2 and (pound_dir_held or bool(props.get("tripleJumpDown", false)))):
					p["coyote"] = 0.0
					p["on_ground"] = false
					if trigger_ground_pound(eng, p):
						return

				# Lv014: Double jump horizontal inertia reversal
				if bool(props.get("doubleJumpInvertVx", false)):
					var rev_vx: float = -float(p["vx"]) * 1.12
					if absf(rev_vx) < 220.0 and move_dir != 0:
						rev_vx = float(move_dir) * 265.0
					p["vx"] = clampf(rev_vx, -320.0, 320.0)
				elif move_dir != 0 and signf(float(p["vx"])) != float(move_dir):
					p["vx"] = float(move_dir) * max_run_spd * 1.08

				eng.add_shock_ring(float(p["x"]) + 14.0, foot_py, Color("#a855f7"), 34.0, 0.25)
				eng.add_afterimage(Color("#a855f7"))
				p["last_action_tag"] = "air_jump"
			else:
				p["jumps_left"] = maxi(0, int(p["max_jumps"]) - 1)
				eng.add_shock_ring(float(p["x"]) + 14.0, foot_py, Color("#00f5ff"), 24.0, 0.20)
				p["last_action_tag"] = "jump_long" if absf(float(p["vx"])) > 160.0 else "jump_short"

			p["coyote"] = 0.0
			p["on_ground"] = false
			p["jump_hold_t"] = 0.0
			p["jump_air_t"] = 0.0
			p["jump_released_early"] = false
			p["jump_cut_done"] = false
			p["on_slope_ramp"] = false
			p["slope_jump_consumed"] = true
			var jvy: float = JUMP_VY_HEAVY if (float(p["heavy_curse_timer"]) > 0.0 or int(p.get("carried_coins", 0)) >= 4) else (-652.0 if is_air else JUMP_VY_NORMAL)
			var cur_vy_rel: float = float(p["vy"]) * float(p["grav_dir"])
			if is_air and cur_vy_rel < jvy:
				p["vy"] = clampf(cur_vy_rel - 240.0, -1080.0, jvy) * float(p["grav_dir"])
			else:
				p["vy"] = jvy * float(p["grav_dir"])
			if is_air:
				p["spring_trail_timer"] = maxf(float(p.get("spring_trail_timer", 0.0)), 0.14)
			if bool(p["in_curse_jump_shot"]):
				shoot_triggered = true
			eng.spring_impulse_scale(0.90, 1.11)
			eng.emit_sfx("jump_air" if is_air else "jump")
			eng.spawn_particles(float(p["x"]) + 14.0, foot_py, Color("#c084fc") if is_air else Color("#00f5ff"), 8, 0.9)

	# Precision 3-Tier Variable Jump Height with 4-Frame Minimum Hop Floor
	if bool(p["on_ground"]):
		p["jump_hold_t"] = 0.0
		p["jump_air_t"] = 0.0
		p["jump_released_early"] = false
		p["jump_cut_done"] = false
	else:
		p["jump_air_t"] = float(p.get("jump_air_t", 0.0)) + dt
		var rising_rel: float = float(p["vy"]) * float(p["grav_dir"])
		if rising_rel < 0.0 and float(p.get("spring_trail_timer", 0.0)) <= 0.0 and float(p.get("catapult_vx_timer", 0.0)) <= 0.0 and not bool(p.get("has_flight", false)):
			if jump_held and not bool(inp.get("jump_released", false)):
				p["jump_hold_t"] = float(p.get("jump_hold_t", 0.0)) + dt
			else:
				p["jump_released_early"] = true
			if bool(p.get("jump_released_early", false)) and (not bool(p.get("jump_cut_done", false))) and float(p.get("jump_air_t", 0.0)) >= 0.080:
				p["jump_cut_done"] = true
				var held_s: float = float(p.get("jump_hold_t", 0.0))
				if held_s <= 0.095:
					if rising_rel < -195.0:
						p["vy"] = -195.0 * float(p["grav_dir"])
				else:
					if rising_rel < -160.0:
						p["vy"] = (rising_rel * 0.50) * float(p["grav_dir"])

	# Combat gating when sword is actively sheathed
	if bool(inp.get("slash_pressed", false)):
		if bool(p.get("sheathed", false)):
			eng.emit_sfx("sword_sheathe")
		else:
			p["attack_count_stage"] = int(p.get("attack_count_stage", 0)) + 1
			p["last_action_tag"] = "slash"
			eng.world_state.step_sun_heat(0.0, false, true)
			Sector1And2Mechanics.notify_peace_doves(eng, float(p["x"]) + 14.0, float(p["y"]) + 21.0)
			eng.perform_melee_slash()

	if shoot_triggered:
		if bool(p.get("sheathed", false)):
			eng.emit_sfx("sword_sheathe")
		else:
			p["attack_count_stage"] = int(p.get("attack_count_stage", 0)) + 1
			p["last_action_tag"] = "shoot"
			eng.world_state.step_sun_heat(0.0, false, true)
			Sector1And2Mechanics.notify_peace_doves(eng, float(p["x"]) + 14.0, float(p["y"]) + 21.0)
			fire_energy_shot(eng, p, props)

	if bool(inp.get("bomb_pressed", false)):
		if not eng.carrying_item.is_empty() and str(eng.carrying_item.get("t", "")) == "signal_battery":
			eng.emit_sfx("block")
			eng.emit_toast("携带信号电池期间无法投弹！", "CANNOT USE BOMBS WHILE CARRYING BATTERY!", "s2_battery", "#fde047")
		elif int(p["bombs"]) > 0:
			p["bombs"] = int(p["bombs"]) - 1
			if int(p.get("shop_bonus_bombs", 0)) > 0:
				p["shop_bonus_bombs"] = maxi(0, int(p["shop_bonus_bombs"]) - 1)
			if (bool(p.get("shop_bomb_pending", false)) or (eng.shop != null and bool(eng.shop.pending_bomb_refund))) and eng.shop != null:
				p["shop_bomb_pending"] = false
				eng.shop.confirm_bomb_consumed()
			p["last_action_tag"] = "throw_bomb"
			eng.spring_impulse_scale(1.12, 0.92)
			eng.emit_sfx("shoot")
			eng.bombs.append({
				"x": float(p["x"]) + 14.0,
				"y": float(p["y"]) + 8.0,
				"vx": float(p["facing"]) * 275.0,
				"vy": -280.0 * float(p["grav_dir"]),
				"fuse": 0.92
			})
			eng.hud_dirty = true

	var grav_scale: float = 1.0
	var rel_vy: float = float(p["vy"]) * float(p["grav_dir"])
	if bool(p.get("ground_pounding", false)):
		grav_scale = 1.90
	elif not bool(p["on_ground"]) and not bool(p["has_flight"]):
		if rel_vy < -40.0 and bool(p.get("jump_cut_done", false)) and float(p.get("spring_trail_timer", 0.0)) <= 0.0 and float(p.get("catapult_vx_timer", 0.0)) <= 0.0:
			grav_scale = 2.65 if float(p.get("jump_hold_t", 0.0)) <= 0.095 else 2.15
		elif jump_held and absf(rel_vy) <= 82.0:
			grav_scale = 0.65
		elif rel_vy > 35.0:
			grav_scale = 1.32
	elif bool(p["has_flight"]) and not bool(p.get("wings_folded", false)) and jump_held and rel_vy > 110.0:
		grav_scale = 0.42

	p["vy"] = float(p["vy"]) + GRAVITY_ACCEL * grav_scale * float(p["grav_dir"]) * dt
	var max_fall: float = 920.0 if bool(p.get("ground_pounding", false)) else TERMINAL_FALL_VY
	if float(p["grav_dir"]) > 0.0 and float(p["vy"]) > max_fall:
		p["vy"] = max_fall
	elif float(p["grav_dir"]) < 0.0 and float(p["vy"]) < -max_fall:
		p["vy"] = -max_fall

static func fire_energy_shot(eng: RefCounted, p: Dictionary, props: Dictionary) -> void:
	p["attack_anim"] = 0.22
	eng.spring_impulse_scale(1.15, 0.90)
	eng.emit_sfx("shoot")
	var bup: bool = bool(p.get("bullet_up", false))
	var bspd: float = 545.0 if bup else 455.0
	var down_shot: bool = bool(props.get("airDownRecoilShot", false)) and not bool(p.get("on_ground", false))
	var vx_b: float = float(p["facing"]) * bspd
	var vy_b: float = 0.0
	if down_shot:
		vx_b = float(p["facing"]) * 180.0
		vy_b = 520.0
		p["vy"] = minf(float(p["vy"]), -330.0)
		p["vx"] = float(p["vx"]) - float(p["facing"]) * 145.0
	eng.bullets.append({
		"x": (float(p["x"]) + float(p["w"]) + 2.0) if int(p["facing"]) > 0 else (float(p["x"]) - 24.0),
		"y": float(p["y"]) + 10.0,
		"w": 28.0 if bup else 24.0,
		"h": 18.0 if bup else 20.0,
		"vx": vx_b,
		"vy": vy_b,
		"upgraded": bup,
		"pierce_left": 1 if bup else 0,
		"vengeful": bup and bool(props.get("vengefulBullet", false)),
		"origin_x": float(p["x"]) + 14.0,
		"origin_y": float(p["y"]) + 20.0,
		"s3_wave": false,
		"reflected": false,
		"bounce_count": 0,
		"life": 2.35
	})
