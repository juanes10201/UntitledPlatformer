extends Area2D

@export var SprintPlayerVel : float = 12000.0
@export var SprintPlayerDist : float = 400.0
@export var MaxVelocity : float = 350.0
@export var Acc : float = 30.0
var Velocity : float = 0.0
@onready var Player : CharacterBody2D = SaveGame.get_player()
@export var MaxDistancePlayer : float = 100.0
@export var MinVelocity : float = 4.0

@export var WaitStart : float = 1.0

var Enabled : bool = false

func set_enabled(state : bool) -> void:
	Enabled = state

func _ready() -> void:
	await get_tree().create_timer(WaitStart).timeout
	set_enabled(true)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	#Velocity += Acc
	#if(Velocity > MaxVelocity): Velocity = MaxVelocity
	if(!Enabled): return
	var dist : float = clamp(abs(global_position.x-Player.global_position.x), 0.0, MaxDistancePlayer)
	Velocity = MinVelocity+(dist/MaxDistancePlayer)*(MaxVelocity-MinVelocity)
	
	if(abs(global_position.x-Player.global_position.x) > SprintPlayerDist):
		Velocity = SprintPlayerVel
	
	position.x += Velocity*delta
