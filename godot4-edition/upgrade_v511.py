import os, re, json, glob

root = os.path.dirname(os.path.abspath(__file__))

def patch_file(rel, pairs):
    p = os.path.join(root, rel)
    txt = open(p, "r", encoding="utf-8").read()
    for old, new in pairs:
        if new not in txt:
            assert old in txt, f"Pattern missing in {rel}: {old[:60]!r}"
            txt = txt.replace(old, new, 1)
    open(p, "w", encoding="utf-8").write(txt)

# 1. Sanitize underscore UIDs in ALL .import & .tscn files
for imp_p in sorted(glob.glob(os.path.join(root, "**/*.import"), recursive=True) + glob.glob(os.path.join(root, "**/*.tscn"), recursive=True)):
    t = open(imp_p, "r", encoding="utf-8").read()
    nt = re.sub(r'\nuid="uid://[^"]*_[^"]*"', "", t)
    nt = re.sub(r' uid="uid://[^"]*_[^"]*"', "", nt)
    if nt != t:
        open(imp_p, "w", encoding="utf-8").write(nt)

# 2. Version 5.1.1 & export_presets.cfg
mp = os.path.join(root, "data/game_metadata.json")
md = json.load(open(mp, "r", encoding="utf-8"))
md["version"] = "5.1.1"
open(mp, "w", encoding="utf-8").write(json.dumps(md, ensure_ascii=False, indent=2) + "\n")

pgp = os.path.join(root, "project.godot")
open(pgp, "w", encoding="utf-8").write(re.sub(r'config/version="[^"]*"', 'config/version="5.1.1"', open(pgp, "r", encoding="utf-8").read()))

epp = os.path.join(root, "export_presets.cfg")
ept = open(epp, "r", encoding="utf-8").read()
for a, b in [
    ('package/retain_data_on_uninstall=false', 'package/retain_data_on_uninstall=true'),
    ('version/code=510', 'version/code=511'),
    ('version/name="5.1.0"', 'version/name="5.1.1"'),
    ('export_path="../GodchardAdventure-Android-v5.0.0-release.apk"', 'export_path="../GodchardAdventure-Android-v5.1.1-release.apk"'),
    ('include_filter="*.json, *.bin, *.ttf, *.png, *.jpg, *.jpeg, *.ogg, *.wav"', 'include_filter="*.json, *.bin, *.ttf, *.ogg, *.wav"'),
    ('exclude_filter="data/levels_act*.json, docs/*, ci_compile_godot4_v4.sh, .github/*, *.md"', 'exclude_filter="data/levels_act*.json, docs/*, config/*, upgrade_v511.py, ci_compile_godot4_v4.sh, .github/*, *.md"'),
]:
    ept = ept.replace(a, b)
open(epp, "w", encoding="utf-8").write(ept)

# 3. save_manager.gd: null-safe mid_stage_session + lightweight 2-slot persist + unlock_up_to_stage
patch_file("scripts/core/save_manager.gd", [
    ('\tif typeof(d.get("mid_stage_session", null)) == TYPE_DICTIONARY:\n\t\tmid_stage_session = d["mid_stage_session"].duplicate(true)',
     '\tif typeof(d.get("mid_stage_session", null)) == TYPE_DICTIONARY:\n\t\tvar raw_ms: Dictionary = d["mid_stage_session"]\n\t\tmid_stage_session = {}\n\t\tfor mk in raw_ms.keys():\n\t\t\tif raw_ms[mk] != null:\n\t\t\t\tmid_stage_session[str(mk)] = raw_ms[mk].duplicate(true) if typeof(raw_ms[mk]) in [TYPE_DICTIONARY, TYPE_ARRAY] else raw_ms[mk]'),
])
smp = os.path.join(root, "scripts/core/save_manager.gd")
smt = open(smp, "r", encoding="utf-8").read()
if "func unlock_up_to_stage(" not in smt:
    i0 = smt.index("func persist() -> void:")
    i1 = smt.index("func is_stage_cleared(")
    smt = smt[:i0] + """func persist() -> void:
\tvar payload: Dictionary = build_save_payload()
\tvar json_text: String = JSON.stringify(payload)
\t_write_text_file(PRIMARY_SAVE_PATH, json_text)
\t_write_text_file(BACKUP_SAVE_PATH, json_text)

func unlock_up_to_stage(target_stage: int) -> void:
\tvar capped: int = clampi(target_stage, 1, 150)
\tfor lv_i in range(1, capped):
\t\tvar ks: String = str(lv_i)
\t\tcleared[ks] = true
\t\tif int(best_stars.get(ks, 0)) < 3:
\t\t\tbest_stars[ks] = 3
\t\tif not medals_by_lv.has(ks) or typeof(medals_by_lv[ks]) != TYPE_DICTIONARY:
\t\t\tmedals_by_lv[ks] = { "copper": true, "silver": true, "gold": false, "anti_troll": false }
\tunlocked_max = maxi(unlocked_max, capped)
\tlast_lv = capped
\tif capped > 50:
\t\tmagic_sword_unlocked = true
\tmid_stage_session = {}
\tpersist()

""" + smt[i1:]
    open(smp, "w", encoding="utf-8").write(smt)

# 4. world_state.gd, sector_1_2_mechanics.gd, sector_3_arcadia.gd
patch_file("scripts/core/world_state.gd", [
    ('if not cp.is_empty():\n\t\trestore_checkpoint_snapshot(cp.get("world_state", {}))',
     'if not cp.is_empty() and typeof(cp.get("world_state", null)) == TYPE_DICTIONARY:\n\t\trestore_checkpoint_snapshot(cp["world_state"])'),
    ('\telif scope == "mech_freeze":\n\t\tmech_time_scale = 0.0 if active else 1.0',
     '\telif scope == "mech_freeze":\n\t\tif group_id == "":\n\t\t\tmech_time_scale = 0.0 if active else 1.0'),
    ('if ts2 != hs0:', 'if not is_same(ts2, hs0):'),
    ('func restore_checkpoint_snapshot(snap: Dictionary) -> void:\n\tif snap.is_empty():\n\t\treturn',
     'func restore_checkpoint_snapshot(snap_v: Variant) -> void:\n\tif typeof(snap_v) != TYPE_DICTIONARY:\n\t\treturn\n\tvar snap: Dictionary = snap_v\n\tif snap.is_empty():\n\t\treturn'),
])

patch_file("scripts/sectors/sector_1_2_mechanics.gd", [
    ('var init_sig: Dictionary = props.get("initSignals", {})', 'var init_sig: Dictionary = props["initSignals"] if typeof(props.get("initSignals", null)) == TYPE_DICTIONARY else {}'),
    ('if not cp.is_empty() and cp.has("signal_groups"):', 'if not cp.is_empty() and typeof(cp.get("signal_groups", null)) == TYPE_DICTIONARY:'),
    ('var init_pol: Dictionary = props.get("initPolarity", {})', 'var init_pol: Dictionary = props["initPolarity"] if typeof(props.get("initPolarity", null)) == TYPE_DICTIONARY else {}'),
    ('if not cp.is_empty() and cp.has("polarity_groups"):', 'if not cp.is_empty() and typeof(cp.get("polarity_groups", null)) == TYPE_DICTIONARY:'),
    ('if not cp.is_empty() and cp.has("seq_progress"):', 'if not cp.is_empty() and typeof(cp.get("seq_progress", null)) == TYPE_DICTIONARY:'),
    ('if not cp.is_empty() and cp.has("purified_save_keys"):', 'if not cp.is_empty() and typeof(cp.get("purified_save_keys", null)) == TYPE_DICTIONARY:'),
    ('"tested": false, "revealed_fake": false,\n\t\t\t"layer": layer_val, "broken": false', '"tested": false, "revealed_fake": false,\n\t\t\t"layer": layer_val, "broken": bool(eng.broken_solid_keys.get(key, false))'),
    ('and eng.entities[idx] == e:', 'and is_same(eng.entities[idx], e):'),
])

