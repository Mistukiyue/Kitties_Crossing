extends CanvasLayer
## P1-05 距离 HUD；P1-07 死亡面板；P1-09 调试信息。

@onready var distance_label: Label = $Distance
@onready var death_panel: Control = $DeathPanel
@onready var debug_label: Label = $Debug
@onready var flash: ColorRect = $Flash

var _debug_timer := 0.0


func _ready() -> void:
	GameState.distance_changed.connect(_on_distance_changed)
	GameState.died.connect(_on_died)
	GameState.restarted.connect(_on_restarted)
	_on_distance_changed(GameState.distance_m)
	death_panel.visible = false


func _process(delta: float) -> void:
	_debug_timer -= delta
	if _debug_timer > 0.0:
		return
	_debug_timer = 0.25

	debug_label.text = "FPS %d | world %.0f | car %.0f | nut %.0f | gap %.2fs | %s" % [
		Engine.get_frames_per_second(),
		GameState.scroll_speed,
		GameState.debug_car_speed,
		GameState.debug_nut_speed,
		GameState.debug_interval,
		GameState.debug_pattern,
	]


func _on_distance_changed(meters: float) -> void:
	distance_label.text = "%d m" % int(meters)


func _on_died() -> void:
	# 白闪 + 定格，让玩家看清撞到的是什么，再弹结算面板
	flash.modulate.a = 1.0
	var tween := create_tween()
	tween.tween_property(flash, "modulate:a", 0.0, 0.25)

	death_panel.visible = false
	await get_tree().create_timer(0.4).timeout
	if GameState.dead:
		death_panel.visible = true


func _on_restarted() -> void:
	death_panel.visible = false
	flash.modulate.a = 0.0


func _unhandled_input(event: InputEvent) -> void:
	if not GameState.dead or not GameState.can_restart():
		return

	var pressed := false
	if event is InputEventMouseButton:
		pressed = event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	elif event is InputEventScreenTouch:
		pressed = event.pressed
	elif event is InputEventKey:
		pressed = event.pressed and not event.echo and (event.keycode == KEY_SPACE or event.keycode == KEY_ENTER)

	if pressed:
		GameState.restart()
