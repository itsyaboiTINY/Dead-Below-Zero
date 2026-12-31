extends SceneTree
func _initialize():
	call_deferred("run")

func run():
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	var g=current_scene
	g.set_physics_process(false)
	var p=g.player
	var sound=g.sound
	assert(sound.music.bus=="Music" and sound.music.stream==sound.samples.music)
	assert(sound.samples.music.resource_path=="res://audio/cold_start.wav")
	assert(sound.samples.music.loop_mode==AudioStreamWAV.LOOP_FORWARD)
	assert(sound.samples.music.loop_end==4608000 and is_equal_approx(sound.samples.music.get_length(),96.0))
	print("PASS Cold Start gameplay music and full-length loop")
	assert(sound.samples.size()==23)
	for id in sound.samples:
		assert(sound.samples[id]!=null and sound.samples[id].get_length()>.025)
	for bus in 4:
		var index=AudioServer.get_bus_index(sound.CHANNELS[bus])
		var old=sound.settings.get_value("mix",sound.CHANNELS[bus])
		sound.volume(bus,0)
		assert(AudioServer.is_bus_mute(index))
		sound.volume(bus,old)
	g.options.toggle()
	assert(paused and g.options.visible)
	g.options.hide()
	paused=false
	for q in 3:
		g.apply_preset(q)
		assert(g.arena.moon.shadow_enabled==(q>0))
		assert(g.arena.snow.amount==[150,370,650][q])
	assert(g.arena.fixtures.size()==9)
	for name in g.Gun.STATS:
		p.acquire(name)
		p.visual.animate(.02)
		assert(p.visual.model==p.visual.MODELS[name])
		g.shoot()
		assert(p.visual.recoil>0)
		p.weapon.reload_mag()
		p.weapon.tick(p.weapon.stats.reload*.5)
		p.visual.animate(.05)
		assert(p.visual.mag.position.y<-.2)
		p.weapon.upgrade([])
		p.visual.update_gun()
		assert(p.visual.key.ends_with("1"))
	for id in g.R.TYPES:
		var z=g.spawn(Vector3.RIGHT*4,id)
		assert(z.visual.body.get_child_count()==6)
		assert(z.visual.chest.mesh!=null)
		z.position.x+=.1
		z.visual.animate(.06)
		assert(z.visual.stride>0)
		z.hit(5,Vector3.RIGHT)
		z.visual.animate(.06)
		assert(z.visual.tint!="")
	p.hp=0
	p.visual.animate(.7)
	assert(p.visual.body.rotation.x< -1.4)
	print("PASS rig instances, locomotion, hit and death poses, all weapons, reload, tiers, 23 audio sources, bus volume, presets and settings")
	quit()
