extends Node2D
## P2-01 滚栗子（占位绘制）：比车小、比车快，一边下滚一边左右摆动。

signal recycled

const SIZE := 90.0
const BODY := Color("#A9714B")
const DARK := Color("#7A4E32")
const LIGHT := Color("#D9A066")
const OUTLINE := Color("#4A3B32")

var speed := 520.0
var sway_amp := 32.0
var sway_freq := 2.2
var display_size := Vector2(SIZE, SIZE)
var active := false

var _t := 0.0
var _phase := 0.0
var _base_x := 540.0

@onready var hitbox: Area2D = $Hitbox


func _ready() -> void:
	set_process(false)
	visible = false
	hitbox.monitoring = false
	hitbox.monitorable = false


func activate(start_x: float, start_y: float, p_speed: float, p_sway_amp: float, p_sway_freq: float, p_size: Vector2) -> void:
	_base_x = start_x
	position = Vector2(start_x, start_y)
	speed = p_speed
	sway_amp = p_sway_amp
	sway_freq = p_sway_freq
	display_size = p_size
	scale = display_size / Vector2(SIZE, SIZE)
	_t = 0.0
	_phase = randf() * TAU
	rotation = 0.0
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

	_t += delta
	position.y += speed * delta
	position.x = _base_x + sin(_phase + _t * sway_freq) * sway_amp
	rotation += 5.5 * delta

	if position.y - display_size.y * 0.5 > 2000.0:
		deactivate()


func _draw() -> void:
	# 软刺
	for i in 4:
		var angle := TAU * i / 4.0 + PI / 4.0
		var spike := Vector2(cos(angle), sin(angle)) * 40.0
		draw_circle(spike, 9, DARK)
		draw_arc(spike, 9, 0.0, TAU, 12, OUTLINE, 3.0, true)

	# 身体
	draw_circle(Vector2.ZERO, 37, BODY)
	draw_arc(Vector2.ZERO, 37, 0.0, TAU, 48, OUTLINE, 5.0, true)

	# 浅色肚皮
	draw_circle(Vector2(-8, 10), 16, LIGHT)

	# 螺旋纹
	draw_arc(Vector2(2, -6), 18, -1.2, 2.0, 20, DARK, 4.0, true)

	# 眼睛
	draw_circle(Vector2(-13, -8), 5.5, OUTLINE)
	draw_circle(Vector2(14, -8), 5.5, OUTLINE)
	draw_circle(Vector2(-14.5, -9.5), 1.8, Color.WHITE)
	draw_circle(Vector2(12.5, -9.5), 1.8, Color.WHITE)

	# 微笑
	draw_arc(Vector2(0, 6), 8, 0.2, 1.4, 10, OUTLINE, 2.5, true)
	draw_arc(Vector2(0, 6), 8, 1.7, 2.9, 10, OUTLINE, 2.5, true)
