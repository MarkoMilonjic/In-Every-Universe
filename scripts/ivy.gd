extends CharacterBody2D

enum State { IDLE, ATTACK, HURT, DEAD }

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var ranged_overlay: AnimatedSprite2D = $AnimatedSprite2D/ranged

@onready var die_sfx: AudioStreamPlayer2D = $SFX/dieSFX
@onready var melee_sfx: AudioStreamPlayer2D = $SFX/meleeSFX
@onready var jump_sfx: AudioStreamPlayer2D = $SFX/jumpSFX
@onready var ranged_sfx: AudioStreamPlayer2D = $SFX/rangedSFX
@onready var charge_sfx: AudioStreamPlayer2D = $SFX/chargeSFX

@onready var animation_player: AnimationPlayer = $AnimationPlayer

@onready var attack_area: Area2D = $AttackArea
@onready var attack_shape: CollisionShape2D = $AttackArea/CollisionShape2D
@onready var attack_area_2: Area2D = $AttackArea2
@onready var attack_shape_2: CollisionShape2D = $AttackArea2/CollisionShape2D
@onready var ranged_attack_area: Area2D = $RangedAttackArea
@onready var ranged_shape: CollisionShape2D = $RangedAttackArea/CollisionShape2D
@onready var air_attack_area: Area2D = $AirAttackArea
@onready var air_shape: CollisionShape2D = $AirAttackArea/CollisionShape2D

const SPEED := 350.0
const JUMP_VELOCITY := -1200.0
const MAX_HP := 2

const ATTACK_ANIMS := [
	"melee", "melee_left",
	"air_melee", "air_melee_left",
	"ranged", "ranged_left",
	"air_ranged", "air_ranged_left",
]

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
	_hide_overlays()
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
		_end_attack(true)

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
	else:
		if direction != 0.0:
			velocity.x = direction * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0.0, SPEED)

	# Jump input (allows double-jump to cancel an air attack)
	var wants_jump := Input.is_action_just_pressed("jump")
	if wants_jump and (state == State.IDLE or (state == State.ATTACK and not on_floor and jump_count < max_jumps)):
		if state == State.ATTACK:
			_end_attack(false)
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
		_hide_overlays()
		_stop_attack_audio()
		animated_sprite_2d.position = Vector2.ZERO
		_update_locomotion_animation(is_on_floor())

func _start_attack(is_melee: bool, on_floor: bool) -> void:
	state = State.ATTACK
	_disable_hitboxes()
	_stop_attack_audio()

	var facing_left := facing < 0
	var anim_name := ""

	if is_melee:
		if on_floor:
			anim_name = "melee_left" if facing_left else "melee"
			attack_shape.set_deferred("disabled", false)
			attack_shape_2.set_deferred("disabled", false)
		else:
			anim_name = "air_melee_left" if facing_left else "air_melee"
			air_shape.set_deferred("disabled", false)
		if melee_sfx.stream != null:
			melee_sfx.play()
	else:
		if on_floor:
			anim_name = "ranged_left" if facing_left else "ranged"
		else:
			anim_name = "air_ranged_left" if facing_left else "air_ranged"
		ranged_shape.set_deferred("disabled", false)
		if ranged_sfx.stream != null:
			ranged_sfx.play()
		if charge_sfx.stream != null:
			charge_sfx.play()

	state_timer = _get_anim_duration(anim_name, 0.35)
	if animation_player.has_animation(anim_name):
		animation_player.play(anim_name)

func _end_attack(play_reset: bool = false) -> void:
	_disable_hitboxes()
	_hide_overlays()
	_stop_attack_audio()
	if animation_player.is_playing():
		var current := String(animation_player.current_animation)
		if current in ATTACK_ANIMS:
			animation_player.stop()
	if play_reset and animation_player.has_animation(&"RESET"):
		animation_player.play(&"RESET")
	if state == State.ATTACK:
		_enter_idle()

func _enter_idle() -> void:
	state = State.IDLE
	state_timer = 0.0
	_disable_hitboxes()
	_hide_overlays()
	_stop_attack_audio()

func _stop_attack_audio() -> void:
	if melee_sfx != null and melee_sfx.playing:
		melee_sfx.stop()
	if ranged_sfx != null and ranged_sfx.playing:
		ranged_sfx.stop()
	if charge_sfx != null and charge_sfx.playing:
		charge_sfx.stop()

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
	animated_sprite_2d.flip_h = facing < 0
	attack_area.scale.x = facing
	attack_area_2.scale.x = facing
	ranged_attack_area.scale.x = facing
	air_attack_area.scale.x = facing

func _disable_hitboxes() -> void:
	attack_shape.set_deferred("disabled", true)
	attack_shape_2.set_deferred("disabled", true)
	ranged_shape.set_deferred("disabled", true)
	air_shape.set_deferred("disabled", true)

func _hide_overlays() -> void:
	if ranged_overlay != null:
		ranged_overlay.visible = false

func _get_anim_duration(anim_name: StringName, fallback: float) -> float:
	if animation_player.has_animation(anim_name):
		return maxf(animation_player.get_animation(anim_name).length, 0.05)
	return fallback

func _on_animation_player_finished(anim_name: StringName) -> void:
	var name_str := String(anim_name)
	if name_str in ATTACK_ANIMS:
		if state == State.ATTACK:
			_end_attack(false)
	elif name_str == "hit":
		if state == State.HURT:
			is_invincible = false
			_enter_idle()

func take_damage(amount: int = 1) -> void:
	if state == State.DEAD or is_invincible:
		return

	current_hp -= amount
	GameManager.IvyBreakHeart()

	if current_hp <= 0:
		die()
	else:
		hurt()

func hurt() -> void:
	state = State.HURT
	is_invincible = true
	_disable_hitboxes()
	_hide_overlays()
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
	_hide_overlays()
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
		GameManager.ivy_death()
