extends Node

# Текущие показатели ресурсов
var corruption: int = 0
var insanity: float = 0.0

# Динамические параметры (инициализируются базовыми значениями из DataManager)
var current_cap: int = DataManager.INITIAL_CORRUPTION_CAP
var current_passive_interval: float = DataManager.BASE_PASSIVE_INTERVAL

# Списки активных апгрейдов
var click_modifiers: Array[UpgradeData] = []
var passive_modifiers: Array[UpgradeData] = []
# Список ID апгрейдов, которые СЕЙЧАС видны в магазине
var available_in_store: Array[DataManager.Upgrade] = []
# Словарь уровней: { UpgradeID : Текущий_Тир }
var upgrade_levels: Dictionary = {}

# Основной таймер пассивного получения ресурсов
var passive_timer: Timer = Timer.new()

func _ready():
	# 1. Создаем экземпляр класса Timer прямо здесь
	passive_timer = Timer.new()
	# 1. Сначала добавляем в дерево
	if not passive_timer.get_parent():
		add_child(passive_timer)
	# 3. Настраиваем "жестко"
	passive_timer.wait_time = DataManager.BASE_PASSIVE_INTERVAL
	passive_timer.one_shot = false
	# 2. Подключаем сигнал (только один раз)
	if not passive_timer.timeout.is_connected(_on_passive_tick):
		passive_timer.timeout.connect(_on_passive_tick)
	# 5. Запускаем
	passive_timer.start()
	# 3. Настраиваем и ПРИНУДИТЕЛЬНО запускаем
	current_passive_interval = DataManager.BASE_PASSIVE_INTERVAL
	_update_timer_settings()
	
	# Подписываемся на глобальную шину событий
	SignalManager.upgrade_purchased.connect(_on_upgrade_purchased)
	
	# Запуск таймера
	unlock_upgrade(DataManager.Upgrade.TURTLE)
	unlock_upgrade(DataManager.Upgrade.OBSERVER)

## Логика покупки / повышения уровня апгрейда
func _on_upgrade_purchased(upgrade_id: DataManager.Upgrade):
	var data = DataManager.get_upgrade_resource(upgrade_id)
	if not data: return

	# Рассчитываем цену перед покупкой
	var price = int(data.base_price * pow(DataManager.UPGRADE_PRICE_MULTIPLIER, upgrade_levels.get(upgrade_id, 0)))
	
	# Сама логика покупки
	if not upgrade_levels.has(upgrade_id):
		upgrade_levels[upgrade_id] = 1
		if DataManager.UpgradeType.CLICK in data.capabilities: click_modifiers.append(data)
		if DataManager.UpgradeType.PASSIVE in data.capabilities: passive_modifiers.append(data)
		SignalManager.spawn_asset.emit(data)
	else:
		upgrade_levels[upgrade_id] += 1

	_apply_level_up_effects(data)
	
	# ВАЖНО: Обновляем UI после вычета денег
	# Передаем текущую порчу и 0 в дельту, чтобы сработал сигнал обновления
	SignalManager.corruption_changed.emit(corruption, 0)

## Внутренние эффекты при покупке (Лимит и Скорость)
func _apply_level_up_effects(data: UpgradeData):
	# 1. Лимит (LIMIT)
	if DataManager.UpgradeType.LIMIT in data.capabilities:
		current_cap += data.add_cap
		SignalManager.cap_updated.emit(current_cap)
	
	# 2. Ускорение времени (TIME_REDUCTION)
	if DataManager.UpgradeType.TIME_REDUCTION in data.capabilities:
		current_passive_interval = max(
			DataManager.MIN_PASSIVE_INTERVAL, 
			current_passive_interval - data.time_reduction
		)
		_update_timer_settings()

## Универсальная формула расчета силы апгрейда по уровням
func _calculate_current_power(base: float, step: float, level: int) -> float:
	if level <= 0: return 0.0
	# Если шаг (step) равен 0, используем базовое значение как шаг
	var actual_step = step if step > 0 else base
	# Формула: База + Шаг за каждый уровень после первого
	return base + (actual_step * (level - 1))

## Логика Клика (вызывается из Transmitter.gd)
func process_click():
	var c_delta = float(DataManager.BASE_CLICK_CORRUPTION)
	var i_delta = DataManager.BASE_CLICK_INSANITY
	
	for data in click_modifiers:
		var lvl = upgrade_levels.get(data.id, 0)
		var power_c = _calculate_current_power(data.base_add_corr, data.step_add_corr, lvl)
		var power_i = _calculate_current_power(data.base_add_ins, data.step_add_ins, lvl)
		
		c_delta = (c_delta + power_c) * data.mult_corr
		i_delta = (i_delta + power_i) * data.mult_ins
			
	_apply_resources(int(c_delta), i_delta)

## Логика Тика Пассивного дохода
func _on_passive_tick():
	var c_delta = 0.0
	var i_delta = 0.0
	
	for data in passive_modifiers:
		# Получаем уровень (если только купили, он должен быть 1)
		var lvl = upgrade_levels.get(data.id, 0)
		if lvl > 0:
			var power_c = _calculate_current_power(data.base_add_corr, data.step_add_corr, lvl)
			var power_i = _calculate_current_power(data.base_add_ins, data.step_add_ins, lvl)
			
			# Накапливаем изменения
			c_delta += power_c * data.mult_corr
			i_delta += power_i * data.mult_ins
	
	if c_delta > 0 or i_delta > 0:
		_apply_resources(int(c_delta), i_delta)

## Финальное применение и отправка сигналов
func _apply_resources(c_delta: int, i_delta: float):
	if corruption + c_delta >= current_cap:
		corruption = current_cap
		SignalManager.cap_reached.emit()
	else:
		corruption += c_delta
	
	insanity = clamp(insanity + i_delta, 0.0, 100.0)
	
	SignalManager.corruption_changed.emit(corruption, c_delta)
	SignalManager.insanity_changed.emit(insanity)
	
	if insanity >= 100.0:
		SignalManager.event_ready.emit("choice_available")

func add_insanity(amount: float):
	insanity = clamp(insanity + amount, 0.0, 100.0)
	SignalManager.insanity_changed.emit(insanity)
	if insanity >= 100.0:
		SignalManager.event_ready.emit("choice_available")

func _update_timer_settings():
	var interval = max(DataManager.MIN_PASSIVE_INTERVAL, current_passive_interval)
	passive_timer.wait_time = interval
	passive_timer.one_shot = false # Убедись, что он циклический
	passive_timer.autostart = true
	
	if passive_timer.is_stopped():
		passive_timer.start()
	
	print("DEBUG: Таймер настроен на интервал: ", interval)

## Метод для открытия новых товаров (вызывай его после ивентов)
func unlock_upgrade(id: DataManager.Upgrade):
	if id not in available_in_store:
		available_in_store.append(id)
		# Оповещаем магазин, что нужно перерисовать список
		SignalManager.store_updated.emit()
