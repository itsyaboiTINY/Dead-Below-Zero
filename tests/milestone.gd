extends SceneTree
var g
var p
var a
const R = preload("res://actors/roster.gd")
const Gun = preload("res://weapons/arsenal.gd")

func _initialize():
	call_deferred("run")

func fresh():
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	g = current_scene
	g.set_physics_process(false)
	p = g.player
	a = g.arena
	g.points = 200000
	g.waves.wave = 1

func buy(item,side=0):
	for shop in a.shops:
		if shop.item==item and (not side or side==shop.side):
			p.position = shop.pos
			g.interact()
			return
	assert(false)

func key(code):
	var k = InputEventKey.new()
	k.keycode = code
	k.pressed = true
	g._input(k)

func open():
	buy("Gate",-1)
	buy("Gate",1)
	buy("Power")

func test_pickups():
	await fresh()
	for i in 5:
		g.strike(g.spawn(Vector3.RIGHT*2),100,Vector3.RIGHT)
	assert(not g.insta_drop and g.drop_time>0)
	g.tick_drop(g.DROP_SECONDS)
	for i in 10:
		g.strike(g.spawn(Vector3.RIGHT*2),100,Vector3.RIGHT)
	assert(g.insta_drop and g.drop_time>0 and g.kills_to_drop in range(15,26))
	p.position=g.drop_pos
	g.tick_drop(.01)
	assert(p.insta_time==15 and p.minigun_time==0)
	p.position=Vector3.ZERO
	p.aim=Vector3.RIGHT
	var armored=g.spawn(Vector3.RIGHT*2,"Armored")
	var captain=g.spawn(Vector3.RIGHT*4,"The Captain")
	p.step(14.9,Vector3.ZERO,Vector3.RIGHT,a.bounds())
	g.shoot()
	assert(armored.hp==0 and g.kills==16)
	p.weapon.tick(.3)
	g.shoot()
	assert(captain.hp==captain.max_hp-35)
	p.step(.11,Vector3.ZERO,Vector3.RIGHT,a.bounds())
	assert(p.insta_time==0)
	armored=g.spawn(Vector3.RIGHT*2,"Armored")
	p.weapon.tick(.3)
	g.shoot()
	assert(armored.hp==140)
	print("PASS alternating drops, 15s Insta-Kill, boss resistance and expiry")
	await fresh()
	open()
	p.position=a.LOADER_POS
	g.interact()
	assert(p.loader_time==0)
	g.waves.wave=2
	p.visual.animate(.01)
	assert(p.visual.loader.visible)
	var gun=p.weapon
	g.interact()
	p.visual.animate(.01)
	assert(p.loader_time==20 and p.plating==60 and p.weapon==gun)
	p.bite(30)
	assert(p.hp==85 and p.plating==45)
	p.position=Vector3(7.5,0,3.6)
	var blocked=g.spawn(Vector3(10.5,0,3.6))
	var close=g.spawn(Vector3(6,0,3.6),"Armored")
	var distant=g.spawn(Vector3(3,0,3.6))
	g.slam()
	g.slam()
	assert(close.hp==55 and blocked.hp==blocked.max_hp and distant.hp==distant.max_hp)
	p.step(3.,Vector3.ZERO,Vector3.RIGHT,a.bounds())
	g.slam()
	assert(close.hp==0)
	p.bite(100)
	assert(p.hp==30 and p.plating==0 and p.loader_time==0 and not g.loader_ready())
	g.waves.wave=5
	p.position=a.LOADER_POS
	g.interact()
	p.step(20.,Vector3.ZERO,Vector3.RIGHT,a.bounds())
	assert(p.plating==0 and p.loader_time==0 and p.weapon==gun)
	print("PASS loader boarding, armor overflow, slam cover, range, cooldown and return")

