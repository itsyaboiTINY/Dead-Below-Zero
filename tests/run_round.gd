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
	assert(game.drop_time == game.DROP_SECONDS)
	var original_pos = p.position
	var original = p.weapon
	var ammo = original.rounds + original.reserve
	p.position = game.drop_pos
	game.tick_drop(dt)
	assert(game.drop_time == 0 and p.firing_weapon == p.minigun)
	assert(p.minigun_time == 12 and not game.Gun.STATS.has("Minigun"))
	p.position = original_pos
	game.shoot()
	assert(p.visual.rotor != null and not p.minigun.fire())
	for i in 100:
		p.step(.06,Vector3.ZERO,Vector3.RIGHT,game.arena.bounds())
		assert(p.minigun.fire())
	assert(p.minigun.remaining == 0 and original.rounds+original.reserve == ammo)
	p.step(6.1,Vector3.ZERO,Vector3.RIGHT,game.arena.bounds())
	p.visual.update_gun()
	assert(p.firing_weapon == original and p.visual.rotor == null)
	game.drop_time = game.DROP_SECONDS
	game.tick_drop(game.DROP_SECONDS)
	assert(game.drop_time == 0 and p.minigun_time == 0)
	print("PASS first drop, pickup, sustained fire, inventory restoration and expiry")
	p.position = game.arena.HEALTH_PACK_POS
	game.tick_drop(dt)
	assert(game.health_pack_ready and p.hp == p.max_hp)
	p.hp = 40
	game.tick_drop(dt)
	game.tick_drop(dt)
	assert(p.hp == 75 and not game.health_pack_ready and game.points == 500)
	p.position = original_pos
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
	assert(game.health_pack_ready and p.hp == 75)
	p.add_perk("Cold Blooded")
	p.position = game.arena.HEALTH_PACK_POS
	game.tick_drop(dt)
	assert(p.hp == 200 and not game.health_pack_ready)
	print("PASS health pack full-health preservation, single use, round restock and perk cap")
	await create_timer(.8).timeout
	print("PASS full opening round, sprint to gate, payment, five-second break, second round")
	quit()
