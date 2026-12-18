
extends SceneTree

func _initialize():
	print("\n========== Battle Final Test ==========\n")

	test_player_death_protection()
	test_enemy_death_protection()
	test_invalid_input()

	print("\n========== Test Finished ==========\n")
	quit()


# テスト1：プレイヤー死亡後の行動制限
func test_player_death_protection():
	print("\n--- Test 1: Player Death Protection ---")

	var manager = preload("res://scripts/battle/BattleManager.gd").new("APPLE", 10, 1)

	var result1 = manager.submit_guess("ZZZZZ")
	print("First Result: ", result1)

	var result2 = manager.submit_guess("APPLE")
	print("Second Result: ", result2)


# テスト2：敵死亡後の行動制限
func test_enemy_death_protection():
	print("\n--- Test 2: Enemy Death Protection ---")

	var manager = preload("res://scripts/battle/BattleManager.gd").new("APPLE", 5, 10)

	var result1 = manager.submit_guess("APPLE")
	print("First Result: ", result1)

	var result2 = manager.submit_guess("ZZZZZ")
	print("Second Result: ", result2)


# テスト3：無効な入力
func test_invalid_input():
	print("\n--- Test 3: Invalid Input ---")

	var manager = preload("res://scripts/battle/BattleManager.gd").new("APPLE", 10, 10)

	var result = manager.submit_guess("APP")
	print("Invalid Input Result: ", result)

	print("Enemy HP: ", manager.enemy.current_hp)
	print("Player HP: ", manager.player_hp)
