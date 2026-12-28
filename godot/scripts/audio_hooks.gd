extends Node
# Replace these streams in the inspector or assign them from an audio asset pack.
@export var boot: AudioStream
@export var printer: AudioStream
@export var terminal: AudioStream
@export var corrupted_voice: AudioStream
var player: AudioStreamPlayer
func _ready() -> void:
	player = AudioStreamPlayer.new()
	add_child(player)
func play_hook(hook: String) -> void:
	var stream: AudioStream = get(hook)
	if stream:
		player.stream = stream
		player.play()
