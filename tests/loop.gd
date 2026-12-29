extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	var g = current_scene
	g.set_physics_process(false)
	var p = g.player
	var mark = Vector3(7,1,-3)
	assert(g.aim_point(g.camera.unproject_position(mark)).distance_to(mark-Vector3.UP)<.01)
	p.step(1,Vector3(1,0,1),Vector3.ZERO,g.arena.bounds())
	assert(is_equal_approx(p.position.length(),p.speed))
	p.step(10,Vector3.RIGHT,Vector3.ZERO,g.arena.bounds())
	assert(p.position.x == g.arena.bounds()[1].x)
	p.position = Vector3.ZERO
	p.step(0,Vector3.ZERO,Vector3.RIGHT,g.arena.bounds())
	assert(p.aim == Vector3.RIGHT)
	assert(g.waves.tick(2,0) and g.waves.pending == 4)
	var far = g.spawn(Vector3.RIGHT*6)
	var near = g.spawn(Vector3.RIGHT*3)
	g.shoot()
	assert(near.hp == 25 and far.hp == 60 and p.weapon.rounds == 11)
	g.shoot()
	assert(near.hp == 25)
	p.weapon.tick(.25)
	g.shoot()
	assert(g.points == 100 and g.pack.size() == 1)
	var key = InputEventKey.new()
	key.pressed = true
	key.keycode = KEY_R
	g._input(key)
	p.weapon.tick(.4)
	assert(not p.weapon.fire())
	p.weapon.tick(2)
	assert(p.weapon.rounds == 12)
	for i in 12:
		p.weapon.tick(.25)
		assert(p.weapon.fire())
	assert(p.weapon.remaining > 0 and p.weapon.rounds == 0)
	p.weapon.tick(2)
	far.chase(.2,p,g.pack)
	assert(far.position.x < 6)
	g.waves.pending = 0
	g.shoot()
	p.weapon.tick(.25)
	g.shoot()
	assert(g.pack.is_empty() and not g.waves.tick(1,0))
	assert(g.waves.tick(4.1,0) and g.waves.wave == 2 and g.waves.pending == 6)
	g.spawn(Vector3.RIGHT*.95)
	for i in 500:
		g._physics_process(1.0/60)
	assert(g.ended and p.hp == 0)
	key.keycode = KEY_ENTER
	g._input(key)
	await process_frame
	await process_frame
	assert(current_scene.player.hp == 100 and current_scene.points == 0)
	assert(not current_scene.ended and current_scene.pack.is_empty())
	await create_timer(.35).timeout
	print("PASS movement bounds aim damage cooldown kills reload pursuit waves death restart")
	quit()



