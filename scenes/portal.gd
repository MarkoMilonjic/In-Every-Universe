extends Node2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var idleSFX: AudioStreamPlayer2D = $idleSFX


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	idleSFX.play()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass



func next() -> void:
	queue_free()
	GameManager.next_level()


func _on_area_2d_body_entered(body: Node2D) -> void:
	animation_player.play("jump")
	await animation_player.animation_finished
	next()