patch_file("scripts/sectors/sector_3_arcadia.gd", [('if oth_c != s and', 'if not is_same(oth_c, s) and')])

# 5. stage_engine.gd
sep = os.path.join(root, "scripts/core/stage_engine.gd")
setxt = open(sep, "r", encoding="utf-8").read()
if "func _safe_dup_dict(" not in setxt:
    setxt = setxt.replace("func start_stage(stage_id: int) -> void:", "func _safe_dup_dict(v: Variant) -> Dictionary:\n\tif typeof(v) == TYPE_DICTIONARY:\n\t\treturn (v as Dictionary).duplicate(true)\n\treturn {}\n\nfunc start_stage(stage_id: int) -> void:", 1)
    setxt = setxt.replace("\t\tsave.last_lv = lv_id\n\t\tsave.persist()\n\t\ttotal_lv_deaths", "\t\tsave.last_lv = lv_id\n\t\ttotal_lv_deaths", 1)
    ms0 = setxt.index('\tif save != null and typeof(save.mid_stage_session) == TYPE_DICTIONARY')
    ms1 = setxt.index('\tif event_bus != null:', ms0)
    setxt = setxt[:ms0] + """\tif save != null and typeof(save.mid_stage_session) == TYPE_DICTIONARY and int(save.mid_stage_session.get("lv_id", -1)) == lv_id:
\t\tvar ms: Dictionary = save.mid_stage_session
\t\tif typeof(ms.get("active_checkpoint", null)) == TYPE_DICTIONARY and not (ms["active_checkpoint"] as Dictionary).is_empty():
\t\t\tactive_checkpoint = _safe_dup_dict(ms.get("active_checkpoint", {}))
\t\telif float(ms.get("safe_gx", -999.0)) > -900.0 and float(ms.get("safe_gy", -999.0)) > -900.0:
\t\t\tvar bounds_ms: Dictionary = _safe_dup_dict(lv_data.get("bounds", { "minX": -2.0, "maxX": 60.0 }))
\t\t\tactive_checkpoint = {
\t\t\t\t"x": clampf(float(ms.get("safe_gx", 2.0)), float(bounds_ms.get("minX", -2.0)) + 0.5, float(bounds_ms.get("maxX", 60.0)) - 1.0),
\t\t\t\t"y": clampf(float(ms.get("safe_gy", 2.0)), -2.0, 24.0),
\t\t\t\t"layer": int(ms.get("layer", 0)),
\t\t\t\t"signal_groups": _safe_dup_dict(ms.get("signal_groups", {})),
\t\t\t\t"polarity_groups": _safe_dup_dict(ms.get("polarity_groups", {})),
\t\t\t\t"s3_valves": _safe_dup_dict(ms.get("s3_valves", {})),
\t\t\t\t"s3_sundial_phase": bool(ms.get("s3_sundial_phase", false)),
\t\t\t\t"broken_solid_keys": _safe_dup_dict(ms.get("broken_solid_keys", {})),
\t\t\t\t"fired_logic_ids": _safe_dup_dict(ms.get("fired_logic_ids", {})),
\t\t\t\t"world_state": _safe_dup_dict(ms.get("world_state", {}))
\t\t\t}
\t\trevealed_invis_keys = _safe_dup_dict(ms.get("revealed_invis_keys", {}))
\t\tattempt_deaths = int(ms.get("attempt_deaths", 0))
""" + setxt[ms1:]
    for k_cp in ["filled_slot_keys", "consumed_carry_keys", "broken_solid_keys", "fired_logic_ids"]:
        setxt = setxt.replace(f'active_checkpoint.get("{k_cp}", {{}}).duplicate(true)', f'_safe_dup_dict(active_checkpoint.get("{k_cp}", {{}}))')
    setxt = setxt.replace('\t\t\t"skin": str(o.get("skin", "")),\n\t\t\t"rotatable": bool(o.get("rotatable", false)),', '\t\t\t"skin": str(o.get("skin", "")),\n\t\t\t"wireGroup": str(o.get("wireGroup", "")),\n\t\t\t"group": str(o.get("group", "")),\n\t\t\t"move_t": 0.0,\n\t\t\t"rotatable": bool(o.get("rotatable", false)),', 1)
    setxt = setxt.replace('\t\t\tvar ph: float = 0.5 - 0.5 * cos(move_time * mspd)', '\t\t\tvar wg_s: String = str(s_m.get("wireGroup", s_m.get("group", "")))\n\t\t\tvar wg_frozen: bool = wg_s != "" and world_state != null and world_state.clock_scopes.has(wg_s) and str((world_state.clock_scopes[wg_s] as Dictionary).get("scope", "")) == "mech_freeze" and bool((world_state.clock_scopes[wg_s] as Dictionary).get("active", false))\n\t\t\tif not wg_frozen:\n\t\t\t\ts_m["move_t"] = float(s_m.get("move_t", 0.0)) + mech_dt * (1.0 if world_state.mech_time_scale >= 0.0 else -1.0)\n\t\t\tvar ph: float = 0.5 - 0.5 * cos(float(s_m.get("move_t", 0.0)) * mspd)', 1)
    setxt = setxt.replace('\t_step_core_entities(dt, enemy_dt, prev_y, active_solids, inp)', '\t_step_core_entities(dt, world_dt, enemy_dt, prev_y, active_solids, inp)', 1)
    setxt = setxt.replace('\t\tauto_save_timer += dt\n\t\tif auto_save_timer >= 3.5:\n\t\t\tauto_save_timer = 0.0\n\t\t\tflush_mid_stage_save()\n', '', 1)
    setxt = setxt.replace('if s_chk == ignore_s or', 'if is_same(s_chk, ignore_s) or', 1)
    setxt = setxt.replace('\t\t\t\tif st == "mirror":\n', '\t\t\t\tif st == "mirror":\n\t\t\t\t\tvar m_key_cur: String = str(s.get("key", s.get("uuid", "")))\n\t\t\t\t\tif m_key_cur != "" and str(b.get("last_mirror_key", "")) == m_key_cur:\n\t\t\t\t\t\tbreak\n\t\t\t\t\tb["last_mirror_key"] = m_key_cur\n', 1)
    setxt = setxt.replace('\t\t\t\t\tfire_logic_event(str(s.get("uuid", "")), "on_bullet_reflect", {})', '\t\t\t\t\tfire_logic_event(str(s.get("uuid", "")), "on_bullet_reflect", {})\n\t\t\t\t\tbreak', 1)
    setxt = setxt.replace('if c_scope == "mech_freeze":\n\t\t\t\t\t\t\tplat_freeze_timer = 5.5 if next_clk_on else 0.0', 'if c_scope == "mech_freeze" and str(e.get("group", "")) == "":\n\t\t\t\t\t\t\tplat_freeze_timer = 5.5 if next_clk_on else 0.0', 1)
    setxt = setxt.replace('func _step_core_entities(dt: float, world_dt: float, prev_y: float, active_solids: Array, inp: Dictionary) -> void:', 'func _step_core_entities(dt: float, world_dt: float, enemy_dt: float, prev_y: float, active_solids: Array, inp: Dictionary) -> void:', 1)
    setxt = setxt.replace('_step_s1_enemy(e, i, dt, world_dt, active_solids)\n\t\t\tif i < entities.size() and entities[i] == e:', '_step_s1_enemy(e, i, dt, enemy_dt, active_solids)\n\t\t\tif i < entities.size() and is_same(entities[i], e):', 1)
    open(sep, "w", encoding="utf-8").write(setxt)

