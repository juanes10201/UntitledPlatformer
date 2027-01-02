extends ColorRect

func _ready() -> void:
	if(!SaveGame.get_config_value("CrtShader")): queue_free()
