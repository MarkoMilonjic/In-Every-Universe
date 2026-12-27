extends Control
@onready var coin_count_label: Label = $CoinCountLabel

func _ready() -> void:
	GameManager.coin_added.connect(_update_label)
	_update_label(GameManager.coin)

func _update_label(amount: int) -> void:
	coin_count_label.text = ": " + str(amount)
