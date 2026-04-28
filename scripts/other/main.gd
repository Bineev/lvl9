extends Node2D

# Ссылка на сцену сгустка (убедись, что путь верный)
const CLUSTER_SCENE = preload("res://scenes/insanity_cluster.tscn")

func _ready() -> void:
	print("--- ЭФИР БЕЗУМИЯ: СИСТЕМА ЗАПУЩЕНА ---")
	
	# Запускаем цикл появления сгустков
	_schedule_next_spawn()

## Логика планирования появления
func _schedule_next_spawn() -> void:
	# Берем рандомный интервал из DataManager [15, 30]
	var wait_time = randf_range(
		DataManager.INSANITY_SPAWN_INTERVAL[0], 
		DataManager.INSANITY_SPAWN_INTERVAL[1]
	)
	
	# Создаем одноразовый таймер
	get_tree().create_timer(wait_time).timeout.connect(_spawn_insanity_cluster)

## Создание объекта на экране
func _spawn_insanity_cluster() -> void:
	var cluster = CLUSTER_SCENE.instantiate()
	var spawn_pos = Vector2.ZERO
	var is_valid_pos = false
	
	# Область 1024x1024 (от 448 до 1472 по X, от 28 до 1052 по Y)
	# Мёртвая зона (центр): 
	# X: от 800 до 1120 (центр передатчика и шкала)
	# Y: везде, где глаз и эмиттер перекрывают обзор
	
	while not is_valid_pos:
		# Рандомная точка во всей зоне 1024x1024
		var tx = randf_range(448 + 100, 1472 - 100)
		var ty = randf_range(28 + 100, 1052 - 100)
		spawn_pos = Vector2(tx, ty)
		
		# ПРОВЕРКА: Не попадает ли точка в центральный "столб"?
		# Ширина столба примерно 400 пикселей (от 760 до 1160)
		var in_horizontal_center = (tx > 760 and tx < 1160)
		
		# Если точка ВНЕ этого центрального столба — она валидна
		if not in_horizontal_center:
			is_valid_pos = true
			
	add_child(cluster)
	cluster.global_position = spawn_pos
	
	_schedule_next_spawn()


func _input(event: InputEvent) -> void:
	if OS.is_debug_build() and event.is_action_pressed("ui_focus_next"): # Tab
		_spawn_insanity_cluster()
	elif Input.is_key_pressed(KEY_3):
		# Проверяем, есть ли он в базе
		var data = DataManager.get_upgrade_resource(DataManager.Upgrade.OBSERVER)
		if data:
			print("Покупаем: ", data.display_name)
			SignalManager.upgrade_purchased.emit(DataManager.Upgrade.OBSERVER)
