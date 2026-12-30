extends Area2D
@export var Text : RichTextLabel
@export var ShowObject : Node2D
@export var HideObject : Node2D
@export var AutoActivate : bool = false
@export var AutoTime : float = 1.0
var Activated : bool = false

func _ready() -> void:
	if(!visible): queue_free()
	if(ShowObject):
		ShowObject.hide()
	if(HideObject):
		HideObject.show()
	if(AutoActivate):
		await get_tree().create_timer(AutoTime).timeout
		_on_body_entered(SaveGame.get_player())

func _on_body_entered(body: Node2D) -> void:
	if(!Activated && body && body.is_in_group("Player") && body.IsMainPlayer):
		play_text()

func play_text() -> void:
	Activated = true
	if(Text):
		Text.animate()
	if(ShowObject):
		if("enter" in ShowObject):
			ShowObject.enter()
		else:
			ShowObject.show()
		await get_tree().create_timer(.5).timeout
	if(HideObject):
		if("exit" in HideObject):
			HideObject.exit()
		else:
			HideObject.hide()
	if($Hologram && $Hologram.animation != "show"): $Hologram.play("show")

func _on_erase_text_body_entered(body: Node2D) -> void:
	if(body && body.is_in_group("Player") && body.IsMainPlayer):
		if(Text):
			Text.Animate = false
			Text.text = ""
		if($Hologram):
			$Hologram.play("hide")
