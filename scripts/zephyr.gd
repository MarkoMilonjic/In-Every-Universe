extends CharacterBody2D

enum State { IDLE, ATTACK, HURT, DEAD }

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var ranged_sprite: AnimatedSprite2D = $AnimatedSprite2D/ranged
@onready var ranged_left_sprite: AnimatedSprite2D = $AnimatedSprite2D/rangedleft

@onready var die_sfx: AudioStreamPlayer2D = $SFX/dieSFX
@onready var melee_sfx: AudioStreamPlayer2D = $SFX/meleeSFX
@onready var jump_sfx: AudioStreamPlayer2D = $SFX/jumpSFX
@onready var ranged_sfx: AudioStreamPlayer2D = $SFX/rangedSFX
@onready var coin_loss_sfx: AudioStreamPlayer2D = $SFX/coinlossSFX
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var attack_area: Area2D = $AttackArea
@onready var attack_shape: CollisionShape2D = $AttackArea/CollisionShape2D
@onready var ranged_area: Area2D = $RangedAttackArea
@onready var ranged_shape: CollisionShape2D = $RangedAttackArea/CollisionShape2D

const SPEED := 300.0
const JUMP_VELOCITY := -1100.0
const MAX_HP := 2

var current_hp := MAX_HP
var state: State = State.IDLE
var is_invincible := false
var max_jumps := 2
var jump_count := 0
var was_on_floor := true
var facing := 1 # 1 = right, -1 = left
var state_timer := 0.0
var _death_handled := false

func _ready() -> void:
	_disable_hitboxes()
	_hide_ranged_overlays()
	_stop_attack_audio()
	reset_hp()
	if not animation_player.animation_finished.is_connected(_on_animation_player_finished):
		animation_player.animation_finished.connect(_on_animation_player_finished)

func _physics_process(delta: float) -> void:
	if state == State.DEAD:
		velocity.x = move_toward(velocity.x, 0.0, SPEED)
		move_and_slide()
		return

	var on_floor := is_on_floor()

	# Gravity & jump reset
	if not on_floor:
		velocity += get_gravity() * delta
	else:
		jump_count = 0

	# Interrupt air attack on landing
	if on_floor and not was_on_floor and state == State.ATTACK:
		_end_attack()

	was_on_floor = on_floor

	# State timers (safety fallback so states can never hang)
	if state == State.ATTACK or state == State.HURT:
		state_timer -= delta
		if state_timer <= 0.0:
			if state == State.HURT:
				is_invincible = false
			_enter_idle()

	var direction := Input.get_axis("left", "right")
	if direction != 0.0 and state == State.IDLE:
		facing = 1 if direction > 0.0 else -1
		_apply_facing()

	# Horizontal movement
	if state == State.ATTACK and on_floor:
		velocity.x = 0.0
	elif state != State.DEAD:
		if direction != 0.0:
			velocity.x = direction * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0.0, SPEED)

	# Jump input (allows double-jump to cancel an air attack)
	var wants_jump := Input.is_action_just_pressed("jump")
	if wants_jump and (state == State.IDLE or (state == State.ATTACK and not on_floor and jump_count < max_jumps)):
		if state == State.ATTACK:
			_end_attack()
		if on_floor:
			velocity.y = JUMP_VELOCITY
			jump_count = 1
			jump_sfx.play()
		elif jump_count < max_jumps:
			velocity.y = JUMP_VELOCITY
			jump_count += 1
			jump_sfx.play()
			animated_sprite_2d.play("doublejump")

	# Attack inputs
	if state == State.IDLE:
		if Input.is_action_just_pressed("attack"):
			_start_attack(true, on_floor)
		elif Input.is_action_just_pressed("rangedattack"):
			_start_attack(false, on_floor)

	move_and_slide()

	# Locomotion animations when free
	if state == State.IDLE:
		_disable_hitboxes()
		_hide_ranged_overlays()
		_stop_attack_audio()
		animated_sprite_2d.position = Vector2.ZERO
		_update_locomotion_animation(is_on_floor())

func _start_attack(is_melee: bool, on_floor: bool) -> void:
	state = State.ATTACK
	_disable_hitboxes()
	_stop_attack_audio()

	var anim_name := ""
	if is_melee:
		anim_name = "melee" if on_floor else "air_melee"
		if melee_sfx.stream != null:
			melee_sfx.play()
	else:
		anim_name = "ranged" if on_floor else "air_ranged"
		if ranged_sfx.stream != null:
			ranged_sfx.play()

	state_timer = _get_anim_duration(anim_name, 0.35)
	if animation_player.has_animation(anim_name):
		animation_player.play(anim_name)

