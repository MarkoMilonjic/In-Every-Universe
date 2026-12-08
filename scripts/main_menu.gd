extends Node2D
@onready var buttonSFX: AudioStreamPlayer2D = $buttonSFX


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#Music.play_all_audio()
	pass


func _on_start_pressed() -> void:
	buttonSFX.play()
	await buttonSFX.finished
	get_tree().change_scene_to_file("res://scenes/level_1.tscn")


func _on_options_pressed() -> void:
	buttonSFX.play()
	await buttonSFX.finished
	get_tree().change_scene_to_file("res://scenes/settings.tscn")

func _on_exit_pressed() -> void:
	buttonSFX.play()
	await buttonSFX.finished
	get_tree().quit()
