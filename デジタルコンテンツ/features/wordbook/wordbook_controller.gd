class_name WordbookController
extends RefCounted

signal word_unlocked(word_entry: Dictionary)
signal wordbook_updated

const DEFAULT_MASTER_PATH: String = "res://data/default_wordbook.json"
const SAVE_PATH: String = "user://wordbook_save.json"

var entries: Array[Dictionary] = []

func _init(custom_master_path: String = "") -> void:
	var master_path := custom_master_path if custom_master_path != "" else DEFAULT_MASTER_PATH
	load_master_data(master_path)
	load_progress()

func load_master_data(master_path: String = DEFAULT_MASTER_PATH) -> bool:
	if not FileAccess.file_exists(master_path):
		return false
	
	var file := FileAccess.open(master_path, FileAccess.READ)
	if not file:
		return false
	
	var content := file.get_as_text()
	file.close()
	
	var json := JSON.new()
	if json.parse(content) != OK:
		return false
	
	if typeof(json.data) != TYPE_DICTIONARY:
		return false
	
	var data: Dictionary = json.data
	entries.clear()
	var words_val = data.get("words", [])
	if typeof(words_val) == TYPE_ARRAY:
		for w in words_val:
			if typeof(w) == TYPE_DICTIONARY:
				var copy: Dictionary = w.duplicate(true)
				copy["word"] = str(copy.get("word", "")).to_lower()
				copy["unlocked"] = bool(copy.get("unlocked", false))
				copy["defeat_count"] = int(copy.get("defeat_count", 0))
				entries.append(copy)
	return true

func unlock_word(target_word: String) -> bool:
	var normalized := target_word.strip_edges().to_lower()
	if normalized == "":
		return false
	
	for i in range(entries.size()):
		var entry: Dictionary = entries[i]
		if str(entry.get("word", "")) == normalized:
			var was_unlocked := bool(entry.get("unlocked", false))
			entry["unlocked"] = true
			entry["defeat_count"] = int(entry.get("defeat_count", 0)) + 1
			entries[i] = entry
			save_progress()
			wordbook_updated.emit()
			if not was_unlocked:
				word_unlocked.emit(entry.duplicate(true))
			return true
	
	var new_entry: Dictionary = {
		"id": "custom_%d" % (entries.size() + 1),
		"word": normalized,
		"meaning": "登録済み単語",
		"level": 1,
		"unlocked": true,
		"defeat_count": 1
	}
	entries.append(new_entry)
	save_progress()
	wordbook_updated.emit()
	word_unlocked.emit(new_entry.duplicate(true))
	return true

func get_all_words() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for e in entries:
		result.append(e.duplicate(true))
	return result

func get_unlocked_words() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for e in entries:
		if bool(e.get("unlocked", false)):
			result.append(e.duplicate(true))
	return result

func get_locked_words() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for e in entries:
		if not bool(e.get("unlocked", false)):
			result.append(e.duplicate(true))
	return result

func save_progress(save_path: String = SAVE_PATH) -> bool:
	var unlocked_map: Dictionary = {}
	for e in entries:
		unlocked_map[str(e.get("word", ""))] = {
			"unlocked": bool(e.get("unlocked", false)),
			"defeat_count": int(e.get("defeat_count", 0))
		}
	
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if not file:
		return false
	
	file.store_string(JSON.stringify(unlocked_map, "\t"))
	file.close()
	return true

func load_progress(save_path: String = SAVE_PATH) -> bool:
	if not FileAccess.file_exists(save_path):
		return false
	
	var file := FileAccess.open(save_path, FileAccess.READ)
	if not file:
		return false
	
	var content := file.get_as_text()
	file.close()
	
	var json := JSON.new()
	if json.parse(content) != OK or typeof(json.data) != TYPE_DICTIONARY:
		return false
	
	var saved_map: Dictionary = json.data
	for i in range(entries.size()):
		var entry: Dictionary = entries[i]
		var w := str(entry.get("word", ""))
		if saved_map.has(w) and typeof(saved_map[w]) == TYPE_DICTIONARY:
			var s_info: Dictionary = saved_map[w]
			entry["unlocked"] = bool(s_info.get("unlocked", false))
			entry["defeat_count"] = int(s_info.get("defeat_count", 0))
			entries[i] = entry
	return true
