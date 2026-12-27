extends Node

signal zephyr_hp_changed(new_hp: int)
signal ivy_hp_changed(new_hp: int)
signal coin_added(new_coin: int)
var coin = 0
var enemyKilled = 0
var enemyTotal =  0
var coinTotal = 0
var zephbossKilled = 0
var ivybossKilled = 0
var level = 1
var ZephyrHP = 2
var IvyHP = 2

func _ready() -> void:
	pass

func get_enemy_total() -> void:
	enemyTotal = get_tree().get_nodes_in_group("Enemies").size()
func get_coin_total() -> void:
	coinTotal =  get_tree().get_nodes_in_group("Coins").size()
func add_enemy():
	enemyKilled += 1
func add_coin() -> int:
	coin += 1
	coin_added.emit(coin)
	return coin
func lose_coins() -> void:
	coin = 0
	coin_added.emit(coin)

func next_level() -> void:
	ZephyrHP = 2
	IvyHP = 2
	if level < 4:
		level += 1
		get_tree().change_scene_to_file("res://scenes/level_" + str(level) + ".tscn")
	else:
		ending()

func add_zeph_boss() -> void:
	zephbossKilled += 1
	print(zephbossKilled)
	next_level()
func add_ivy_boss() -> void:
	ivybossKilled += 1
	print(ivybossKilled)
	next_level()
func zeph_death() -> void:
	next_level()
func ivy_death() -> void:
	next_level()

func ZephyrBreakHeart() -> void:
	if ZephyrHP > 0:
		ZephyrHP -= 1
		zephyr_hp_changed.emit(ZephyrHP)

func IvyBreakHeart() -> void:
		if IvyHP > 0:
			IvyHP -= 1
			ivy_hp_changed.emit(IvyHP)
	
func ending() -> void:
	Music.fade_out_all
	if zephbossKilled > 0 and ivybossKilled == 0:
		get_tree().change_scene_to_file("res://scenes/endingA.tscn")
	elif ivybossKilled > 0 and zephbossKilled == 0:
		get_tree().change_scene_to_file("res://scenes/endingB.tscn")
	elif ivybossKilled == 0 and zephbossKilled == 0:
		get_tree().change_scene_to_file("res://scenes/endingC.tscn")
	elif ivybossKilled > 0 and zephbossKilled > 0:
		get_tree().change_scene_to_file("res://scenes/endingD.tscn")

func reset() -> void:
	zephbossKilled = 0
	ivybossKilled = 0
	level = 1
	coin = 0
	enemyKilled = 0
	enemyTotal =  0
	coinTotal = 0
	ZephyrHP = 2
	IvyHP = 2
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
