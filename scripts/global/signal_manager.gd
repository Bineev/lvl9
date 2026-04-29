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
signal letter_dropped(node)
signal passive_tick_dispatched(upgrade_id: DataManager.Upgrade)
# SignalManager.gd
signal request_word_check()
signal word_completed(index: int) 
# SignalManager.gd
signal global_stats_changed() # Универсальный сигнал для обновления UI магазина
signal letter_collected(char: String, letter_instance: Node) # Передаем саму букву
signal letter_accepted() # Манускрипт подтверждает успех
signal letter_rejected() # Манускрипт подтверждает ошибку
