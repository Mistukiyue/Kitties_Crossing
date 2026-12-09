extends Node
## P1-05 游戏状态：滚动速度、距离、死亡与重开。
## P2-06 难度曲线：世界速度随距离缓慢提升。

signal distance_changed(meters: float)
signal died
signal restarted

var base_scroll_speed := 240.0
var scroll_speed := 240.0
var pixels_per_meter := 48.0
var distance_m := 0.0
var running := true
var dead := false

var debug_pattern := "single"
var debug_car_speed := 440.0
var debug_nut_speed := 520.0
var debug_interval := 1.2

var _dead_at_msec := 0


func _ready() -> void:
	base_scroll_speed = float(Config.get_value("speed.base", 240.0))
	scroll_speed = base_scroll_speed
	pixels_per_meter = float(Config.get_value("distance.pixels_per_meter", 48.0))


func _process(delta: float) -> void:
	if not running:
		return

	var difficulty := clampf(distance_m / 1200.0, 0.0, 1.0)
	scroll_speed = lerpf(base_scroll_speed, base_scroll_speed * 1.3, difficulty)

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
	scroll_speed = base_scroll_speed
	distance_changed.emit(distance_m)
	restarted.emit()
