extends SceneTree
var g
func _initialize():
	call_deferred("run")

func snap(id):
	g.hud.queue_redraw()
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	print(id," ",img.get_size())
	img.save_png("res://source/"+id+".png")
	img.resize(960,540,Image.INTERPOLATE_LANCZOS)
	img.save_png("res://source/"+id+"-small.png")

func run():
	root.borderless=true
	root.size=Vector2i(1920,1080)
	seed(37)
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	g=current_scene
	g.set_physics_process(false)
	g.apply_preset(2)
	g.waves.wave=3
	g.points=850
	var p=g.player
	p.step(0,Vector3.ZERO,Vector3(5,0,-3),g.arena.bounds())
	for i in 4:
		g.spawn(Vector3(5,0,-3).rotated(Vector3.UP,i*1.64),["Armored","Walker","Walker","Runner"][i])
	for i in 24:
		g.simulate(.016,g.arena.bounds())
		await process_frame
	await snap("yard")
	for shop in g.arena.shops:
		if shop.item=="Gate": g.arena.unlock(shop)
	g.arena.powered=true
	g.waves.wave=10
	g.points=3250
	p.acquire("Assault rifle")
	p.weapon.upgrade([])
	for item in ["Cold Blooded","Quick Hands","Overdrive","Adrenaline"]: p.add_perk(item)
	g.spawn(Vector3(-6,0,-3),"The Behemoth")
	g.spawn(Vector3(-2,0,5),"Exploder")
	g.spawn(Vector3(9,0,-6),"Spitter")
	g.spawn(Vector3(6,0,-4),"Lurker")
	g.spawn(Vector3(-10,0,1),"Runner")
	g.spawn(Vector3(11,0,3))
	for i in 30:
		g.simulate(.016,g.arena.bounds())
		p.step(.016,Vector3.ZERO,g.pack[0].position,g.arena.bounds())
		await process_frame
	g.notice_time=0
	g.shoot()
	await snap("charge")
	p.position=Vector3(13.3,0,0)
	p.step(.3,Vector3.ZERO,Vector3(2,0,-5),g.arena.bounds())
	await snap("storage")
	g.options.toggle()
	await snap("settings")
	g.options.hide()
	paused=false
	await create_timer(.7).timeout
	quit()
