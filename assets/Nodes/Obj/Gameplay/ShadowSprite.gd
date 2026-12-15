extends AnimatedSprite2D

func _ready() -> void:
	if(!Edition.PlayerShadow):
		hide()

func _process(delta: float) -> void:
	if(animation != get_parent().animation): play(get_parent().animation)
