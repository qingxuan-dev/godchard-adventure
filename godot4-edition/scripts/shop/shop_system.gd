class_name ShopSystem
extends RefCounted

const TIMED_ITEM_DURATION: float = 5.0
const TIMED_IDS: Array[String] = [
	"wall_phase", "sky_wings", "golden_body", "bullet_plus", "sword_plus", "map_lens"
]

var save: SaveManager
var catalog: Array = []
var stage_used: Dictionary = {}
var active_timers: Dictionary = {}
var stage_stall_purchases: Array = []
var map_lens_active: bool = false
var siphoned_stage_coins: int = 0
var active_debt_tags: int = 0
var pending_shield_refund: bool = false
var pending_bomb_refund: bool = false
var _pending_bomb_refund_cnt: int = 0
var _engine_ref: WeakRef = null

func _init(p_save: SaveManager = null, p_catalog: Array = []) -> void:
	save = p_save
	catalog = p_catalog.duplicate(true)
	_ensure_map_lens_in_catalog()

func bind_engine(p_eng: RefCounted) -> void:
	_engine_ref = weakref(p_eng) if p_eng != null else null

func _get_engine() -> RefCounted:
	if _engine_ref == null:
		return null
	var ref_obj: Variant = _engine_ref.get_ref()
	if ref_obj != null and ref_obj is RefCounted:
		return ref_obj as RefCounted
	return null

func _ensure_map_lens_in_catalog() -> void:
	for it_var in catalog:
		var it: Dictionary = it_var
		if str(it.get("id", "")) == "map_lens":
			return
	catalog.append({
		"id": "map_lens",
		"price": 55,
		"timed": true,
		"duration": 5.0,
		"icon": "s3_shop_lens",
		"zhName": "全息透视透镜（5秒）",
		"enName": "X-RAY LENS (5.0s)",
		"zhShort": "透视5s",
		"enShort": "X-RAY",
		"zhDesc": "【一次性计时道具·5秒】点击局内图标开启 5.0 秒全图战术透视：显形隐形砖、伪墙、暗刃云与假旗。",
		"enDesc": "[1-Use Timed · 5.0s] Tap HUD icon for 5.0s X-Ray reveal of invisible blocks, fake walls & mimics."
	})

func is_unlocked() -> bool:
	return save != null

func is_timed_item(item_id: String) -> bool:
	return item_id in TIMED_IDS

func get_item_timer(item_id: String) -> float:
	return maxf(0.0, float(active_timers.get(item_id, 0.0)))

func _flush_pending_refunds(p: Dictionary = {}) -> void:
	var refunded_any: bool = false
	if pending_shield_refund:
		pending_shield_refund = false
		if save != null:
			save.shop_stock["aegis_shield"] = get_stock("aegis_shield") + 1
			refunded_any = true
		if not p.is_empty():
			p["from_shop_shield"] = false
	if pending_bomb_refund:
		var ref_cnt: int = maxi(1, _pending_bomb_refund_cnt)
		pending_bomb_refund = false
		_pending_bomb_refund_cnt = 0
		if save != null:
			save.shop_stock["bomb_pack"] = get_stock("bomb_pack") + ref_cnt
			refunded_any = true
		if not p.is_empty():
			p["shop_bomb_pending"] = false
			p["shop_bonus_bombs"] = 0
	if refunded_any and save != null:
		save.persist()

func confirm_shield_consumed() -> void:
	if pending_shield_refund:
		pending_shield_refund = false
		mark_used_in_stage("aegis_shield")

func confirm_bomb_consumed() -> void:
	if pending_bomb_refund:
		pending_bomb_refund = false
		_pending_bomb_refund_cnt = 0
		mark_used_in_stage("bomb_pack")

func clear_pending_refunds_on_win() -> void:
	pending_shield_refund = false
	pending_bomb_refund = false
	_pending_bomb_refund_cnt = 0

