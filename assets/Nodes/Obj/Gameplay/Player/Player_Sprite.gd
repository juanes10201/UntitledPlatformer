extends AnimatedSprite2D

var FlipHAnim : bool = true
@onready var Player : Node2D = get_parent()

@onready var JuiceStretchLogic : Node2D = $JuiceStretchLogic

@export var positions: Dictionary[String, Vector2] = {
	"Idle": Vector2(0, -0.58)
}

func offset_play(animation: String = "", flipH : bool = Player.LastDirection<0.0 ,flipV : bool = Player.GravityDirection == Global.GravityDirections.INVERTED):
	FlipHAnim = flipH
	flip_h = flipH
	flip_v = flipV
	if(animation in positions):
		offset = positions[animation]
		JuiceStretchLogic.Offset = offset
	play(animation)
