class_name TestWordbook
extends SceneTree

func _init() -> void:
	print("--- [TEST START] WordbookController ---")
	var wb := WordbookController.new()
	assert(wb.get_all_words().size() >= 15, "初期単語数が15語未満です")
	assert(wb.get_unlocked_words().size() == 0, "初期解放数が0ではありません")
	
	var unlocked := wb.unlock_word("SCHEDULE")
	assert(unlocked == true, "単語アンロックに失敗しました")
	assert(wb.get_unlocked_words().size() == 1, "解放済み件数が1ではありません")
	assert(wb.get_locked_words().size() == wb.get_all_words().size() - 1, "未解放件数が一致しません")
	
	var reloaded := WordbookController.new()
	assert(reloaded.get_unlocked_words().size() == 1, "再読み込み後も解放状態が保持されていません")
	
	print("--- [TEST PASSED] All wordbook assertions succeeded! ---")
	quit(0)
