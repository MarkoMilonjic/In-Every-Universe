extends Area2D

# Export this so you can set "left" or "right" directly in the Inspector!
@export var attack_direction: String = "left"

var boss_owner: Node2D = null

func _ready() -> void:
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("die"):
		if boss_owner and not boss_owner.isattacking and not boss_owner.isdead:
			# Pass the direction of THIS detection zone to the boss
			boss_owner.choose_attack(attack_direction)
