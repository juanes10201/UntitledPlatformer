extends Line2D

var GlobalTargetPoint : bool = false
var TargetPoint : Vector2

var MaxTimeShoot : float = 1.0
var TimeShoot : float = 0.0

@export var ColorBulletInitial : Color
@export var ColorBulletShoot : Color

func _on_shoot_timer_timeout() -> void:
	get_parent().shoot_line(self)

func _process(delta: float) -> void:
	if(TimeShoot > 0.0):
		var _mix_color = ColorBulletInitial
		_mix_color.a = TimeShoot/MaxTimeShoot
		default_color = ColorBulletShoot.blend(_mix_color)
		default_color.a *= ColorBulletShoot.a
		TimeShoot -= delta
