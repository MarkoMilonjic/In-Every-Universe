extends Control
@onready var buttonSFX: AudioStreamPlayer2D = $buttonSFX

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_volume_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(0, value)


func _on_check_box_toggled(toggled_on: bool) -> void:
	AudioServer.set_bus_mute(0, toggled_on)


func _on_button_pressed() -> void:
	buttonSFX.play()
	await buttonSFX.finished
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func _on_musicvolume_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(1, value)

func _on_check_box_2_toggled(toggled_on: bool) -> void:
	AudioServer.set_bus_mute(1, toggled_on)


func _on_sfxvolume_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(2, value)


func _on_check_box_3_toggled(toggled_on: bool) -> void:
	AudioServer.set_bus_mute(2, toggled_on)


func _on_ambiancevolume_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(3, value)


func _on_check_box_4_toggled(toggled_on: bool) -> void:
	AudioServer.set_bus_mute(3, toggled_on)




func _on_fullscreen_toggled(toggled_on: bool) -> void:
	if toggled_on:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
