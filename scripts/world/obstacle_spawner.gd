extends Node2D
## P1-06 障碍生成器：对象池 + 定时生成（先只做发条小汽车）。
## 设计修正：玩家只能左右移动，横向驶来的车会把猫逼到边界形成必死；
## 因此障碍统一从前方（上方）进入并向下移动，左右位置做偏移。

const POOL_SIZE := 6
const SPAWN_Y := -140.0
const BAND_LEFT := 230.0
const BAND_RIGHT := 850.0
const SPAWN_MARGIN := 90.0

@export var car_scene: PackedScene
@export var spawn_interval := 1.4

var _pool: Array = []
var _timer := 0.8
var _spawn_left := true


func _ready() -> void:
	for i in POOL_SIZE:
		var car = car_scene.instantiate()
		add_child(car)
		car.deactivate()
		_pool.append(car)
	GameState.restarted.connect(_on_restarted)


func _on_restarted() -> void:
	for car in _pool:
		car.deactivate()
	_timer = 0.8
	_spawn_left = true


func _process(delta: float) -> void:
	if not GameState.running:
		return

	_timer -= delta
	if _timer > 0.0:
		return

	_timer += spawn_interval
	_spawn()


func _spawn() -> void:
	var car = _get_free()
	if car == null:
		return

	car.activate(_pick_x(), SPAWN_Y, _car_speed(), 0.0, _car_size())


func _pick_x() -> float:
	var x: float
	if _spawn_left:
		x = randf_range(BAND_LEFT + SPAWN_MARGIN, BAND_LEFT + 250.0)
	else:
		x = randf_range(BAND_RIGHT - 250.0, BAND_RIGHT - SPAWN_MARGIN)
	_spawn_left = not _spawn_left
	return x


func _car_entry() -> Dictionary:
	var obstacles: Array = Config.get_value("obstacles", [])
	for entry in obstacles:
		if entry is Dictionary and entry.get("id", "") == "windup_car":
			return entry
	return {}


func _car_speed() -> float:
	return float(_car_entry().get("speed", 400.0))


func _car_size() -> Vector2:
	var size: Array = _car_entry().get("size", [120, 170])
	return Vector2(float(size[0]), float(size[1]))


func _get_free():
	for car in _pool:
		if not car.active:
			return car
	return null
