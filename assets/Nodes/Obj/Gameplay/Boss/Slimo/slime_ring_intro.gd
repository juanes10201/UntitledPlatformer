extends Area2D

@export var CutOnDistance : bool = false
@export var CutDistance : float = 200.0
@onready var Player = SaveGame.get_player()
@export var OnlyOnce : bool = false
@export var Enabled : bool = true
@export var AutoStart : bool = false
@export var RecordDialogueId : int = 1

@export var MaxAmountTimes : int = -1 

func _ready() -> void:
	if(AutoStart):
		play_anim()

func _process(delta: float) -> void:
	if(!Enabled): queue_free()
	if($AnimationPlayer.is_playing() && CutOnDistance && position.distance_to(Player.position) >= CutDistance):
		$AnimationPlayer.stop()

func _on_body_entered(body: Node2D) -> void:
	play_anim()

func play_anim(anim : String = "RingIntro") -> void:
	if(!Enabled): return
	if(MaxAmountTimes == 0): return
	if(!OnlyOnce || !SaveGame.GetDialogue(RecordDialogueId) ):
		force_play_anim(anim)

func force_play_anim(anim : String = "RingIntro") -> void:
	print("Playing anim")
	MaxAmountTimes -= 1
	SaveGame.SetDialogue(RecordDialogueId)
	$AnimationPlayer.play(anim)
