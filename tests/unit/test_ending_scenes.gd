extends GutTest
## Svaki cvor na koji se skripta zavrsne scene poziva sa $Ime mora postojati u odgovarajucoj sceni.

func _nedostajuci_cvorovi(slovo: String) -> Array:
	var scena = autofree(load("res://scenes/ending%s.tscn" % slovo).instantiate())
	var kod := FileAccess.get_file_as_string("res://scripts/ending%s.gd" % slovo)
	var rx := RegEx.new()
	rx.compile("\\$(\\w+)")
	var nedostaju: Array = []
	for m in rx.search_all(kod):
		var ime: String = m.get_string(1)
		if scena.get_node_or_null(ime) == null:
			nedostaju.append(ime)
	return nedostaju

func test_endingA_skripta_koristi_samo_postojece_cvorove():
	assert_eq(_nedostajuci_cvorovi("A"), [], "nedostajuci cvorovi u endingA")

func test_endingB_skripta_koristi_samo_postojece_cvorove():
	assert_eq(_nedostajuci_cvorovi("B"), [], "nedostajuci cvorovi u endingB")

func test_endingC_skripta_koristi_samo_postojece_cvorove():
	assert_eq(_nedostajuci_cvorovi("C"), [], "nedostajuci cvorovi u endingC")

func test_endingD_skripta_koristi_samo_postojece_cvorove():
	assert_eq(_nedostajuci_cvorovi("D"), [], "nedostajuci cvorovi u endingD")
