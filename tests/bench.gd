extends SceneTree
func _initialize():
	call_deferred("run")

func run():
	root.borderless=true
	root.size=Vector2i(1920,1080)
	seed(404)
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	var g=current_scene
	g.set_physics_process(false)
	if g.has_method("apply_preset"):
		g.apply_preset(int(OS.get_cmdline_user_args()[0]))
	for shop in g.arena.shops:
		if shop.item=="Gate": g.arena.unlock(shop)
	g.arena.powered=true
	g.waves.wave=12
	g.player.acquire("LMG")
	g.player.immunity=999.
	g.spawn(Vector3(6,0,4),"The Behemoth")
	var models=["Walker","Runner","Armored","Spitter","Lurker","Exploder"]
	for i in 35:
		g.spawn(Vector3((i%7-3)*2.,0,(int(i/7)-2)*3.),models[i%6])
	print("Display ",root.size," / ",root.get_texture().get_size()," / ",RenderingServer.get_video_adapter_name())
	print("Framebuffer ",root.get_texture().get_image().get_size())
	var samples=[]
	var last=Time.get_ticks_usec()
	for i in 420:
		var p=g.player
		var dt=1./60.
		var dest=Vector3(cos(i*.02)*5,0,sin(i*.02)*5)
		p.step(dt,p.position.direction_to(dest),g.pack[0].position,g.arena.bounds(),true)
		g.shoot()
		g.simulate(dt,g.arena.bounds())
		while g.pack.size()<36:
			g.spawn(g.arena.spawn_point(p.position),models[i%6])
		g.effects.advance(dt,g.camera,g.home)
		g.hud.queue_redraw()
		await RenderingServer.frame_post_draw
		var now=Time.get_ticks_usec()
		if i>=60: samples.append(now-last)
		last=now
	samples.sort()
	print("36 combatants / 360 frames / median ",samples[180]," us / p95 ",samples[341]," us / draws ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	quit()


