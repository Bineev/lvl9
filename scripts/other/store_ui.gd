extends Control

# Ссылки на HBox внутри групп
@onready var click_list = $CategoryStack/ClickGroup/List
@onready var passive_list = $CategoryStack/PassiveGroup/List
@onready var cap_list =$CategoryStack/CapGroup/List

const ITEM_SCENE = preload("res://scenes/store_item.tscn")

func _ready():
	# Жесткая фиксация в правой части
	global_position = Vector2(1472, 0)
	SignalManager.store_updated.connect(_populate_store)
	_populate_store()

func _populate_store():
	# Очистка старых кнопок
	for list in [click_list, passive_list, cap_list]:
		for child in list.get_children(): child.queue_free()

	# Итерируемся только по ОТКРЫТЫМ ID
	for upgrade_id in GameState.available_in_store:
		# Достаем полные данные из "энциклопедии" DataManager
		var data = DataManager.get_upgrade_resource(upgrade_id)
		if not data: continue
		
		var item = ITEM_SCENE.instantiate()
		
		# Распределяем по полкам как раньше
		if DataManager.UpgradeType.LIMIT in data.capabilities:
			cap_list.add_child(item)
		elif DataManager.UpgradeType.PASSIVE in data.capabilities:
			passive_list.add_child(item)
		else:
			click_list.add_child(item)
			
		item.setup(data)
