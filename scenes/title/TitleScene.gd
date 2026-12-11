extends Control

func _ready():
	print("标题脚本已启动")
	$Button.pressed.connect(_on_start_pressed)

func _on_start_pressed():
	print("START按钮被点击了！")
	GameManager.start_new_game()
