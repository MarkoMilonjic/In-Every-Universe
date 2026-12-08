extends GutTest
## Jedinični testovi za GameManager (autoload): brojači, prelazak nivoa, reset i izbor kraja igre.

func before_each():
	GameManager.coin = 0
	GameManager.enemyKilled = 0
	GameManager.zephbossKilled = 0
	GameManager.ivybossKilled = 0
	GameManager.level = 1

func _scena() -> String:
	await get_tree().process_frame
	await get_tree().process_frame
	return get_tree().current_scene.scene_file_path

func test_pocetno_stanje_nivoa():
	assert_eq(GameManager.level, 1, "igra pocinje od nivoa 1")

func test_add_coin_povecava_brojac():
	GameManager.add_coin()
	GameManager.add_coin()
	assert_eq(GameManager.coin, 2, "dva novcica")

func test_add_enemy_povecava_brojac():
	GameManager.add_enemy()
	assert_eq(GameManager.enemyKilled, 1, "jedan ubijen neprijatelj")

func test_next_level_prelazi_na_sledeci_nivo():
	GameManager.next_level()
	assert_eq(GameManager.level, 2, "level uvecan na 2")
	assert_eq(await _scena(), "res://scenes/level_2.tscn", "ucitana scena level_2")

func test_next_level_ne_prelazi_cetvrti_nivo():
	GameManager.level = 4
	GameManager.next_level()
	assert_eq(GameManager.level, 4, "level ostaje 4 (nema level_5)")

func test_reset_vraca_brojace_na_nulu():
	GameManager.coin = 7
	GameManager.enemyKilled = 3
	GameManager.zephbossKilled = 1
	GameManager.ivybossKilled = 1
	GameManager.level = 3
	GameManager.reset()
	assert_eq(GameManager.coin, 0, "coin")
	assert_eq(GameManager.enemyKilled, 0, "enemyKilled")
	assert_eq(GameManager.zephbossKilled, 0, "zephbossKilled")
	assert_eq(GameManager.ivybossKilled, 0, "ivybossKilled")
	assert_eq(GameManager.level, 1, "level")
	assert_eq(await _scena(), "res://scenes/main_menu.tscn", "povratak u glavni meni")

func test_add_zeph_boss_povecava_brojac_i_prelazi_nivo():
	GameManager.level = 1
	GameManager.add_zeph_boss()
	assert_eq(GameManager.zephbossKilled, 1, "zephbossKilled")
	assert_eq(GameManager.level, 2, "prelazak na sledeci nivo")

func test_add_ivy_boss_povecava_brojac_i_prelazi_nivo():
	GameManager.level = 1
	GameManager.add_ivy_boss()
	assert_eq(GameManager.ivybossKilled, 1, "ivybossKilled")
	assert_eq(GameManager.level, 2, "prelazak na sledeci nivo")

func test_kraj_C_bez_pobedjenih_bosova():
	GameManager.level = 4
	GameManager.next_level()
	assert_eq(await _scena(), "res://scenes/endingC.tscn", "kraj C")

func test_kraj_A_samo_zephyr_boss():
	GameManager.zephbossKilled = 1
	GameManager.ending()
	assert_eq(await _scena(), "res://scenes/endingA.tscn", "kraj A")

func test_kraj_B_samo_ivy_boss():
	GameManager.ivybossKilled = 1
	GameManager.ending()
	assert_eq(await _scena(), "res://scenes/endingB.tscn", "kraj B")

func test_kraj_D_oba_bosa():
	GameManager.zephbossKilled = 1
	GameManager.ivybossKilled = 1
	GameManager.ending()
	assert_eq(await _scena(), "res://scenes/endingD.tscn", "kraj D")