# 6. game_main.gd: eliminate ALL draw_arc & draw_polyline, hollow glass draw_rect, clock rotation, Dict!=Dict, LRU 3, real OpenGL Stage 8 smoke test
gmp = os.path.join(root, "scripts/game_main.gd")
gmt = open(gmp, "r", encoding="utf-8").read()
if "func _draw_safe_arc_on(" not in gmt:
    gmt = gmt.replace("while heavy_tex_lru.size() > 12:", "while heavy_tex_lru.size() > 3:", 1)
    if "ui.request_fresh_restart.connect" not in gmt:
        gmt = gmt.replace("\tui.request_retry_stage.connect(_on_retry_stage)\n", "\tui.request_retry_stage.connect(_on_retry_stage)\n\tui.request_fresh_restart.connect(_on_fresh_restart)\n", 1)
    if "func _on_fresh_restart(" not in gmt:
        gmt = gmt.replace("func _on_return_title() -> void:", """func _on_fresh_restart() -> void:
\tif not ui.in_game:
\t\treturn
\tengine.manual_fresh_restart()
\thero_land_pose_timer = 0.0
\thero_hurt_pose_timer = 0.0
\thero_was_airborne = false
\tui.refresh_hud()
\tqueue_redraw()
\tstage_box.queue_redraw()

func _on_return_title() -> void:""", 1)
    gmt = gmt.replace("func _draw_uv_tiled_on(", """func _draw_safe_arc_on(c: Control, center: Vector2, radius: float, start_ang: float, end_ang: float, _pts: int, col: Color, width: float = 1.6) -> void:
\tif radius <= 0.5 or is_nan(radius) or is_inf(radius):
\t\treturn
\tvar prev_p: Vector2 = center + Vector2(cos(start_ang), sin(start_ang)) * radius
\tfor si in range(1, 13):
\t\tvar ang_i: float = start_ang + (end_ang - start_ang) * (float(si) / 12.0)
\t\tvar cur_p: Vector2 = center + Vector2(cos(ang_i), sin(ang_i)) * radius
\t\tc.draw_line(prev_p, cur_p, col, maxf(1.0, width))
\t\tprev_p = cur_p

func _draw_safe_ring_pts_on(c: Control, pts: PackedVector2Array, col: Color, width: float = 1.4) -> void:
\tif pts.size() < 2:
\t\treturn
\tfor pi in range(pts.size() - 1):
\t\tc.draw_line(pts[pi], pts[pi + 1], col, maxf(1.0, width))

func _draw_box_frame_on(c: Control, r: Rect2, col: Color, bw: float = 1.6) -> void:
\tif r.size.x <= 1.0 or r.size.y <= 1.0:
\t\treturn
\tvar t: float = clampf(bw, 1.0, minf(r.size.x, r.size.y) * 0.45)
\tc.draw_rect(Rect2(r.position.x, r.position.y, r.size.x, t), col, true)
\tc.draw_rect(Rect2(r.position.x, r.position.y + r.size.y - t, r.size.x, t), col, true)
\tc.draw_rect(Rect2(r.position.x, r.position.y + t, t, maxf(0.0, r.size.y - t * 2.0)), col, true)
\tc.draw_rect(Rect2(r.position.x + r.size.x - t, r.position.y + t, t, maxf(0.0, r.size.y - t * 2.0)), col, true)

func _draw_uv_tiled_on(""", 1)
    gmt = gmt.replace("\tif dst_r.size.x <= 0.5 or dst_r.size.y <= 0.5:\n\t\treturn", "\tif dst_r.size.x <= 0.5 or dst_r.size.y <= 0.5 or is_nan(dst_r.size.x) or is_nan(dst_r.size.y) or is_inf(dst_r.size.x) or is_inf(dst_r.size.y):\n\t\treturn", 1)
    gmt = gmt.replace("if e2d != e and", "if not is_same(e2d, e) and", 1)
    gmt = gmt.replace('c.draw_rect(r, Color("#fde047") if tested_gp else Color(0.75, 0.95, 1.0, 0.82 * alpha_mul), false, 1.5)', '_draw_box_frame_on(c, r, Color("#fde047") if tested_gp else Color(0.75, 0.95, 1.0, 0.82 * alpha_mul), 1.6)', 1)
    gmt = gmt.replace('_draw_sprite_on(c, _tex("clock_gear" if use_gear else "clock_gold"), Rect2(ex, ey + sin(t_sec * 3.5) * 2.5, ew, eh), false, false, tint, c_rot, cam_off)', '_safe_draw_tex(c, _tex("clock_gear" if use_gear else "clock_gold"), Rect2(ex, ey + sin(t_sec * 3.5) * 2.5, ew, eh), false, tint)', 1)
    gmt = re.sub(r'\bc\.draw_arc\(', '_draw_safe_arc_on(c, ', gmt)
    gmt = re.sub(r'\bc\.draw_polyline\(', '_draw_safe_ring_pts_on(c, ', gmt)
    gmt = gmt.replace('\tsave.deaths_by_lv["8"] = 6\n\tsave.persist()\n\t_on_start_stage(8)', '\tsave.deaths_by_lv["8"] = 6\n\tsave.mid_stage_session = { "lv_id": 8, "safe_gx": 2.4, "signal_groups": null, "world_state": null }\n\tsave.persist()\n\t_on_start_stage(8)\n\tfor rf_i in range(12):\n\t\tengine.step_frame(0.016, { "shoot_pressed": rf_i == 1, "right": rf_i < 5 })\n\t\tqueue_redraw()\n\t\tstage_box.queue_redraw()\n\t\tawait get_tree().process_frame', 1)
    gmt = gmt.replace("[SMOKE TEST PASS] v5.1.0", "[SMOKE TEST PASS] v5.1.1", 1)
    open(gmp, "w", encoding="utf-8").write(gmt)

# 7. ui_director.gd & hint_blueprint_view.gd: eliminate ALL draw_arc + Title v5.1.1 stamp + Quick Unlock + Fresh Restart + font-safe symbols
hbp = os.path.join(root, "scripts/ui/hint_blueprint_view.gd")
hbt = open(hbp, "r", encoding="utf-8").read()
if "func _safe_arc(" not in hbt:
    hbt = hbt.replace("func _draw() -> void:", "func _safe_arc(center: Vector2, radius: float, col: Color, width: float = 1.4) -> void:\n\tif radius <= 0.5:\n\t\treturn\n\tvar prev_p: Vector2 = center + Vector2(radius, 0.0)\n\tfor si in range(1, 13):\n\t\tvar ang_i: float = TAU * (float(si) / 12.0)\n\t\tvar cur_p: Vector2 = center + Vector2(cos(ang_i), sin(ang_i)) * radius\n\t\tdraw_line(prev_p, cur_p, col, maxf(1.0, width))\n\t\tprev_p = cur_p\n\nfunc _draw() -> void:", 1)
    hbt = hbt.replace('draw_arc(op, pulse_r, 0.0, TAU, 20, Color(0.99, 0.88, 0.28, 0.62), 1.4)', '_safe_arc(op, pulse_r, Color(0.99, 0.88, 0.28, 0.62), 1.4)')
    hbt = hbt.replace('draw_arc(p1, 7.5, 0.0, TAU, 16, Color("#fde047"), 1.3)', '_safe_arc(p1, 7.5, Color("#fde047"), 1.3)')
    open(hbp, "w", encoding="utf-8").write(hbt)

uip = os.path.join(root, "scripts/ui/ui_director.gd")
uit = open(uip, "r", encoding="utf-8").read()
if "func _ui_safe_ring(" not in uit:
    uit = uit.replace("func _tex(", "func _ui_safe_ring(c: Control, center: Vector2, radius: float, col: Color, width: float = 1.6) -> void:\n\tif c == null or radius <= 0.5:\n\t\treturn\n\tvar prev_p: Vector2 = center + Vector2(radius, 0.0)\n\tfor si in range(1, 13):\n\t\tvar ang_i: float = TAU * (float(si) / 12.0)\n\t\tvar cur_p: Vector2 = center + Vector2(cos(ang_i), sin(ang_i)) * radius\n\t\tc.draw_line(prev_p, cur_p, col, maxf(1.0, width))\n\t\tprev_p = cur_p\n\nfunc _tex(", 1)
    uit = uit.replace('touch_overlay.draw_arc(draw_r.get_center(), minf(draw_r.size.x, draw_r.size.y) * 0.50, 0.0, TAU, 36, Color(glow_c.r, glow_c.g, glow_c.b, 0.78), 2.2)', '_ui_safe_ring(touch_overlay, draw_r.get_center(), minf(draw_r.size.x, draw_r.size.y) * 0.50, Color(glow_c.r, glow_c.g, glow_c.b, 0.78), 2.2)')
    uit = uit.replace('c.draw_arc(center, rad, 0.0, TAU, 16, rim_c, 1.6 if earned else 1.0)', '_ui_safe_ring(c, center, rad, rim_c, 1.6 if earned else 1.0)')
    uit = uit.replace('clear_medals_canvas.draw_arc(center, ring_r, 0.0, TAU, 32, Color(1.0, 0.92, 0.38, (1.0 - rp) * 0.85), 2.4)', '_ui_safe_ring(clear_medals_canvas, center, ring_r, Color(1.0, 0.92, 0.38, (1.0 - rp) * 0.85), 2.4)')
