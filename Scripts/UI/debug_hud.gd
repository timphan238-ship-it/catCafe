extends CanvasLayer
## Temporary debug overlay: shows the player's money and income in the top-left corner.

@onready var currency_label: Label = $CurrencyLabel


func _ready() -> void:
	Game.currency_changed.connect(_refresh)
	_refresh(Game.currency)


func _refresh(amount: float) -> void:
	currency_label.text = "Money  $%.2f   (+%.1f / sec)" % [amount, Game.income_per_second()]
