extends Node2D

const SPEED = 100

var direction = -1

var isdead = false


@onready var hitbox: CollisionShape2D = $killzone/hitbox

@onready var hurtshape: Area2D = $AnimatedSprite2D/hurtshape

@onready var ray_cast_right: RayCast2D = $RayCastRight
@onready var ray_cast_left: RayCast2D = $RayCastLeft
@onready var ray_cast_down_right: RayCast2D = $RayCastDownRight
@onready var ray_cast_down_left: RayCast2D = $RayCastDownLeft

@onready var ray_cast_mc_left: RayCast2D = $RayCastMCLeft
@onready var ray_cast_mc_right: RayCast2D = $RayCastMCRight


@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var deathSFX: AudioStreamPlayer2D = $deathSFX

func _ready() -> void:
	add_to_group("enemies")
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	
	if isdead == false:
		if direction != 0:
			animated_sprite.play("walk")
	
		if ray_cast_right.is_colliding():
			direction = -1;
			animated_sprite.flip_h = false;
		if ray_cast_left.is_colliding():
			direction = 1;
			animated_sprite.flip_h = true;
		if  not ray_cast_down_left.is_colliding():
			direction = 1;
			animated_sprite.flip_h = true;
		if  not ray_cast_down_right.is_colliding():
			direction = -1;
			animated_sprite.flip_h = false;
		position.x += direction * SPEED * delta
	else:
		await animated_sprite.animation_finished
		queue_free()

func _on_hurtshape_area_entered(area: Area2D) -> void:
	GameManager.add_enemy()
	deathSFX.play()
	animated_sprite.play("death")
	isdead = true;
	hitbox.set_deferred("disabled", false)
