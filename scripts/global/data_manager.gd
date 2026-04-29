extends Node

# --- ЕНАМЫ И КОНСТАНТЫ (Статика) ---
enum UpgradeType { CLICK, PASSIVE, LIMIT, TIME_REDUCTION }
enum Upgrade { TURTLE, OBSERVER, SAC, WOLF_DOLL }
enum IdleAnimation { NONE, JITTER, BOUNCE, PULSE, FLOATING }

@export var ui_font: Font = preload("res://styles/KellySlab-Regular.ttf")

const BASE_CLICK_CORRUPTION = 1
const BASE_CLICK_INSANITY = 0.0
const INITIAL_CORRUPTION_CAP = 150
const BASE_PASSIVE_INTERVAL = 5.0
const MIN_PASSIVE_INTERVAL = 0.1 # Минимально допустимая задержка тика
# Центр игровой области 1024x1024
const VIEWPORT_CENTER = Vector2(960, 540)
const GAME_AREA_SIZE = 1024

# Координаты внутри области 1024x1024
const ASSET_POSITIONS = {
	Upgrade.TURTLE: VIEWPORT_CENTER + Vector2(-150, 200),  # Слева от центра
	Upgrade.OBSERVER: VIEWPORT_CENTER + Vector2(-350, 300),# В углу области
	Upgrade.SAC: VIEWPORT_CENTER + Vector2(400, -350),     # Вверху справа области
	Upgrade.WOLF_DOLL: VIEWPORT_CENTER + Vector2(300, 250) # Справа снизу области
}
# Твоя проверенная точка:
const TRANSMITTER_POSITION = VIEWPORT_CENTER + Vector2(0, 90) 
const TRANSMITTER_RELATIVE_POS = Vector2(512, 650) # Центр по X, чуть ниже центра по Y
const EYE_UI_POSITION = Vector2(960, 460) # Око выносим чуть выше игровой зоны или в самый верх

const CORRUPTION_TITLE = "ПОРЧА" # Или "ECHO SIGNAL" для лора

# --- ЦВЕТОВАЯ ПАЛИТРА (Расширенная) ---
const COLOR_WHITE = Color("#ffffff")
const COLOR_BLACK = Color("#000000")
const COLOR_ETHER_GREEN = Color("#39ff14")
const COLOR_PRISON_RED = Color("#8b0000")
const COLOR_UI_DIM = Color("#7f7f7f")      # Серый для второстепенного текста

# Цвета состояний кнопок магазина
const COLOR_UI_HOVER_BORDER = Color("#39ff14") # Зеленая рамка при наведении
# Вариант Б: Грязный оранжево-коричневый (хорошо контрастирует с черным)
const COLOR_UI_DISABLED_TXT = Color("#a64d1d") 
const COLOR_UI_NORMAL_BORDER = Color("#cccccc")# Светло-серая рамка в покое
# Можно добавить отдельный цвет для заголовка, чуть тусклее
#const CORRUPTION_UI_POSITION = Vector2(960, 950) # Внизу по центру
const CORRUPTION_UI_POSITION = Vector2(900, 50) 

const UPGRADE_PRICE_MULTIPLIER = 1.2 # Коэффициент роста цены (1.5 ^ уровень)
const DEFAULT_MAX_TIERS = 10         # Максимальный уровень прокачки по умолчанию
const BASE_UPGRADE_PRICE = 50        # Стартовая цена, если не указана в ресурсе

# DataManager.gd
const INSANITY_SPAWN_INTERVAL = [15.0, 30.0] # Рандом от 15 до 30 сек
#const INSANITY_SPAWN_INTERVAL = [1, 2] # Рандом от 15 до 30 сек
const INSANITY_CLUSTER_LIFETIME = 5.0        # Исчезает через 5 сек
const INSANITY_CLUSTER_VALUE = 10.0          # +10% к шкале безумия за клик

# --- ЭФИРНЫЙ ШИФР ---
const ETHER_ALPHABET = "АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ"
# Слоги для генерации (фонемы Бездны)
const ELDRITCH_SYLLABLES = ["ГОР", "ХО", "МОР", "ТУУ", "ЛУМ", "ИЗТ", "ВАХ", "НАК", "ШУБ", "НИГ", "ЙОГ", "ТАТ"]

# Сюда запишем результат генерации при старте игры
var manuscript_words: Array[String] = []

## Функция генерации случайной фразы
func generate_random_phrase():
	manuscript_words.clear()
	# Генерируем 3 слова разной длины (например, из 2, 1 и 3 слогов)
	var lengths = [2, 1, 3]
	
	for length in lengths:
		var new_word = ""
		for i in range(length):
			new_word += ELDRITCH_SYLLABLES.pick_random()
		manuscript_words.append(new_word)
	
	print("СИСТЕМА: Сгенерирована фраза: ", manuscript_words)

# Цвета для манускрипта (если еще не добавили)
const COLOR_LETTER_BURN = Color("#ff4444") # Ярко-красный для сгорания
# --- РЕЕСТР (Каталог всех .tres файлов) ---
@export var upgrade_registry: Array[UpgradeData] = [
	preload("res://resources/Observer.tres")
]

# Хелпер для поиска нужного ресурса по ID
func get_upgrade_resource(id: Upgrade) -> UpgradeData:
	for res in upgrade_registry:
		if res.id == id:
			return res
	push_error("Апгрейд с ID %s не найден в реестре DataManager!" % id)
	return null