if "v5.1.1 · HD" not in uit:
    if "signal request_fresh_restart" not in uit:
        uit = uit.replace("signal request_retry_stage()\n", "signal request_retry_stage()\nsignal request_fresh_restart()\n", 1)
    uit = uit.replace('\tmenu_vbox.add_child(btn_exit_img)', '\tmenu_vbox.add_child(btn_exit_img)\n\tvar ver_lbl: Label = Label.new()\n\tver_lbl.position = Vector2(56.0, 378.0)\n\tver_lbl.size = Vector2(252.0, 22.0)\n\tver_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER\n\tver_lbl.text = "v5.1.1 · HD 150-STAGE EDITION"\n\tver_lbl.add_theme_font_size_override("font_size", 11)\n\tver_lbl.add_theme_color_override("font_color", Color(0.40, 0.91, 0.98, 0.82))\n\tleft_col.add_child(ver_lbl)', 1)
    uit = uit.replace('\tr_ast.add_child(b_ast)', '\tr_ast.add_child(b_ast)\n\tvar r_jmp: HBoxContainer = _make_setting_row("ui_grid", _tr("换包/重装进度一键恢复", "Quick Progress Restore"))\n\tfor tgt_lv in [8, 50, 80]:\n\t\tvar b_ul: Button = Button.new()\n\t\tb_ul.mouse_filter = Control.MOUSE_FILTER_PASS\n\t\tb_ul.text = _tr("解锁%03d关" % tgt_lv, "LV.%03d" % tgt_lv)\n\t\tvar cap_tgt: int = tgt_lv\n\t\tb_ul.pressed.connect(func() -> void:\n\t\t\tif save != null and save.has_method("unlock_up_to_stage"): save.unlock_up_to_stage(cap_tgt)\n\t\t\taudio.play_named("coin", 1.1)\n\t\t\tpush_toast(_tr("已解锁至第 %03d 关！" % cap_tgt, "Unlocked LV.%03d!" % cap_tgt), "ui_grid", "#4ade80")\n\t\t\t_refresh_options_contents()\n\t\t)\n\t\tr_jmp.add_child(b_ul)', 1)
    uit = uit.replace('\tbtn_row.add_child(btn_death_hint)\n\n\tbtn_death_hall = Button.new()', '\tbtn_row.add_child(btn_death_hint)\n\n\tvar btn_death_fresh: Button = Button.new()\n\tbtn_death_fresh.custom_minimum_size = Vector2(108.0, 40.0)\n\tbtn_death_fresh.text = "↺ 起点重开"\n\tbtn_death_fresh.pressed.connect(func() -> void:\n\t\taudio.play_named("block", 1.06)\n\t\tclose_all_modals(true)\n\t\trequest_fresh_restart.emit()\n\t)\n\tbtn_row.add_child(btn_death_fresh)\n\n\tbtn_death_hall = Button.new()', 1)
    uit = uit.replace("🔒", "◆").replace("💡", "★")
open(uip, "w", encoding="utf-8").write(uit)

# 8. ci_compile_godot4_v4.sh: Xvfb real OpenGL smoke test + permanent committed keystore + v5.1.1 + strict old-package cleanup
cip = os.path.join(root, "ci_compile_godot4_v4.sh")
cit = open(cip, "r", encoding="utf-8").read()
cit = cit.replace("fonts-dejavu-core zip unzip", "fonts-dejavu-core zip unzip xvfb libgl1-mesa-dri libegl1 mesa-utils")
cit = cit.replace("libegl1-mesa", "libegl1")
cit = cit.replace('timeout 180 "$GODOT_BIN" --headless --path "$WORK_DIR/project" --import || true\ntimeout 120 "$GODOT_BIN" --headless --path "$WORK_DIR/project" --import || true\nSMOKE_LOG="$WORK_DIR/smoke.log"\ntimeout 150 "$GODOT_BIN" --headless --path "$WORK_DIR/project" -- --smoke-test 2>&1 | tee "$SMOKE_LOG"',
                  'timeout 240 "$GODOT_BIN" --headless --path "$WORK_DIR/project" --import\nSMOKE_LOG="$WORK_DIR/smoke.log"\nxvfb-run -a -s "-screen 0 1280x720x24" env LIBGL_ALWAYS_SOFTWARE=1 timeout 180 "$GODOT_BIN" --rendering-driver opengl3 --audio-driver Dummy --path "$WORK_DIR/project" -- --smoke-test 2>&1 | tee "$SMOKE_LOG"')
cit = cit.replace('  rm -f "$HOME/.android/debug.keystore" "$WORK_DIR/release.keystore"\n  K_PASS="godchard123"\n  keytool -genkeypair -v -keystore "$HOME/.android/debug.keystore" -alias androiddebugkey -keyalg RSA -keysize 2048 -validity 10000 -storepass android -keypass android -dname "CN=Android Debug,O=Android,C=US"\n  keytool -genkeypair -v -keystore "$WORK_DIR/release.keystore" -alias godchard -keyalg RSA -keysize 2048 -validity 10000 -storepass "$K_PASS" -keypass "$K_PASS" -dname "CN=Godchard Adventure,O=Qingxuan,C=CN"',
                  '  K_PASS="godchard123"\n  [ -f "$HOME/.android/debug.keystore" ] || keytool -genkeypair -v -keystore "$HOME/.android/debug.keystore" -alias androiddebugkey -keyalg RSA -keysize 2048 -validity 10000 -storepass android -keypass android -dname "CN=Android Debug,O=Android,C=US"\n  mkdir -p "$PROJ_DIR/config"\n  [ -f "$PROJ_DIR/config/godchard_release.keystore" ] || keytool -genkeypair -v -keystore "$PROJ_DIR/config/godchard_release.keystore" -alias godchard -keyalg RSA -keysize 2048 -validity 10000 -storepass "$K_PASS" -keypass "$K_PASS" -dname "CN=Godchard Adventure Permanent,O=Qingxuan,C=CN"\n  cp "$PROJ_DIR/config/godchard_release.keystore" "$WORK_DIR/release.keystore"')
cit = cit.replace('config/version="5.1.0"', 'config/version="5.1.1"')
cit = cit.replace("v5.1.0", "v5.1.1").replace("code=510", "code=511").replace("notes_v510.md", "notes_v511.md")
if 'git rm -rf --ignore-unmatch apk pc 2>/dev/null || true\n      rm -rf apk pc\n      mkdir -p apk' not in cit:
    cit = cit.replace('      mkdir -p apk\n      cp "$OUT_APK"', '      git rm -rf --ignore-unmatch apk pc 2>/dev/null || true\n      rm -rf apk pc\n      mkdir -p apk\n      cp "$OUT_APK"', 1)
if 'git add -A apk godot4-edition/config' not in cit:
    cit = cit.replace('git add -A apk', 'mkdir -p godot4-edition/config && cp -f "$PROJ_DIR/config/godchard_release.keystore" godot4-edition/config/godchard_release.keystore && git add -A apk godot4-edition/config', 1)
