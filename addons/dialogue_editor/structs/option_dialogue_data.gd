class_name OptionDialogueData

var option_name: String
var next_dialogue: DialogueData

func _init(
	option_name: String,
	next_dialogue: DialogueData
) -> void:
	self.option_name = option_name
	self.next_dialogue = next_dialogue
