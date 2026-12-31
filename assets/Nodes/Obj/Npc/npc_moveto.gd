extends CharacterBody2D

signal Dialog_Ended

enum Directions{
	Go = 1,
	Return = -1,
	none = 0
}
@export var ApplyGravity : bool = true
var Direction = Directions.Go
@export var WaitTimeInteract : float = 0.0
@export var SPEED = 50.0
const JUMP_VELOCITY = -400.0
@export var AccX : float = 30.0
@export var NeedToInteract : bool = true
@export var PauseGame : bool = false
@export var PointTo : Marker2D
@onready var InitialX : float = self.position.x
@onready var GoToX : float = PointTo.position.x if PointTo else 0.0
@export var SeePlayerDirection : bool = true
@export var MainSprite : AnimatedSprite2D
var Move : bool = true
@export var Dialogue_Action : String = "npc_lobby1"
@export var OnlyOnce : bool = false
@export var RecordDialogueId : int = 0
@export var RecordOnlyOnce : bool = false
@onready var Player = SaveGame.get_player()
@export var HideAnim : bool = false
var Done : bool = false
var InDialogue : bool = false

@export var ActivateTimed : bool = false
@export var ActivateTime : float = 1.0

@export var Enabled : bool = true

@export var CutOnMaxDistance : bool = true
@export var MaxDistance : float = 250.0

@export var DialogueTrigger: Node
@export var ReEnablePlayerPhysics : bool = true
@export var PlayAnim : bool = false
@export var CustomAnim : AnimationPlayer

@export var PauseAnim : AnimationPlayer
@export var PauseInput : bool = false

func _ready() -> void:
	if(!MainSprite): MainSprite = $Sprite
	DialogueTrigger.Action = Dialogue_Action
	DialogueTrigger.NeedAction = NeedToInteract
	DialogueTrigger.PauseGame = PauseGame
	DialogueTrigger.OnlyOnce = OnlyOnce
	DialogueTrigger.RecordDialogueId = RecordDialogueId
	DialogueTrigger.RecordOnlyOnce = RecordOnlyOnce
	MainSprite.play("hide")
	if(ActivateTimed):
		await get_tree().create_timer(ActivateTime).timeout
		StartDialog()

func StartDialogAnim() -> void:
	print("Playing interact dialogue anim")
	if(MainSprite.animation != "interact"):
		MainSprite.play("interact") 

func StartDialog() -> void:
	await get_tree().create_timer(WaitTimeInteract).timeout
	StartDialogAnim()
	InDialogue = true
	Done = false
	if(Enabled):
		if(CustomAnim):
			CustomAnim.play("InteractDialogue")
		if(PauseAnim):
			PauseAnim.pause()
		if(PauseInput):
			Player.EnableMovement = false
		DialogueTrigger.start_dialog()
	else:
		emit_signal("Dialog_Ended")

func _physics_process(delta: float) -> void:
	if(!Enabled): queue_free()
	if(Done || (!InDialogue && RecordOnlyOnce && SaveGame.GetDialogue(RecordDialogueId))):
		Done = true
		if(MainSprite.animation != "hide"): MainSprite.play("hide")
		return
	if(CutOnMaxDistance && !Move && Player && self.global_position.distance_to(Player.global_position) > MaxDistance):
		Dialogic.end_timeline()
	if not is_on_floor() && ApplyGravity:
		velocity += get_gravity() * delta
	if(PointTo && Move && !HideAnim):
		if(MainSprite.animation != "hide"): MainSprite.play("move")
		MainSprite.speed_scale = velocity.x/SPEED
		$Sprite.scale.x = abs($Sprite.scale.x) if self.global_position.x-GoToX > 0 else abs($Sprite.scale.x)*-1
		if(Direction == Directions.Go): GoToX = PointTo.position.x
		elif(Direction == Directions.Return): GoToX = InitialX
		if(abs(GoToX - self.global_position.x) < 60):
			velocity.x = lerp(velocity.x, 0.0, 5*delta)
			if(abs(velocity.x) < 0.1): Direction *= -1
		elif(GoToX <= self.global_position.x):
			if(abs(velocity.x) < SPEED):
				velocity.x -= AccX*delta
		elif(GoToX >= self.global_position.x):
			if(abs(velocity.x) < SPEED):
				velocity.x += AccX*delta
	else:
		velocity.x = lerp(velocity.x, 0.0, 8*delta)
		if(Player && SeePlayerDirection): MainSprite.scale.x = abs(MainSprite.scale.x) if Player.global_position < MainSprite.global_position else abs(MainSprite.scale.x)*-1 
		#if(MainSprite.animation != "hide"): MainSprite.play("interact")

	move_and_slide()

func _on_timeline_ended():
	if(CustomAnim):
		CustomAnim.stop()
	if(OnlyOnce && HideAnim):
		Done = true
	if(!Player.PlayIntro && ReEnablePlayerPhysics):
		Player._pause_game_no_menu(false)
		if(PlayAnim):
			Player.play_anim_npc("Exit")
	Move = true
	Dialogic.timeline_ended.disconnect(_on_timeline_ended)
	InDialogue = false
	if(PauseAnim): PauseAnim.play()
	Dialog_Ended.emit()
	if(PauseInput):
		Player.EnableMovement = true
