@tool
extends LineDialogueGraphNode
class_name ChoiceDialogueGraphNode

@onready var option_name_box = $OptionsContainer/HBoxContainer/OptionText
@onready var option_list = $OptionsContainer/OptionsList

func init(is_start_node):
	self.is_start_node = is_start_node
	## Slot for input
	if is_start_node:
		set_slot(
			0, false, 0, Color.WHITE,
			false, 0, Color.WHITE
		)
	else:
		set_slot(
			0, true, 0, Color.WHITE,
			false, 0, Color.WHITE
		)


func get_node_data() -> Dictionary:
	var data = super.get_node_data()
	data["options"] = get_options()
	return data


func _on_add_option_pressed() -> void:
	if option_name_box.text != "":
		var idx = option_list.add_item(option_name_box.text)
		print("Added slot: ", str(idx))
		option_name_box.text = ""
		## Set slot to add
		set_slot(
			get_slot_idx(idx),
			false, 0, Color.WHITE, true, 0, Color.WHITE
		)


func get_slot_idx(idx):
	return idx + 1
#
#func _on_remove_option_pressed() -> void:
	#for idx in option_list.get_selected_items():
		#print("Removed slot: ", str(idx))
		#option_list.remove_item(idx)
		#clear_slot(get_slot_idx(idx))

func _on_remove_option_pressed() -> void:
	print("Deleting option")
	var selected = option_list.get_selected_items()
	selected.sort()
	selected.reverse()

	var conns_to_disconnect := []
	#print("here1")
	for idx in selected:
		# Почему то у порта справа индекс начинается не с 1 а с 0
		#var slot = get_slot_idx(idx)
		var slot = idx
		#print(slot)
		conns_to_disconnect.append_array(_get_port_connections_for_port(slot))
	#print("here2")
	
	for con in conns_to_disconnect:
		print(con)
	_disconnect_connections(conns_to_disconnect)

	for idx in selected:
		option_list.remove_item(idx)

	_rebuild_slots(is_start_node)

func get_options():
	var options: Array[String]
	for i in range(option_list.item_count):
		options.append(option_list.get_item_text(i))
	return options

func load_node_data(data: Dictionary):
	super.load_node_data(data)
	var options = data.get("options", [])
	for option in options:
		option_list.add_item(option)
	

func _load_message():
	for key in texts.keys():
		if key != "en":
			options.add_item(key)

func load_ports(is_start_node):
	init(is_start_node)
	for idx in range(option_list.item_count):
		print(get_slot_idx(idx))
		set_slot(
			get_slot_idx(idx),
			false, 0, Color.WHITE, true, 0, Color.WHITE
		)

func _get_port_connections_for_port(slot_idx: int) -> Array:
	var ge := get_graph()
	print(ge)
	if ge == null:
		return []
	
	var out := []
	for c in ge.get_connection_list():
		# В Godot 4 это Dictionary с полями:
		# from_node, from_port, to_node, to_port
		print(c)
		if c["from_node"].validate_node_name() == name.validate_node_name() and int(c["from_port"]) == slot_idx:
			out.append(c)
			print(c)
	print(out)
	return out


func _disconnect_connections(conns: Array) -> void:
	var ge := get_graph()
	if ge == null:
		return

	for c in conns:
		ge.disconnect_node(
			c["from_node"], int(c["from_port"]),
			c["to_node"], int(c["to_port"])
		)

func _rebuild_slots(is_start_node: bool) -> void:
	# полностью очищаем слоты и строим заново
	clear_all_slots()
	init(is_start_node)

	for i in range(option_list.item_count):
		var slot = get_slot_idx(i)
		set_slot(slot, false, 0, Color.WHITE, true, 0, Color.WHITE)
