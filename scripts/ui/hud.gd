extends CanvasLayer
## P1-05 HUD：实时显示距离。

@onready var distance_label: Label = $Distance


func _ready() -> void:
	GameState.distance_changed.connect(_on_distance_changed)
	_on_distance_changed(GameState.distance_m)


func _on_distance_changed(meters: float) -> void:
	distance_label.text = "%d m" % int(meters)
