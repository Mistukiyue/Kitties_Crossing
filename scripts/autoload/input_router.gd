extends Node
## 输入抽象：鼠标、触摸拖动、键盘统一成"目标屏幕 X 坐标"。
## 手机与 PC 共用同一套目标坐标，玩家只负责平滑跟随。

const TOUCH_SENSITIVITY := 1.25
const KEY_SPEED := 1000.0
const MIN_X := 0.0
const MAX_X := 1080.0

var target_x := 540.0

var _touch_active := false
var _touch_anchor_finger := 0.0
var _touch_anchor_target := 0.0


func _ready() -> void:
	# 避免触摸设备同时派发模拟鼠标事件
	Input.set_emulate_mouse_from_touch(false)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_touch_active = true
			_touch_anchor_finger = event.position.x
			_touch_anchor_target = target_x
		else:
			_touch_active = false

	elif event is InputEventScreenDrag and _touch_active:
		target_x = _touch_anchor_target + (event.position.x - _touch_anchor_finger) * TOUCH_SENSITIVITY
		target_x = clampf(target_x, MIN_X, MAX_X)

	elif event is InputEventMouseMotion and not _touch_active:
		target_x = clampf(event.position.x, MIN_X, MAX_X)


func _process(delta: float) -> void:
	var axis := 0.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		axis -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		axis += 1.0

	if axis != 0.0:
		target_x = clampf(target_x + axis * KEY_SPEED * delta, MIN_X, MAX_X)
