extends Node
## P1-05 游戏状态：全局滚动速度与距离。

signal distance_changed(meters: float)

var scroll_speed := 240.0
var pixels_per_meter := 48.0
var distance_m := 0.0
var running := true


func _ready() -> void:
	scroll_speed = float(Config.get_value("speed.base", 240.0))
	pixels_per_meter = float(Config.get_value("distance.pixels_per_meter", 48.0))


func _process(delta: float) -> void:
	if not running:
		return
	distance_m += scroll_speed * delta / pixels_per_meter
	distance_changed.emit(distance_m)


func reset() -> void:
	distance_m = 0.0
	distance_changed.emit(distance_m)