cit = cit.replace('DIST_DIR="${PROJ_DIR}/dist"', 'DIST_DIR="${WORK_DIR}/dist"')
open(cip, "w", encoding="utf-8").write(cit)
print("[UPGRADE v5.1.1 OK]")
    p = os.path.join(root, rel)
    txt = open(p, "r", encoding="utf-8").read()
    for old, new in pairs:
        if new not in txt:
            assert old in txt, f"Pattern missing in {rel}: {old[:60]!r}"
            txt = txt.replace(old, new, 1)
    open(p, "w", encoding="utf-8").write(txt)

# 1. Sanitize underscore UIDs in ALL .import & .tscn files
for imp_p in sorted(glob.glob(os.path.join(root, "**/*.import"), recursive=True) + glob.glob(os.path.join(root, "**/*.tscn"), recursive=True)):
    t = open(imp_p, "r", encoding="utf-8").read()
    nt = re.sub(r'\nuid="uid://[^"]*_[^"]*"', "", t)
    nt = re.sub(r' uid="uid://[^"]*_[^"]*"', "", nt)
    if nt != t:
        open(imp_p, "w", encoding="utf-8").write(nt)

# 2. Version 5.1.1 & export_presets.cfg
mp = os.path.join(root, "data/game_metadata.json")
md = json.load(open(mp, "r", encoding="utf-8"))
md["version"] = "5.1.1"
open(mp, "w", encoding="utf-8").write(json.dumps(md, ensure_ascii=False, indent=2) + "\n")

pgp = os.path.join(root, "project.godot")
open(pgp, "w", encoding="utf-8").write(re.sub(r'config/version="[^"]*"', 'config/version="5.1.1"', open(pgp, "r", encoding="utf-8").read()))

epp = os.path.join(root, "export_presets.cfg")
ept = open(epp, "r", encoding="utf-8").read()
for a, b in [
    ('package/retain_data_on_uninstall=false', 'package/retain_data_on_uninstall=true'),
    ('version/code=510', 'version/code=511'),
    ('version/name="5.1.0"', 'version/name="5.1.1"'),
    ('export_path="../GodchardAdventure-Android-v5.0.0-release.apk"', 'export_path="../GodchardAdventure-Android-v5.1.1-release.apk"'),
    ('include_filter="*.json, *.bin, *.ttf, *.png, *.jpg, *.jpeg, *.ogg, *.wav"', 'include_filter="*.json, *.bin, *.ttf, *.ogg, *.wav"'),
    ('exclude_filter="data/levels_act*.json, docs/*, ci_compile_godot4_v4.sh, .github/*, *.md"', 'exclude_filter="data/levels_act*.json, docs/*, config/*, upgrade_v511.py, ci_compile_godot4_v4.sh, .github/*, *.md"'),
]:
    ept = ept.replace(a, b)
open(epp, "w", encoding="utf-8").write(ept)

# 3. save_manager.gd: null-safe mid_stage_session + lightweight 2-slot persist + unlock_up_to_stage
patch_file("scripts/core/save_manager.gd", [
    ('\tif typeof(d.get("mid_stage_session", null)) == TYPE_DICTIONARY:\n\t\tmid_stage_session = d["mid_stage_session"].duplicate(true)',
     '\tif typeof(d.get("mid_stage_session", null)) == TYPE_DICTIONARY:\n\t\tvar raw_ms: Dictionary = d["mid_stage_session"]\n\t\tmid_stage_session = {}\n\t\tfor mk in raw_ms.keys():\n\t\t\tif raw_ms[mk] != null:\n\t\t\t\tmid_stage_session[str(mk)] = raw_ms[mk].duplicate(true) if typeof(raw_ms[mk]) in [TYPE_DICTIONARY, TYPE_ARRAY] else raw_ms[mk]'),
])
smp = os.path.join(root, "scripts/core/save_manager.gd")
smt = open(smp, "r", encoding="utf-8").read()
if "func unlock_up_to_stage(" not in smt:
    i0 = smt.index("func persist() -> void:")
    i1 = smt.index("func is_stage_cleared(")
    smt = smt[:i0] + """func persist() -> void:
\tvar payload: Dictionary = build_save_payload()
\tvar json_text: String = JSON.stringify(payload)
\t_write_text_file(PRIMARY_SAVE_PATH, json_text)
\t_write_text_file(BACKUP_SAVE_PATH, json_text)

func unlock_up_to_stage(target_stage: int) -> void:
\tvar capped: int = clampi(target_stage, 1, 150)
\tfor lv_i in range(1, capped):
\t\tvar ks: String = str(lv_i)
\t\tcleared[ks] = true
\t\tif int(best_stars.get(ks, 0)) < 3:
\t\t\tbest_stars[ks] = 3
\t\tif not medals_by_lv.has(ks) or typeof(medals_by_lv[ks]) != TYPE_DICTIONARY:
\t\t\tmedals_by_lv[ks] = { "copper": true, "silver": true, "gold": false, "anti_troll": false }
\tunlocked_max = maxi(unlocked_max, capped)
\tlast_lv = capped
\tif capped > 50:
\t\tmagic_sword_unlocked = true
\tmid_stage_session = {}
\tpersist()

""" + smt[i1:]
    open(smp, "w", encoding="utf-8").write(smt)

# 4. world_state.gd, sector_1_2_mechanics.gd, sector_3_arcadia.gd
patch_file("scripts/core/world_state.gd", [
    ('if not cp.is_empty():\n\t\trestore_checkpoint_snapshot(cp.get("world_state", {}))',
     'if not cp.is_empty() and typeof(cp.get("world_state", null)) == TYPE_DICTIONARY:\n\t\trestore_checkpoint_snapshot(cp["world_state"])'),
    ('\telif scope == "mech_freeze":\n\t\tmech_time_scale = 0.0 if active else 1.0',
     '\telif scope == "mech_freeze":\n\t\tif group_id == "":\n\t\t\tmech_time_scale = 0.0 if active else 1.0'),
    ('if ts2 != hs0:', 'if not is_same(ts2, hs0):'),
    ('func restore_checkpoint_snapshot(snap: Dictionary) -> void:\n\tif snap.is_empty():\n\t\treturn',
     'func restore_checkpoint_snapshot(snap_v: Variant) -> void:\n\tif typeof(snap_v) != TYPE_DICTIONARY:\n\t\treturn\n\tvar snap: Dictionary = snap_v\n\tif snap.is_empty():\n\t\treturn'),
])

patch_file("scripts/sectors/sector_1_2_mechanics.gd", [
    ('var init_sig: Dictionary = props.get("initSignals", {})', 'var init_sig: Dictionary = props["initSignals"] if typeof(props.get("initSignals", null)) == TYPE_DICTIONARY else {}'),
    ('if not cp.is_empty() and cp.has("signal_groups"):', 'if not cp.is_empty() and typeof(cp.get("signal_groups", null)) == TYPE_DICTIONARY:'),
    ('var init_pol: Dictionary = props.get("initPolarity", {})', 'var init_pol: Dictionary = props["initPolarity"] if typeof(props.get("initPolarity", null)) == TYPE_DICTIONARY else {}'),
    ('if not cp.is_empty() and cp.has("polarity_groups"):', 'if not cp.is_empty() and typeof(cp.get("polarity_groups", null)) == TYPE_DICTIONARY:'),
    ('if not cp.is_empty() and cp.has("seq_progress"):', 'if not cp.is_empty() and typeof(cp.get("seq_progress", null)) == TYPE_DICTIONARY:'),
    ('if not cp.is_empty() and cp.has("purified_save_keys"):', 'if not cp.is_empty() and typeof(cp.get("purified_save_keys", null)) == TYPE_DICTIONARY:'),
    ('"tested": false, "revealed_fake": false,\n\t\t\t"layer": layer_val, "broken": false', '"tested": false, "revealed_fake": false,\n\t\t\t"layer": layer_val, "broken": bool(eng.broken_solid_keys.get(key, false))'),
    ('and eng.entities[idx] == e:', 'and is_same(eng.entities[idx], e):'),
])