func reset_for_new_stage() -> void:
	_flush_pending_refunds()
	stage_used.clear()
	active_timers.clear()
	stage_stall_purchases.clear()
	map_lens_active = false
	siphoned_stage_coins = 0
	active_debt_tags = 0

func has_used_in_stage(item_id: String) -> bool:
	if is_timed_item(item_id):
		return get_item_timer(item_id) > 0.0
	return bool(stage_used.get(item_id, false))

func mark_used_in_stage(item_id: String) -> void:
	stage_used[item_id] = true

func get_stock(item_id: String) -> int:
	if save == null:
		return 0
	return maxi(0, int(save.shop_stock.get(item_id, 0)))

func is_owned(item_id: String) -> bool:
	return get_stock(item_id) > 0

func is_equipped(item_id: String) -> bool:
	return has_used_in_stage(item_id)

func is_active(item_id: String) -> bool:
	return is_unlocked() and has_used_in_stage(item_id)

func get_catalog_item(item_id: String) -> Dictionary:
	for it_var in catalog:
		var it: Dictionary = it_var
		if str(it.get("id", "")) == item_id:
			return it
	return {}

func buy_one(item_id: String) -> Dictionary:
	if save == null:
		return { "ok": false, "reason": "locked" }
	var found: Dictionary = get_catalog_item(item_id)
	if found.is_empty():
		return { "ok": false, "reason": "missing" }
	var price: int = maxi(20, int(found.get("price", 80)))
	if save.coins < price:
		return { "ok": false, "reason": "no_coins", "price": price }
	save.coins -= price
	save.shop_stock[item_id] = get_stock(item_id) + 1
	save.persist()
	return { "ok": true, "action": "bought", "stock": get_stock(item_id), "item": found }

func _has_native_stage_ability(item_id: String, p: Dictionary) -> bool:
	if item_id == "sky_wings":
		return bool(p.get("has_flight", false)) and not bool(p.get("from_shop_flight", false))
	if item_id == "bullet_plus":
		return bool(p.get("bullet_up", false)) and not bool(p.get("from_shop_bullet", false))
	if item_id == "sword_plus":
		return bool(p.get("sword_up", false)) and not bool(p.get("from_shop_sword", false))
	return false

func _is_bomb_locked_by_battery(p: Dictionary) -> bool:
	if bool(p.get("battery_locks_bomb", false)) and bool(p.get("carrying_signal_battery", false)):
		return true
	var eng: RefCounted = _get_engine()
	if eng != null:
		var lv_d: Variant = eng.get("lv_data")
		var carry_d: Variant = eng.get("carrying_item")
		if typeof(lv_d) == TYPE_DICTIONARY and typeof(carry_d) == TYPE_DICTIONARY:
			var pr_d: Variant = (lv_d as Dictionary).get("props", {})
			if typeof(pr_d) == TYPE_DICTIONARY and bool((pr_d as Dictionary).get("batteryLocksBomb", false)):
				if not (carry_d as Dictionary).is_empty() and str((carry_d as Dictionary).get("t", "")) == "signal_battery":
					return true
	return false

func can_consume_now(item_id: String, p: Dictionary, in_game: bool) -> bool:
	if save == null or not in_game or p.is_empty() or bool(p.get("dead", false)):
		return false
	if get_stock(item_id) <= 0:
		return false
	if item_id == "aegis_shield":
		return not bool(p.get("shield", false))
	if item_id == "bomb_pack":
		return not _is_bomb_locked_by_battery(p)
	if _has_native_stage_ability(item_id, p):
		return false
	if is_timed_item(item_id):
		return get_item_timer(item_id) <= 0.05
	return not has_used_in_stage(item_id)

