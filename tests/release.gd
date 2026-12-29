extends SceneTree
const S=preload("res://session.gd")
const Records=preload("res://records.gd")
var path="user://release_test_"+str(OS.get_process_id())
func _initialize():
	call_deferred("run")

func event(e):
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func tap(code,joy=false):
	var e
	if joy:
		e=InputEventJoypadButton.new()
		e.button_index=code
	else:
		e=InputEventKey.new()
		e.keycode=code
		e.physical_keycode=code
	for down in [true,false]:
		e.pressed=down
		event(e.duplicate())

func axis(id,value):
	var e=InputEventJoypadMotion.new()
	e.axis=id
	e.axis_value=value
	event(e)

func wait_scene():
	await process_frame
	await process_frame
	await process_frame

func run():
	S.config_path=path+".cfg"
	S.records=Records.new(path+".json")
	var bad=ConfigFile.new()
	bad.set_value("mix","Master","bad")
	bad.set_value("video","preset",12)
	bad.set_value("input","right",-4)
	bad.save(S.config_path)
	change_scene_to_file("res://menu.tscn")
	await wait_scene()
	var ui=current_scene.options
	assert(ui.page=="title" and ui.buttons.size()==7 and ui.current==1)
	assert(current_scene.sound.settings.get_value("mix","Master")==80)
	tap(KEY_DOWN)
	await process_frame
	tap(KEY_ENTER)
	await process_frame
	assert(ui.page=="difficulty")
	tap(JOY_BUTTON_DPAD_UP,true)
	await process_frame
	tap(JOY_BUTTON_A,true)
	await process_frame
	assert(S.difficulty=="Casual" and ui.page=="title")
	for index in [2,3,4,5]:
		ui.buttons[index].pressed.emit()
		assert(ui.page==["scores","settings","controls","credits"][index-2])
		if index==3:
			ui.select(0)
			ui.change(47,1)
			ui.change(28,4)
			ui.change(31,5)
		tap(JOY_BUTTON_B,true)
		assert(ui.page=="title")
	print("PASS menu screens, keyboard navigation, gamepad selection and malformed preferences")
	for mode in S.LEVELS:
		ui.open("difficulty")
		ui.choose(mode)
		tap(JOY_BUTTON_A,true)
		await wait_scene()
		var g=current_scene
		assert(g.has_method("shoot") and g.quality==0)
		assert(g.sound.settings.get_value("mix","Music")==47 and S.difficulty==mode)
		assert(is_equal_approx(InputMap.action_get_deadzone("pad_move_left"),.28))
		assert(is_equal_approx(InputMap.action_get_deadzone("pad_aim_left"),.31))
		g.set_physics_process(false)
		var p=g.player
		g.waves.delay=0
		g._physics_process(.02)
		var enemy=g.pack[0]
		var f=S.LEVELS[mode]
		assert(enemy.max_hp==roundi(60*f.health) and enemy.spec.power==roundi(15*f.damage))
		assert(is_equal_approx(enemy.speed,1.8*f.speed))
		assert(is_equal_approx(g.waves.delay,.82*f.delay))
		tap(KEY_W)
		var key=InputEventKey.new()
		key.keycode=KEY_W
		key.physical_keycode=KEY_W
		key.pressed=true
		event(key.duplicate())
		var before=p.position
		g._physics_process(.02)
		assert(p.position.z<before.z)
		key.pressed=false
		event(key.duplicate())
		axis(JOY_AXIS_LEFT_X,1.)
		axis(JOY_AXIS_RIGHT_Y,-1.)
		axis(JOY_AXIS_TRIGGER_RIGHT,1.)
		g._physics_process(.03)
		assert(p.position.x>0 and p.aim.z<-.99 and p.weapon.rounds==11)
		axis(JOY_AXIS_LEFT_X,0.)
		axis(JOY_AXIS_RIGHT_Y,0.)
		axis(JOY_AXIS_TRIGGER_RIGHT,0.)
		tap(JOY_BUTTON_X,true)
		assert(p.weapon.remaining>0)
		p.acquire("LMG")
		tap(JOY_BUTTON_Y,true)
		assert(p.slot==0)
		p.position=Vector3(8,0,0)
		g.points=400
		tap(JOY_BUTTON_A,true)
		assert(g.arena.gates[1].open and g.points==0)
		tap(JOY_BUTTON_START,true)
		assert(paused and g.options.page=="pause")
		g.set_physics_process(true)
		var elapsed=g.elapsed
		await physics_frame
		await physics_frame
		assert(g.elapsed==elapsed)
		tap(KEY_ESCAPE)
		assert(not paused)
		g.set_physics_process(false)
		g.waves.pending=0
		g.remove_enemy(enemy,true)
		g.points=0
		p.hp=0
		g._physics_process(.02)
		assert(g.options.page=="over" and g.score==100 and g.completed()==1)
		tap(KEY_ENTER)
		await wait_scene()
		g=current_scene
		assert(g.player.hp==100 and g.kills==0 and g.score==0 and not g.ended)
		tap(KEY_ESCAPE)
		g.options.buttons[-1].pressed.emit()
		await wait_scene()
		ui=current_scene.options
		assert(ui.page=="title" and not paused)
		print("PASS ",mode," stats, firing, movement, interact, pause, death, restart and menu")
	var saved=Records.new(path+".json")
	assert(saved.top.size()==3 and saved.best_score==100 and saved.total_kills==3 and saved.best_round==1)
	ui.open("scores")
	for suffix in [".json",".json.bak",".cfg"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("PASS score independent of spending, persisted each run exactly once")
	quit()

