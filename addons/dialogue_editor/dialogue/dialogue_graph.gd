extends Resource
class_name DialogueGraph

@export var start_node: String = ""
@export var cur_id: int = 0
@export var data: Dictionary

func build_dialogue_graph():
	clear_data()
	var first_node = data.get(start_node)
	return create_data(first_node)


func create_data(node_data: Dictionary):
	if node_data["has_passed"]:
		return null
	node_data["has_passed"] = true
	var options = _get_options(node_data)
	var next = null
	if not options:
		var connections = node_data.get("connections", {})
		var to_node = connections.get(0)
		if to_node:
			next = create_data(data[to_node])

	return DialogueData.new(
		node_data.get("speaker", ""),
		node_data.get("content", ""),
		node_data.get("signals", []),
		node_data.get("sounds", []),
		next,
		options
	)

func _get_options(node_data: Dictionary) -> Array[OptionDialogueData]:
	var options = node_data.get("options", [])
	var connections = node_data.get("connections", {})
	if not options:
		return []
	var option_list: Array[OptionDialogueData] = []
	for idx in range(options.size()):
		var to_node = connections.get(idx)
		option_list.append(
			OptionDialogueData.new(
				options[idx],
				create_data(data[to_node]) if to_node else null
			)
		)
	return option_list

func clear_data():
	for key in data.keys():
		var data = data[key]
		data["has_passed"] = false
		data[key] = data

func set_current(data: DialogueData):
	self.current = data
