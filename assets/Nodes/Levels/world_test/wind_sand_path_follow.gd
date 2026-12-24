extends PathFollow2D

@export var Activate_on_color : Global.LASER_COLORS = Global.LASER_COLORS.NONE
@onready var Line : Line2D = get_parent().get_parent()
@onready var Path : Path2D = get_parent()
@export var Enabled : bool = true
@export var CooldownAnim : bool = true

@export var CooldownTimer : Timer
@onready var OriginalRatio : float = progress_ratio

@onready var previous_ratio : float = progress_ratio

enum Types {
	None,
	Horizontal,
	HorizontalChangeDir,
	Piston
}
@export var Type : Types = Types.Horizontal
@onready var Player = SaveGame.get_player()

var Direction : float = 1.0
@export var RigidBody : RigidBody2D
@onready var CollisionShape : CollisionShape2D = RigidBody.get_node("Collision")
@onready var SizeX : float = CollisionShape.shape.size.x if CollisionShape else 16.0

@onready var LastGlobalPosition : Vector2 = global_position
@export var ChangeGlobalSpeed : bool = false

const InLineMargin : float = 10.0
var Falling : bool = false

@export var InitialWaitTime : float = .5
@export var InitialWaitTimer : Timer

@export var MovePlayerAlong : bool = true

@export var Sprite : AnimatedSprite2D
@export var VisualInteracted : bool = false
@export var VisualYOffsetWhenInteracted : float = -26.0

@export var MoveBodiesAlong : bool = true

func _ready() -> void:
	RigidBody.freeze_mode = RigidBody2D.FREEZE_MODE_KINEMATIC
	if(Activate_on_color != Global.LASER_COLORS.NONE):
		Enabled = false
	if(Enabled):
		restart()

func restart() -> void:
	#print("Restart")
	Enabled = true
	loop = Line.closed
	if(InitialWaitTimer && InitialWaitTime != 0.0):
		InitialWaitTimer.wait_time = InitialWaitTime
		InitialWaitTimer.start()
	if(PistonSwitchDirTimer): PistonSwitchDirTimer.wait_time = PistonCooldownTime
	if(Type == Types.None): return
	if(!Enabled || progress_ratio >= OriginalRatio):
		Enabled = true
		if(Type == Types.HorizontalChangeDir): return

func _set_shader_to_timer(timer : Timer, node : Node):
	node.material.set_shader_parameter("progress", 1-(timer.time_left/timer.wait_time) )

func _reload_material_shader() -> void:
	for Child in get_children():
		if(Child is RigidBody2D):
			if(InitialWaitTimer && !InitialWaitTimer.is_stopped() ):
				_set_shader_to_timer(InitialWaitTimer, Child)
			elif(PistonSwitchDirTimer && !PistonSwitchDirTimer.is_stopped() ):
				_set_shader_to_timer(PistonSwitchDirTimer, Child)
			elif(!CooldownTimer.is_stopped()):
				_set_shader_to_timer(CooldownTimer, Child)
			else:
				Child.material.set_shader_parameter("progress", 0.0 )
var PreviousTan : int = 1
func get_tangent() -> int:
	#var curve = get_parent().curve
	#var p1 = curve.sample_baked(progress - 1.0)
	#var p2 = curve.sample_baked(progress + 1.0)
	#if(abs(p1.x-p2.x) <= 0.1): return PreviousTan
	#if(p1.x-p2.x > 0.0):
	#	PreviousTan = 1
	#	return 1
	PreviousTan -1
	return -1

var InternalSpeed : float = 0.0
var VelocityProgressRatio : float = 0.0#Vector2(0.0, 0.0)
var VelocityPosition : Vector2 = Vector2(0.0, 0.0)
var LastPosition : Vector2 = Vector2(0.0, 0.0)

@export var StopAcc : float = 0.0

var ChangingVel : bool = false

@export var PistonCooldownTime : float = .2

#@export var OneWayCollisionMargin : float = -2.0
@export var OneWayCollision : bool = false

@export var FallCooldownTimer : Timer

var InteractingBodies : Array[Node2D] = []

func is_in_closed_line() -> bool:
	if(Line is Line2D):
		for i in range(Line.points.size()-1):
			if(is_in_line(position+RigidBody.position, i) ): return true
	return false

func is_in_line(position : Vector2, LineId : int, margin : float = InLineMargin):
	var closest_point := Geometry2D.get_closest_point_to_segment(position, Line.points[LineId], Line.points[LineId+1])
	#print("distance: " + str(closest_point.distance_to(position+RigidBody.position)))
	return closest_point.distance_to(position) <= margin

