extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	var game = current_scene
	game.set_physics_process(false)
	var p = game.player
	var dt = 1./60
	for frame in 1200:
		game._physics_process(dt)
		if not game.pack.is_empty():
			var target = game.pack[0]
			p.step(0,Vector3.ZERO,target.position,game.arena.bounds())
			game.shoot()
		if game.points == 500:
			break
		if frame%10==0:
			await process_frame
	assert(game.points == 500 and game.waves.wave == 1 and game.pack.is_empty())
	for frame in 50:
		p.step(dt,Vector3.RIGHT,Vector3.RIGHT*10,game.arena.bounds(),true)
		game._physics_process(dt)
	game.interact()
	assert(game.points == 100 and game.arena.gates[1].open)
	for frame in 245:
		game._physics_process(dt)
	assert(game.waves.wave == 1 and game.pack.is_empty())
	for frame in 10:
		game._physics_process(dt)
	assert(game.waves.wave == 2 and game.pack.size() == 1 and game.waves.pending == 6)
	await create_timer(.8).timeout
	print("PASS full opening round, sprint to gate, payment, five-second break, second round")
	quit()
