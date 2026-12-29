extends Node2D

@export var Boss : CharacterBody2D

const ShootCooldown : float = .1
@onready var Player = SaveGame.get_player()

const dist_lines : float = 10000

func _process(delta: float) -> void:
	for line in get_children():
		if(line && line is Line2D && line.visible && line.GlobalTargetPoint):
			var local_pos = (line.TargetPoint-global_position).normalized()*dist_lines
			line.set_point_position(1, local_pos)
			var Raycast = line.get_child(0)
			if(Raycast):
				Raycast.target_position = line.points[1]

func _ready() -> void:
	reset()

func reset() -> void:
	for line in get_children():
		line.set_point_position(1, Vector2(0.0, 0.0))
		line.visible = false
		line.GlobalTargetPoint = false
		line.TargetPoint = Vector2(0.0, 0.0)

func add_line(pos : Vector2, update_global : bool = true, time_shoot : float = 0.0) -> Line2D:
	var local_pos = pos-global_position
	print("Local post add line: " + str(pos))
	for line in get_children():
		if(!line.visible):
			#print("oh shoot")
			line.set_point_position(1, local_pos.normalized()*dist_lines)
			line.visible = true
			line.GlobalTargetPoint = update_global
			line.TargetPoint = pos
			if(time_shoot):
				line.MaxTimeShoot = time_shoot
				line.TimeShoot = time_shoot
			return line
	return null

func shoot_line(line : Line2D) -> void:
	if(!line.visible): return
	for Raycast in line.get_children():
		#print(Raycast)
		if(Raycast && Raycast is RayCast2D):
			Raycast.target_position = line.points[1]
			Raycast.enabled = true
			if(Raycast.is_colliding()):
				var hit_collider = Raycast.get_collider()
				hit_collider.On_Death()
			Player._play_sound(Boss.AudioShoot)
	line.visible = false


func shoot_all():
	#print("kill")
	for line in get_children():
		shoot_line(line)
		if(get_tree()): await get_tree().create_timer(ShootCooldown).timeout
	reset()
	Player._play_sound(Boss.AudioFall)
