extends Node2D
@onready var audio_stream_player_2d: AudioStreamPlayer2D = $AudioStreamPlayer2D
@onready var button_sfx: AudioStreamPlayer2D = $buttonSFX


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Music.stop_all_audio()
	audio_stream_player_2d.play()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_reset_pressed() -> void:
	button_sfx.play()
	await button_sfx.finished
	GameManager.reset()
