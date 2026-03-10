@tool
extends GraphNode
class_name LineDialogueGraphNode

@onready var speaker_box: TextEdit = $DialogContainer/Speaker
@onready var lang_box: LineEdit = $DialogContainer/HBoxContainer/LangText
@onready var options: OptionButton = $DialogContainer/HBoxContainer/OptionButton
@onready var message_box: TextEdit = $DialogContainer/Message

@onready var sounds_list: ItemList = $FileContainer/SoundList
@onready var file_dialog: FileDialog = $FileContainer/FileDialog

@onready var signal_container: ItemList = $SignalContainer/SignalList
@onready var signal_text_box: TextEdit = $SignalContainer/HBoxContainer/SignalText

var sound_paths: PackedStringArray
var cur_id: int
var texts: Dictionary 
var is_start_node := false

signal node_changed

func _ready() -> void:
	texts["en"] = ""
	if not lang_exists_options("en"):
		options.add_item("en")

	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILES
	file_dialog.access = FileDialog.ACCESS_RESOURCES
	file_dialog.filters = PackedStringArray(["*.ogg ; OGG", "*.wav ; WAV", "*.mp3 ; MP3"])
	file_dialog.files_selected.connect(_on_sounds_selected)

func init(is_start_node):
	self.is_start_node = is_start_node
	if is_start_node:
		set_slot(
			0, false, 0, Color.WHITE,
			true, 0, Color.WHITE
		)
	else:
		set_slot(
			0, true, 0, Color.WHITE,
			true, 0, Color.WHITE
		)

### MESSAGES
func remove_text():
	var lang = get_cur_lang()
	if texts.get(lang):
		texts.erase(lang)
	options.remove_item(cur_id)
	cur_id = options.get_selected_id()

func _on_lang_added() -> void:
	var lang = lang_box.text
	var exists = texts.get(lang)
	if exists != null or lang == "":
		return
	options.add_item(lang)
	texts[lang] = ""
	lang_box.text = ""

func lang_exists_options(lang):
	for idx in range(options.item_count):
		if options.get_item_text(idx) == lang:
			return true
	return false

func _on_lang_remove() -> void:
	if cur_id == 0:
		return
	remove_text()

func _on_item_selected(index: int) -> void:
	cur_id = index
	var lang = get_cur_lang()
	message_box.text = texts.get(lang, "")

func get_cur_lang():
	return options.get_item_text(cur_id)

func _on_message_text_changed() -> void:
	if cur_id != -1:
		var lang = get_cur_lang()
		if lang != "":
			texts[lang] = message_box.text
###

### SOUNDS
func _on_add_sound_pressed() -> void:
	file_dialog.popup_centered()

func _on_sounds_selected(paths: PackedStringArray) -> void:
	for p in paths:
		if not sound_paths.has(p):
			sound_paths.append(p)
			sounds_list.add_item(p) # или p целиком

func _on_remove_sound_pressed() -> void:
	var sel := sounds_list.get_selected_items()
	if sel.is_empty():
		return
	var idx := sel[0]
	sounds_list.remove_item(idx)
	sound_paths.remove_at(idx)
###

func _on_add_signal_pressed() -> void:
	if signal_text_box.text == "":
		return
	signal_container.add_item(signal_text_box.text)
	signal_text_box.text = ""

func _on_remove_signal_pressed() -> void:
	var items = signal_container.get_selected_items()
	for item_idx in items:
		signal_container.remove_item(item_idx)

func get_signals():
	var signals: Array[String] = []
	for i in range(signal_container.item_count):
		signals.append(signal_container.get_item_text(i))
	return signals

func get_sounds():
	var sounds: Array[String] = []
	for i in range(sounds_list.item_count):
		sounds.append(sounds_list.get_item_text(i))
	return sounds

func get_node_data() -> Dictionary:
	var data = Dictionary()
	data["speaker"] = speaker_box.text
	data["content"] = message_box.text
	data["signals"] = get_signals()
	data["sounds"] = get_sounds()
	data["type"] = get_script().get_global_name().validate_node_name()
	data["position"] = position_offset
	return data

func load_node_data(data: Dictionary):
	var speaker_name = data.get("speaker")
	var content = data.get("content")
	var signals = data.get("signals", [])
	var sounds = data.get("sounds", [])
	
	speaker_box.text = speaker_name
	message_box.text = content
	#texts = messages
	#_load_message()
	for sign in signals:
		signal_container.add_item(sign)
	for sound in sounds:
		sounds_list.add_item(sound)
	

func _load_message():
	for key in texts.keys():
		print(key)
		if key != "en":
			options.add_item(key)
		else:
			message_box.text = texts["en"]

func load_ports(is_start_node):
	init(is_start_node)
	

func get_graph() -> GraphEdit:
	return get_parent() as GraphEdit
