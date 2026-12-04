extends Node2D
@export var TrailGradient : Gradient
@export var AmountTrails : int = 5
@export var TimeIntervalTrail : float = .1
@export var Enabled : bool = true
@export var InitialTrail : AnimatedSprite2D
var CurrentTime : float = 0.0

var RecordedPositions : Array[Vector2] = []
var RecordedSprites : Array[Array]
var Trails : Array[Node2D] = []

@export var MainSprite : AnimatedSprite2D

func _make_material_unique(_node : Node2D) -> void:
	var unique_material = _node.material.duplicate()
	_node.material = unique_material

func _ready() -> void:
	Trails.append(InitialTrail)
	InitialTrail.hide()
	for i in range(AmountTrails-1):
		var _new_trail = InitialTrail.duplicate()
		add_child(_new_trail)
		Trails.append(_new_trail)
		_make_material_unique(_new_trail)
		_new_trail.hide()

func get_current_frame() -> Array:
	return [MainSprite.animation, MainSprite.frame]

func set_enabled(state : bool) -> void:
	visible = state
	Enabled = state

func _process(delta: float) -> void:
	if(Enabled):
		CurrentTime -= delta
		if(CurrentTime <= 0.0):
			CurrentTime = TimeIntervalTrail
			RecordedPositions.push_back(get_parent().global_position)
			var _current_frame : Array = get_current_frame()
			RecordedSprites.push_back(_current_frame)
			if(RecordedPositions.size() > AmountTrails):
				RecordedPositions.pop_front()
				RecordedSprites.pop_front()
			for _i in range(RecordedPositions.size()):
				var _trail_pos = RecordedPositions[_i]
				var _trail : Node2D = Trails[_i]
				_trail.global_position = _trail_pos
				_trail.show()
				
				var _opacity : float = float(_i + 1) / float(AmountTrails)
				print(_opacity)
				_trail.animation = RecordedSprites[_i][0]
				_trail.frame = RecordedSprites[_i][1]
				if(TrailGradient):
					var _color = TrailGradient.sample(_opacity)
					_trail.material.set_shader_parameter("color", _color)
					print(_color)
