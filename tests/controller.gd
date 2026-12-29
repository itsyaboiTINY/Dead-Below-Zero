extends SceneTree
const Pad=preload("res://controls.gd")

func _initialize():
	call_deferred("run")

func axis(code,value):
	var e=InputEventJoypadMotion.new()
	e.axis=code
	e.axis_value=value
	Input.parse_input_event(e.duplicate())
	Input.flush_buffered_events()

func tap(code,action):
	var e=InputEventJoypadButton.new()
	e.button_index=code
	for down in [true,false]:
		e.pressed=down
		Input.parse_input_event(e.duplicate())
		Input.flush_buffered_events()
		assert(Input.is_action_pressed(action)==down,action)

func run():
	var pad=Pad.new()
	var count=InputMap.action_get_events("ui_up").size()
	Pad.new()
	assert(InputMap.action_get_events("ui_up").size()==count)
	tap(JOY_BUTTON_LEFT_STICK,"pad_sprint")
	tap(JOY_BUTTON_X,"pad_reload")
	tap(JOY_BUTTON_A,"pad_use")
	tap(JOY_BUTTON_Y,"pad_swap")
	tap(JOY_BUTTON_START,"pad_pause")
	tap(JOY_BUTTON_A,"ui_accept")
	tap(JOY_BUTTON_B,"ui_cancel")
	for i in 4:
		tap([JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN][i],Pad.UI[i])
	axis(JOY_AXIS_TRIGGER_RIGHT,.15)
	assert(not Input.is_action_pressed("pad_fire"))
	axis(JOY_AXIS_TRIGGER_RIGHT,.8)
	assert(Input.is_action_pressed("pad_fire"))
	axis(JOY_AXIS_TRIGGER_RIGHT,0.)
	assert(not Input.is_action_pressed("pad_fire"))
	pad.set_zones(.4,.1)
	axis(JOY_AXIS_LEFT_X,.3)
	axis(JOY_AXIS_RIGHT_Y,.3)
	assert(pad.move()==Vector2.ZERO and pad.aim().y>0.)
	pad.set_zones(.1,.4)
	assert(pad.move().x>0. and pad.aim()==Vector2.ZERO)
	axis(JOY_AXIS_LEFT_X,-1.)
	axis(JOY_AXIS_LEFT_Y,1.)
	axis(JOY_AXIS_RIGHT_X,1.)
	axis(JOY_AXIS_RIGHT_Y,-1.)
	assert(Input.is_action_pressed("ui_left") and Input.is_action_pressed("ui_down"))
	assert(pad.move().is_equal_approx(Vector2(-1,1).normalized()))
	assert(pad.aim().is_equal_approx(Vector2(1,-1).normalized()))
	for i in 4: axis(i,0.)
	assert(pad.move().is_zero_approx() and pad.aim().is_zero_approx())
	print("PASS synthetic controller sticks, independent dead zones, trigger, buttons, UI and repeat registration")
	quit()

