extends GutTest
## Jedinični testovi za novčić i neprijatelja.

func before_each():
	GameManager.coin = 0
	GameManager.enemyKilled = 0

func test_novcic_povecava_brojac_pri_sakupljanju():
	var c = add_child_autofree(load("res://scenes/coin.tscn").instantiate())
	c._on_body_entered(null)
	assert_eq(GameManager.coin, 1, "sakupljen jedan novcic")

func test_get_coin_total_broji_novcice_u_grupi():
	for i in 3:
		var c = add_child_autofree(load("res://scenes/coin.tscn").instantiate())
		c.add_to_group("Coins")
	GameManager.get_coin_total()
	assert_eq(GameManager.coinTotal, 3, "tri novcica u grupi Coins")

func test_neprijatelj_ink_je_u_grupi_enemies():
	var e = add_child_autofree(load("res://scenes/ink.tscn").instantiate())
	await get_tree().process_frame
	assert_true(e.is_in_group("enemies"), "ink pripada grupi enemies")

func test_pogodak_ink_neprijatelja_belezi_ubistvo():
	var e = add_child_autofree(load("res://scenes/ink.tscn").instantiate())
	await get_tree().process_frame
	e._on_hurtshape_area_entered(null)
	assert_true(e.isdead, "neprijatelj oznacen kao mrtav")
	assert_eq(GameManager.enemyKilled, 1, "enemyKilled uvecan")

func test_ivy_boss_nema_pocetno_5_zivota():
	var b = add_child_autofree(load("res://scenes/inkserpent.tscn").instantiate())
	await get_tree().process_frame
	assert_eq(b.hp, 5, "inkserpent pocinje sa 5 HP")
