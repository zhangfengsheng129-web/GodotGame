extends Control

@onready var map_content: Control = $ScrollContainer/MapContent

# 节点类型对应的显示图标与文字
const TYPE_ICONS = {
	"battle": "⚔️ 戦闘",
	"event":  "❓ イベント",
	"shop":   "💰 ショップ",
	"boss":   "💀 BOSS"
}

# 爬塔地图数据结构：从第1层(底部)往上爬到第5层(顶部Boss)
# pos 是节点在画布上的坐标，next 是相连的上一层节点ID
var tower_map = {
	"start": {"next": ["1_1", "1_2", "1_3"]},
	
	# 第1层（底部起点层）
	"1_1": {"type": "battle", "pos": Vector2(300, 1000), "next": ["2_1", "2_2"]},
	"1_2": {"type": "battle", "pos": Vector2(600, 1000), "next": ["2_2"]},
	"1_3": {"type": "event",  "pos": Vector2(900, 1000), "next": ["2_2", "2_3"]},
	
	# 第2层
	"2_1": {"type": "event",  "pos": Vector2(350, 780),  "next": ["3_1"]},
	"2_2": {"type": "shop",   "pos": Vector2(600, 780),  "next": ["3_1", "3_2"]},
	"2_3": {"type": "battle", "pos": Vector2(850, 780),  "next": ["3_2"]},
	
	# 第3层
	"3_1": {"type": "battle", "pos": Vector2(450, 560),  "next": ["4_1", "4_2"]},
	"3_2": {"type": "event",  "pos": Vector2(750, 560),  "next": ["4_2"]},
	
	# 第4层（Boss前休整/商店）
	"4_1": {"type": "shop",   "pos": Vector2(450, 340),  "next": ["boss"]},
	"4_2": {"type": "battle", "pos": Vector2(750, 340),  "next": ["boss"]},
	
	# 第5层（塔顶Boss）
	"boss": {"type": "boss",  "pos": Vector2(600, 120),  "next": []}
}

func _ready():
	# 1. 彻底禁用横向滚动，只保留上下滚动
	$ScrollContainer.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	
	# 2. 让内部画布宽度严格等于滚动容器当前的实际宽度（防止撑出横向滚动条）
	map_content.custom_minimum_size = Vector2($ScrollContainer.size.x, 1200)
	
	draw_lines()
	create_nodes()
	await get_tree().process_frame
	$ScrollContainer.scroll_vertical = 1200

# 1. 自动在相连的节点之间画出《杀戮尖塔》路线连线
func draw_lines():
	for from_id in tower_map.keys():
		if from_id == "start":
			continue
		var from_pos = tower_map[from_id]["pos"] + Vector2(60, 25) # 连线从按钮中心出发
		for to_id in tower_map[from_id]["next"]:
			var to_pos = tower_map[to_id]["pos"] + Vector2(60, 25)
			var line = Line2D.new()
			line.add_point(from_pos)
			line.add_point(to_pos)
			line.width = 4.0
			# 如果是从当前所在节点连出去的线，标成亮黄色；否则标成暗灰色
			if from_id == GameManager.current_node_id:
				line.default_color = Color(1.0, 0.85, 0.2, 1.0)
			else:
				line.default_color = Color(0.5, 0.5, 0.5, 0.6)
			map_content.add_child(line)

# 2. 自动生成所有节点按钮并控制解锁状态
func create_nodes():
	var unlocked_nodes = tower_map[GameManager.current_node_id]["next"]
	
	for node_id in tower_map.keys():
		if node_id == "start":
			continue
		var info = tower_map[node_id]
		var btn = Button.new()
		btn.text = TYPE_ICONS[info["type"]]
		btn.position = info["pos"]
		btn.size = Vector2(120, 50)
		
		# 判断该节点是否允许点击
		var can_enter = node_id in unlocked_nodes
		btn.disabled = not can_enter
		
		# 高亮当前可选择的下一步节点（绿色边框/亮色），当前所在节点标蓝
		if can_enter:
			btn.modulate = Color(0.6, 1.0, 0.6) # 可选节点发绿光提示
		elif node_id == GameManager.current_node_id:
			btn.modulate = Color(0.4, 0.8, 1.0) # 当前站立的节点
		
		btn.pressed.connect(func(): GameManager.enter_node(node_id, info["type"]))
		map_content.add_child(btn)
