# ManuscriptSlot.gd
extends PanelContainer

@onready var label = $CharLabel

var target_char: String = ""
var is_revealed: bool = false
var is_filled: bool = false

func setup(character: String):
	target_char = character
	_refresh_visual()

func reveal():
	is_revealed = true
	_refresh_visual()

#func _ready():
	#SignalManager.letter_collected.connect(_on_letter_collected)

#func _on_letter_collected(char: String):
	## Если слот еще закрыт (#) или уже заполнен (зеленый) — игнорируем
	#if not is_revealed or is_filled: 
		#return
	#
	#if char == target_char:
		#_fill_slot()


func _fill_slot():
	is_filled = true
	_refresh_visual()
	# Тряска при успехе
	var tw = create_tween()
	tw.tween_property(self, "scale", Vector2(1.2, 1.2), 0.1)
	tw.tween_property(self, "scale", Vector2.ONE, 0.1)
	
	SignalManager.request_word_check.emit()

func _apply_penalty(_wrong_char: String):
	# Вызываем штраф через GameState
	GameState.apply_misclick_penalty()
	# Визуальный эффект ошибки на слоте
	var tw = create_tween()
	tw.tween_property(label, "modulate", Color.WHITE, 0.1)
	tw.tween_property(label, "modulate", DataManager.COLOR_PRISON_RED, 0.2)

func _refresh_visual():
	label.text = target_char # Всегда показываем букву (твоя новая логика)
	
	if not is_revealed:
		# Полностью прозрачный, пока слово не открыто
		label.modulate.a = 0 
	elif is_filled:
		# Ярко-зеленый (успех)
		label.modulate = DataManager.COLOR_ETHER_GREEN
	else:
		# Ярко-красный (искаженный сигнал)
		label.modulate = DataManager.COLOR_PRISON_RED
