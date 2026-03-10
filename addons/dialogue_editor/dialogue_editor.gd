@tool
extends EditorPlugin

var dock: Control
const DOCK_SCENE_PATH := preload("res://addons/dialogue_editor/dialogue_editor_dock.tscn")

func _enter_tree() -> void:
	print("Entered dialog dock")
	_make_dock_if_needed()

func _exit_tree() -> void:
	print("Exited dialog dock")
	if dock:
		remove_control_from_docks(dock)
		dock.queue_free()
		dock = null

func _handles(object: Object) -> bool:
	return object is DialogueGraph

func _edit(object: Object) -> void:
	if dock == null:
		push_error("Dialogue Editor: dock is still null. Check errors above (scene/script load failed).")
		return
	if not object:
		return
	dock.clear_graph()
	await get_tree().process_frame
	dock.show()
	dock.edit_graph(object as DialogueGraph)

func _make_visible(visible: bool) -> void:
	if dock:
		dock.visible = visible

func _make_dock_if_needed() -> void:
	if dock != null:
		return

	dock = DOCK_SCENE_PATH.instantiate()
	if dock == null:
		push_error("Dialogue Editor: failed to instantiate dock scene.")
		return

	add_control_to_dock(DOCK_SLOT_RIGHT_UL, dock)
	_make_visible(false)

func _save_external_data():
	return
