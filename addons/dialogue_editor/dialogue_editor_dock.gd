@tool
extends Control
class_name DialogueEditorDock

const LINE_DIALOGUE_NODE = preload("res://addons/dialogue_editor/dialogue/LineDialogueGraphNode.tscn")
const CHOICE_DIALOGUE_NODE = preload("res://addons/dialogue_editor/dialogue/ChoiceDialogueGraphNode.tscn")

@onready var graph: GraphEdit = $Panel/VBox/GraphEdit
@onready var btn_add_line: Button = $Panel/VBox/MarginContainer/Toolbar/AddLine
@onready var btn_add_choice: Button = $Panel/VBox/MarginContainer/Toolbar/AddChoice
@onready var btn_save: Button = $Panel/VBox/MarginContainer/Toolbar/Save

var data: DialogueGraph
var _id_counter := 1
var new_data: Dictionary
var start_node: String = ""

func _ready() -> void:
	btn_add_line.pressed.connect(_on_add_line)
	btn_add_choice.pressed.connect(_on_add_choice)
	btn_save.pressed.connect(_on_save)

	graph.connection_request.connect(_on_connect_request)
	graph.disconnection_request.connect(_on_disconnect_request)
	graph.node_selected.connect(_on_node_selected)

func edit_graph(g: DialogueGraph) -> void:
	print("Started editing graph ", g.resource_path)
	print("Nodes to load: ", g.data.keys().size())
	new_data.clear()
	clear_graph()
	data = g
	_load_from_resource()

func _load_from_resource() -> void:
	if data == null:
		return
	print("Loading resource")
	var nodes = data.data
	print(nodes.keys().size())
	if nodes.keys().size() == 0:
		start_node = ""
		return
	start_node = data.start_node
	var connections = []
	
	for node_name in nodes.keys():
		var node_data = nodes[node_name]
		var type = node_data["type"]
		var inst: LineDialogueGraphNode
		## заменить
		if type == "LineDialogueGraphNode":
			inst = LINE_DIALOGUE_NODE.instantiate() as LineDialogueGraphNode
		elif type == "ChoiceDialogueGraphNode":
			inst = CHOICE_DIALOGUE_NODE.instantiate() as ChoiceDialogueGraphNode
		else:
			print("Couldn't find type: ", type)
			return
		
		inst.name = node_name
		graph.add_child(inst)
		await get_tree().process_frame
		inst.load_node_data(node_data)
		inst.position_offset = node_data["position"]
		inst.load_ports(node_name == data.start_node)
		
		var node_connections = node_data.get("connections", {})
		for con in node_connections.keys():
			connections.append({
				"from_node": node_name,
				"from_port": con,
				"to_node": node_connections[con],
				"to_port": 0,
			})
			
	for connection in connections:
		graph.connect_node(connection.from_node, connection.from_port, connection.to_node, connection.to_port)

func clear_graph():
	if not graph:
		return
	var children = graph.get_children()
	for child in children:
		if child is GraphNode:
			child.queue_free()
	graph.clear_connections()

func create_line_node(is_start_node) -> LineDialogueGraphNode:
	var node = LINE_DIALOGUE_NODE.instantiate() as LineDialogueGraphNode
	node.init(is_start_node)
	return node

func create_choice_node(is_start_node) -> ChoiceDialogueGraphNode:
	var node = CHOICE_DIALOGUE_NODE.instantiate() as ChoiceDialogueGraphNode
	node.init(is_start_node)
	return node

func _disconnect_all_from_node(node_id: String) -> void:
	# убираем все текущие коннекты, исходящие из node_id
	var conns := graph.get_connection_list()
	for c in conns:
		if String(c.from_node) == node_id:
			graph.disconnect_node(c.from_node, c.from_port, c.to_node, c.to_port)

func _on_add_line() -> void:
	if data == null:
		return

	var is_start_node = start_node == ""
	var node = create_line_node(is_start_node)
	graph.add_child(node)
	node.position_offset = graph.scroll_offset
	await get_tree().process_frame

	if is_start_node:
		start_node = node.name.validate_node_name()
#
	#var key = node.name.validate_node_name()
	#print("Added node: ", key)
	#new_data[key] = node.get_node_data()

func _on_add_choice() -> void:
	if data == null:
		return
	var is_start_node = start_node == ""
	var node = create_choice_node(is_start_node)
	graph.add_child(node)
	node.position_offset = graph.scroll_offset
	await get_tree().process_frame
	if is_start_node:
		start_node = node.name.validate_node_name()
#
	#var key = node.name.validate_node_name()
	#print("Added choice node: ", key)
	#new_data[key] = node.get_node_data()

func _new_id() -> int:
	data.cur_id += 1
	return data.cur_id

func _on_connect_request(from_node: StringName, from_port: int, to_node: StringName, _to_port: int) -> void:
	graph.connect_node(from_node, from_port, to_node, _to_port)


func _on_disconnect_request(from_node: StringName, from_port: int, to_node: StringName, _to_port: int) -> void:
	#print(from_node, " ", from_port, " ", to_node)
	graph.disconnect_node(from_node, from_port, to_node, _to_port)

func _on_node_selected(node_name: Object) -> void:
	pass

func _on_save() -> void:
	#_sync_links_to_resource()
	#data.data = {}
	if data.resource_path == "":
		print("DialogueGraph has no resource_path. Save it once as .tres, then press Save here.")
		return
	
	for node in graph.get_children():
		if node is LineDialogueGraphNode:
			new_data[node.name.validate_node_name()] = node.get_node_data()
	
	## TODO рефактор
	var connections = graph.get_connection_list()
	var connections_dict = {}
	for con in connections:
		#print(con)
		var node_connection = connections_dict.get(con.from_node.validate_node_name(), [])
		node_connection.append({"from_port": con.from_port, "to": con.to_node.validate_node_name()})
		#print(con.from_node.validate_node_name())
		connections_dict[con.from_node.validate_node_name()] = node_connection
	print("Setting connections to nodes")
	for node_name in new_data.keys():
		var node_connections = connections_dict.get(node_name.validate_node_name())
		if not node_connections:
			print("No connections found for node: ", node_name.validate_node_name())
			new_data[node_name]["connections"] = {}
			continue
		var cons_dict = {}
		for conn in node_connections:
			cons_dict[conn.from_port] = conn.to
		new_data[node_name]["connections"] = cons_dict
	print(new_data.keys())
	data.start_node = start_node
	data.data = new_data
	data.emit_changed()
	var err := ResourceSaver.save(data, data.resource_path)
	if err != OK:
		print("Save failed: %s" % err)
	else:
		print("Saved to ", data.resource_path)
		data = ResourceLoader.load(data.resource_path, "", ResourceLoader.CACHE_MODE_REPLACE) as DialogueGraph
		#get_editor_interface().inspect_object(data)

func _on_graph_edit_delete_nodes_request(nodes: Array[StringName]) -> void:
	print("Tryinh to delete ", nodes)