func _tick_falling() -> void:
	var _falling = (progress_ratio >= 0.99 || progress_ratio <= 0.01)
	if(Falling && is_in_closed_line() && FallCooldownTimer.is_stopped()):
		print("again")
		_falling = false
	if(Falling != _falling):
		if(_falling && RigidBody):
			if(FallCooldownTimer): FallCooldownTimer.start()
			RigidBody.freeze = false
		else:
			_reset_falling()
		Falling = _falling

func _reset_falling() -> void:
	RigidBody.freeze = true
	global_position = RigidBody.global_position
	RigidBody.position = Vector2(0.0,0.0)
	progress = Path.curve.get_closest_offset(Path.to_local(RigidBody.global_position))

func tick_global_speed() -> void:
	Line.GlobalSpeed = VelocityProgressRatio

func _tick_one_way_collision() -> void:
	if(Player && CollisionShape):
		#CollisionShape.disabled = Player.global_position.y >= global_position.y-CollisionShape.shape.size.y/2-OneWayCollisionMargin
		if(InteractingBodies.size() > 0): CollisionShape.disabled = false
		else:
			if(Player.GravityDirection == Global.GravityDirections.MAIN):
				CollisionShape.disabled = Player.velocity.y < 0
			else:
				CollisionShape.disabled = Player.velocity.y > 0

@onready var PreviousPosition : Vector2 = global_position

@onready var WaterTileset = SaveGame.get_group_node("WaterTileset")

var InternalVel : float

func _physics_process(delta: float) -> void:
	if(Line.ChangeOnWater && WaterTileset && global_position.y >= WaterTileset.WaterLevel):
		InternalVel = clampf(Line.Speed, -Line.OnWaterSpeed, Line.OnWaterSpeed)
	else:
		InternalVel = Line.Speed
	PreviousPosition = global_position
	if(Player && Player.EnemiesPhysics && !Enabled && Activate_on_color != Global.LASER_COLORS.NONE && Player.LASERS_ENABLED[Activate_on_color]):
		Activate_on_color = Global.LASER_COLORS.NONE
		restart()
	if(VisualInteracted):
		if(!PlayerInteracted):
			Sprite.play("idle")
		elif(Player.global_position.x > global_position.x):
			Sprite.play("right")
			#Sprite.flip_h = false
		elif(Player.global_position.x < global_position.x):
			Sprite.play("left")
			#Sprite.flip_h = true
		else:
			Sprite.play("idle")
				
		if(Sprite.animation == "right"):
			var _lerpf_amount = abs(Player.global_position.x-global_position.x)/60*VisualYOffsetWhenInteracted
			Sprite.offset.y = lerpf(Sprite.offset.y, _lerpf_amount, 5*delta)
			print(_lerpf_amount)
		elif(Sprite.animation == "left"):
			var _lerpf_amount = abs(Player.global_position.x-global_position.x)/60*VisualYOffsetWhenInteracted
			Sprite.offset.y = lerpf(Sprite.offset.y, _lerpf_amount, 5*delta)
			print(_lerpf_amount)
		else:
			Sprite.offset.y = lerpf(Sprite.offset.y, 0.0, 5*delta)
	_reload_material_shader()
	if(OneWayCollision): _tick_one_way_collision()
	if(Type == Types.Piston):
		_piston_movement_tick(delta)
		_piston_speed_tick(delta)
	else:
		if(!Line.Closed): _tick_falling()
		if(!Falling):
			if(Enabled && Line.Enabled && CooldownTimer.is_stopped()):
				_block_movement_tick(delta)
				
				if(ChangingVel && Line.GlobalMovingNode == self && ChangeGlobalSpeed): 
					tick_global_speed()
				if(previous_ratio > progress_ratio && Type != Types.HorizontalChangeDir):
					restart()
				else:
					previous_ratio = progress_ratio
				LastGlobalPosition = global_position
			if(Type != Types.Piston):
				_block_speed_tick(delta)

func _piston_speed_tick(delta: float) -> void:
	if(Enabled && PistonSwitchDirTimer.is_stopped() && InitialWaitTimer.is_stopped()):
		if(!ChangingVel): progress_ratio += Line.GlobalSpeed * delta
		if(Direction == 1):
			if(InternalSpeed >= InternalVel): InternalSpeed = InternalVel
			else: InternalSpeed += Line.Acc*delta
		else:
			if(InternalSpeed >= InternalVel): InternalSpeed = InternalVel/3
			else: InternalSpeed += Line.Acc*delta/3
		if(VelocityProgressRatio > InternalVel): VelocityProgressRatio = InternalVel

