extends Node2D
@export var ShadowLight : PointLight2D

func enter() -> void:
	if($AudioLights): $AudioLights.play()
	if(ShadowLight):
		ShadowLight.hide()
	show()

func exit() -> void:
	hide()
