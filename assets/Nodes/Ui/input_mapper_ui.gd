@tool
extends Node2D
@export var Text : String = "Dash"
@export var InputMapName : String = "player_dash" 
@export var NodeKeyboardKeys : Node
@export var LabelText : RichTextLabel

var MappingInput : bool = false
var MappingInputId : int = 0
var MappingOldEvent : InputEvent = null

func _ready() -> void:
	_reload_keys()

func clear_events() -> void:
	InputMap.action_erase_events(InputMapName)
	_reload_keys()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	LabelText.text = Text
	if(MappingInput):
		pass

func _reload_keys() -> void:
	var key_count = 0
	for Child in NodeKeyboardKeys.get_children():
		Child.Count = key_count
		var key : String = get_input_event_key(key_count, InputMapName)
		Child.Event = get_event(key_count, InputMapName)
		print("Setting up key: " + key)
		Child.set_text(key)
		key_count += 1

func _input(event: InputEvent) -> void:
	if event is InputEventKey && event.pressed && !event.echo && MappingInput:
		var keycode = event.keycode  #event.physical_keycode
		var pressed_key : String = OS.get_keycode_string(keycode)
		print("Key pressed: ", pressed_key)
		remap_input(event, MappingInputId)
		MappingInput = false

func _get_keys_events() -> Array:
	#aprendi a usar lambda en godot yayyy
	return InputMap.action_get_events(InputMapName).filter(func(e): return e is InputEventKey)

func _get_non_key_events() -> Array:
	return InputMap.action_get_events(InputMapName).filter(func(e): return !(e is InputEventKey))

func get_events() -> Array:
	return InputMap.action_get_events(InputMapName)

func remap_input(pressed : InputEventKey, slot : int) -> void:
	var NewEvent := InputEventKey.new()
	NewEvent.physical_keycode = pressed.physical_keycode
	
	
	var keys : Array = _get_keys_events()
	for e in _get_keys_events():
		if(e.physical_keycode == pressed.physical_keycode):
			keys.erase(e)
			load_input_from_array(keys)
			_reload_keys()
			return
	keys.remove_at(slot)
	keys.insert(slot, NewEvent)
	
	load_input_from_array(keys)
	
	_reload_keys()

func load_input_from_array(Arr : Array) -> void:
	var Events : Array = _get_non_key_events()
	Events.append_array(Arr)
	InputMap.action_erase_events(InputMapName)
	for e in Events:
		InputMap.action_add_event(InputMapName, e)

func get_input_event_key(InputId : int, InputName : String) -> String:
	var events = InputMap.action_get_events(InputName)
	for event in events:
		if(event is InputEventKey):
			if InputId <= 0:
				return OS.get_keycode_string(event.physical_keycode)
			InputId -= 1
	return ""

func get_event(InputId : int, InputName : String) -> InputEvent:
	var events = InputMap.action_get_events(InputName)
	if(InputId < events.size()):
		return events[InputId]
	return null

func button_was_pressed(id : int, Event : InputEvent) -> void:
	print("Remapping input: " + InputMapName + "; Button id: " + str(id))
	MappingInput = true
	MappingInputId = id
	MappingOldEvent = Event

func _on_interact_button_pressed() -> void:
	clear_events()
		
