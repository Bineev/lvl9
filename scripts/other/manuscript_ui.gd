# ManuscriptUI.gd
extends Control

# Добавляем индекс текущего активного слова
var current_word_index: int = 0
const SLOT_SCENE = preload("res://scenes/manuscript_slot.tscn")
@onready var rows_container: VBoxContainer = $PanelContainer/MarginContainer/RowsStack

func _ready():
	# Скрываем манускрипт на старте
	modulate.a = 0.0
	# Игнорируем попадания мыши, пока не активен
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	# Подписываемся на появление ассетов (генераторов)
	SignalManager.spawn_asset.connect(_on_generator_spawned)
	# 1. ГЛАВНОЕ: Этот узел теперь игнорирует позицию HUD, UILayer и всего остального.
	# Он отрисовывается в координатах экрана (0,0).
	top_level = true 
	
	# 2. Сбрасываем якоря, чтобы они не тянули узел в стороны
	anchors_preset = PRESET_TOP_LEFT
	
	# 3. Тупо задаем глобальные экранные координаты
	# x=20 (от левого края монитора), y=600 (внизу)
	global_position = Vector2(50, 400)
	
	# 4. Устанавливаем размер вручную, чтобы он не схлопнулся
	size = Vector2(400, 300)
	
	_setup_manuscript()
	# Подписываемся на проверку
	SignalManager.request_word_check.connect(check_word_complete)
	SignalManager.letter_collected.connect(_on_letter_collected)
	# Подписываемся на сигнал глобального ивента
	SignalManager.event_ready.connect(_on_event_ready)


func _setup_manuscript():
	# Очистка
	for child in rows_container.get_children():
		child.queue_free()
	
	# Используем динамический массив из DataManager
	for word in DataManager.manuscript_words:
		var h_box = HBoxContainer.new()
		h_box.alignment = BoxContainer.ALIGNMENT_BEGIN
		h_box.add_theme_constant_override("separation", 4)
		rows_container.add_child(h_box)
		
		for character in word:
			var slot = SLOT_SCENE.instantiate()
			h_box.add_child(slot)
			slot.setup(character)

func check_word_complete():
	# Теперь current_word_index существует и мы можем получить нужный ряд
	var rows = rows_container.get_children()
	if current_word_index >= rows.size(): return
	
	var current_word_row = rows[current_word_index]
	var all_filled = true
	
	for slot in current_word_row.get_children():
		if not slot.is_filled:
			all_filled = false
			break
	
	if all_filled:
		_on_word_completed()

func _on_word_completed():
	# Награда за сбор слова остается
	GameState.corruption += 1
	SignalManager.corruption_changed.emit(GameState.corruption, 1)
	
	# Эффект торжества для собранного слова
	var current_row = rows_container.get_child(current_word_index)
	var tw = create_tween()
	tw.tween_property(current_row, "modulate", Color.WHITE, 0.1)
	tw.tween_property(current_row, "modulate", Color(1.5, 1.5, 1.5), 0.1) # Свечение
	tw.tween_property(current_row, "modulate", Color.WHITE, 0.2)
	
	print("СЛОВО РАСШИФРОВАННО. ОЖИДАЙТЕ ПРИХОДА БЕЗУМИЯ.")
	# Больше никакой автоматической разблокировки!

func unlock_word(index: int):
	current_word_index = index # Запоминаем, какое слово сейчас в работе
	var rows = rows_container.get_children()
	if index < rows.size():
		for slot in rows[index].get_children():
			slot.reveal()


func _on_event_ready(type: String):
	if type == "choice_available": # Это наше 100% безумие
		var next_index = current_word_index + 1
		if next_index < rows_container.get_child_count():
			unlock_word(next_index)
			print("БЕЗУМИЕ ОТКРЫЛО НОВУЮ СТРОКУ ШИФРА")


func _on_generator_spawned(data: UpgradeData):
	# Проверяем, является ли купленный апгрейд пассивным
	if DataManager.UpgradeType.PASSIVE in data.capabilities:
		# Если манускрипт еще скрыт — проявляем его
		if modulate.a < 1.0:
			_activate_manuscript()

func _activate_manuscript():
	var tw = create_tween()
	# Эффект плавного проявления из тьмы
	tw.tween_property(self, "modulate:a", 1.0, 1.5)
	
	# Включаем взаимодействие
	mouse_filter = Control.MOUSE_FILTER_PASS
	# Разблокируем первое слово
	unlock_word(0)
	
	# Можно добавить звук "шелеста пергамента"
	print("МАНИФЕСТАЦИЯ МАНУСКРИПТА")


func is_letter_needed(char: String) -> bool:
	# Если мы уже всё собрали — буквы не нужны
	if current_word_index >= rows_container.get_child_count():
		return false
		
	var row = rows_container.get_child(current_word_index)
	for slot in row.get_children():
		# Если буква совпадает и слот ещё красный (не заполнен)
		if slot.target_char == char and not slot.is_filled:
			return true
	return false


# ManuscriptUI.gd

# ManuscriptUI.gd

func _on_letter_collected(char: String, letter_node: Node):
	if modulate.a < 0.1 or current_word_index >= rows_container.get_child_count():
		return

	var current_row = rows_container.get_child(current_word_index)
	var letter_was_useful = false
	
	for slot in current_row.get_children():
		if slot.target_char == char and not slot.is_filled:
			slot._fill_slot()
			letter_was_useful = true
			# ГОВОРИМ БУКВЕ: "ТЫ МОЛОДЕЦ"
			SignalManager.letter_accepted.emit()
			break
	
	if not letter_was_useful:
		# ГОВОРИМ БУКВЕ: "ОШИБКА"
		SignalManager.letter_rejected.emit()
		_trigger_misclick_penalty()


func _trigger_misclick_penalty():
	# Вызываем визуальный глитч и вычет ресурсов в GameState
	GameState.apply_misclick_penalty()
	# Добавим маленькую красную вспышку самому манускрипту для фидбека
	var tw = create_tween()
	tw.tween_property(self, "modulate", DataManager.COLOR_PRISON_RED, 0.1)
	tw.tween_property(self, "modulate", Color.WHITE, 0.1)
