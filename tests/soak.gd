extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	seed(77)
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	var g = current_scene
	g.set_physics_process(false)
	g.points=100000
	var p = g.player
	for name in ["Gate","Power","LMG","Overdrive","The Overclocker","The Overclocker","The Overclocker"]:
		for shop in g.arena.shops:
			if shop.item==name:
				p.position=shop.pos
				g.interact()
	p.position=Vector3.ZERO
	assert(p.weapon.tier==3 and g.arena.powered and p.perks.size()==1)
	p.immunity=5000
	var bosses = {}
	var roster = {}
	for frame in 30000:
		g._physics_process(1./60)
		if g.waves.wave>=16: break
		if not g.pack.is_empty():
			var z = g.pack[0]
			roster[z.kind]=true
			if z.boss: bosses[g.waves.wave]=z.kind
			p.step(0.,Vector3.ZERO,z.position,g.arena.bounds())
			if p.weapon.reserve==0: p.weapon.refill()
			g.shoot()
		if frame%50==0:
			await process_frame
	print("Simulated rounds ",g.waves.wave," ",bosses," types ",roster.size())
	assert(g.waves.wave==16 and bosses.size()==3 and roster.size()==9)
	p.immunity=0
	p.bite(999)
	g._physics_process(.016)
	assert(g.ended)
	var key = InputEventKey.new()
	key.keycode=KEY_ENTER
	key.pressed=true
	g._input(key)
	await process_frame
	await process_frame
	var next = current_scene
	assert(not next.arena.powered and next.player.inventory.size()==1 and next.player.weapon.tier==0)
	assert(next.player.perks.is_empty() and next.points==0 and is_equal_approx(next.arena.bounds()[1].x,8.4))
	await create_timer(.5).timeout
	print("PASS 15-round assisted run and complete restart reset")
	quit()

