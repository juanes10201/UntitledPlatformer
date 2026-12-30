extends Area2D
@export var TimeState : bool = false

func _on_body_entered(body: Node2D) -> void:
	var _player = SaveGame.get_player()
	if(_player):
		_player ._set_time_state(TimeState, false)
