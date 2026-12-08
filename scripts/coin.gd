extends Area2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	add_to_group("coins")
	
func _on_body_entered(body: Node2D) -> void:
	GameManager.add_coin()
	animation_player.play("PickUp")
