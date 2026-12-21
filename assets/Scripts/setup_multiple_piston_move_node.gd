extends Node2D

@export var Line : Line2D
@export var InitialPistonMove : PathFollow2D
@export var Amount : int = 10

func _spawn() -> void:
	var _distance : float = 1.0/float(Amount)
	for i in range(Amount-1):
		var _pistonMove := InitialPistonMove.duplicate()
		add_sibling(_pistonMove)
		_pistonMove.progress_ratio = InitialPistonMove.progress_ratio+_distance*(i+1)

func _ready() -> void:
	_spawn.call_deferred()
