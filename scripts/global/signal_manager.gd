extends Node

# Ресурсы
signal corruption_changed(total: int, delta: int)
signal insanity_changed(percent: float)
# Сигнал для обновления лимита порчи в UI
signal cap_updated(new_cap: int)
# Апгрейды
signal upgrade_purchased(upgrade_id: DataManager.Upgrade)
signal spawn_asset(data: UpgradeData) # Передаем весь ресурс для визуала

# Состояние
signal cap_reached()
signal event_ready(type: String)

signal store_updated()
