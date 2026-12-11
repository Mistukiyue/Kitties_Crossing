extends Node2D
## P1-06 发条小汽车（占位绘制）：从前方驶来，沿斑马线向下移动，出屏后回收。

signal recycled

const WIDTH := 120.0
const HEIGHT := 170.0

const BODY := Color("#FFB3A7")
const OUTLINE := Color("#4A3B32")
const WINDOW := Color("#BFE8FF")
const LIGHT := Color("#FFD166")
const WHEEL := Color("#5C4A3D")

var speed := 400.0
var drift := 0.0
var display_size := Vector2(WIDTH, HEIGHT)
var active := false

@onready var hitbox: Area2D = $Hitbox


func _ready() -> void:
	set_process(false)
	visible = false
	hitbox.monitoring = false
	hitbox.monitorable = false


func activate(start_x: float, start_y: float, p_speed: float, p_drift: float, p_size: Vector2) -> void:
	position = Vector2(start_x, start_y)
	speed = p_speed
	drift = p_drift
	display_size = p_size
	scale = display_size / Vector2(WIDTH, HEIGHT)
	active = true
	visible = true
	set_process(true)
	hitbox.monitoring = true
	hitbox.monitorable = true


func deactivate() -> void:
	active = false
	visible = false
	set_process(false)
	hitbox.monitoring = false
	hitbox.monitorable = false
	position = Vector2(-10000.0, -10000.0)
	recycled.emit()


func _process(delta: float) -> void:
	if not GameState.running:
		return

	position.x += drift * delta
	position.y += speed * delta

	if position.y - display_size.y * 0.5 > 2000.0:
		deactivate()


func _draw() -> void:
	# 车轮
	for wheel_rect in [
		Rect2(-74, -72, 22, 44),
		Rect2(52, -72, 22, 44),
		Rect2(-74, 28, 22, 44),
		Rect2(52, 28, 22, 44),
	]:
		_draw_box(wheel_rect, WHEEL, 8, 0)

	# 车身
	_draw_box(Rect2(-60, -85, 120, 170), BODY, 26, 6)

	# 前挡风玻璃与后窗
	_draw_box(Rect2(-40, -58, 80, 42), WINDOW, 12, 4)
	_draw_box(Rect2(-40, 26, 80, 30), WINDOW, 10, 4)

	# 车灯
	for light_x in [-36.0, 36.0]:
		draw_circle(Vector2(light_x, 70), 10, LIGHT)
		draw_arc(Vector2(light_x, 70), 10, 0.0, TAU, 20, OUTLINE, 3.0, true)

	# 发条旋钮
	draw_line(Vector2(0, -85), Vector2(0, -104), OUTLINE, 5.0, true)
	draw_circle(Vector2(0, -110), 12, LIGHT)
	draw_arc(Vector2(0, -110), 12, 0.0, TAU, 20, OUTLINE, 4.0, true)

	# 挡风玻璃上的小眼睛
	draw_circle(Vector2(-16, -38), 5, OUTLINE)
	draw_circle(Vector2(16, -38), 5, OUTLINE)
	draw_circle(Vector2(-17.5, -39.5), 1.8, Color.WHITE)
	draw_circle(Vector2(14.5, -39.5), 1.8, Color.WHITE)


func _draw_box(rect: Rect2, color: Color, radius: int, border: int) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	if border > 0:
		style.set_border_width_all(border)
		style.border_color = OUTLINE
	draw_style_box(style, rect)