func _end_attack() -> void:
	_disable_hitboxes()
	_hide_ranged_overlays()
	_stop_attack_audio()
	if animation_player.is_playing():
		var current := String(animation_player.current_animation)
		if current in ["melee", "air_melee", "ranged", "air_ranged"]:
			animation_player.stop()
	if state == State.ATTACK:
		_enter_idle()

func _enter_idle() -> void:
	state = State.IDLE
	state_timer = 0.0
	_disable_hitboxes()
	_hide_ranged_overlays()
	_stop_attack_audio()

func _stop_attack_audio() -> void:
	if melee_sfx != null and melee_sfx.playing:
		melee_sfx.stop()
	if ranged_sfx != null and ranged_sfx.playing:
		ranged_sfx.stop()

func _update_locomotion_animation(on_floor: bool) -> void:
	if not on_floor:
		if jump_count >= 2 and animated_sprite_2d.animation == "doublejump" and animated_sprite_2d.is_playing():
			return
		if velocity.y < 0.0:
			animated_sprite_2d.play("jumping")
		else:
			animated_sprite_2d.play("falling")
	else:
		if abs(velocity.x) > 1.0:
			animated_sprite_2d.play("running")
		else:
			animated_sprite_2d.play("idle")

func _apply_facing() -> void:
	animated_sprite_2d.scale.x = abs(animated_sprite_2d.scale.x) * facing
	attack_area.scale.x = facing
	ranged_area.scale.x = facing

func _disable_hitboxes() -> void:
	attack_shape.set_deferred("disabled", true)
	ranged_shape.set_deferred("disabled", true)

func _hide_ranged_overlays() -> void:
	if ranged_sprite != null:
		ranged_sprite.visible = false
	if ranged_left_sprite != null:
		ranged_left_sprite.visible = false

func _get_anim_duration(anim_name: StringName, fallback: float) -> float:
	if animation_player.has_animation(anim_name):
		return maxf(animation_player.get_animation(anim_name).length, 0.05)
	return fallback

func _on_animation_player_finished(anim_name: StringName) -> void:
	match String(anim_name):
		"melee", "air_melee", "ranged", "air_ranged":
			if state == State.ATTACK:
				_end_attack()
		"hit":
			if state == State.HURT:
				is_invincible = false
				_enter_idle()

func take_damage(amount: int = 1) -> void:
	if state == State.DEAD or is_invincible:
		return
	if GameManager.coin >= 10:
			GameManager.lose_coins()
			coin_loss_sfx.play()
			hurt()
			return
	current_hp -= amount
	GameManager.ZephyrBreakHeart()

	if current_hp <= 0:
		die()
	else:
		hurt()

func hurt() -> void:
	state = State.HURT
	is_invincible = true
	_disable_hitboxes()
	_hide_ranged_overlays()
	_stop_attack_audio()

	state_timer = _get_anim_duration(&"hit", 0.25)
	if animation_player.has_animation(&"hit"):
		animation_player.play(&"hit")

func reset_hp() -> void:
	current_hp = MAX_HP
	is_invincible = false
	_death_handled = false
	_enter_idle()

func die() -> void:
	if state == State.DEAD:
		return

	state = State.DEAD
	is_invincible = true
	velocity = Vector2.ZERO
	_disable_hitboxes()
	_hide_ranged_overlays()
	_stop_attack_audio()

	animated_sprite_2d.play("dying")
	if die_sfx.stream != null:
		die_sfx.play()

	var wait_time := 0.6
	if animated_sprite_2d.sprite_frames != null and animated_sprite_2d.sprite_frames.has_animation("dying"):
		var frames := animated_sprite_2d.sprite_frames
		var fps := frames.get_animation_speed("dying")
		var count := frames.get_frame_count("dying")
		if fps > 0.0 and count > 0:
			wait_time = maxf(count / fps, 0.1)

	var timer := get_tree().create_timer(wait_time, false)
	await timer.timeout

	if state == State.DEAD and not _death_handled:
		_death_handled = true
		GameManager.zeph_death()