patch_file("scripts/sectors/sector_3_arcadia.gd", [('if oth_c != s and', 'if not is_same(oth_c, s) and')])

# 5. stage_engine.gd
sep = os.path.join(root, "scripts/core/stage_engine.gd")
setxt = open(sep, "r", encoding="utf-8").read()
if "func _safe_dup_dict(" not in setxt:
    setxt = setxt.replace("func start_stage(stage_id: int) -> void:", "func _safe_dup_dict(v: Variant) -> Dictionary:\n\tif typeof(v) == TYPE_DICTIONARY:\n\t\treturn (v as Dictionary).duplicate(true)\n\treturn {}\n\nfunc start_stage(stage_id: int) -> void:", 1)
    setxt = setxt.replace("\t\tsave.last_lv = lv_id\n\t\tsave.persist()\n\t\ttotal_lv_deaths", "\t\tsave.last_lv = lv_id\n\t\ttotal_lv_deaths", 1)
    ms0 = setxt.index('\tif save != null and typeof(save.mid_stage_session) == TYPE_DICTIONARY')
    ms1 = setxt.index('\tif event_bus != null:', ms0)
    setxt = setxt[:ms0] + """\tif save != null and typeof(save.mid_stage_session) == TYPE_DICTIONARY and int(save.mid_stage_session.get("lv_id", -1)) == lv_id:
\t\tvar ms: Dictionary = save.mid_stage_session
\t\tif typeof(ms.get("active_checkpoint", null)) == TYPE_DICTIONARY and not (ms["active_checkpoint"] as Dictionary).is_empty():
\t\t\tactive_checkpoint = _safe_dup_dict(ms.get("active_checkpoint", {}))
\t\telif float(ms.get("safe_gx", -999.0)) > -900.0 and float(ms.get("safe_gy", -999.0)) > -900.0:
\t\t\tvar bounds_ms: Dictionary = _safe_dup_dict(lv_data.get("bounds", { "minX": -2.0, "maxX": 60.0 }))
\t\t\tactive_checkpoint = {
\t\t\t\t"x": clampf(float(ms.get("safe_gx", 2.0)), float(bounds_ms.get("minX", -2.0)) + 0.5, float(bounds_ms.get("maxX", 60.0)) - 1.0),
\t\t\t\t"y": clampf(float(ms.get("safe_gy", 2.0)), -2.0, 24.0),
\t\t\t\t"layer": int(ms.get("layer", 0)),
\t\t\t\t"signal_groups": _safe_dup_dict(ms.get("signal_groups", {})),
\t\t\t\t"polarity_groups": _safe_dup_dict(ms.get("polarity_groups", {})),
\t\t\t\t"s3_valves": _safe_dup_dict(ms.get("s3_valves", {})),
\t\t\t\t"s3_sundial_phase": bool(ms.get("s3_sundial_phase", false)),
\t\t\t\t"broken_solid_keys": _safe_dup_dict(ms.get("broken_solid_keys", {})),
\t\t\t\t"fired_logic_ids": _safe_dup_dict(ms.get("fired_logic_ids", {})),
\t\t\t\t"world_state": _safe_dup_dict(ms.get("world_state", {}))
\t\t\t}
\t\trevealed_invis_keys = _safe_dup_dict(ms.get("revealed_invis_keys", {}))
\t\tattempt_deaths = int(ms.get("attempt_deaths", 0))
""" + setxt[ms1:]
    for k_cp in ["filled_slot_keys", "consumed_carry_keys", "broken_solid_keys", "fired_logic_ids"]:
        setxt = setxt.replace(f'active_checkpoint.get("{k_cp}", {{}}).duplicate(true)', f'_safe_dup_dict(active_checkpoint.get("{k_cp}", {{}}))')
    setxt = setxt.replace('\t\t\t"skin": str(o.get("skin", "")),\n\t\t\t"rotatable": bool(o.get("rotatable", false)),', '\t\t\t"skin": str(o.get("skin", "")),\n\t\t\t"wireGroup": str(o.get("wireGroup", "")),\n\t\t\t"group": str(o.get("group", "")),\n\t\t\t"move_t": 0.0,\n\t\t\t"rotatable": bool(o.get("rotatable", false)),', 1)
    setxt = setxt.replace('\t\t\tvar ph: float = 0.5 - 0.5 * cos(move_time * mspd)', '\t\t\tvar wg_s: String = str(s_m.get("wireGroup", s_m.get("group", "")))\n\t\t\tvar wg_frozen: bool = wg_s != "" and world_state != null and world_state.clock_scopes.has(wg_s) and str((world_state.clock_scopes[wg_s] as Dictionary).get("scope", "")) == "mech_freeze" and bool((world_state.clock_scopes[wg_s] as Dictionary).get("active", false))\n\t\t\tif not wg_frozen:\n\t\t\t\ts_m["move_t"] = float(s_m.get("move_t", 0.0)) + mech_dt * (1.0 if world_state.mech_time_scale >= 0.0 else -1.0)\n\t\t\tvar ph: float = 0.5 - 0.5 * cos(float(s_m.get("move_t", 0.0)) * mspd)', 1)
    setxt = setxt.replace('\t_step_core_entities(dt, enemy_dt, prev_y, active_solids, inp)', '\t_step_core_entities(dt, world_dt, enemy_dt, prev_y, active_solids, inp)', 1)
    setxt = setxt.replace('\t\tauto_save_timer += dt\n\t\tif auto_save_timer >= 3.5:\n\t\t\tauto_save_timer = 0.0\n\t\t\tflush_mid_stage_save()\n', '', 1)
    setxt = setxt.replace('if s_chk == ignore_s or', 'if is_same(s_chk, ignore_s) or', 1)
    setxt = setxt.replace('\t\t\t\tif st == "mirror":\n', '\t\t\t\tif st == "mirror":\n\t\t\t\t\tvar m_key_cur: String = str(s.get("key", s.get("uuid", "")))\n\t\t\t\t\tif m_key_cur != "" and str(b.get("last_mirror_key", "")) == m_key_cur:\n\t\t\t\t\t\tbreak\n\t\t\t\t\tb["last_mirror_key"] = m_key_cur\n', 1)
    setxt = setxt.replace('\t\t\t\t\tfire_logic_event(str(s.get("uuid", "")), "on_bullet_reflect", {})', '\t\t\t\t\tfire_logic_event(str(s.get("uuid", "")), "on_bullet_reflect", {})\n\t\t\t\t\tbreak', 1)
    setxt = setxt.replace('if c_scope == "mech_freeze":\n\t\t\t\t\t\t\tplat_freeze_timer = 5.5 if next_clk_on else 0.0', 'if c_scope == "mech_freeze" and str(e.get("group", "")) == "":\n\t\t\t\t\t\t\tplat_freeze_timer = 5.5 if next_clk_on else 0.0', 1)
    setxt = setxt.replace('func _step_core_entities(dt: float, world_dt: float, prev_y: float, active_solids: Array, inp: Dictionary) -> void:', 'func _step_core_entities(dt: float, world_dt: float, enemy_dt: float, prev_y: float, active_solids: Array, inp: Dictionary) -> void:', 1)
    setxt = setxt.replace('_step_s1_enemy(e, i, dt, world_dt, active_solids)\n\t\t\tif i < entities.size() and entities[i] == e:', '_step_s1_enemy(e, i, dt, enemy_dt, active_solids)\n\t\t\tif i < entities.size() and is_same(entities[i], e):', 1)
    open(sep, "w", encoding="utf-8").write(setxt)

