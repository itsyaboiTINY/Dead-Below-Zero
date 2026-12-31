extends Node3D
const R = preload("res://actors/roster.gd")
const Body = preload("res://actors/body.gd")
const Catalog = preload("res://perks/catalog.gd")
const Shop = preload("res://shop.gd")
const Gun = preload("res://weapons/arsenal.gd")
const Zombie = preload("res://actors/zombie.gd")
var arena = preload("res://maps/quay.gd").new()
var player = preload("res://actors/player.gd").new()
var waves = preload("res://waves.gd").new()
var effects = preload("res://effects.gd").new()
var pack := []
const Session=preload("res://session.gd")
var rules=Session.LEVELS[Session.difficulty]
var points := 0
var score:=0
var kills:=0
const DROP_SECONDS = 10.0
var drop_time := 0.0
var drop_pos := Vector3.ZERO
var kills_to_drop := 5
var insta_drop := false
var next_insta := false
var loader_round = Gun.LOADER.first_round

func loader_ready():
	return waves.wave >= loader_round and player.loader_time <= 0

func at_loader():
	return loader_ready() and player.position.distance_squared_to(arena.LOADER_POS) <= 3.24
var drop_rng := RandomNumberGenerator.new()
var health_pack_ready := true
var elapsed:=0.
var recorded=false
var camera := Camera3D.new()
var hud = preload("res://hud.gd").new()
var ended := false
var home := Vector3(0,30,17.5)
var notice := ""
var notice_time := 0.


var sound=preload("res://sound.gd").new()
var options=preload("res://settings.gd").new()
var quality=1
var hit_dir=Vector3.ZERO
var bolts = []
var pool = []
var boss = null
var bins = {}

func launch(pos,dir,power):
	var node
	if pool.is_empty():
		node = Body.box(self,Vector3.ZERO,Vector3.ONE*.38,"97ff50",false)
	else:
		node = pool.pop_back()
	node.show()
	node.position = pos+Vector3.UP
	bolts.append({node=node,dir=dir,power=power,life=2.})

func tick_bolts(dt):
	for i in range(bolts.size()-1,-1,-1):
		var shot = bolts[i]
		shot.life -= dt
		var old = shot.node.position
		shot.node.position += shot.dir*R.SPIT_SPEED*dt
		if not clear_path(old,shot.node.position):
			shot.life = 0
		elif shot.node.position.distance_to(player.position+Vector3.UP)<.68:
			if player.immunity<=0: hit_dir=-shot.dir
			player.bite(shot.power)
			shot.life = 0
		if shot.life<=0:
			pool.append(shot.node)
			shot.node.hide()
			bolts.remove_at(i)

func clear_path(a,b):
	return arena.ray_limit(a,a.direction_to(b),a.distance_to(b))>=a.distance_to(b)

func howl(source):
	for z in pack:
		if not z.boss and z.position.distance_to(source.position)<=R.BUFF_RADIUS:
			z.buff = R.BUFF_TIME
	for i in R.SUMMON_COUNT:
		if pack.size()<R.ACTIVE_CAP:
			spawn(arena.spawn_point(player.position),"Runner" if i==0 else "Walker")

func bucket(p):
	return Vector2i(floori(p.x),floori(p.z))

func simulate(dt,bounds):
	tick_bolts(dt)
	arena.rebuild(player.position)
	bins.clear()
	for z in pack:
		var id = bucket(z.position)
		if not bins.has(id):
			bins[id] = []
		bins[id].append(z)
	for z in pack.duplicate():
		var old = z.position
		var goal = player.position
		if z.kind=="The Captain" and z.rage<=0 and old.distance_to(goal)>4.:
			z.patrol_time -= dt
			if z.patrol_time<=0 or z.patrol.distance_to(old)<1:
				z.patrol_time = 3.
				z.patrol = (goal+Vector3(randf_range(-3.,3.),0,randf_range(-3.,3.))).clamp(bounds[0],bounds[1])
			if clear_path(old,z.patrol):
				goal = z.patrol
		var near = []
		var id = bucket(old)
		for x in [-1,0,1]:
			for y in [-1,0,1]:
				var key = id+Vector2i(x,y)
				if bins.has(key):
					near.append_array(bins[key])
		var health = player.hp
		z.chase(dt,player,near,arena.waypoint(old,goal),clear_path(old,player.position))
		if health>player.hp:
			hit_dir=player.position.direction_to(old)
			effects.shake = old.direction_to(player.position)*.15
		var next = z.position.clamp(bounds[0],bounds[1])
		z.position = arena.constrain(old,next)
		if z.state=="Dash" and z.position.distance_to(old)<.01:
			z.state = "Recover"
			z.timer = 1.25
		if z.hp<=0:
			remove_enemy(z,false)

func tick_drop(dt):
	if health_pack_ready and player.position.distance_squared_to(arena.HEALTH_PACK_POS) <= 1.0:
		var restored = player.use_health_pack()
		if restored > 0:
			health_pack_ready = false
			sound.play("buy")
			message("Health pack   +%d HP" % restored)
	if drop_time <= 0: return
	drop_time = maxf(0,drop_time-dt)
	if drop_time > 0 and player.position.distance_squared_to(drop_pos) <= 1.0:
		drop_time = 0
		if insta_drop:
			player.insta_time = Gun.INSTA_SECONDS
			message("INSTA-KILL   /   Bosses resist")
		else:
			player.minigun_time = Gun.MINIGUN_SECONDS
			player.minigun.cooldown = 0
			message("MINIGUN   /   Hold fire")
		sound.play("power")

func remove_enemy(enemy,credit):
	if credit:
		var reward = enemy.spec.reward
		if "Salvager" in player.perks:
			reward = roundi(reward*Catalog.LIST.Salvager.value)
		points += reward
		score += reward
		kills += 1
		if drop_time <= 0 and player.minigun_time <= 0 and player.insta_time <= 0:
			kills_to_drop -= 1
			if kills_to_drop == 0:
				drop_pos = enemy.position
				drop_time = DROP_SECONDS
				insta_drop = next_insta
				next_insta = not insta_drop
				kills_to_drop = drop_rng.randi_range(15,25) if insta_drop else Gun.INSTA_KILLS_REQUIRED
		if enemy.boss:
			message(enemy.kind+" defeated   +"+str(reward))
			boss = null
	pack.erase(enemy)
	if pack.is_empty() and waves.pending == 0:
		waves.delay = waves.BREAK

func spawn(at,model="Walker"):
	var enemy = Zombie.new()
	add_child(enemy)
	enemy.position = at
	enemy.setup(waves.wave,model)
	enemy.max_hp=roundi(enemy.max_hp*rules.health)
	enemy.hp=enemy.max_hp
	enemy.speed*=rules.speed
	enemy.spec=enemy.spec.duplicate()
	enemy.spec.power=roundi(enemy.spec.power*rules.damage)
	pack.append(enemy)
	if enemy.boss:
		boss = enemy
		effects.tone(model)
		message("INCOMING   /   "+model)
	return enemy


func message(value):
	notice = value
	notice_time = 1.4




