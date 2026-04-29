extends Button

var is_active_click: bool = false # Флаг, что именно по этой букве кликнули

func _ready():
	# Подключаем сигналы один раз
	SignalManager.letter_accepted.connect(_on_accepted)
	SignalManager.letter_rejected.connect(_on_rejected)
	# УБИРАЕМ отсюда _start_floating(), он будет только в setup

func setup(letter: String):
	text = letter
	top_level = true 
	_start_floating() # Теперь вызывается один раз

func _pressed():
	is_active_click = true # Помечаем, что мы ждем вердикт
	SignalManager.letter_collected.emit(text, self)

func _on_accepted():
	if is_active_click:
		_play_success_fx()

func _on_rejected():
	if is_active_click:
		is_active_click = false # Сбрасываем флаг, чтобы не "взрываться" повторно
		_play_error_fx()

func _play_success_fx():
	disabled = true
	var tw = create_tween()
	tw.tween_property(self, "scale", Vector2.ZERO, 0.15)
	tw.tween_callback(queue_free)

func _play_error_fx():
	disabled = true
	var tw = create_tween().set_parallel(true)
	tw.tween_property(self, "modulate", DataManager.COLOR_PRISON_RED, 0.1)
	tw.tween_property(self, "scale", Vector2(1.5, 1.5), 0.2)
	tw.tween_property(self, "modulate:a", 0.0, 0.2)
	tw.chain().tween_callback(queue_free)

func _start_floating():
	var tw = create_tween().set_parallel(true)
	tw.tween_property(self, "global_position:y", global_position.y - 250, 7.0)
	tw.tween_property(self, "modulate:a", 0.0, 5.0).set_delay(2.0)
	tw.chain().tween_callback(queue_free)
