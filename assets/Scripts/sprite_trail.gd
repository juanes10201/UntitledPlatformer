extends Node2D
@export var TrailGradient : Gradient
@export var AmountTrails : int = 5
@export var TimeIntervalTrail : float = .05
@export var TimeRemoveIntervalTrail : float = .01
@export var Enabled : bool = true
@export var InitialTrail : AnimatedSprite2D
@export var WaitTimeStop : float = 1.0
var CurrentTime : float = 0.0
var CurrentRemoveTime : float = 0.0
var CurrentWaitTimeStop : float = -1.0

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

func set_enabled_timed(state : bool) -> void:
	if(state): set_enabled(state)
	elif(CurrentWaitTimeStop == -1.0 && Enabled):
		CurrentWaitTimeStop = WaitTimeStop

func set_enabled(state : bool) -> void:
	if(state && !Enabled):
		RecordedPositions.clear()
		RecordedSprites.clear()
	#visible = state
	Enabled = state

func _redraw() -> void:
	for _i in range(Trails.size()):
		var _trail : Node2D = Trails[_i]
		if(_i < RecordedPositions.size()):
			var _trail_pos = RecordedPositions[_i]
			_trail.global_position = _trail_pos
			_trail.show()
			
			_trail.offset = MainSprite.offset
			
			var _index : float = float(_i + 1) / float(AmountTrails)
			_trail.modulate.a = modulate.a
			
			_trail.animation = RecordedSprites[_i][0]
			_trail.frame = RecordedSprites[_i][1]
			if(TrailGradient):
				var _color = TrailGradient.sample(_index)
				_trail.material.set_shader_parameter("color", _color)
			else:
				_trail.hide()

func _process(delta: float) -> void:
	if(CurrentWaitTimeStop != -1.0):
		CurrentWaitTimeStop -= delta
		modulate.a = CurrentWaitTimeStop/WaitTimeStop
		modulate.a = clamp(modulate.a, 0.0, 1.0)
		print(modulate.a)
		if(CurrentWaitTimeStop <= 0):
			CurrentWaitTimeStop = -1
			set_enabled(false)
		_redraw()
	if(visible):
		if(CurrentWaitTimeStop == -1.0 && Enabled): modulate.a = 1.0
		CurrentTime -= delta
		CurrentRemoveTime -= delta
		if(CurrentRemoveTime <= 0.0):
			CurrentRemoveTime = TimeRemoveIntervalTrail
			if RecordedPositions.size() > 0 && (!Enabled || RecordedPositions.size() > AmountTrails):
				RecordedPositions.pop_front()
				RecordedSprites.pop_front()
			_redraw()
		if(CurrentTime <= 0.0):
			CurrentTime = TimeIntervalTrail
			if(Enabled):
				RecordedPositions.push_back(MainSprite.global_position)
				var _current_frame : Array = get_current_frame()
				RecordedSprites.push_back(_current_frame)
				_redraw()