func consume_for_current_stage(item_id: String, p: Dictionary, in_game: bool) -> Dictionary:
	if save == null:
		return { "ok": false, "reason": "locked" }
	if not in_game or p.is_empty() or bool(p.get("dead", false)):
		return { "ok": false, "reason": "not_in_stage" }
	var cur_stock: int = get_stock(item_id)
	if cur_stock <= 0:
		return { "ok": false, "reason": "no_stock" }
	if item_id == "aegis_shield" and bool(p.get("shield", false)):
		return { "ok": false, "reason": "shield_already_active" }
	if item_id == "bomb_pack" and _is_bomb_locked_by_battery(p):
		var eng_b: RefCounted = _get_engine()
		if eng_b != null and eng_b.has_method("emit_toast"):
			eng_b.emit_toast("手握信号电池期间无法使用商城炸弹包！请先按 [↓] 放下电池！", "CANNOT USE BOMB PACK WHILE CARRYING BATTERY!", "s2_battery", "#fde047")
		return {
			"ok": false,
			"reason": "battery_locks_bomb",
			"zh": "手握信号电池期间无法使用商城炸弹包！",
			"en": "CANNOT USE BOMB PACK WHILE CARRYING BATTERY!"
		}
	if _has_native_stage_ability(item_id, p):
		var eng_n: RefCounted = _get_engine()
		if eng_n != null and eng_n.has_method("emit_toast"):
			eng_n.emit_toast("当前已拥有该关卡原生能力，无需重复激活商城道具！", "NATIVE STAGE ABILITY ALREADY ACTIVE · NO STOCK DEDUCTED!", "ui_hint", "#fde047")
		return {
			"ok": false,
			"reason": "native_ability_active",
			"zh": "当前已拥有该关卡原生能力，不可重复激活！",
			"en": "NATIVE ABILITY ALREADY ACTIVE!"
		}
	if is_timed_item(item_id) and get_item_timer(item_id) > 0.05:
		return { "ok": false, "reason": "timer_already_running" }

	save.shop_stock[item_id] = cur_stock - 1
	mark_used_in_stage(item_id)
	save.persist()
	_grant_single_attempt_effect(item_id, p)
	return {
		"ok": true,
		"action": "consumed",
		"stock": get_stock(item_id),
		"timed": is_timed_item(item_id),
		"duration": TIMED_ITEM_DURATION if is_timed_item(item_id) else 0.0
	}

func buy_or_toggle(item_id: String, player: Dictionary, in_game: bool) -> Dictionary:
	if can_consume_now(item_id, player, in_game):
		return consume_for_current_stage(item_id, player, in_game)
	if in_game and get_stock(item_id) > 0 and (_has_native_stage_ability(item_id, player) or (item_id == "bomb_pack" and _is_bomb_locked_by_battery(player))):
		return consume_for_current_stage(item_id, player, in_game)
	return buy_one(item_id)

func _grant_single_attempt_effect(item_id: String, p: Dictionary) -> void:
	if p.is_empty():
		return
	if item_id == "bomb_pack":
		p["bombs"] = int(p.get("bombs", 0)) + 2
		p["shop_bomb_pending"] = true
		p["shop_bonus_bombs"] = int(p.get("shop_bonus_bombs", 0)) + 2
		pending_bomb_refund = true
		_pending_bomb_refund_cnt += 1
	elif item_id == "aegis_shield":
		p["shield"] = true
		p["from_shop_shield"] = true
		pending_shield_refund = true
	elif item_id == "wall_phase":
		active_timers["wall_phase"] = TIMED_ITEM_DURATION
		p["phase_walk_timer"] = TIMED_ITEM_DURATION
		p["has_wall_phase"] = true
	elif item_id == "sky_wings":
		active_timers["sky_wings"] = TIMED_ITEM_DURATION
		p["shop_flight_timer"] = TIMED_ITEM_DURATION
		p["has_flight"] = true
		p["from_shop_flight"] = true
		p["max_wing_fuel"] = 100.0
		p["wing_fuel"] = 100.0
	elif item_id == "golden_body":
		active_timers["golden_body"] = TIMED_ITEM_DURATION
		p["golden_timer"] = TIMED_ITEM_DURATION
		p["invuln_timer"] = maxf(float(p.get("invuln_timer", 0.0)), TIMED_ITEM_DURATION)
		p["poison_timer"] = 0.0
		p["gold_charges"] = 0
	elif item_id == "bullet_plus":
		active_timers["bullet_plus"] = TIMED_ITEM_DURATION
		p["shop_bullet_timer"] = TIMED_ITEM_DURATION
		p["bullet_up"] = true
		p["from_shop_bullet"] = true
	elif item_id == "sword_plus":
		active_timers["sword_plus"] = TIMED_ITEM_DURATION
		p["shop_sword_timer"] = TIMED_ITEM_DURATION
		p["sword_up"] = true
		p["from_shop_sword"] = true
	elif item_id == "map_lens":
		active_timers["map_lens"] = TIMED_ITEM_DURATION
		map_lens_active = true
		p["map_lens"] = true

