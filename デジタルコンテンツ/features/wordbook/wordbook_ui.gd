class_name WordbookUI
extends Control

signal wordbook_closed

@export var controller_script: Script = preload("res://features/wordbook/wordbook_controller.gd")

var controller: WordbookController
var current_filter: String = "all"

@onready var summary_label: Label = $VBoxContainer/HeaderRow/SummaryLabel
@onready var all_button: Button = $VBoxContainer/FilterRow/AllButton
@onready var unlocked_button: Button = $VBoxContainer/FilterRow/UnlockedButton
@onready var locked_button: Button = $VBoxContainer/FilterRow/LockedButton
@onready var close_button: Button = $VBoxContainer/HeaderRow/CloseButton
@onready var word_list: VBoxContainer = $VBoxContainer/WordScroll/WordList

func _ready() -> void:
	controller = controller_script.new()
	controller.wordbook_updated.connect(_on_wordbook_updated)
	
	all_button.pressed.connect(func() -> void: _set_filter("all"))
	unlocked_button.pressed.connect(func() -> void: _set_filter("unlocked"))
	locked_button.pressed.connect(func() -> void: _set_filter("locked"))
	close_button.pressed.connect(_on_close_pressed)
	
	_refresh_ui()

func register_defeated_word(word: String) -> void:
	if controller == null:
		controller = controller_script.new()
	controller.unlock_word(word)
	_refresh_ui()

func _set_filter(filter_mode: String) -> void:
	current_filter = filter_mode
	_refresh_ui()

func _refresh_ui() -> void:
	if controller == null:
		return
	
	var all_words := controller.get_all_words()
	var unlocked_words := controller.get_unlocked_words()
	summary_label.text = "単語図鑑: %d / %d 解放済み" % [unlocked_words.size(), all_words.size()]
	
	var target_list: Array[Dictionary]
	match current_filter:
		"unlocked":
			target_list = unlocked_words
		"locked":
			target_list = controller.get_locked_words()
		_:
			target_list = all_words
	
	for child in word_list.get_children():
		child.queue_free()
	
	if target_list.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.text = "表示対象の単語がありません"
		word_list.add_child(empty_lbl)
		return
	
	for entry in target_list:
		var is_unlocked := bool(entry.get("unlocked", false))
		var lv := int(entry.get("level", 1))
		var row_lbl := Label.new()
		if is_unlocked:
			var w_str := str(entry.get("word", ""))
			var meaning := str(entry.get("meaning", ""))
			var count := int(entry.get("defeat_count", 0))
			row_lbl.text = "[Lv.%d][解放] %s - %s (撃破:%d)" % [lv, w_str, meaning, count]
		else:
			row_lbl.text = "[Lv.%d][未解放] ???" % lv
		word_list.add_child(row_lbl)

func _on_wordbook_updated() -> void:
	_refresh_ui()

func _on_close_pressed() -> void:
	wordbook_closed.emit()
	hide()
