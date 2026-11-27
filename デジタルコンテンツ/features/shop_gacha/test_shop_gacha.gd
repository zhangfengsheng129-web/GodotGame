class_name TestShopGacha
extends SceneTree

func _init() -> void:
	print("--- [TEST START] ShopGachaController ---")
	var controller := ShopGachaController.new()
	controller.set_player_state(100, 10, 20)
	
	var initial_coins := controller.get_coins()
	var initial_hp := controller.get_hp()
	print("初期状態: コイン = ", initial_coins, ", HP = ", initial_hp, "/", controller.get_max_hp())
	assert(initial_coins == 100, "初期コイン不一致")
	assert(initial_hp == 10, "初期HP不一致")
	
	var potion_success := controller.buy_hp_potion()
	print("ポーション購入結果: ", potion_success, ", コイン = ", controller.get_coins(), ", HP = ", controller.get_hp())
	assert(potion_success == true, "ポーション購入失敗")
	assert(controller.get_coins() == 50, "ポーション購入後コイン不一致")
	assert(controller.get_hp() == 20, "ポーション購入後HP不一致")
	
	var potion_overheal := controller.buy_hp_potion()
	print("HP最大時ポーション購入（失敗期待）: ", potion_overheal)
	assert(potion_overheal == false, "HP最大時ガード失敗")
	
	var item := controller.roll_gacha()
	print("ガチャ獲得アイテム: ", item.get("name", "NONE"), ", 残りコイン: ", controller.get_coins())
	assert(not item.is_empty(), "ガチャ排出空")
	assert(controller.get_coins() == 20, "ガチャ後コイン不一致")
	assert(controller.get_inventory().size() == 1, "インベントリ追加不一致")
	
	var gacha_shortage := controller.roll_gacha()
	print("コイン不足時ガチャ（失敗期待）: ", gacha_shortage.is_empty())
	assert(gacha_shortage.is_empty(), "コイン不足時ガード失敗")
	
	print("--- [TEST PASSED] All shop_gacha assertions succeeded! ---")
	quit(0)
