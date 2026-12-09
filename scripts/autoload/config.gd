extends Node
## 全局配置加载器：读取 res://data/config.json，支持 "a.b.c" 点路径访问。

const CONFIG_PATH := "res://data/config.json"

var data: Dictionary = {}


func _ready() -> void:
	load_config()


func load_config() -> bool:
	var file := FileAccess.open(CONFIG_PATH, FileAccess.READ)
	if file == null:
		push_error("无法读取配置：%s" % CONFIG_PATH)
		return false

	var text := file.get_as_text()
	file.close()

	var parsed: Variant = JSON.parse_string(text)
	if parsed is Dictionary:
		data = parsed
		return true

	push_error("配置格式错误（需要 JSON 对象）：%s" % CONFIG_PATH)
	return false


func get_value(path: String, fallback: Variant = null) -> Variant:
	var current: Variant = data
	for key in path.split("."):
		if not (current is Dictionary):
			return fallback
		var section: Dictionary = current
		if not section.has(key):
			return fallback
		current = section[key]
	return current
