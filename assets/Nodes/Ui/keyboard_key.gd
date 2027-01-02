extends Node2D

@export var TextLabel : RichTextLabel
@export var SpriteKeycap : AnimatedSprite2D
@export var KeyButton : Button

@onready var InputMapper : Node = get_parent().get_parent()

@onready var TextSizeBig : float = TextLabel.get_theme_font_size("normal_font_size")
@export var TextSizeSmall : int
@export var MaxLengthSmall : int = 3

@export var UnhoveredKeyColor : Color

var Count : int = 0
var Event : InputEvent = null

var Hovered : bool = false

func set_text(txt : String) -> void:
	print("Set key to: " + str(txt))
	TextLabel.text = txt
	SpriteKeycap.animation = "enabled"
	TextLabel.add_theme_font_size_override("normal_font_size", TextSizeSmall if txt.length() >= MaxLengthSmall else TextSizeBig)
	if(txt == ""):
		remove_text()

func remove_text() -> void:
	SpriteKeycap.animation = "disabled"
	TextLabel.text = ""

func _on_button_pressed() -> void:
	if(InputMapper):
		InputMapper.button_was_pressed(Count, Event)

func _process(delta: float) -> void:
	Hovered = KeyButton.is_hovered()
	SpriteKeycap.modulate = Color.WHITE if Hovered else UnhoveredKeyColor
