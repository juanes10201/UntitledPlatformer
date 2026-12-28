extends Line2D

var GlobalTargetPoint : bool = false
var TargetPoint : Vector2

func _on_shoot_timer_timeout() -> void:
	get_parent().shoot_line(self)
