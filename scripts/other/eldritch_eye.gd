extends Control

@onready var bar: ProgressBar = $EyeBackground/ProgressFill

func _ready():
	# Позиционируем всё Око целиком
	global_position = DataManager.EYE_UI_POSITION - (size / 2.0)
	
	# Инициализируем значение из GameState
	bar.value = GameState.insanity
	
	# Подписываемся на сигнал
	SignalManager.insanity_changed.connect(_on_insanity_changed)

func _on_insanity_changed(percent: float):
	# Создаем плавный переход значения бара
	var tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	# Анимируем встроенное свойство value
	tween.tween_property(bar, "value", percent, 0.4)
	
	# Эффект вибрации при накоплении безумия
	if percent > 0:
		_apply_insanity_jitter(percent)

func _apply_insanity_jitter(intensity: float):
	# Рассчитываем силу тряски
	var shake = intensity * 0.05
	
	# Создаем случайное смещение
	var random_offset = Vector2(
		randf_range(-shake, shake), 
		randf_range(-shake, shake)
	)
	
	# Трясем спрайт глаза. 
	# Используем position, так как TextureRect — это Control-узел.
	# (0, 0) — это его исходная позиция внутри родителя EldritchEye.
	$EyeBackground.position = random_offset