# 6. game_main.gd: eliminate ALL draw_arc & draw_polyline, hollow glass draw_rect, clock rotation, Dict!=Dict, LRU 3, fresh restart, real OpenGL Stage 8 smoke test
gmp = os.path.join(root, "scripts/game_main.gd")
gmt = open(gmp, "r", encoding="utf-8").read()
if "func _draw_safe_arc_on(" not in gmt:
    gmt = gmt.replace("while heavy_tex_lru.size() > 12:", "while heavy_tex_lru.size() > 3:", 1)
    gmt = gmt.replace("\tui.request_retry_stage.connect(_on_retry_stage)\n", "\tui.request_retry_stage.connect(_on_retry_stage)\n\tui.request_fresh_restart.connect(_on_fresh_restart)\n", 1)
    gmt = gmt.replace("func _on_return_title() -> void:", """func _on_fresh_restart() -> void:
\tif not ui.in_game:
\t\treturn
\tengine.manual_fresh_restart()
\thero_land_pose_timer = 0.0
\thero_hurt_pose_timer = 0.0
\thero_was_airborne = false
\tui.refresh_hud()
\tqueue_redraw()
\tstage_box.queue_redraw()

func _on_return_title() -> void:""", 1)
    gmt = gmt.replace("func _draw_uv_tiled_on(", """func _draw_safe_arc_on(c: Control, center: Vector2, radius: float, start_ang: float, end_ang: float, _pts: int, col: Color, width: float = 1.6) -> void:
\tif radius <= 0.5 or is_nan(radius) or is_inf(radius):
\t\treturn
\tvar prev_p: Vector2 = center + Vector2(cos(start_ang), sin(start_ang)) * radius
\tfor si in range(1, 13):
\t\tvar ang_i: float = start_ang + (end_ang - start_ang) * (float(si) / 12.0)
\t\tvar cur_p: Vector2 = center + Vector2(cos(ang_i), sin(ang_i)) * radius
\t\tc.draw_line(prev_p, cur_p, col, maxf(1.0, width))
\t\tprev_p = cur_p

func _draw_safe_ring_pts_on(c: Control, pts: PackedVector2Array, col: Color, width: float = 1.4) -> void:
\tif pts.size() < 2:
\t\treturn
\tfor pi in range(pts.size() - 1):
\t\tc.draw_line(pts[pi], pts[pi + 1], col, maxf(1.0, width))

func _draw_box_frame_on(c: Control, r: Rect2, col: Color, bw: float = 1.6) -> void:
\tif r.size.x <= 1.0 or r.size.y <= 1.0:
\t\treturn
\tvar t: float = clampf(bw, 1.0, minf(r.size.x, r.size.y) * 0.45)
\tc.draw_rect(Rect2(r.position.x, r.position.y, r.size.x, t), col, true)
\tc.draw_rect(Rect2(r.position.x, r.position.y + r.size.y - t, r.size.x, t), col, true)
\tc.draw_rect(Rect2(r.position.x, r.position.y + t, t, maxf(0.0, r.size.y - t * 2.0)), col, true)
\tc.draw_rect(Rect2(r.position.x + r.size.x - t, r.position.y + t, t, maxf(0.0, r.size.y - t * 2.0)), col, true)

func _draw_uv_tiled_on(""", 1)
    gmt = gmt.replace("\tif dst_r.size.x <= 0.5 or dst_r.size.y <= 0.5:\n\t\treturn", "\tif dst_r.size.x <= 0.5 or dst_r.size.y <= 0.5 or is_nan(dst_r.size.x) or is_nan(dst_r.size.y) or is_inf(dst_r.size.x) or is_inf(dst_r.size.y):\n\t\treturn", 1)
    gmt = gmt.replace("if e2d != e and", "if not is_same(e2d, e) and", 1)
    gmt = gmt.replace('c.draw_rect(r, Color("#fde047") if tested_gp else Color(0.75, 0.95, 1.0, 0.82 * alpha_mul), false, 1.5)', '_draw_box_frame_on(c, r, Color("#fde047") if tested_gp else Color(0.75, 0.95, 1.0, 0.82 * alpha_mul), 1.6)', 1)
    gmt = gmt.replace('_draw_sprite_on(c, _tex("clock_gear" if use_gear else "clock_gold"), Rect2(ex, ey + sin(t_sec * 3.5) * 2.5, ew, eh), false, false, tint, c_rot, cam_off)', '_safe_draw_tex(c, _tex("clock_gear" if use_gear else "clock_gold"), Rect2(ex, ey + sin(t_sec * 3.5) * 2.5, ew, eh), false, tint)', 1)
    gmt = re.sub(r'\bc\.draw_arc\(', '_draw_safe_arc_on(c, ', gmt)
    gmt = re.sub(r'\bc\.draw_polyline\(', '_draw_safe_ring_pts_on(c, ', gmt)
    gmt = gmt.replace('\tsave.deaths_by_lv["8"] = 6\n\tsave.persist()\n\t_on_start_stage(8)', '\tsave.deaths_by_lv["8"] = 6\n\tsave.mid_stage_session = { "lv_id": 8, "safe_gx": 2.4, "signal_groups": null, "world_state": null }\n\tsave.persist()\n\t_on_start_stage(8)\n\tfor rf_i in range(12):\n\t\tengine.step_frame(0.016, { "shoot_pressed": rf_i == 1, "right": rf_i < 5 })\n\t\tqueue_redraw()\n\t\tstage_box.queue_redraw()\n\t\tawait get_tree().process_frame', 1)
    gmt = gmt.replace("[SMOKE TEST PASS] v5.1.0", "[SMOKE TEST PASS] v5.1.1", 1)
    open(gmp, "w", encoding="utf-8").write(gmt)

# 7. ui_director.gd & hint_blueprint_view.gd: eliminate ALL draw_arc + Title v5.1.1 stamp + Quick Unlock + Fresh Restart + font-safe symbols
hbp = os.path.join(root, "scripts/ui/hint_blueprint_view.gd")
hbt = open(hbp, "r", encoding="utf-8").read()
if "func _safe_arc(" not in hbt:
    hbt = hbt.replace("func _draw() -> void:", "func _safe_arc(center: Vector2, radius: float, col: Color, width: float = 1.4) -> void:\n\tif radius <= 0.5:\n\t\treturn\n\tvar prev_p: Vector2 = center + Vector2(radius, 0.0)\n\tfor si in range(1, 13):\n\t\tvar ang_i: float = TAU * (float(si) / 12.0)\n\t\tvar cur_p: Vector2 = center + Vector2(cos(ang_i), sin(ang_i)) * radius\n\t\tdraw_line(prev_p, cur_p, col, maxf(1.0, width))\n\t\tprev_p = cur_p\n\nfunc _draw() -> void:", 1)
    hbt = hbt.replace('draw_arc(op, pulse_r, 0.0, TAU, 20, Color(0.99, 0.88, 0.28, 0.62), 1.4)', '_safe_arc(op, pulse_r, Color(0.99, 0.88, 0.28, 0.62), 1.4)')
    hbt = hbt.replace('draw_arc(p1, 7.5, 0.0, TAU, 16, Color("#fde047"), 1.3)', '_safe_arc(p1, 7.5, Color("#fde047"), 1.3)')
    open(hbp, "w", encoding="utf-8").write(hbt)

uip = os.path.join(root, "scripts/ui/ui_director.gd")
uit = open(uip, "r", encoding="utf-8").read()
if "func _ui_safe_ring(" not in uit:
    uit = uit.replace("func _tex(", "func _ui_safe_ring(c: Control, center: Vector2, radius: float, col: Color, width: float = 1.6) -> void:\n\tif c == null or radius <= 0.5:\n\t\treturn\n\tvar prev_p: Vector2 = center + Vector2(radius, 0.0)\n\tfor si in range(1, 13):\n\t\tvar ang_i: float = TAU * (float(si) / 12.0)\n\t\tvar cur_p: Vector2 = center + Vector2(cos(ang_i), sin(ang_i)) * radius\n\t\tc.draw_line(prev_p, cur_p, col, maxf(1.0, width))\n\t\tprev_p = cur_p\n\nfunc _tex(", 1)
    uit = uit.replace('touch_overlay.draw_arc(draw_r.get_center(), minf(draw_r.size.x, draw_r.size.y) * 0.50, 0.0, TAU, 36, Color(glow_c.r, glow_c.g, glow_c.b, 0.78), 2.2)', '_ui_safe_ring(touch_overlay, draw_r.get_center(), minf(draw_r.size.x, draw_r.size.y) * 0.50, Color(glow_c.r, glow_c.g, glow_c.b, 0.78), 2.2)')
    uit = uit.replace('c.draw_arc(center, rad, 0.0, TAU, 16, rim_c, 1.6 if earned else 1.0)', '_ui_safe_ring(c, center, rad, rim_c, 1.6 if earned else 1.0)')
    uit = uit.replace('clear_medals_canvas.draw_arc(center, ring_r, 0.0, TAU, 32, Color(1.0, 0.92, 0.38, (1.0 - rp) * 0.85), 2.4)', '_ui_safe_ring(clear_medals_canvas, center, ring_r, Color(1.0, 0.92, 0.38, (1.0 - rp) * 0.85), 2.4)')
