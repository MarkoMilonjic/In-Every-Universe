extends CharacterBody2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var dieSFX: AudioStreamPlayer2D = $SFX/dieSFX
@onready var meleeSFX: AudioStreamPlayer2D = $SFX/meleeSFX
@onready var jumpSFX: AudioStreamPlayer2D = $SFX/jumpSFX
@onready var rangedSFX: AudioStreamPlayer2D = $SFX/rangedSFX

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var ranged: AnimatedSprite2D = $AnimatedSprite2D/ranged



const SPEED = 300.0
const JUMP_VELOCITY = -1100.0
const MAX_HP = 2

var current_hp = MAX_HP
var is_invincible = false
var is_attacking = false
var is_dead = false
var max_jumps = 2
var jump_count = 0
var was_on_floor = true 

func _ready() -> void:
	reset_hp()

func _physics_process(delta: float) -> void:
	if is_dead:
		return
		
	if not is_on_floor():
		velocity += get_gravity() * delta
	else:
		jump_count = 0 
	# INTERRUPT AIR ATTACK ON LANDING:
	if is_on_floor() and not was_on_floor and is_attacking:
		is_attacking = false 
		animated_sprite_2d.stop()
		animation_player.stop()
		$AnimatedSprite2D/ranged.visible = false
		$AnimatedSprite2D/rangedleft.visible = false

	was_on_floor = is_on_floor()

	if Input.is_action_just_pressed("jump") and not is_attacking:
		if is_on_floor():
			jumpSFX.play()
			velocity.y = JUMP_VELOCITY
			jump_count = 1
		elif jump_count < max_jumps:
			jumpSFX.play()
			velocity.y = JUMP_VELOCITY
			jump_count += 1
			animated_sprite_2d.play("doublejump")

	var direction := Input.get_axis("left", "right")
	
	if is_attacking:
		if is_on_floor():
			velocity.x = 0
		else:
			if direction:
				velocity.x = direction * SPEED
			else:
				velocity.x = move_toward(velocity.x, 0, SPEED)
	else:
		if direction:
			velocity.x = direction * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
		
	move_and_slide()


	if not is_attacking and not is_invincible:
		if direction > 0:
			animated_sprite_2d.scale.x = abs(animated_sprite_2d.scale.x)
			get_node("AttackArea").set_scale(Vector2(1, 1))
			get_node("C1").set_scale(Vector2(1, 1))
			get_node("RangedAttackArea").set_scale(Vector2(1, 1))
		elif direction < 0:
			animated_sprite_2d.scale.x = -abs(animated_sprite_2d.scale.x)
			get_node("AttackArea").set_scale(Vector2(-1, 1))
			get_node("C1").set_scale(Vector2(-1, 1))
			get_node("RangedAttackArea").set_scale(Vector2(-1, 1))


	if Input.is_action_just_pressed("attack") and not is_attacking:
		trigger_attack()
		$AttackArea/CollisionShape2D.disabled = false
		
	# 5.5 Handle Ranged Attack Input
	if Input.is_action_just_pressed("rangedattack") and not is_attacking:
		trigger_attack()

	if not is_attacking and not is_invincible:
		$AttackArea/CollisionShape2D.set_deferred("disabled", true)
		$RangedAttackArea/CollisionShape2D.set_deferred("disabled", true)
		$AnimatedSprite2D.position = Vector2(0, 0)
		rangedSFX.stop()
		meleeSFX.stop()
		if not is_on_floor():
			if jump_count == 2 and animated_sprite_2d.animation == "doublejump" and animated_sprite_2d.is_playing():
				pass 
			elif velocity.y < 0:
				if jump_count == 1:
					animated_sprite_2d.play("jumping")
			else:
				animated_sprite_2d.play("falling")
		
		else:
			if abs(velocity.x) > 1:
				animated_sprite_2d.play("running")
			else: 
				animated_sprite_2d.play("idle")

func trigger_attack() -> void:
	#IN CASE IT LOCKS:
	if is_attacking:
		return
	is_attacking = true
	if Input.is_action_just_pressed("attack"):
		if is_on_floor():
			animation_player.play("melee")
		else:
			animation_player.play("air_melee")
		
	elif Input.is_action_just_pressed("rangedattack"):
		if is_on_floor():
			animation_player.play("ranged")
		else:
			animation_player.play("air_ranged")
	await animated_sprite_2d.animation_finished
	$AnimatedSprite2D/ranged.visible = false
	is_attacking = false

func take_damage(amount: int = 1) -> void:
	if is_dead or is_invincible:
		return
	current_hp -= amount
	GameManager.ZephyrBreakHeart()
	if current_hp <= 0:
		die()
	else:
		hurt()

func hurt() -> void:
	is_invincible = true
	is_attacking = false
	animation_player.play("hit")
	$AttackArea/CollisionShape2D.set_deferred("disabled", true)
	$RangedAttackArea/CollisionShape2D.set_deferred("disabled", true)
	await animation_player.animation_finished
	is_invincible = false

func reset_hp() -> void:
	current_hp = MAX_HP
	is_dead = false
	is_invincible = false
func die() -> void:
	if is_dead: 
		return 
	is_dead = true
	velocity = Vector2.ZERO 
	animated_sprite_2d.play("dying")
	dieSFX.play()
	
	await animated_sprite_2d.animation_finished
	GameManager.zeph_death()
