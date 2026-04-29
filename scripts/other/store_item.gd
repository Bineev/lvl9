extends Button

var upgrade_data: UpgradeData

@onready var name_label: Label = $VBoxContainer/MarginContainer/Content/NameLabel
@onready var tier_label: Label = $VBoxContainer/MarginContainer/Content/TierLabel
@onready var desc_label: Label = $VBoxContainer/MarginContainer/Content/DescLabel
@onready var price_label: Label = $VBoxContainer/MarginContainer/Content/PriceLabel

func _ready():
	# Подключаем сигналы для визуального отклика
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	SignalManager.global_stats_changed.connect(_update_ui)

func setup(data: UpgradeData):
	upgrade_data = data
	_update_ui()

func _process(_delta):
	# Если данных ещё нет — выходим из функции, чтобы не вызвать ошибку
	if upgrade_data == null: 
		return
	
	var price = _get_current_price()
	var level = GameState.upgrade_levels.get(upgrade_data.id, 0)
	
	var can_afford = GameState.corruption >= price
	var not_maxed = level < upgrade_data.max_tiers
	
	# Состояние кнопки
	disabled = not (can_afford and not_maxed)
	
	# Управляем цветом текста в реальном времени (для Disabled состояния)
	_handle_text_colors(disabled, not_maxed)

func _get_current_price() -> int:
	if upgrade_data == null: return 0 # Защита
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
	desc_label.text = _generate_dynamic_description()
	tier_label.text = "[ %d / %d ]" % [level, upgrade_data.max_tiers]
	price_label.text = str(price) if level < upgrade_data.max_tiers else "MAX"

func _handle_text_colors(is_disabled: bool, not_maxed: bool):
	if not not_maxed: # --- МАКСИМАЛЬНЫЙ УРОВЕНЬ ---
		name_label.modulate = DataManager.COLOR_UI_DIM
		desc_label.modulate = DataManager.COLOR_UI_DIM
		tier_label.modulate = DataManager.COLOR_UI_DIM
		
		price_label.text = "MAX"
		price_label.modulate = DataManager.COLOR_PRISON_RED
		
	elif is_disabled: # --- НЕДОСТАТОЧНО СРЕДСТВ ---
		# Красим всё в серый, кроме цены (она будет тускло-красной)
		name_label.modulate = DataManager.COLOR_UI_DIM
		desc_label.modulate = DataManager.COLOR_UI_DIM
		tier_label.modulate = DataManager.COLOR_UI_DIM
		
		price_label.modulate = DataManager.COLOR_UI_DISABLED_TXT
		
	else: # --- ДОСТУПНО ДЛЯ ПОКУПКИ ---
		name_label.modulate = DataManager.COLOR_WHITE
		desc_label.modulate = DataManager.COLOR_WHITE
		tier_label.modulate = DataManager.COLOR_UI_DIM # Тир всегда лучше оставлять чуть тусклее
		
		price_label.modulate = DataManager.COLOR_ETHER_GREEN


func _generate_dynamic_description() -> String:
	var level = GameState.upgrade_levels.get(upgrade_data.id, 0)
	
	if level >= upgrade_data.max_tiers:
		return "МАКСИМАЛЬНЫЙ УРОВЕНЬ"

	var lines = []
	var wait = GameState.current_passive_interval
	
	# Считаем итоговую мощность для СЛЕДУЮЩЕГО уровня (level + 1)
	# Это то число, которое станет актуальным ПОСЛЕ нажатия кнопки
	var power_after_purchase = GameState.calculate_current_power(
		upgrade_data.base_add_corr, 
		upgrade_data.step_add_corr, 
		level + 1
	)
	
	# Формируем строки с абсолютными значениями
	if DataManager.UpgradeType.PASSIVE in upgrade_data.capabilities:
		# Показываем: "Итоговое_значение в Текущий_интервал"
		lines.append("%d ПОРЧИ в %.1fс" % [int(power_after_purchase), wait])
		
	if DataManager.UpgradeType.CLICK in upgrade_data.capabilities:
		# Показываем: "Итоговое_значение за клик"
		# Добавляем базовый клик игрока (1), чтобы число было честным
		var total_click = DataManager.BASE_CLICK_CORRUPTION + int(power_after_purchase)
		lines.append("%d ЗА КЛИК" % total_click)
		
	if DataManager.UpgradeType.LIMIT in upgrade_data.capabilities:
		# Для лимита показываем, какой станет ОБЩАЯ вместимость
		var next_total_cap = GameState.current_cap + upgrade_data.add_cap
		lines.append("%d ВМЕСТИМОСТЬ" % next_total_cap)
		
	return "\n".join(lines)



# --- АНИМАЦИЯ СТИЛЯ ---

func _on_mouse_entered():
	if disabled: return
	name_label.modulate = DataManager.COLOR_ETHER_GREEN
	
	var style = get_theme_stylebox("hover").duplicate()
	add_theme_stylebox_override("hover", style)
	
	var tw = create_tween().set_parallel(true)
	# Анимируем цвет рамки (это работает)
	tw.tween_property(style, "border_color", DataManager.COLOR_UI_HOVER_BORDER, 0.1)
	
	# Анимируем ширину каждой стороны отдельно (именно так это работает в Godot 4)
	tw.tween_property(style, "border_width_left", 4, 0.1)
	tw.tween_property(style, "border_width_top", 4, 0.1)
	tw.tween_property(style, "border_width_right", 4, 0.1)
	tw.tween_property(style, "border_width_bottom", 4, 0.1)

func _on_mouse_exited():
	if disabled: return
	name_label.modulate = DataManager.COLOR_WHITE
	# Сброс произойдет автоматически при смене состояния на Normal
