extends RefCounted

const MOVE = ["pad_move_left","pad_move_right","pad_move_up","pad_move_down"]
const AIM = ["pad_aim_left","pad_aim_right","pad_aim_up","pad_aim_down"]
const UI = ["ui_left","ui_right","ui_up","ui_down"]

func _init():
	for i in 4:
		var direction = -1.0 if i%2==0 else 1.0
		var axis = JOY_AXIS_LEFT_X if i<2 else JOY_AXIS_LEFT_Y
		_axis(MOVE[i],axis,direction)
		_axis(AIM[i],JOY_AXIS_RIGHT_X if i<2 else JOY_AXIS_RIGHT_Y,direction)
		_axis(UI[i],axis,direction)
		_button(UI[i],[JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN][i])
	_axis("pad_fire",JOY_AXIS_TRIGGER_RIGHT,1.)
	_button("pad_sprint",JOY_BUTTON_LEFT_STICK)
	_button("pad_reload",JOY_BUTTON_X)
	_button("pad_use",JOY_BUTTON_A)
	_button("pad_swap",JOY_BUTTON_Y)
	_button("pad_pause",JOY_BUTTON_START)
	_button("ui_accept",JOY_BUTTON_A)
	_button("ui_cancel",JOY_BUTTON_B)
	set_zones(.2,.22)

func _axis(action,axis,value):
	var event=InputEventJoypadMotion.new()
	event.axis=axis
	event.axis_value=value
	_register(action,event)

func _button(action,button):
	var event=InputEventJoypadButton.new()
	event.button_index=button
	_register(action,event)

func _register(action,event):
	event.device=-1
	if not InputMap.has_action(action):
		InputMap.add_action(action,.35)
	if not InputMap.action_has_event(action,event):
		InputMap.action_add_event(action,event)

func set_zones(left,right):
	for action in MOVE:
		InputMap.action_set_deadzone(action,clampf(left,0.,.95))
	for action in AIM:
		InputMap.action_set_deadzone(action,clampf(right,0.,.95))

# get_vector uses the average action dead zone for circular filtering.
func move() -> Vector2:
	return Input.get_vector(MOVE[0],MOVE[1],MOVE[2],MOVE[3])

func aim() -> Vector2:
	return Input.get_vector(AIM[0],AIM[1],AIM[2],AIM[3])
