extends Control
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var buttonSFX: AudioStreamPlayer2D = $buttonSFX

func _ready() -> void:
	animation_player.play("RESET")

func resume():
	get_tree().paused = false
	animation_player.play_backwards("new_animation")
func pause():
	get_tree().paused = true
	animation_player.play("new_animation")

func escape():
	if Input.is_action_just_pressed("esc") and get_tree().paused == false:
		pause()
	elif Input.is_action_just_pressed("esc") and get_tree().paused == true:
		resume()

func _on_resume_pressed() -> void:
	buttonSFX.play()
	await buttonSFX.finished
	resume()


func _on_reset_pressed() -> void:
	buttonSFX.play()
	await buttonSFX.finished
	resume()
	get_tree().reload_current_scene()


func _on_leave_pressed() -> void:
	buttonSFX.play()
	await buttonSFX.finished
	resume()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _process(delta: float) -> void:
	escape()
