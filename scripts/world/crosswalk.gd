extends Node2D
## P1-01 斑马线：奶油色条纹 + 两侧车道虚线，随世界向下滚动。
## 纯代码绘制，后续可整体替换为 BG-06 蜡笔纹理。

const VIEW_W := 1080.0
const VIEW_H := 1920.0
const BAND_WIDTH := 620.0
const BAND_X := (VIEW_W - BAND_WIDTH) * 0.5
const STRIPE_HEIGHT := 120.0
const STRIPE_GAP := 80.0
const STRIPE_STEP := STRIPE_HEIGHT + STRIPE_GAP
const DASH_HEIGHT := 110.0
const DASH_GAP := 130.0
const DASH_STEP := DASH_HEIGHT + DASH_GAP

const CREAM := Color("#FFF6E5")
const DASH_COLOR := Color(1.0, 1.0, 1.0, 0.28)
const DASH_X_LEFT := 100.0
const DASH_X_RIGHT := 966.0

@export var scroll_speed: float = 240.0

var _stripe_offset := 0.0
var _dash_offset := 0.0
var _stripes: Array[ColorRect] = []
var _dashes: Array[ColorRect] = []
var _dash_base_y: Array[float] = []


func _ready() -> void:
	_create_stripes()
	_create_lane_dashes()


func _process(delta: float) -> void:
	_stripe_offset = fmod(_stripe_offset + scroll_speed * delta, STRIPE_STEP)
	for i in _stripes.size():
		_stripes[i].position.y = i * STRIPE_STEP - STRIPE_STEP + _stripe_offset

	_dash_offset = fmod(_dash_offset + scroll_speed * delta, DASH_STEP)
	for i in _dashes.size():
		_dashes[i].position.y = _dash_base_y[i] + _dash_offset


func _create_stripes() -> void:
	var count := int(ceil(VIEW_H / STRIPE_STEP)) + 2
	for i in count:
		var stripe := ColorRect.new()
		stripe.color = CREAM
		stripe.size = Vector2(BAND_WIDTH, STRIPE_HEIGHT)
		stripe.position = Vector2(BAND_X, i * STRIPE_STEP - STRIPE_STEP)
		stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(stripe)
		_stripes.append(stripe)


func _create_lane_dashes() -> void:
	var count := int(ceil(VIEW_H / DASH_STEP)) + 2
	for x in [DASH_X_LEFT, DASH_X_RIGHT]:
		for i in count:
			var base_y := i * DASH_STEP - DASH_STEP
			var dash := ColorRect.new()
			dash.color = DASH_COLOR
			dash.size = Vector2(12.0, DASH_HEIGHT)
			dash.position = Vector2(x, base_y)
			dash.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(dash)
			_dashes.append(dash)
			_dash_base_y.append(base_y)
