extends TextureButton

var anchor_pos: Vector2

func _ready() -> void:
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	
	# Ждем кадр, чтобы кнопка точно знала свой размер (size)
	await get_tree().process_frame
	
	# Рассчитываем "Мертвую точку" (Верхний левый угол)
	# чтобы ЦЕНТР кнопки был в твоем TRANSMITTER_POSITION
	anchor_pos = DataManager.TRANSMITTER_POSITION - (size / 2.0)
	
	# Устанавливаем и фиксируем
	global_position = anchor_pos
	
	pressed.connect(_on_pressed)


func _on_pressed() -> void:
	GameState.process_click()
	_play_jitter()

func _play_jitter() -> void:
	# Убиваем старый твин сразу, чтобы избежать наложения векторов
	var tw = create_tween()
	
	# Тряска строго относительно зафиксированного anchor_pos
	for i in 5:
		var offset = Vector2(randf_range(-5, 5), randf_range(-5, 5))
		tw.tween_property(self, "global_position", anchor_pos + offset, 0.02)
	
	# ЖЕСТКИЙ возврат в "мертвую" точку
	tw.tween_property(self, "global_position", anchor_pos, 0.02)
