extends Node2D
## P0 占位主场景：验证工程、分辨率与配置表加载。


func _ready() -> void:
	print("== 喵喵过街 ==")
	print("viewport: ", get_viewport_rect().size)
	print("config version: ", Config.get_value("version", -1))
	print("speed.base: ", Config.get_value("speed.base", 0.0))
	print("crosswalk_width: ", Config.get_value("lane.crosswalk_width", 0.0))
