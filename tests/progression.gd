extends SceneTree
const Gun = preload("res://weapons/arsenal.gd")
var g

func _initialize():
	call_deferred("run")

func press(code):
	var key = InputEventKey.new()
	key.keycode = code
	key.pressed = true
	g._input(key)

func run():
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	g = current_scene
	g.set_physics_process(false)
	var p = g.player
	var a = g.arena
	assert(p.weapon.title == "Pistol")
	p.step(.5,Vector3.RIGHT,Vector3.ZERO,a.bounds(),true)
	assert(p.position.x > .5*p.speed)
	for i in 100:
		var at = a.spawn_point(p.position)
		assert(abs(at.x)<9 and abs(at.z)==8 and at.distance_to(p.position)>=6)
	assert(g.waves.tick(3,0) and g.waves.banner>0)
	g.waves.tick(1.8,1)
	assert(g.waves.banner == 0)
	p.position = Vector3.ZERO
	p.aim = Vector3.RIGHT
	var z = g.spawn(Vector3.RIGHT*3)
	g.shoot()
	assert(z.stagger.x>0 and z.torso.rotation.x<0)
	var fx = g.effects
	assert(fx.numbers.size()==1 and fx.get_child_count()>=9)
	assert(g.sound.samples.pistol.get_length()>.1 and g.sound.voices.size()==20)
	fx.advance(.016,g.camera,g.home)
	assert(g.camera.position.x<0)
	press(KEY_N)
	assert(fx.numbers.is_empty() and not fx.show_damage)
	p.weapon.tick(.3)
	g.shoot()
	assert(fx.numbers.is_empty() and g.points==100)
	await create_timer(.17).timeout
	assert(z.rotation.x<0)
	await create_timer(.6).timeout
	assert(not is_instance_valid(z))
	press(KEY_N)
	assert(fx.show_damage)
	for shop in a.shops:
		if shop.side and shop.item!="Gate":
			assert(not a.available(shop))
	for shop in a.shops:
		if shop.item!="Gate":
			continue
		p.position = Vector3(8*shop.side,0,0)
		g.points = 399
		press(KEY_E)
		assert(a.available(shop) and g.points==399)
		g.points = 500
		press(KEY_E)
		press(KEY_E)
		assert(not a.available(shop) and g.points==100)
		p.step(1,Vector3.RIGHT*shop.side,Vector3.ZERO,a.bounds())
		assert(abs(p.position.x)>9)
	var seen = {}
	for i in 250:
		var at = a.spawn_point(Vector3.ZERO)
		seen[at]=true
	assert(seen.size()==8)
	g.points = 100000
	for shop in a.shops:
		if not a.available(shop) or shop.item in g.Catalog.LIST or shop.item in ["Power","The Overclocker"]:
			continue
		p.position = shop.pos
		var before = g.points
		if shop.item=="Ammo":
			press(KEY_E)
			assert(g.points==before)
			p.weapon.fire()
			press(KEY_E)
			assert(p.weapon.rounds==p.weapon.stats.mag)
		elif shop.item=="Mystery":
			var rolls = {}
			for i in 30:
				var last = p.weapon.title
				press(KEY_E)
				assert(p.weapon.title!=last and p.weapon.title!="Pistol")
				rolls[p.weapon.title]=true
			assert(rolls.size()>=3 and g.points==before-30*shop.price)
			continue
		else:
			press(KEY_E)
			assert(p.weapon.title==shop.item)
		assert(g.points==before-shop.price)
	p.position = Vector3.ZERO
	p.aim = Vector3.RIGHT
	for model in Gun.STATS:
		p.weapon = Gun.new(model)
		var gun = p.weapon
		var target = g.spawn(Vector3.RIGHT*2)
		g.shoot()
		assert(target.hp==maxi(0,60-gun.stats.damage*gun.stats.pellets))
		assert(not gun.fire())
		gun.tick(gun.stats.interval+.01)
		assert(gun.fire())
		gun.reserve=1
		gun.reload_mag()
		gun.tick(4)
		assert(gun.reserve==0 and gun.rounds==gun.stats.mag-1)
		g.pack.erase(target)
		if target.hp>0:
			target.queue_free()
	await create_timer(.8).timeout
	assert(fx.get_child_count()==0)
	print("PASS sprint entries announcements hit effects audio shake toggle deaths gates shops ammo mystery and all five guns")
	quit()



