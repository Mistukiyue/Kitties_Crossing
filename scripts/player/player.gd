extends Node2D
## P1-03 小猫左右移动；P1-07 碰撞死亡；P1-08 重开。

const MOVE_SMOOTH := 0.08
const BAND_LEFT := 230.0
const BAND_RIGHT := 850.0
const HALF_WIDTH := 60.0
const EDGE_MARGIN := 8.0
const MIN_X := BAND_LEFT + HALF_WIDTH + EDGE_MARGIN
const MAX_X := BAND_RIGHT - HALF_WIDTH - EDGE_MARGIN

const BODY_COLOR := Color("#FFB3A7")
const OUTLINE := Color("#4A3B32")
const NOSE_COLOR := Color("#FF8FA3")

@onready var hitbox: Area2D = $Hitbox

var dead := false
var _start_position := Vector2.ZERO
var _invuln_until_msec := 0


func _ready() -> void:
	_start_position = position
	position.x = clampf(position.x, MIN_X, MAX_X)
	hitbox.area_entered.connect(_on_area_entered)
	GameState.restarted.connect(_on_restarted)


func _process(delta: float) -> void:
	if dead or not GameState.running:
		return

	var target := clampf(InputRouter.target_x, MIN_X, MAX_X)
	var weight := 1.0 - exp(-delta / MOVE_SMOOTH)
	position.x = lerpf(position.x, target, weight)


func _on_area_entered(_area: Area2D) -> void:
	if dead:
		return
	if Time.get_ticks_msec() < _invuln_until_msec:
		return
	die()


func die() -> void:
	dead = true
	GameState.game_over()
	rotation = 0.2
	modulate = Color(1.0, 0.75, 0.75)
	queue_redraw()


func _on_restarted() -> void:
	dead = false
	position = _start_position
	rotation = 0.0
	modulate = Color.WHITE
	_invuln_until_msec = Time.get_ticks_msec() + 800
	queue_redraw()


func _draw() -> void:
	# 影子
	draw_set_transform(Vector2(0, 64), 0.0, Vector2(1.25, 0.38))
	draw_circle(Vector2.ZERO, 46, Color(0, 0, 0, 0.10))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 尾巴
	draw_arc(Vector2(48, 18), 32, -1.3, 0.9, 24, OUTLINE, 12.0, true)
	draw_arc(Vector2(48, 18), 32, -1.3, 0.9, 24, BODY_COLOR, 6.0, true)

	# 耳朵
	var ear_l := PackedVector2Array([Vector2(-54, -28), Vector2(-28, -74), Vector2(-6, -40)])
	var ear_r := PackedVector2Array([Vector2(54, -28), Vector2(28, -74), Vector2(6, -40)])
	draw_colored_polygon(ear_l, BODY_COLOR)
	draw_colored_polygon(ear_r, BODY_COLOR)
	draw_polyline(PackedVector2Array([ear_l[0], ear_l[1], ear_l[2], ear_l[0]]), OUTLINE, 6.0, true)
	draw_polyline(PackedVector2Array([ear_r[0], ear_r[1], ear_r[2], ear_r[0]]), OUTLINE, 6.0, true)

	# 身体
	draw_circle(Vector2(0, 4), 58, BODY_COLOR)
	draw_arc(Vector2(0, 4), 58, 0.0, TAU, 64, OUTLINE, 6.0, true)

	# 眼睛：活着是圆眼，死亡是 ×
	if dead:
		_draw_x_eye(Vector2(-22, -6))
		_draw_x_eye(Vector2(22, -6))
	else:
		draw_circle(Vector2(-22, -6), 7.5, OUTLINE)
		draw_circle(Vector2(22, -6), 7.5, OUTLINE)
		draw_circle(Vector2(-24, -9), 2.5, Color.WHITE)
		draw_circle(Vector2(20, -9), 2.5, Color.WHITE)

	# 鼻子
	var nose := PackedVector2Array([Vector2(-6, 12), Vector2(6, 12), Vector2(0, 19)])
	draw_colored_polygon(nose, NOSE_COLOR)

	# 嘴
	draw_arc(Vector2(-7, 20), 9, 0.2, 1.4, 12, OUTLINE, 3.0, true)
	draw_arc(Vector2(7, 20), 9, 1.7, 2.9, 12, OUTLINE, 3.0, true)

	# 胡须
	draw_line(Vector2(-30, 12), Vector2(-52, 8), OUTLINE, 3.0, true)
	draw_line(Vector2(-30, 20), Vector2(-54, 20), OUTLINE, 3.0, true)
	draw_line(Vector2(-29, 28), Vector2(-50, 34), OUTLINE, 3.0, true)
	draw_line(Vector2(30, 12), Vector2(52, 8), OUTLINE, 3.0, true)
	draw_line(Vector2(30, 20), Vector2(54, 20), OUTLINE, 3.0, true)
	draw_line(Vector2(29, 28), Vector2(50, 34), OUTLINE, 3.0, true)


func _draw_x_eye(center: Vector2) -> void:
	draw_line(center + Vector2(-7, -7), center + Vector2(7, 7), OUTLINE, 4.0, true)
	draw_line(center + Vector2(7, -7), center + Vector2(-7, 7), OUTLINE, 4.0, true)