func run():
	await test_pickups()
	seed(730)
	await fresh()
	open()
	p.position=Vector3.ZERO
	p.aim=Vector3.RIGHT
	var back_target=g.spawn(Vector3(4,0,0))
	var first_target=g.spawn(Vector3(2,0,0))
	g.shoot()
	assert(first_target.hp==25 and back_target.hp==60)
	await fresh()
	open()
	buy("Harpoon rifle")
	assert(p.weapon.title=="Harpoon rifle")
	p.position=Vector3.ZERO
	p.aim=Vector3.RIGHT
	var far=g.spawn(Vector3(6,0,0))
	var mid=g.spawn(Vector3(4,0,0))
	var near=g.spawn(Vector3(2,0,0))
	var balance=g.points
	g.shoot()
	assert(near.hp==0 and mid.hp==0 and far.hp==60 and g.points==balance+200)
	p.weapon.tick(1.)
	p.position=Vector3(6,0,3.6)
	var front=g.spawn(Vector3(7,0,3.6))
	var behind=g.spawn(Vector3(12,0,3.6))
	g.shoot()
	assert(front.hp==0 and behind.hp==60)
	print("PASS Harpoon rifle nearest pair, rewards and cover")
	await fresh()
	buy("Gate",-1)
	buy("Gate",1)
	var points = g.points
	buy("Cold Blooded")
	buy("The Overclocker")
	assert(not a.powered and p.perks.is_empty() and p.weapon.tier==0 and g.points==points)
	buy("Power")
	assert(a.powered)
	buy("Cold Blooded")
	buy("Quick Hands")
	buy("Adrenaline")
	buy("Overdrive")
	buy("Second Chance")
	buy("Overdrive")
	assert(p.max_hp==200 and p.hp==200 and p.perks.size()==4 and g.points==points-8500)
	assert(is_equal_approx(p.speed,8.125))
	var first = p.weapon
	assert(is_equal_approx(first.stats.interval,.24/1.3) and is_equal_approx(first.stats.reload,.66))
	first.fire()
	buy("SMG")
	var second = p.weapon
	assert(first.rounds==11 and second.rounds==32 and p.slot==1)
	second.fire()
	second.reload_mag()
	key(KEY_1)
	p.step(2,Vector3.ZERO,Vector3.ZERO,a.bounds())
	assert(p.weapon==first and second.reserve==159 and first.reserve==72)
	key(KEY_2)
	assert(p.weapon==second)
	var wheel = InputEventMouseButton.new()
	wheel.pressed = true
	for button in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_UP]:
		wheel.button_index = button
		var old = p.slot
		g._input(wheel)
		assert(p.slot!=old)
	points = g.points
	for i in 3:
		buy("The Overclocker")
		assert(second.tier==i+1 and second.stats.damage==[39,52,78][i])
		assert(second.stats.mag==[40,48,64][i])
		key(KEY_1)
		assert(p.weapon.tier==0 and p.weapon.rounds==11)
		key(KEY_2)
		assert(p.weapon==second)
	buy("The Overclocker")
	assert(points-g.points==30000)
	key(KEY_1)
	buy("LMG")
	assert(p.weapon.title=="LMG" and p.inventory.size()==2 and p.inventory[1]==second)
	print("PASS power prices perks limit inventory replacement wheel slots reload independence and tiers")
	await fresh()
	open()
	points = g.points
	for item in ["Second Chance","Frost Rounds","Salvager","Deep Pockets"]:
		buy(item)
	assert(points-g.points==7000 and p.weapon.stats.stock==108)
	p.bite(150)
	assert(p.hp==100 and not "Second Chance" in p.perks and p.immunity==3.)
	p.bite(200)
	assert(p.hp==100)
	p.position=Vector3.ZERO
	p.aim=Vector3.RIGHT
	var target=g.spawn(Vector3.RIGHT*4)
	g.shoot()
	assert(target.slow>0)
	target.chase(.1,p,g.pack)
	assert(target.position.x>3.89)
	p.weapon.tick(.3)
	points=g.points
	g.shoot()
	assert(g.points==points+125)
	p.immunity=0
	p.bite(200)
	assert(p.hp==0)
	print("PASS one revive protection consumption frost slowdown reserves and bonus points")
	await fresh()
	var seen = {}
	for i in 500:
		assert(R.roll(1)=="Walker")
		seen[R.roll(9)] = true
	assert(seen.size()==6)
	var z = g.spawn(Vector3.RIGHT*2,"Runner")
	z.chase(.1,p,g.pack)
	assert(z.position.x<1.5)
	z.position.x=.9
	z.chase(.01,p,g.pack)
	assert(p.hp==90)
	for model in ["Armored","Exploder","Spitter","Lurker"]:
		await fresh()
		z = g.spawn(Vector3.RIGHT*1.2,model)
		z.chase(.01,p,g.pack)
		assert(z.state!="" and is_instance_valid(z.cue))
		z.chase(1.2,p,g.pack)
		if model=="Spitter":
			assert(g.bolts.size()==1)
			g.tick_bolts(.11)
			assert(g.pool.size()==1)
			g.launch(Vector3.RIGHT*5,Vector3.LEFT,18)
			assert(g.pool.is_empty())
			p.position.z=3
			g.tick_bolts(.73)
			assert(p.hp==82)
		if model=="Lurker":
			assert(z.state=="Dash")
			z.chase(.05,p,g.pack)
		if model=="Exploder": assert(z.hp==0)
		assert(p.hp==100-z.spec.power)
	print("PASS six standard types, spawn gating, telegraphs, attacks, dodge and projectile reuse")
	for wave in [5,10,15,20]:
		await fresh()
		g.waves.wave=wave-1
		g.waves.delay=0
		g._physics_process(.016)
		z=g.boss
		assert(z.kind==R.BOSSES[(int(wave/5)-1)%3])
		z.position=Vector3.RIGHT*5
		if z.kind=="The Captain":
			z.hit(1,Vector3.RIGHT)
			assert(z.rage>0)
			z.chase(2.4,p,g.pack)
			assert(z.rage<=0)
		elif z.kind=="The Behemoth":
			assert(z.state=="Charge" or z.state=="")
			if z.state=="": z.chase(.01,p,g.pack)
			z.heading = Vector3.LEFT
			p.position.z=3
			z.chase(1.3,p,g.pack)
			for i in 43: z.chase(.016,p,g.pack)
			assert(p.hp==100 and z.state=="Recover")
			z.state="Dash"
			z.position=Vector3(1.4,0,3)
			z.timer=.2
			z.chase(.04,p,g.pack)
			assert(p.hp==52)
		else:
			var friend = g.spawn(Vector3.RIGHT*4)
			z.chase(1.3,p,g.pack)
			assert(g.pack.size()==5 and friend.buff>0)
			friend.chase(4.1,p,g.pack)
			assert(friend.buff<=0)
		z.position=Vector3.RIGHT*2
		p.position=Vector3.ZERO
		p.aim=Vector3.RIGHT
		z.hp=1
		points=g.points
		g.shoot()
		assert(g.boss==null and g.points==points+z.spec.reward)
		await create_timer(.65).timeout
	print("PASS scheduled bosses, rage, dodge, charge damage, recovery, summon, buff expiry and kill rewards")
	await fresh()
	open()
	for side in [-1,1]:
		for flank in [-1,1]:
			p.position=Vector3(13*side,0,3.6*flank)
			z=g.spawn(Vector3(6*side,0,3.6*flank))
			assert(not g.clear_path(z.position,p.position))
			for i in 480:
				g.simulate(1./60,a.bounds())
				for b in a.blocks:
					assert(not b.has_point(Vector2(z.position.x,z.position.z)))
			assert(z.position.distance_to(p.position)<1.2)
			g.pack.erase(z)
			z.queue_free()
	print("PASS navigation around four obstacles")
	await create_timer(.5).timeout
	quit()
