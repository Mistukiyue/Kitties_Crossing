extends Node
## P1-05 游戏状态：全局滚动速度、距离、死亡与重开。

signal distance_changed(meters: float)
signal died
signal restarted

var scroll_speed := 240.0
var pixels_per_meter := 48.0
var distance_m := 0.0
var running := true
var dead := false

var _dead_at_msec := 0


func _ready() -> void:
	scroll_speed = float(Config.get_value("speed.base", 240.0))
	pixels_per_meter = float(Config.get_value("distance.pixels_per_meter", 48.0))


func _process(delta: float) -> void:
	if not running:
		return
	distance_m += scroll_speed * delta / pixels_per_meter
	distance_changed.emit(distance_m)


func game_over() -> void:
	if dead:
		return
	dead = true
	running = false
	_dead_at_msec = Time.get_ticks_msec()
	died.emit()


func can_restart() -> bool:
	return dead and Time.get_ticks_msec() - _dead_at_msec >= 300


func restart() -> void:
	if not dead:
		return
	dead = false
	running = true
	distance_m = 0.0
	distance_changed.emit(distance_m)
	restarted.emit()
