extends Control

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var heart1: AnimatedSprite2D = $AnimatedSprite2D
@onready var heart2: AnimatedSprite2D = $AnimatedSprite2D2

var _is_animating: bool = false

func _ready() -> void:
	_sync_hearts(GameManager.ZephyrHP)
	animation_player.play("default")
	if not GameManager.zephyr_hp_changed.is_connected(_on_zephyr_hp_changed):
		GameManager.zephyr_hp_changed.connect(_on_zephyr_hp_changed)

func _on_zephyr_hp_changed(new_hp: int) -> void:
	if _is_animating:
		await animation_player.animation_finished
	_is_animating = true

	if new_hp == 1:
		heart1.visible = true
		heart2.visible = true
		animation_player.play("break")
		await animation_player.animation_finished
		heart1.visible = false
	elif new_hp <= 0:
		heart2.visible = true
		animation_player.play("break2")
		await animation_player.animation_finished
		heart2.visible = false
	else:
		_sync_hearts(new_hp)
		animation_player.play("default")

	_is_animating = false

func _sync_hearts(hp: int) -> void:
	heart1.visible = hp >= 2
	heart2.visible = hp >= 1
