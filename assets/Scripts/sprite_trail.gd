extends Node2D
@export var TrailGradient : Gradient
@export var AmountTrails : int = 5
@export var TimeIntervalTrail : float = .05
@export var TimeRemoveIntervalTrail : float = .01
@export var Enabled : bool = true
var InitialTrail : AnimatedSprite2D
@export var WaitTimeStop : float = .7
var CurrentTime : float = 0.0
var Hidding : bool = false

var RecordedPositions : Array[Vector2] = []
var RecordedSprites : Array[Array]
var Trails : Array[Node2D] = []

@export var MainSprite : AnimatedSprite2D

func _make_material_unique(_node : Node2D) -> void:
	var unique_material = _node.material.duplicate(Node.DUPLICATE_USE_INSTANTIATION)
	_node.material = unique_material

func _ready() -> void:
	InitialTrail = MainSprite.duplicate()
	InitialTrail.top_level = true
	InitialTrail.stop()
	InitialTrail.use_parent_material = false
	InitialTrail.material = material if material else null
	add_child(InitialTrail)
	for child in InitialTrail.get_children():
		child.free()
	_make_material_unique(InitialTrail)
	material = null
	
	Trails.append(InitialTrail)
	InitialTrail.hide()
	for i in range(AmountTrails-1):
		var _new_trail = InitialTrail.duplicate()
		add_child(_new_trail)
		Trails.append(_new_trail)
		_make_material_unique(_new_trail)
		_new_trail.hide()
	modulate.a = 1.0 if Enabled else MinAlpha

func get_current_frame() -> Array:
	return [MainSprite.animation, MainSprite.frame, MainSprite.flip_h, MainSprite.flip_v]

func set_enabled_timed(state : bool) -> void:
	Hidding = !state
	if(state):set_enabled(state)
	#elif(!Hidding && Enabled):
	#	Hidding = true

func set_enabled(state : bool) -> void:
	if(state):
		modulate.a = 1.0
		if(!Enabled):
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
			
			_trail.animation = RecordedSprites[_i][0]
			_trail.frame = RecordedSprites[_i][1]
			_trail.flip_h = RecordedSprites[_i][2]
			_trail.flip_v = RecordedSprites[_i][3]
			if(TrailGradient):
				var _color = TrailGradient.sample(_index)
				_trail.modulate = _color
				_trail.modulate.a *= modulate.a
				#print(_trail.modulate)
				_trail.material.set_shader_parameter("color", _color)
			else:
				_trail.hide()

@export var MinAlpha : float = 0.35
@export var MarginErrorAlpha : float = 0.01
@export var VelHideAlpha : float = 3.0

func _process(delta: float) -> void:
	print(modulate.a)
	if(Hidding && abs(modulate.a-MinAlpha) > MarginErrorAlpha):
		modulate.a = lerpf(modulate.a, MinAlpha, delta*VelHideAlpha)
	
	if(visible && modulate.a > 0.0):
		CurrentTime -= delta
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
