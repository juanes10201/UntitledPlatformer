@tool
extends Node2D
@export var Var : String = "Shake"
@export var Text : String = ""
@export var ShowOnCondition : bool = false
@export var ConditionVar : String = "Cheats"
@onready var Status : bool = true
@export var Enabled : bool = true

@onready var EnabledStateSprite : AnimatedSprite2D = $EnabledState
@export var TextLabel : RichTextLabel

@export var UnhoveredButtonColor : Color

@onready var StatusButton : Button = $Button

func _process(delta: float) -> void:
	if(TextLabel): TextLabel.text = Text
	if(Engine.is_editor_hint()): return
	
	if(EnabledStateSprite && StatusButton):
		EnabledStateSprite.modulate = Color.WHITE if StatusButton.is_hovered() else UnhoveredButtonColor
	
	var _s = SaveGame.get_config_value(Var)
	if(_s != null): Status = _s
	EnabledStateSprite.animation = str(Status)
	if(ShowOnCondition):
		if(ConditionVar != "" && SaveGame.get_config_value(ConditionVar) == 1):
			Enabled = true
			EnabledStateSprite.animation = str(Status)
			modulate.a = 1
		else:
			Enabled = false
			EnabledStateSprite.animation = "false"
			modulate.a = 0.3

func _ready() -> void:
	var _s = SaveGame.get_config_value(Var)
	print("Condition " + Var + " is " + str(_s))
	if(_s != null): Status = _s
	EnabledStateSprite.animation = str(Status)

func _on_button_pressed() -> void:
	if(!Enabled): return
	print("Config " + Var + " set to " + str(!Status))
	SaveGame.set_config_value(Var, int(!Status))
	Status = !Status
	EnabledStateSprite.animation = str(Status)
