extends Button

var upgrade_data: UpgradeData

@onready var name_label: Label = $VBoxContainer/MarginContainer/Content/NameLabel
@onready var tier_label: Label = $VBoxContainer/MarginContainer/Content/TierLabel
@onready var price_label: Label = $VBoxContainer/MarginContainer/Content/PriceLabel

func setup(data: UpgradeData):
	upgrade_data = data
	_update_ui()

func _process(_delta):
	var price = _get_current_price()
	var level = GameState.upgrade_levels.get(upgrade_data.id, 0)
	
	# Блокировка если нет денег или макс уровень
	disabled = (GameState.corruption < price) or (level >= upgrade_data.max_tiers)
	modulate.a = 1.0 if not disabled else 0.4

func _get_current_price() -> int:
	var level = GameState.upgrade_levels.get(upgrade_data.id, 0)
	return int(upgrade_data.base_price * pow(DataManager.UPGRADE_PRICE_MULTIPLIER, level))

func _pressed():
	var price = _get_current_price()
	if GameState.corruption >= price:
		GameState.corruption -= price
		SignalManager.upgrade_purchased.emit(upgrade_data.id)
		_update_ui()

func _update_ui():
	var level = GameState.upgrade_levels.get(upgrade_data.id, 0)
	var price = _get_current_price()
	
	name_label.text = upgrade_data.display_name
	tier_label.text = "[ %d / %d ]" % [level, upgrade_data.max_tiers]
	
	if level >= upgrade_data.max_tiers:
		price_label.text = "MAX"
		price_label.modulate = DataManager.COLOR_PRISON_RED
	else:
		price_label.text = str(price)
		price_label.modulate = DataManager.COLOR_ETHER_GREEN
