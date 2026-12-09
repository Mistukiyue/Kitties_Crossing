extends Node2D
## P1-06 障碍生成；P2-01 滚栗子；P2-04 波次导演；P2-05 模式公平校验；P2-06 难度曲线。
## 障碍统一从前方（上方）进入，靠"模式 + 距离"制造非均匀压力。

const CAR_POOL_SIZE := 12
const NUT_POOL_SIZE := 8
const SPAWN_Y := -140.0
const BAND_LEFT := 230.0
const BAND_RIGHT := 850.0
const SPAWN_MARGIN := 90.0
const CENTER_X := 540.0

@export var car_scene: PackedScene
@export var chestnut_scene: PackedScene

var _car_pool: Array = []
var _nut_pool: Array = []
var _pending: Array = []
var _wave_timer := 1.0
var _pattern_name := "single"
var _interval := 1.2
var _car_speed := 440.0
var _nut_speed := 520.0
var _wave_index := 0
var _chestnut_intro_done := false
var _rng := RandomNumberGenerator.new()
var _car_size := Vector2(120, 170)
var _nut_size := Vector2(90, 90)


func _ready() -> void:
	_rng.randomize()
	_car_size = _read_size("windup_car", Vector2(120, 170))
	_nut_size = _read_size("chestnut", Vector2(90, 90))

	_create_pool(car_scene, _car_pool, CAR_POOL_SIZE)
	_create_pool(chestnut_scene, _nut_pool, NUT_POOL_SIZE)

	GameState.restarted.connect(_on_restarted)


func _create_pool(scene: PackedScene, pool: Array, count: int) -> void:
	for i in count:
		var node = scene.instantiate()
		add_child(node)
		node.deactivate()
		pool.append(node)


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
	_nut_speed = lerpf(520.0, 760.0, difficulty)
	GameState.debug_car_speed = _car_speed
	GameState.debug_nut_speed = _nut_speed
	GameState.debug_interval = _interval


func _tick_pending(delta: float) -> void:
	for i in range(_pending.size() - 1, -1, -1):
		var event: Dictionary = _pending[i]
		event["t"] -= delta
		if event["t"] <= 0.0:
			_spawn(event["type"], event["x"], event["speed"], event["drift"])
			_pending.remove_at(i)


