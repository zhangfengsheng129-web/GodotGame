class_name ShopGachaController
extends RefCounted

signal coins_changed(new_coins: int)
signal hp_changed(current_hp: int, max_hp: int)
signal item_obtained(item_data: Dictionary)
signal transaction_failed(reason: String)

var data_path: String = "res://data/gacha_pool.json"

var player_coins: int = 140
var player_hp: int = 18
var player_max_hp: int = 20
var inventory: Array[Dictionary] = []

var potion_price: int = 50
var potion_heal_amount: int = 10
var gacha_cost: int = 30
var gacha_pool: Array[Dictionary] = []

func _init(custom_data_path: String = "") -> void:
	if custom_data_path != "":
		data_path = custom_data_path
	load_gacha_data()

func load_gacha_data() -> bool:
	if not FileAccess.file_exists(data_path):
		return false
	
	var file := FileAccess.open(data_path, FileAccess.READ)
	if not file:
		return false
	
	var content := file.get_as_text()
	file.close()
	
	var json := JSON.new()
	var parse_result := json.parse(content)
	if parse_result != OK:
		return false
	
	var parsed_dict = json.data
	if typeof(parsed_dict) != TYPE_DICTIONARY:
		return false
	
	var data: Dictionary = parsed_dict
	potion_price = int(data.get("potion_price", 50))
	potion_heal_amount = int(data.get("potion_heal_amount", 10))
	gacha_cost = int(data.get("gacha_cost", 30))
	
	gacha_pool.clear()
	var items_val = data.get("items", [])
	if typeof(items_val) == TYPE_ARRAY:
		for item in items_val:
			if typeof(item) == TYPE_DICTIONARY:
				gacha_pool.append(item)
	return true

func set_player_state(coins: int, current_hp: int, max_hp: int) -> void:
	player_coins = coins
	player_hp = current_hp
	player_max_hp = max_hp
	coins_changed.emit(player_coins)
	hp_changed.emit(player_hp, player_max_hp)

func buy_hp_potion() -> bool:
	if player_coins < potion_price:
		transaction_failed.emit("コインが不足しています")
		return false
	
	if player_hp >= player_max_hp:
		transaction_failed.emit("HPは既に最大です")
		return false
	
	player_coins -= potion_price
	player_hp = mini(player_hp + potion_heal_amount, player_max_hp)
	coins_changed.emit(player_coins)
	hp_changed.emit(player_hp, player_max_hp)
	return true

func roll_gacha() -> Dictionary:
	if player_coins < gacha_cost:
		transaction_failed.emit("ガチャを引くコインが不足しています")
		return {}
	
	if gacha_pool.is_empty():
		transaction_failed.emit("ガチャプールが空です")
		return {}
	
	var total_weight: int = 0
	for item in gacha_pool:
		total_weight += int(item.get("weight", 1))
	
	if total_weight <= 0:
		transaction_failed.emit("景品重み設定が不正です")
		return {}
	
	var roll := randi_range(1, total_weight)
	var accumulated_weight: int = 0
	var selected_item: Dictionary = {}
	
	for item in gacha_pool:
		accumulated_weight += int(item.get("weight", 1))
		if roll <= accumulated_weight:
			selected_item = item.duplicate(true)
			break
	
	if selected_item.is_empty():
		selected_item = gacha_pool[0].duplicate(true)
	
	player_coins -= gacha_cost
	inventory.append(selected_item)
	coins_changed.emit(player_coins)
	item_obtained.emit(selected_item)
	return selected_item

func get_inventory() -> Array[Dictionary]:
	return inventory

func get_coins() -> int:
	return player_coins

func get_hp() -> int:
	return player_hp

func get_max_hp() -> int:
	return player_max_hp
