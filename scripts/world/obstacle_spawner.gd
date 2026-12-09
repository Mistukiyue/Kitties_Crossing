extends Node2D
## P1-06 障碍生成；P2-04 波次导演；P2-06 难度曲线。
## 障碍统一从前方（上方）进入，靠"模式 + 距离"制造非均匀压力。

const POOL_SIZE := 12
const SPAWN_Y := -140.0
const BAND_LEFT := 230.0
const BAND_RIGHT := 850.0
const SPAWN_MARGIN := 90.0
const CENTER_X := 540.0

@export var car_scene: PackedScene

var _pool: Array = []
var _pending: Array = []
var _wave_timer := 1.0
var _pattern_name := "single"
var _interval := 1.2
var _car_speed := 420.0
var _wave_index := 0
var _rng := RandomNumberGenerator.new()
var _car_size := Vector2(120, 170)


func _ready() -> void:
	_rng.randomize()
	_car_size = _read_car_size()

	for i in POOL_SIZE:
		var car = car_scene.instantiate()
		add_child(car)
		car.deactivate()
		_pool.append(car)

	GameState.restarted.connect(_on_restarted)


func _process(delta: float) -> void:
	if not GameState.running:
		return

	_update_difficulty()
	_tick_pending(delta)

	_wave_timer -= delta
	if _wave_timer <= 0.0:
		_run_wave()


func _update_difficulty() -> void:
	var difficulty := clampf(GameState.distance_m / 1200.0, 0.0, 1.0)
	_car_speed = lerpf(440.0, 660.0, difficulty)
	GameState.debug_car_speed = _car_speed
	GameState.debug_interval = _interval


func _tick_pending(delta: float) -> void:
	for i in range(_pending.size() - 1, -1, -1):
		var event: Dictionary = _pending[i]
		event["t"] -= delta
		if event["t"] <= 0.0:
			_spawn_car(event["x"], event["speed"], event["drift"])
			_pending.remove_at(i)


func _run_wave() -> void:
	var pattern := _pick_pattern()
	_pattern_name = pattern["name"]
	GameState.debug_pattern = _pattern_name

	# 同一模式内共用速度与横向漂移，保证队形不被随机速度打散
	var pattern_speed := _car_speed * _rng.randf_range(0.97, 1.03)
	if GameState.distance_m < 20.0:
		pattern_speed *= 0.9

	var pattern_drift := 0.0
	if pattern["name"] == "single" or pattern["name"] == "center":
		pattern_drift = _rng.randf_range(-10.0, 10.0)

	for event in pattern["events"]:
		var lane: float = event[0]
		var delay: float = event[1]
		_pending.append({
			"t": delay,
			"x": _lane_x(lane, pattern["spread"]),
			"speed": pattern_speed,
			"drift": pattern_drift,
		})

	_wave_index += 1
	var difficulty := clampf(GameState.distance_m / 1200.0, 0.0, 1.0)
	var cooldown: float = pattern["cooldown"] * lerpf(1.0, 0.6, difficulty)
	if _wave_index % 7 == 0:
		cooldown += 1.0
	_interval = cooldown * _rng.randf_range(0.9, 1.1)
	_wave_timer = _interval


func _pick_pattern() -> Dictionary:
	var d := GameState.distance_m

	# 开局前三波只从左右两侧来，先让玩家看懂"车会从前面来"
	if d < 12.0 and _wave_index < 3:
		var side := -1.0 if _rng.randi_range(0, 1) == 0 else 1.0
		return {"name": "single", "events": [[side, 0.0]], "cooldown": 1.3, "spread": 180.0}

	var patterns: Array = []

	patterns.append({"name": "single", "events": [[_rand_lane(), 0.0]], "cooldown": 1.2, "spread": 180.0})
	patterns.append({"name": "center", "events": [[0.0, 0.0]], "cooldown": 1.3, "spread": 180.0})

	if d >= 20.0:
		patterns.append({"name": "gate", "events": [[-1.0, 0.0], [1.0, 0.0]], "cooldown": 1.7, "spread": 190.0})
		patterns.append({"name": "side_l", "events": [[-1.0, 0.0], [0.0, 0.0]], "cooldown": 1.6, "spread": 180.0})
		patterns.append({"name": "side_r", "events": [[1.0, 0.0], [0.0, 0.0]], "cooldown": 1.6, "spread": 180.0})

	if d >= 120.0:
		patterns.append({"name": "stagger_lr", "events": [[-1.0, 0.0], [1.0, 0.5]], "cooldown": 1.5, "spread": 180.0})
		patterns.append({"name": "stagger_cl", "events": [[0.0, 0.0], [-1.0, 0.5]], "cooldown": 1.5, "spread": 180.0})
		patterns.append({"name": "stagger_cr", "events": [[0.0, 0.0], [1.0, 0.5]], "cooldown": 1.5, "spread": 180.0})

	if d >= 350.0:
		patterns.append({"name": "sweep", "events": [[-1.0, 0.0], [0.0, 0.45], [1.0, 0.9]], "cooldown": 2.0, "spread": 180.0})

	return patterns[_rng.randi_range(0, patterns.size() - 1)]


func _rand_lane() -> float:
	return float(_rng.randi_range(-1, 1))


func _lane_x(lane: float, spread: float) -> float:
	var x := CENTER_X + lane * spread + _rng.randf_range(-12.0, 12.0)
	return clampf(x, BAND_LEFT + SPAWN_MARGIN, BAND_RIGHT - SPAWN_MARGIN)


func _spawn_car(x: float, speed: float, drift: float) -> void:
	var car = _get_free()
	if car == null:
		return
	car.activate(x, SPAWN_Y, speed, drift, _car_size)


func _read_car_size() -> Vector2:
	var obstacles: Array = Config.get_value("obstacles", [])
	for entry in obstacles:
		if entry is Dictionary and entry.get("id", "") == "windup_car":
			var size: Array = entry.get("size", [120, 170])
			return Vector2(float(size[0]), float(size[1]))
	return Vector2(120, 170)


func _get_free():
	for car in _pool:
		if not car.active:
			return car
	return null


func _on_restarted() -> void:
	for car in _pool:
		car.deactivate()
	_pending.clear()
	_wave_timer = 1.0
	_wave_index = 0
	_pattern_name = "single"
	GameState.debug_pattern = "single"
	GameState.debug_car_speed = 440.0
	GameState.debug_interval = 1.2
