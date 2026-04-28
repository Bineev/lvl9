extends Node2D

const TABLE_ASSET_SCENE = preload("res://scenes/table_asset.tscn")
const TRANSMITTER_SCENE = preload("res://scenes/transmitter.tscn")

func _ready():
	y_sort_enabled = true
	SignalManager.spawn_asset.connect(_on_spawn_asset)
	_initialize_world()

func _initialize_world():
	# Спавним передатчик в координатах относительно центра 1024x1024
	var transmitter = TRANSMITTER_SCENE.instantiate()
	add_child(transmitter)
	# Координаты берем из DataManager
	transmitter.position = DataManager.TRANSMITTER_POSITION - get_parent().position

func _on_spawn_asset(data: UpgradeData):
	if DataManager.ASSET_POSITIONS.has(data.id):
		var asset = TABLE_ASSET_SCENE.instantiate()
		add_child(asset)
		# Корректируем позицию относительно вложенности в GameViewport
		asset.position = DataManager.ASSET_POSITIONS[data.id] - get_parent().position
		asset.setup(data)
