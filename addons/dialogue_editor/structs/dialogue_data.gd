class_name DialogueData

var id: int
var speaker: String
var content: String
var signals: Array[String]
var sounds: Array[String]
var next: DialogueData
var options: Array[OptionDialogueData]

func _init(
	speaker: String,
	content: String,
	signals: Array[String],
	sounds: Array[String],
	next: DialogueData = null,
	options: Array[OptionDialogueData] = []
) -> void:
	self.speaker = speaker
	self.content = content
	self.signals = signals
	self.sounds = sounds
	self.next = next
	self.options = options
