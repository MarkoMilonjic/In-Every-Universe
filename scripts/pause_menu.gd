extends Control

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var buttonSFX: AudioStreamPlayer2D = $buttonSFX

func _ready() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	animation_player.play("RESET")

func pause() -> void:
	get_tree().paused = true
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	animation_player.play("new_animation")

func resume() -> void:
	get_tree().paused = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	animation_player.play_backwards("new_animation")
	await animation_player.animation_finished
	if not get_tree().paused:
		visible = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("esc"):
		if get_tree().paused:
			resume()
		else:
			pause()
		get_viewport().set_input_as_handled()

func _set_buttons_disabled(disabled: bool) -> void:
	for btn in [$PanelContainer/VBoxContainer/Resume, $PanelContainer/VBoxContainer/Reset, $PanelContainer/VBoxContainer/Leave]:
		if btn is BaseButton:
			btn.disabled = disabled

func _on_resume_pressed() -> void:
	_set_buttons_disabled(true)
	buttonSFX.play()
	await buttonSFX.finished
	_set_buttons_disabled(false)
	resume()

func _on_reset_pressed() -> void:
	_set_buttons_disabled(true)
	buttonSFX.play()
	await buttonSFX.finished
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_leave_pressed() -> void:
	_set_buttons_disabled(true)
	buttonSFX.play()
	await buttonSFX.finished
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
