extends Node2D
## P0/P1 主场景入口。


func _ready() -> void:
	print("== 喵喵过街 ==")
	print("stage: P1-03 小猫左右移动")
	print("viewport: ", get_viewport_rect().size)
	print("speed.base: ", Config.get_value("speed.base", 0.0))
	print("crosswalk_width: ", Config.get_value("lane.crosswalk_width", 0.0))
