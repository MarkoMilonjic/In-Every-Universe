extends GutTest
## Jedinični testovi za igrača Zephyr: HP sistem, nepovredivost i smrt.

var z

func before_each():
	z = load("res://scenes/zephyr.tscn").instantiate()
	add_child_autofree(z)
	await get_tree().process_frame

func test_pocetni_hp_je_maksimalan():
	assert_eq(z.current_hp, 2, "MAX_HP = 2")
	assert_false(z.is_dead, "igrac je ziv")
	assert_false(z.is_invincible, "nije nepovrediv")

func test_jedan_udarac_smanjuje_hp_i_ukljucuje_nepovredivost():
	z.take_damage(1)
	assert_eq(z.current_hp, 1, "hp = 1")
	assert_true(z.is_invincible, "nepovrediv nakon udarca")
	assert_false(z.is_dead, "jos je ziv")

func test_udarac_tokom_nepovredivosti_se_ignorise():
	z.take_damage(1)
	z.take_damage(1)
	assert_eq(z.current_hp, 1, "drugi udarac ignorisan")

func test_drugi_udarac_nakon_nepovredivosti_ubija_igraca():
	z.take_damage(1)
	z.is_invincible = false
	z.take_damage(1)
	assert_eq(z.current_hp, 0, "hp = 0")
	assert_true(z.is_dead, "igrac je mrtav")

func test_udarac_sa_vecom_stetom_ubija_odmah():
	z.take_damage(2)
	assert_true(z.is_dead, "igrac je mrtav")

func test_mrtav_igrac_ne_prima_dalju_stetu():
	z.take_damage(2)
	var hp_posle_smrti: int = z.current_hp
	z.take_damage(1)
	assert_eq(z.current_hp, hp_posle_smrti, "hp se ne menja")

func test_reset_hp_vraca_zivot_i_stanje():
	z.take_damage(2)
	z.reset_hp()
	assert_eq(z.current_hp, 2, "hp vracen na 2")
	assert_false(z.is_dead, "igrac je ponovo ziv")
	assert_false(z.is_invincible, "nije nepovrediv")

func test_killzone_nanosi_stetu_igracu():
	var kz = autofree(load("res://scenes/killzone.tscn").instantiate())
	kz._on_body_entered(z)
	assert_eq(z.current_hp, 1, "killzone oduzima 1 HP")

func test_killzone_ignorise_telo_bez_take_damage():
	var kz = autofree(load("res://scenes/killzone.tscn").instantiate())
	var telo = autofree(Node2D.new())
	kz._on_body_entered(telo)
	assert_eq(z.current_hp, 2, "igrac nepromenjen")
