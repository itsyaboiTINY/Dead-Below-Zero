extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	var g = current_scene
	g.set_physics_process(false)
	for shop in g.arena.shops:
		if shop.item=="Gate": g.arena.unlock(shop)
	g.waves.wave=18
	g.player.immunity=10000
	for count in [55,120]:
		while g.pack.size()<count:
			var i = g.pack.size()
			g.spawn(Vector3((i%15-7)*.98,0,(int(i/15)-4)*1.65),["Runner","Walker","Armored","Spitter","Lurker"][i%5])
		var samples = []
		for i in 240:
			var start = Time.get_ticks_usec()
			g.player.position = Vector3(sin(i*.024)*6,0,cos(i*.024)*6)
			g.simulate(1./60,g.arena.bounds())
			samples.append(Time.get_ticks_usec()-start)
			if i%12==0: await process_frame
		samples.sort()
		assert(g.pack.size()==count)
		for z in g.pack: assert(z.position.is_finite())
		print("PASS ",count," enemies / 240 simulation steps median ",samples[120]," us p95 ",samples[228]," us")
	quit()