func _run_wave() -> void:
	var pattern := _pick_pattern()
	if not _validate_pattern(pattern):
		pattern = {"name": "single", "events": [[_rand_lane(), 0.0, 0]], "cooldown": 1.2, "spread": 180.0}

	_pattern_name = pattern["name"]
	GameState.debug_pattern = _pattern_name

	var car_speed := _car_speed * _rng.randf_range(0.97, 1.03)
	var nut_speed := _nut_speed * _rng.randf_range(0.95, 1.05)
	if GameState.distance_m < 20.0:
		car_speed *= 0.9
		nut_speed *= 0.9

	for event in pattern["events"]:
		var lane: float = event[0]
		var delay: float = event[1]
		var type: int = event[2] if event.size() > 2 else 0
		var drift := 0.0
		if type == 0 and (pattern["name"] == "single" or pattern["name"] == "center"):
			drift = _rng.randf_range(-10.0, 10.0)
		_pending.append({
			"t": delay,
			"type": type,
			"x": _lane_x(lane, pattern["spread"]),
			"speed": car_speed if type == 0 else nut_speed,
			"drift": drift,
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
		return {"name": "single", "events": [[side, 0.0, 0]], "cooldown": 1.3, "spread": 180.0}

	# 首次跨过 30 米，强制来一只栗子，保证玩家能见到第二种障碍
	if not _chestnut_intro_done and d >= 30.0:
		_chestnut_intro_done = true
		return {"name": "chestnut", "events": [[_rand_lane(), 0.0, 1]], "cooldown": 1.4, "spread": 180.0}

	var patterns: Array = []

	patterns.append({"name": "single", "events": [[_rand_lane(), 0.0, 0]], "cooldown": 1.2, "spread": 180.0})
	patterns.append({"name": "center", "events": [[0.0, 0.0, 0]], "cooldown": 1.3, "spread": 180.0})

	if d >= 20.0:
		patterns.append({"name": "gate", "events": [[-1.0, 0.0, 0], [1.0, 0.0, 0]], "cooldown": 1.7, "spread": 190.0})
		patterns.append({"name": "side_l", "events": [[-1.0, 0.0, 0], [0.0, 0.0, 0]], "cooldown": 1.6, "spread": 180.0})
		patterns.append({"name": "side_r", "events": [[1.0, 0.0, 0], [0.0, 0.0, 0]], "cooldown": 1.6, "spread": 180.0})

	if d >= 30.0:
		patterns.append({"name": "chestnut", "events": [[_rand_lane(), 0.0, 1]], "cooldown": 1.0, "spread": 180.0})

	if d >= 120.0:
		patterns.append({"name": "stagger_lr", "events": [[-1.0, 0.0, 0], [1.0, 0.5, 0]], "cooldown": 1.5, "spread": 180.0})
		patterns.append({"name": "stagger_cl", "events": [[0.0, 0.0, 0], [-1.0, 0.5, 0]], "cooldown": 1.5, "spread": 180.0})
		patterns.append({"name": "stagger_cr", "events": [[0.0, 0.0, 0], [1.0, 0.5, 0]], "cooldown": 1.5, "spread": 180.0})

	if d >= 250.0:
		patterns.append({"name": "nut_pair", "events": [[-1.0, 0.0, 1], [1.0, 0.0, 1]], "cooldown": 1.5, "spread": 190.0})

	if d >= 300.0:
		patterns.append({"name": "mixed", "events": [[0.0, 0.0, 0], [-1.0, 0.45, 1]], "cooldown": 1.6, "spread": 180.0})

	if d >= 350.0:
		patterns.append({"name": "sweep", "events": [[-1.0, 0.0, 0], [0.0, 0.45, 0], [1.0, 0.9, 0]], "cooldown": 2.0, "spread": 180.0})

	return patterns[_rng.randi_range(0, patterns.size() - 1)]


func _validate_pattern(pattern: Dictionary) -> bool:
	# 同一时刻最多占 2 条 lane，保证至少有 1 条可通行
	var occupied := {}
	for event in pattern["events"]:
		if float(event[1]) <= 0.05:
			occupied[event[0]] = true
	return occupied.size() <= 2


func _rand_lane() -> float:
	return float(_rng.randi_range(-1, 1))


func _lane_x(lane: float, spread: float) -> float:
	var x := CENTER_X + lane * spread + _rng.randf_range(-12.0, 12.0)
	return clampf(x, BAND_LEFT + SPAWN_MARGIN, BAND_RIGHT - SPAWN_MARGIN)


func _spawn(type: int, x: float, speed: float, drift: float) -> void:
	if type == 0:
		var car = _get_free(_car_pool)
		if car != null:
			car.activate(x, SPAWN_Y, speed, drift, _car_size)
	else:
		var nut = _get_free(_nut_pool)
		if nut != null:
			nut.activate(
				x,
				SPAWN_Y,
				speed,
				_rng.randf_range(26.0, 40.0),
				_rng.randf_range(1.8, 2.6),
				_nut_size
			)


func _get_free(pool: Array):
	for node in pool:
		if not node.active:
			return node
	return null


func _read_size(id: String, fallback: Vector2) -> Vector2:
	var obstacles: Array = Config.get_value("obstacles", [])
	for entry in obstacles:
		if entry is Dictionary and entry.get("id", "") == id:
			var size: Array = entry.get("size", [fallback.x, fallback.y])
			return Vector2(float(size[0]), float(size[1]))
	return fallback


func _on_restarted() -> void:
	for car in _car_pool:
		car.deactivate()
	for nut in _nut_pool:
		nut.deactivate()
	_pending.clear()
	_wave_timer = 1.0
	_wave_index = 0
	_chestnut_intro_done = false
	_pattern_name = "single"
	GameState.debug_pattern = "single"
	GameState.debug_car_speed = 440.0
	GameState.debug_nut_speed = 520.0
	GameState.debug_interval = 1.2
