extends Node2D
@export var TrailGradients : Array[Gradient]
@onready var TrailGradient : Gradient = TrailGradients[0] if TrailGradients.size() > 0 else null
@export var AmountTrails : int = 5
@export var TimeIntervalTrail : float = .05
@export var TimeRemoveIntervalTrail : float = .01
@export var Enabled : bool = true
@export var InitialTrail : AnimatedSprite2D
@export var WaitTimeStop : float = .7
var CurrentTime : float = 0.0
var Hidding : bool = false

var RecordedPositions : Array[Vector2] = []
var RecordedSprites : Array[Array]
var Trails : Array[Node2D] = []

@export var MainSprite : AnimatedSprite2D

func _make_material_unique(_node : Node2D) -> void:
	var unique_material = _node.material.duplicate()
	_node.material = unique_material

func _ready() -> void:
	if(!SaveGame.get_config_value("EnabledTrails")): queue_free()
	Trails.append(InitialTrail)
	InitialTrail.hide()
	InitialTrail.sprite_frames = MainSprite.sprite_frames.duplicate()
	InitialTrail.scale = MainSprite.scale
	for i in range(AmountTrails-1):
		var _new_trail = InitialTrail.duplicate()
		add_child(_new_trail)
		Trails.append(_new_trail)
		_make_material_unique(_new_trail)
		_new_trail.hide()
	modulate.a = 1.0 if Enabled else MinAlpha

func get_current_frame() -> Array:
	var _arr : Array = [MainSprite.animation, MainSprite.frame, MainSprite.flip_h, MainSprite.flip_v]
	#print(MainSprite.rotation)
	if(MainSprite.rotation != 0.0):
		_arr.push_back(MainSprite.rotation)
	return _arr

func set_enabled_timed(state : bool, gradient_id : int = -1) -> void:
	Hidding = !state
	if(state):
		if(gradient_id >= 0): set_gradient(gradient_id)
		set_enabled(state)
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

func set_gradient(id : int) -> void:
	if(id < TrailGradients.size()):
		#print("Set gradient: " + str(id))
		TrailGradient = TrailGradients[id]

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
			_trail.flip_h = RecordedSprites[_i][2]
			_trail.flip_v = RecordedSprites[_i][3]
			if(RecordedSprites[_i].size() > 4):
				_trail.rotation = RecordedSprites[_i][4]
			if(TrailGradient):
				var _color = TrailGradient.sample(_index)
				_trail.material.set_shader_parameter("color", _color)
			else:
				_trail.hide()

@export var MinAlpha : float = 0.5
@export var MarginErrorAlpha : float = 0.1
@export var VelHideAlpha : float = 3.0

func _process(delta: float) -> void:
	#print(TrailGradients.find(TrailGradient))
	if(Hidding):
		if(abs(modulate.a-MinAlpha) > MarginErrorAlpha):
			modulate.a = lerpf(modulate.a, MinAlpha, delta*VelHideAlpha)
		else:
			set_gradient(0)
	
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
