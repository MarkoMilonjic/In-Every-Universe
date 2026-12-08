extends Node2D

const SPEED = 50
var direction = -1
var isdead = false
var hp = 5
var isslamming = false
var isslashing = false
var isattacking = false


@onready var hitbox: CollisionShape2D = $Killzones/killzone/hitbox
@onready var hurtshape: Area2D = $AnimatedSprite2D/hurtshape
@onready var ray_cast_right: RayCast2D = $RayCasts/RayCastRight
@onready var ray_cast_left: RayCast2D = $RayCasts/RayCastLeft
@onready var ray_cast_down_right: RayCast2D = $RayCasts/RayCastDownRight
@onready var ray_cast_down_left: RayCast2D = $RayCasts/RayCastDownLeft
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var deathSFX: AudioStreamPlayer2D = $SFX/deathSFX
@onready var slash_sfx: AudioStreamPlayer2D = $SFX/slashSFX
@onready var slam_sfx: AudioStreamPlayer2D = $SFX/slamSFX
@onready var hit_sfx: AudioStreamPlayer2D = $SFX/hitSFX

@onready var animation_player: AnimationPlayer = $AnimationPlayer

# Grab both detection areas (change paths if your node names differ)
@onready var attack_detect_left: Area2D = $Detect/attackdetect
@onready var attack_detect_right: Area2D = $Detect/attackdetectright


func _ready() -> void:
	add_to_group("enemies")
	add_to_group("zephbosses")
	
	# Connect both detection areas to the boss
	if attack_detect_left:
		attack_detect_left.boss_owner = self
	if attack_detect_right:
		attack_detect_right.boss_owner = self


func _process(delta: float) -> void:
	if isdead == false and isattacking == false:
		if ray_cast_right.is_colliding():
			direction = -1
			animated_sprite.flip_h = false
		if ray_cast_left.is_colliding():
			direction = 1
			animated_sprite.flip_h = true
		if not ray_cast_down_left.is_colliding():
			direction = 1
			animated_sprite.flip_h = true
		if not ray_cast_down_right.is_colliding():
			direction = -1
			animated_sprite.flip_h = false
		position.x += direction * SPEED * delta
	elif isdead:
		animated_sprite.play("death")
		await animated_sprite.animation_finished
		queue_free()


func _on_hurtshape_area_entered(area: Area2D) -> void:
	if hp == 0:
		deathSFX.play()
		isdead = true
		await animated_sprite.animation_finished
		GameManager.add_zeph_boss()
	else:
		hp = hp - 1
		print(hp)
		hit_sfx.play()
		animated_sprite.play("hit")
		await animated_sprite.animation_finished
		animated_sprite.play("idle")


# Receives the side ("left" or "right") from whichever detection zone was entered
func choose_attack(side: String) -> void:
	isattacking = true
	
	# Update the movement direction and sprite flipping to match the attack side
	if side == "right":
		direction = 1
		animated_sprite.flip_h = true
	else: # side == "left"
		direction = -1
		animated_sprite.flip_h = false
	
	# Now execute the attack facing the proper direction
	if randf() > 0.5:
		execute_slash(side)
	else:
		execute_slam(side)


func execute_slash(side: String) -> void:
	isslashing = true
	slash_sfx.play()
	
	# If you have slash_left and slash_right animations:
	var anim_name = "slash_" + side
	if animation_player.has_animation(anim_name):
		animation_player.play(anim_name)
	else:
		animation_player.play("slash") # fallback if you only have one slash
		
	await animation_player.animation_finished
	
	isslashing = false
	isattacking = false
	animated_sprite.play("idle")


func execute_slam(side: String) -> void:
	isslamming = true
	slam_sfx.play()
	
	# Plays "slam_left" or "slam_right" based on the side argument
	animation_player.play("slam_" + side)
	await animation_player.animation_finished
	
	isslamming = false
	isattacking = false
	animated_sprite.play("idle")
