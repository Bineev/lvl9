extends Sprite2D
class_name TableAsset

var data: UpgradeData
var time_passed: float = 0.0
var is_jittering: bool = false

func _ready():
	# Подключаем проверку тика (добавь это в существующий _ready)
	SignalManager.passive_tick_dispatched.connect(_on_passive_tick_received)


func _on_passive_tick_received(id: DataManager.Upgrade):
	if id == data.id:
		_spawn_letter()

func _spawn_letter():
	var letter_scene = preload("res://scenes/eldritch_whisper.tscn")
	var letter = letter_scene.instantiate()
	
	var ui_layer = get_tree().current_scene.get_node("UILayer")
	ui_layer.add_child(letter)
	
	# 1. ЛОГИКА ВЫБОРА БУКВЫ
	var final_char = ""
	# 60% шанс выкинуть букву из манускрипта
	if randf() < 0.6 and DataManager.manuscript_words.size() > 0:
		# Выбираем случайное слово из списка слов манускрипта
		var random_word = DataManager.manuscript_words.pick_random()
		# Выбираем случайную букву из этого слова
		var random_idx = randi() % random_word.length()
		final_char = random_word[random_idx]
	else:
		# 40% шанс на случайный "мусор" из алфавита
		var random_idx = randi() % DataManager.ETHER_ALPHABET.length()
		final_char = DataManager.ETHER_ALPHABET[random_idx]
	
	var screen_pos = get_global_transform_with_canvas().get_origin()
	
	# Теперь буква — это UI элемент, её global_position — это пиксели экрана
	letter.global_position = screen_pos + Vector2(0, -60)
	letter.setup(final_char)
	
	# 3. ИНИЦИАЛИЗАЦИЯ
	letter.setup(final_char)



## Инициализация ассета данными из ресурса .tres
func setup(upgrade_resource: UpgradeData) -> void:
	data = upgrade_resource
	texture = data.sprite
	
	# Используем размер "как есть" из Photoshop
	scale = Vector2.ONE
	
	# Центрируем спрайт, чтобы анимации шли от центра
	centered = true
	
	# Включаем Y-Sort для правильного перекрытия объектов
	y_sort_enabled = true
	
	# Если выбран JITTER, запускаем цикл редких "нервных тиков"
	if data.idle_anim == DataManager.IdleAnimation.JITTER:
		_start_jitter_timer()

## Цикл редких вспышек дрожания (чтобы не было назойливо)
func _start_jitter_timer() -> void:
	# Ждем в покое от 4 до 12 секунд
	await get_tree().create_timer(randf_range(4.0, 12.0)).timeout
	
	# Резко дрожим меньше секунды
	is_jittering = true
	await get_tree().create_timer(randf_range(0.3, 0.6)).timeout
	is_jittering = false
	
	# Сброс смещения и повтор цикла
	offset = Vector2.ZERO
	_start_jitter_timer()

func _process(delta: float) -> void:
	if not data:
		return
	
	time_passed += delta * data.anim_speed
	
	match data.idle_anim:
		DataManager.IdleAnimation.JITTER:
			# Дрожим только во время активной фазы или при критическом безумии
			if is_jittering or GameState.insanity > 95.0:
				var force = 1.0 if GameState.insanity < 95.0 else 2.5
				offset = Vector2(randf_range(-force, force), randf_range(-force, force))
			else:
				offset = Vector2.ZERO
			
		DataManager.IdleAnimation.BOUNCE:
			# Медленное и редкое покачивание (амплитуда 4px)
			offset.y = sin(time_passed * 1.5) * 4.0
			
		DataManager.IdleAnimation.PULSE:
			# Едва заметное "дыхание" (изменение масштаба на 2%)
			var s = 1.0 + sin(time_passed * 1.2) * 0.02
			scale = Vector2(s, s)
			
		DataManager.IdleAnimation.FLOATING:
			# Плавная левитация (для мистических предметов)
			offset.y = sin(time_passed * 0.8) * 12.0