@export var PistonSwitchDirTimer : Timer 

func _piston_movement_tick(delta : float) -> void:	
	if(!Enabled): return
	progress += InternalSpeed * delta * Direction
	if(PistonSwitchDirTimer.is_stopped() && InitialWaitTimer.is_stopped()):
		#print((progress_ratio <= 0.3 && Direction == 1.0) || (progress_ratio >= 0.7 && Direction == -1.0))
		if( (progress_ratio >= 0.95 && Direction == 1.0) || (progress_ratio <= 0.05 && Direction == -1.0) ):
			if(Direction == -1.0): PistonSwitchDirTimer.start()
			InternalSpeed = 20.0
			Direction *= -1
	if(Sprite):
		var _delta_pos = global_position-PreviousPosition
		if(abs(_delta_pos.x) > abs(_delta_pos.y)):
			if(Direction == 1):
				Sprite.play("left")
			else:
				Sprite.play("left-tired")
			Sprite.flip_h = _delta_pos.x > 0
		else:
			if(Direction == 1):
				Sprite.play("down")
			else:
				Sprite.play("down-tired")

func _block_speed_tick(delta: float) -> void:
	if(!ChangingVel): progress_ratio += Line.GlobalSpeed * delta
	if(InternalSpeed > InternalVel): InternalSpeed = InternalVel
	if(VelocityProgressRatio > InternalVel): VelocityProgressRatio = InternalVel

func _block_movement_tick(delta : float) -> void:
	VelocityPosition = global_position - LastPosition
	LastPosition = global_position
	if(VelocityPosition.x != 0.0 && MoveBodiesAlong):
		if(InteractingBodies.size() > 0):
			for Body in InteractingBodies:
				if(!Body.is_in_group("Player")):
					#print(Body)
					Body.global_position += VelocityPosition
		if(PlayerInteracted && MovePlayerAlong):
			Player.global_position += VelocityPosition
	
	if(Player && Type == Types.HorizontalChangeDir && PlayerInteracted):
		Direction = (global_position-Player.global_position).normalized().x
		var tan = get_tangent()
		if(tan): Direction *= tan
		#if(global_position > LastGlobalPosition): Direction *= -1.0
	if(Type != Types.None):
		#print(VelocityPosition)
		if(Type != Types.HorizontalChangeDir || PlayerInteracted):
			var _vel : float = InternalSpeed * delta * Direction
			if(Line.InvertedDir): _vel *= -1.0
			progress += _vel
			VelocityProgressRatio = (progress_ratio-previous_ratio)/delta
			if(InternalSpeed < InternalVel): InternalSpeed += Line.Acc*delta
			InternalSpeed = clamp(InternalSpeed, 0.0, InternalVel)
		elif(Type == Types.HorizontalChangeDir):
			if(!PlayerInteracted && VelocityProgressRatio != 0.0):
				progress_ratio += VelocityProgressRatio*delta
				if(StopAcc): VelocityProgressRatio = lerp(VelocityProgressRatio, 0.0, StopAcc*delta)
				if(abs(VelocityProgressRatio) <= .01 || self != Line.GlobalMovingNode):
					VelocityProgressRatio = 0.0
					InternalSpeed = Line.InitialAccSpeed
					if(ChangingVel): tick_global_speed()
					ChangingVel = false

var PlayerInteracted : bool = false

func _on_enable_area_body_entered(body: Node2D) -> void:
	if(body.is_in_group("Player")):
		PlayerInteracted = true
		if(!InitialWaitTimer || InitialWaitTimer.is_stopped()):
			if(InternalSpeed < Line.InitialAccSpeed): InternalSpeed = Line.InitialAccSpeed
			if(!Enabled): restart()
		if(ChangeGlobalSpeed):
			ChangingVel = true
			Line.GlobalMovingNode = self
	else:
		InteractingBodies.append(body)


func _on_enable_area_body_exited(body: Node2D) -> void:
	if(InteractingBodies.has(body)): InteractingBodies.erase(body)
	if(body.is_in_group("Player")):
		#if(Line.GlobalMovingNode == self): Line.GlobalMovingNode = null
		PlayerInteracted = false
		if(!InitialWaitTimer || InitialWaitTimer.is_stopped()):
			if(InternalSpeed < Line.InitialAccSpeed): InternalSpeed = Line.InitialAccSpeed
		#InternalSpeed = 0.0
		#Vel /= 2


func _on_death_player_area_body_entered(body: Node2D) -> void:
	if(body.is_in_group("Player")):
		body.On_Death()
