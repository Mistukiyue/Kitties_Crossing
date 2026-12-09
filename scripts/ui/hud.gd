extends CanvasLayer
## P1-05 距离 HUD；P1-07 死亡面板与重开输入。

@onready var distance_label: Label = $Distance
@onready var death_panel: Control = $DeathPanel


func _ready() -> void:
	GameState.distance_changed.connect(_on_distance_changed)
	GameState.died.connect(_on_died)
	GameState.restarted.connect(_on_restarted)
	_on_distance_changed(GameState.distance_m)
	death_panel.visible = false


func _on_distance_changed(meters: float) -> void:
	distance_label.text = "%d m" % int(meters)


func _on_died() -> void:
	death_panel.visible = true


func _on_restarted() -> void:
	death_panel.visible = false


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
