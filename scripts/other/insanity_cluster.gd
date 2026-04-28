# InsanityCluster.gd
extends TextureButton

func _ready():
	# Центрируем пивот для анимации появления
	pivot_offset = size / 2
	_spawn_animation()
	
	# Автоматическое исчезновение, если игрок не успел кликнуть
	get_tree().create_timer(DataManager.INSANITY_CLUSTER_LIFETIME).timeout.connect(_fade_out)

func _pressed():
	# 1. Прибавляем безумие (значение берем из DataManager)
	GameState.add_insanity(DataManager.INSANITY_CLUSTER_VALUE)
	
	# 2. Эффект "схлопывания" при клике
	_on_clicked_fx()
	
func _on_clicked_fx():
	disabled = true 
	var tw = create_tween().set_parallel(true)
	
	# Анимируем масштаб и прозрачность одновременно
	tw.tween_property(self, "scale", Vector2(1.5, 1.5), 0.1)
	tw.tween_property(self, "modulate:a", 0.0, 0.1)
	
	# В Godot 4 используется именно tween_callback
	tw.chain().tween_callback(queue_free) 
	
func _spawn_animation():
	scale = Vector2.ZERO
	create_tween().tween_property(self, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK)

func _fade_out():
	if not is_queued_for_deletion():
		var tw = create_tween()
		tw.tween_property(self, "modulate:a", 0.0, 0.5)
		tw.finished.connect(queue_free)
