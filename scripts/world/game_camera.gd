extends Camera2D
## P1-07 屏幕震动：死亡时短促抖动。

var _shake_time := 0.0
var _shake_total := 0.0
var _strength := 0.0


func _ready() -> void:
	GameState.died.connect(_on_died)
	GameState.restarted.connect(_on_restarted)


func _on_died() -> void:
	shake(0.3, 14.0)


func _on_restarted() -> void:
	offset = Vector2.ZERO
	_shake_time = 0.0


func shake(duration: float, strength: float) -> void:
	_shake_time = duration
	_shake_total = duration
	_strength = strength


func _process(delta: float) -> void:
	if _shake_time <= 0.0:
		return

	_shake_time -= delta
	if _shake_time <= 0.0:
		offset = Vector2.ZERO
		return

	var ratio := _shake_time / _shake_total
	offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * _strength * ratio
