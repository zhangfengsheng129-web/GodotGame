class_name ShopGachaUI
extends Control

signal shop_closed

@export var controller_script: Script = preload("res://features/shop_gacha/shop_gacha_controller.gd")

var controller: ShopGachaController

@onready var coins_label: Label = $VBoxContainer/StatusBar/CoinsLabel
@onready var hp_label: Label = $VBoxContainer/StatusBar/HpLabel
@onready var buy_potion_button: Button = $VBoxContainer/ActionsRow/BuyPotionButton
@onready var roll_gacha_button: Button = $VBoxContainer/ActionsRow/RollGachaButton
@onready var close_button: Button = $VBoxContainer/ActionsRow/CloseButton
@onready var log_label: Label = $VBoxContainer/LogPanel/LogLabel
@onready var inventory_list: VBoxContainer = $VBoxContainer/InventoryScroll/InventoryList


func _ready() -> void:
	controller = controller_script.new()
	controller.coins_changed.connect(_on_coins_changed)
	controller.hp_changed.connect(_on_hp_changed)
	controller.item_obtained.connect(_on_item_obtained)
	controller.transaction_failed.connect(_on_transaction_failed)
	
	buy_potion_button.pressed.connect(_on_buy_potion_pressed)
	roll_gacha_button.pressed.connect(_on_roll_gacha_pressed)
	close_button.pressed.connect(_on_close_pressed)
	
	_refresh_status_labels()
	_refresh_inventory_list()

func setup_state(coins: int, current_hp: int, max_hp: int) -> void:
	if controller == null:
		controller = controller_script.new()
	controller.set_player_state(coins, current_hp, max_hp)
	_refresh_status_labels()

func _refresh_status_labels() -> void:
	if controller == null:
		return
	coins_label.text = "COIN: %d" % controller.get_coins()
	hp_label.text = "HP: %d / %d" % [controller.get_hp(), controller.get_max_hp()]
	buy_potion_button.text = "HP回復薬を購入 (%d COIN)" % controller.potion_price
	roll_gacha_button.text = "道具ガチャを引く (%d COIN)" % controller.gacha_cost

func _refresh_inventory_list() -> void:
	for child in inventory_list.get_children():
		child.queue_free()
	
	if controller == null:
		return
	
	var items := controller.get_inventory()
	if items.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.text = "所持アイテムなし"
		inventory_list.add_child(empty_lbl)
		return
	
	for item in items:
		var item_lbl := Label.new()
		var item_name := str(item.get("name", "不明なアイテム"))
		var desc := str(item.get("description", ""))
		item_lbl.text = "- %s: %s" % [item_name, desc]
		inventory_list.add_child(item_lbl)

func _on_buy_potion_pressed() -> void:
	if controller.buy_hp_potion():
		log_label.text = "HP回復薬を購入しました（HP +%d）" % controller.potion_heal_amount

func _on_roll_gacha_pressed() -> void:
	controller.roll_gacha()

func _on_close_pressed() -> void:
	shop_closed.emit()
	hide()

func _on_coins_changed(_new_coins: int) -> void:
	_refresh_status_labels()

func _on_hp_changed(_current_hp: int, _max_hp: int) -> void:
	_refresh_status_labels()

func _on_item_obtained(item_data: Dictionary) -> void:
	var item_name := str(item_data.get("name", "アイテム"))
	var desc := str(item_data.get("description", ""))
	log_label.text = "獲得: %s（%s）" % [item_name, desc]
	_refresh_inventory_list()

func _on_transaction_failed(reason: String) -> void:
	log_label.text = "失敗: %s" % reason
