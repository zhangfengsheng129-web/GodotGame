extends Node

# 玩家基础数据
var player_hp: int = 10
var max_hp: int = 10
var gold: int = 50
var current_node_id: String = "start"
var is_boss_battle: bool = false

# 点击开始游戏
func start_new_game():
	player_hp = 10
	gold = 50
	current_node_id = "start"
	is_boss_battle = false
	get_tree().change_scene_to_file("res://scenes/map/map.tscn")

# 进入选定的关卡节点
func enter_node(node_id: String, node_type: String):
	current_node_id = node_id
	if node_type == "battle":
		is_boss_battle = false
		get_tree().change_scene_to_file("res://scenes/battle/battle.tscn")
	elif node_type == "boss":
		is_boss_battle = true
		get_tree().change_scene_to_file("res://scenes/battle/battle.tscn")
	elif node_type == "shop":
		get_tree().change_scene_to_file("res://scenes/shop/shop.tscn")
	elif node_type == "event":
		get_tree().change_scene_to_file("res://scenes/event/event.tscn")

# 节点通关后返回地图或标题
func complete_current_node():
	if is_boss_battle:
		get_tree().change_scene_to_file("res://scenes/title/TitleScene.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/map/map.tscn")

# 失败返回标题
func game_over():
	get_tree().change_scene_to_file("res://scenes/title/TitleScene.tscn")