func step_timers(dt: float, p: Dictionary, eng: RefCounted = null) -> bool:
	if active_timers.is_empty():
		return false
	var any_active_or_changed: bool = false
	var keys: Array = active_timers.keys()
	for k_var in keys:
		var iid: String = str(k_var)
		var prev_t: float = float(active_timers.get(iid, 0.0))
		if prev_t <= 0.0:
			active_timers.erase(iid)
			continue
		any_active_or_changed = true
		var next_t: float = maxf(0.0, prev_t - dt)
		if next_t <= 0.0:
			active_timers.erase(iid)
			_expire_timed_effect(iid, p, eng)
		else:
			active_timers[iid] = next_t
			_sync_running_timed_effect(iid, next_t, p)
	return any_active_or_changed

func _sync_running_timed_effect(iid: String, rem: float, p: Dictionary) -> void:
	if p.is_empty():
		return
	if iid == "wall_phase":
		p["phase_walk_timer"] = rem
		p["has_wall_phase"] = true
	elif iid == "sky_wings":
		if not bool(p.get("from_shop_flight", false)):
			p["shop_flight_timer"] = 0.0
			active_timers.erase("sky_wings")
			return
		p["shop_flight_timer"] = rem
		p["has_flight"] = true
		p["wing_fuel"] = 100.0
	elif iid == "golden_body":
		p["golden_timer"] = rem
		p["invuln_timer"] = maxf(float(p.get("invuln_timer", 0.0)), rem)
	elif iid == "bullet_plus":
		if not bool(p.get("from_shop_bullet", false)):
			p["shop_bullet_timer"] = 0.0
			active_timers.erase("bullet_plus")
			return
		p["shop_bullet_timer"] = rem
		p["bullet_up"] = true
	elif iid == "sword_plus":
		if not bool(p.get("from_shop_sword", false)):
			p["shop_sword_timer"] = 0.0
			active_timers.erase("sword_plus")
			return
		p["shop_sword_timer"] = rem
		p["sword_up"] = true
	elif iid == "map_lens":
		map_lens_active = true
		p["map_lens"] = true

func _expire_timed_effect(iid: String, p: Dictionary, eng: RefCounted) -> void:
	if p.is_empty():
		if iid == "map_lens":
			map_lens_active = false
		return
	if iid == "wall_phase":
		p["phase_walk_timer"] = 0.0
		p["has_wall_phase"] = false
		if eng != null and eng.has_method("depenetrate_after_phase_walk"):
			eng.depenetrate_after_phase_walk()
	elif iid == "sky_wings":
		p["shop_flight_timer"] = 0.0
		if bool(p.get("from_shop_flight", false)):
			p["has_flight"] = false
			p["from_shop_flight"] = false
	elif iid == "golden_body":
		p["golden_timer"] = 0.0
	elif iid == "bullet_plus":
		p["shop_bullet_timer"] = 0.0
		if bool(p.get("from_shop_bullet", false)):
			p["bullet_up"] = false
			p["from_shop_bullet"] = false
	elif iid == "sword_plus":
		p["shop_sword_timer"] = 0.0
		if bool(p.get("from_shop_sword", false)):
			p["sword_up"] = false
			p["from_shop_sword"] = false
	elif iid == "map_lens":
		map_lens_active = false
		p["map_lens"] = false

