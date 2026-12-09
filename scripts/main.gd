extends Node2D
## P0/P1 主场景入口。


func _ready() -> void:
	print("== 喵喵过街 ==")
	print("stage: P1-09 调试 HUD / P2-04 波次导演")
	print("viewport: ", get_viewport_rect().size)
	print("speed.base: ", GameState.scroll_speed)
	print("pixels_per_meter: ", GameState.pixels_per_meter)
