extends Control

@onready var container: VBoxContainer = $VBoxContainer
@onready var title_label: Label = $VBoxContainer/TitleLabel
@onready var amount_label: Label = $VBoxContainer/AmountLabel

func _ready() -> void:
	# 1. Жёстко задаем позицию из DataManager
	global_position = DataManager.CORRUPTION_UI_POSITION
	
	# 2. Убеждаемся, что Mouse Filter не мешает
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	# 3. Принудительно устанавливаем текст заголовка
	title_label.text = DataManager.CORRUPTION_TITLE
	
	# 4. Сброс якорей, чтобы контейнер не улетал
	container.set_anchors_preset(Control.PRESET_CENTER_TOP)
	
	# Ждем кадр для просчета размеров
	await get_tree().process_frame
	pivot_offset = size / 2
	
	# Подписки
	SignalManager.corruption_changed.connect(_on_corruption_changed)
	SignalManager.cap_updated.connect(_on_cap_updated)
	SignalManager.cap_reached.connect(_on_cap_reached)
	
	_update_display(GameState.corruption)

func _update_display(value: int) -> void:
	amount_label.text = "%d / %d" % [value, GameState.current_cap]

func _on_corruption_changed(total: int, _delta: int) -> void:
	_update_display(total)
	_animate_bump()
	if total < GameState.current_cap:
		amount_label.modulate = DataManager.COLOR_WHITE

func _on_cap_updated(_new_cap: int) -> void:
	_update_display(GameState.corruption)

func _on_cap_reached() -> void:
	amount_label.modulate = DataManager.COLOR_PRISON_RED
	_apply_jitter(3.0)

func _animate_bump() -> void:
	var tween = create_tween()
	amount_label.modulate = DataManager.COLOR_ETHER_GREEN
	tween.set_parallel(true)
	tween.tween_property(self, "scale", Vector2(1.1, 1.1), 0.05)
	tween.tween_property(amount_label, "modulate", DataManager.COLOR_WHITE, 0.2).set_delay(0.05)
	tween.set_parallel(false)
	tween.tween_property(self, "scale", Vector2.ONE, 0.1)

func _apply_jitter(intensity: float) -> void:
	var tw = create_tween()
	for i in 6:
		var offset = Vector2(randf_range(-intensity, intensity), randf_range(-intensity, intensity))
		tw.tween_property(self, "global_position", DataManager.CORRUPTION_UI_POSITION + offset, 0.04)
	tw.tween_property(self, "global_position", DataManager.CORRUPTION_UI_POSITION, 0.04)
