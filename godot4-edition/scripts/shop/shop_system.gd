class_name ShopSystem
extends RefCounted

var save: SaveManager
var catalog: Array = []
var stage_used: Dictionary = {}
var stage_stall_purchases: Array = []
var map_lens_active: bool = false
var siphoned_stage_coins: int = 0
var active_debt_tags: int = 0

func _init(p_save: SaveManager = null, p_catalog: Array = []) -> void:
	save = p_save
	catalog = p_catalog.duplicate(true)
	_ensure_map_lens_in_catalog()

func _ensure_map_lens_in_catalog() -> void:
	for it_var in catalog:
		var it: Dictionary = it_var
		if str(it.get("id", "")) == "map_lens":
			return
	catalog.append({
		"id": "map_lens",
		"price": 60,
		"icon": "ui_hint",
		"zhName": "战术透视透镜",
		"enName": "TACTICAL MAP LENS",
		"zhDesc": "【单次消耗品】仅在当前单关生效：透视隐藏电路、配重刻度与管道回声，过关或死亡即失效。",
		"enDesc": "[1-Use Consumable] Current stage attempt only: reveals hidden wires, scales & pipe echoes."
	})

func is_unlocked() -> bool:
	if save == null:
		return false
	return save.is_stage_cleared(50)

func reset_for_new_stage() -> void:
	stage_used.clear()
	stage_stall_purchases.clear()
	map_lens_active = false
	siphoned_stage_coins = 0
	active_debt_tags = 0

func has_used_in_stage(item_id: String) -> bool:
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

func buy_one(item_id: String) -> Dictionary:
	if save == null or not is_unlocked():
		return { "ok": false, "reason": "locked" }
	var found: Dictionary = {}
	for it_var in catalog:
		var it: Dictionary = it_var
		if str(it.get("id", "")) == item_id:
			found = it
			break
	if found.is_empty():
		return { "ok": false, "reason": "missing" }
	var price: int = maxi(25, int(found.get("price", 80)))
	if save.coins < price:
		return { "ok": false, "reason": "no_coins", "price": price }
	save.coins -= price
	save.shop_stock[item_id] = get_stock(item_id) + 1
	save.persist()
	return { "ok": true, "action": "bought", "stock": get_stock(item_id), "item": found }

func consume_for_current_stage(item_id: String, p: Dictionary, in_game: bool) -> Dictionary:
	if save == null or not is_unlocked():
		return { "ok": false, "reason": "locked" }
	if not in_game or p.is_empty() or bool(p.get("dead", false)):
		return { "ok": false, "reason": "not_in_stage" }
	if has_used_in_stage(item_id):
		return { "ok": false, "reason": "already_used_this_stage" }
	var cur_stock: int = get_stock(item_id)
	if cur_stock <= 0:
		return { "ok": false, "reason": "no_stock" }

	save.shop_stock[item_id] = cur_stock - 1
	mark_used_in_stage(item_id)
	save.persist()
	_grant_single_attempt_effect(item_id, p)
	return { "ok": true, "action": "consumed", "stock": get_stock(item_id) }

func buy_or_toggle(item_id: String, player: Dictionary, in_game: bool) -> Dictionary:
	if get_stock(item_id) > 0 and in_game and not player.is_empty() and not bool(player.get("dead", false)) and not has_used_in_stage(item_id):
		return consume_for_current_stage(item_id, player, in_game)
	return buy_one(item_id)

func _grant_single_attempt_effect(item_id: String, p: Dictionary) -> void:
	if p.is_empty():
		return
	if item_id == "bomb_pack":
		p["bombs"] = int(p.get("bombs", 0)) + 2
		p["shop_bomb_pending"] = true
	elif item_id == "aegis_shield":
		p["shield"] = true
		p["from_shop_shield"] = true
	elif item_id == "bullet_plus":
		p["bullet_up"] = true
		p["from_shop_bullet"] = true
	elif item_id == "sword_plus":
		p["sword_up"] = true
	elif item_id == "golden_body":
		p["gold_charges"] = 1
		p["golden_timer"] = 0.0
	elif item_id == "wall_phase":
		p["has_wall_phase"] = true
		p["wall_phase_charges"] = 1
	elif item_id == "sky_wings":
		p["has_flight"] = true
		p["from_shop_flight"] = true
		p["max_wing_fuel"] = 75.0
		p["wing_fuel"] = 75.0
	elif item_id == "map_lens":
		map_lens_active = true
		p["map_lens"] = true

func apply_stage_buffs(_p: Dictionary) -> void:
	# Shop items are strictly single-use consumables!
	# Starting a new stage or respawning NEVER auto-carries shop buffs from earlier stages!
	stage_used.clear()
	map_lens_active = false

func trigger_golden_body(p: Dictionary) -> bool:
	if p.is_empty() or bool(p.get("dead", false)):
		return false
	if int(p.get("gold_charges", 0)) <= 0 or float(p.get("golden_timer", 0.0)) > 0.0:
		return false
	p["gold_charges"] = int(p["gold_charges"]) - 1
	mark_used_in_stage("golden_body")
	p["golden_timer"] = 4.5
	p["invuln_timer"] = maxf(float(p.get("invuln_timer", 0.0)), 4.5)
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