func apply_stage_buffs(p: Dictionary) -> void:
	_flush_pending_refunds(p)
	stage_used.clear()
	active_timers.clear()
	map_lens_active = false

func trigger_golden_body(p: Dictionary) -> bool:
	if p.is_empty() or bool(p.get("dead", false)):
		return false
	if int(p.get("gold_charges", 0)) <= 0 or float(p.get("golden_timer", 0.0)) > 0.0:
		return false
	p["gold_charges"] = int(p["gold_charges"]) - 1
	mark_used_in_stage("golden_body")
	active_timers["golden_body"] = TIMED_ITEM_DURATION
	p["golden_timer"] = TIMED_ITEM_DURATION
	p["invuln_timer"] = maxf(float(p.get("invuln_timer", 0.0)), TIMED_ITEM_DURATION)
	p["poison_timer"] = 0.0
	return true

func buy_stage_stall_item(stall: Dictionary, player: Dictionary, world_state: RefCounted = null) -> Dictionary:
	var item_kind: String = str(stall.get("shopItem", stall.get("mode", "trap")))
	var price: int = maxi(0, int(stall.get("price", 0)))
	if save != null and price > 0 and save.coins < price:
		price = save.coins
	if save != null and price > 0:
		save.add_coins(-price)

	var record: Dictionary = { "kind": item_kind, "price": price }
	stage_stall_purchases.append(record)

	if item_kind == "map_lens":
		map_lens_active = true
		player["map_lens"] = true
		return { "ok": true, "effect": "map_lens_activated", "reveal_wires": true }
	if item_kind == "useless_receipt":
		player["has_receipt"] = true
		return { "ok": true, "effect": "useless_receipt", "true_wall_hint": true }
	if item_kind == "free_revive_coupon":
		active_debt_tags += 1
		player["revive_debt"] = true
		if world_state != null:
			world_state.reward_debt = int(world_state.reward_debt) + 1
		return { "ok": true, "effect": "revive_debt_incurred", "debt": active_debt_tags }
	if item_kind == "magnet_shield":
		player["shield"] = false
		return { "ok": true, "effect": "shield_magnetized_away" }
	return { "ok": true, "effect": item_kind, "price_paid": price }

func return_slot_refund(player: Dictionary, submitted_kind: String = "") -> Dictionary:
	var refunded_coins: int = 0
	if not stage_stall_purchases.is_empty():
		var last_rec: Dictionary = stage_stall_purchases.pop_back()
		refunded_coins = int(last_rec.get("price", 0))
		if save != null and refunded_coins > 0:
			save.add_coins(refunded_coins)
	player["revive_debt"] = false
	if submitted_kind == "fake_coin" or bool(player.get("has_fake_coin", false)):
		player["has_fake_coin"] = false
		return { "ok": true, "unlocked_exit": true, "refunded": refunded_coins, "reason": "fake_coin_returned" }
	return { "ok": true, "unlocked_exit": refunded_coins > 0 or active_debt_tags > 0, "refunded": refunded_coins, "reason": "item_recycled" }

func siphon_coins_for_debt(amount: int) -> int:
	if save == null or amount <= 0:
		return 0
	var actual: int = mini(save.coins, amount)
	if actual > 0:
		save.add_coins(-actual)
		siphoned_stage_coins += actual
	active_debt_tags += 1
	return actual

func settle_debt_at_register(player: Dictionary, world_state: RefCounted = null) -> Dictionary:
	var recovered: int = siphoned_stage_coins
	siphoned_stage_coins = 0
	active_debt_tags = 0
	player["revive_debt"] = false
	player["has_debt_tag"] = false
	if world_state != null:
		world_state.reward_debt = 0
	if save != null and recovered > 0:
		save.add_coins(recovered)
	return {
		"ok": true,
		"shop_closed": true,
		"recovered_coins": recovered
	}