if "v5.1.1 · HD" not in uit:
    uit = uit.replace("signal request_retry_stage()\n", "signal request_retry_stage()\nsignal request_fresh_restart()\n", 1)
    uit = uit.replace('\tmenu_vbox.add_child(btn_exit_img)', '\tmenu_vbox.add_child(btn_exit_img)\n\tvar ver_lbl: Label = Label.new()\n\tver_lbl.position = Vector2(56.0, 378.0)\n\tver_lbl.size = Vector2(252.0, 22.0)\n\tver_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER\n\tver_lbl.text = "v5.1.1 · HD 150-STAGE EDITION"\n\tver_lbl.add_theme_font_size_override("font_size", 11)\n\tver_lbl.add_theme_color_override("font_color", Color(0.40, 0.91, 0.98, 0.82))\n\tleft_col.add_child(ver_lbl)', 1)
    uit = uit.replace('\tr_ast.add_child(b_ast)', '\tr_ast.add_child(b_ast)\n\tvar r_jmp: HBoxContainer = _make_setting_row("ui_grid", _tr("换包/重装进度一键恢复", "Quick Progress Restore"))\n\tfor tgt_lv in [8, 50, 80]:\n\t\tvar b_ul: Button = Button.new()\n\t\tb_ul.mouse_filter = Control.MOUSE_FILTER_PASS\n\t\tb_ul.text = _tr("解锁%03d关" % tgt_lv, "LV.%03d" % tgt_lv)\n\t\tvar cap_tgt: int = tgt_lv\n\t\tb_ul.pressed.connect(func() -> void:\n\t\t\tif save != null and save.has_method("unlock_up_to_stage"): save.unlock_up_to_stage(cap_tgt)\n\t\t\taudio.play_named("coin", 1.1)\n\t\t\tpush_toast(_tr("已解锁至第 %03d 关！" % cap_tgt, "Unlocked LV.%03d!" % cap_tgt), "ui_grid", "#4ade80")\n\t\t\t_refresh_options_contents()\n\t\t)\n\t\tr_jmp.add_child(b_ul)', 1)
    uit = uit.replace('\tbtn_row.add_child(btn_death_hint)\n\n\tbtn_death_hall = Button.new()', '\tbtn_row.add_child(btn_death_hint)\n\n\tvar btn_death_fresh: Button = Button.new()\n\tbtn_death_fresh.custom_minimum_size = Vector2(108.0, 40.0)\n\tbtn_death_fresh.text = "↺ 起点重开"\n\tbtn_death_fresh.pressed.connect(func() -> void:\n\t\taudio.play_named("block", 1.06)\n\t\tclose_all_modals(true)\n\t\trequest_fresh_restart.emit()\n\t)\n\tbtn_row.add_child(btn_death_fresh)\n\n\tbtn_death_hall = Button.new()', 1)
    uit = uit.replace("🔒", "◆").replace("💡", "★")
open(uip, "w", encoding="utf-8").write(uit)

# 8. ci_compile_godot4_v4.sh: Xvfb real OpenGL smoke test + permanent committed keystore + v5.1.1 + strict old-package cleanup
cip = os.path.join(root, "ci_compile_godot4_v4.sh")
cit = open(cip, "r", encoding="utf-8").read()
cit = cit.replace("fonts-dejavu-core zip unzip", "fonts-dejavu-core zip unzip xvfb libgl1-mesa-dri libegl1 mesa-utils")
cit = cit.replace("libegl1-mesa", "libegl1")
cit = cit.replace('timeout 180 "$GODOT_BIN" --headless --path "$WORK_DIR/project" --import || true\ntimeout 120 "$GODOT_BIN" --headless --path "$WORK_DIR/project" --import || true\nSMOKE_LOG="$WORK_DIR/smoke.log"\ntimeout 150 "$GODOT_BIN" --headless --path "$WORK_DIR/project" -- --smoke-test 2>&1 | tee "$SMOKE_LOG"',
                  'timeout 240 "$GODOT_BIN" --headless --path "$WORK_DIR/project" --import\nSMOKE_LOG="$WORK_DIR/smoke.log"\nxvfb-run -a -s "-screen 0 1280x720x24" env LIBGL_ALWAYS_SOFTWARE=1 timeout 180 "$GODOT_BIN" --rendering-driver opengl3 --audio-driver Dummy --path "$WORK_DIR/project" -- --smoke-test 2>&1 | tee "$SMOKE_LOG"')
cit = cit.replace('  rm -f "$HOME/.android/debug.keystore" "$WORK_DIR/release.keystore"\n  K_PASS="godchard123"\n  keytool -genkeypair -v -keystore "$HOME/.android/debug.keystore" -alias androiddebugkey -keyalg RSA -keysize 2048 -validity 10000 -storepass android -keypass android -dname "CN=Android Debug,O=Android,C=US"\n  keytool -genkeypair -v -keystore "$WORK_DIR/release.keystore" -alias godchard -keyalg RSA -keysize 2048 -validity 10000 -storepass "$K_PASS" -keypass "$K_PASS" -dname "CN=Godchard Adventure,O=Qingxuan,C=CN"',
                  '  K_PASS="godchard123"\n  [ -f "$HOME/.android/debug.keystore" ] || keytool -genkeypair -v -keystore "$HOME/.android/debug.keystore" -alias androiddebugkey -keyalg RSA -keysize 2048 -validity 10000 -storepass android -keypass android -dname "CN=Android Debug,O=Android,C=US"\n  mkdir -p "$PROJ_DIR/config"\n  [ -f "$PROJ_DIR/config/godchard_release.keystore" ] || keytool -genkeypair -v -keystore "$PROJ_DIR/config/godchard_release.keystore" -alias godchard -keyalg RSA -keysize 2048 -validity 10000 -storepass "$K_PASS" -keypass "$K_PASS" -dname "CN=Godchard Adventure Permanent,O=Qingxuan,C=CN"\n  cp "$PROJ_DIR/config/godchard_release.keystore" "$WORK_DIR/release.keystore"')
cit = cit.replace('config/version="5.1.0"', 'config/version="5.1.1"')
cit = cit.replace("v5.1.0", "v5.1.1").replace("code=510", "code=511").replace("notes_v510.md", "notes_v511.md")
if 'git rm -rf --ignore-unmatch apk pc 2>/dev/null || true\n      rm -rf apk pc\n      mkdir -p apk' not in cit:
    cit = cit.replace('      mkdir -p apk\n      cp "$OUT_APK"', '      git rm -rf --ignore-unmatch apk pc 2>/dev/null || true\n      rm -rf apk pc\n      mkdir -p apk\n      cp "$OUT_APK"', 1)
if 'git add -A apk godot4-edition/config' not in cit:
    cit = cit.replace('git add -A apk', 'mkdir -p godot4-edition/config && cp -f "$PROJ_DIR/config/godchard_release.keystore" godot4-edition/config/godchard_release.keystore && git add -A apk godot4-edition/config', 1)
open(cip, "w", encoding="utf-8").write(cit)
print("[UPGRADE v5.1.1 OK]")
