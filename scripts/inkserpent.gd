extends Node2D

const SPEED = 50
var isdead = false
var hp = 5
var isstabing = false
var isswipping = false
var isattacking = false
@onready var hitbox: CollisionShape2D = $Killzones/killzone/hitbox
@onready var stab: Area2D = $Killzones/stab
@onready var swipe: Area2D = $Killzones/swipe
@onready var attackdetect: Area2D = $Detect/attackdetect
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var deathSFX: AudioStreamPlayer2D = $SFX/deathSFX
@onready var stabSFX: AudioStreamPlayer2D = $SFX/stabSFX
@onready var swipeSFX: AudioStreamPlayer2D = $SFX/swipeSFX
@onready var hitSFX: AudioStreamPlayer2D = $SFX/hitSFX
@onready var animation_player: AnimationPlayer = $AnimationPlayer




func _ready() -> void:
	add_to_group("Enemies")
	add_to_group("Ivy_osses")
	
	# Connect both detection areas to the boss
	if attackdetect:
		attackdetect.boss_owner = self


func _process(delta: float) -> void:
	if isdead == true:
		animated_sprite.play("death")
		await animated_sprite.animation_finished
		queue_free()


func _on_hurtshape_area_entered(area: Area2D) -> void:
	if hp == 0:
		deathSFX.play()
		isdead = true
		await animated_sprite.animation_finished
		GameManager.add_ivy_boss()
	else:
		hp = hp - 1
		print(hp)
		hitSFX.play()
		animated_sprite.play("hit")
		await animated_sprite.animation_finished
		animated_sprite.play("idle")


# Receives the side ("left" or "right") from whichever detection zone was entered
func choose_attack(side: String) -> void:
	isattacking = true	
	if randf() > 0.5:
		execute_swipe()
	else:
		execute_stab()


func execute_swipe() -> void:
	isswipping = true
	# If you have slash_left and slash_right animations:
	animation_player.play("swipe")
		
	await animation_player.animation_finished
	
	isswipping = false
	isattacking = false
	animated_sprite.play("idle")


func execute_stab() -> void:
	isstabing = true
	
	animation_player.play("stab")
	await animation_player.animation_finished
	
	isstabing = false
	isattacking = false
	animated_sprite.play("idle")
