extends "res://encounter.gd"
var stick_mode=false
var facing=Vector3.FORWARD

func completed():
	return maxi(0,waves.wave-(0 if waves.pending==0 and pack.is_empty() else 1))

func finish():
	if recorded or not Session.tracking: return
	recorded=true
	if elapsed>0 and waves.wave>0:
		if not Session.records.submit(score,completed(),kills,elapsed,Session.difficulty):
			Session.save_warning=true

func leave(restart):
	finish()
	get_tree().paused=false
	if restart:
		get_tree().reload_current_scene()
	else:
		Session.tracking=false
		get_tree().change_scene_to_file("res://menu.tscn")

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST: finish()

func _ready():
	sound.music_path="res://audio/cold_start.wav"
	add_child(sound)
	rules=Session.LEVELS[Session.difficulty]
	waves.spawn_delay=rules.delay
	add_child(arena)
	add_child(player)
	add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 25
	camera.position = home
	camera.look_at(Vector3(0,0,-.5))
	add_child(effects)
	add_child(hud)
	add_child(options)
	Input.set_default_cursor_shape(Input.CURSOR_CROSS)

func apply_preset(index):
	quality=index
	arena.preset(index)
	RenderingServer.directional_shadow_atlas_set_size([512,1024,2048][index],true)

func _input(event):
	if ended:
		if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ENTER and options.primary_focused():
			get_viewport().set_input_as_handled()
			leave(true)
		return
	if options.visible: return
	if event is InputEventMouseMotion or event is InputEventMouseButton: stick_mode=false
	if event.is_action_pressed("pad_reload"): player.weapon.reload_mag()
	if event.is_action_pressed("pad_use"): interact()
	if event.is_action_pressed("pad_swap"): player.equip(1-player.slot)
	if not ended and event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		player.equip(1-player.slot)
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1: player.equip(0)
			KEY_2: player.equip(1)
			KEY_R: player.weapon.reload_mag()
			KEY_E: interact()
			KEY_N:
				effects.show_damage = not effects.show_damage
				effects.numbers.clear()
				message("Damage numbers " + ("ON" if effects.show_damage else "OFF"))

func interact():
	if at_loader():
		player.board_loader()
		loader_round = waves.wave+Gun.LOADER.return_rounds
		sound.play("power")
		message("LOADER   /   Sprint to slam")
		return
	var paid=points
	var before=arena.powered
	var current=player.weapon
	var count=current.rounds+current.reserve
	Shop.buy(self)
	if before!=arena.powered: sound.play("power")
	elif paid!=points or current!=player.weapon or count!=current.rounds+current.reserve: sound.play("buy")

func _physics_process(dt):
	effects.advance(dt,camera,home)
	notice_time -= dt
	hud.queue_redraw()
	if ended:
		return
	elapsed+=dt
	var move = Vector3(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),0,
		int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	var walk=Session.pad.move()
	move+=Vector3(walk.x,0,walk.y)
	var aim=Session.pad.aim()
	if not aim.is_zero_approx():
		stick_mode=true
		facing=Vector3(aim.x,0,aim.y).normalized()
	var target = aim_point(get_viewport().get_mouse_position())
	if stick_mode: target=player.position+facing*1000.
	var bounds = arena.bounds()
	var previous = player.position
	player.step(dt,move,target,bounds,Input.is_key_pressed(KEY_SHIFT) or Input.is_action_pressed("pad_sprint"))
	player.position = arena.constrain(previous,player.position)
	tick_drop(dt)
	if player.loader_time > 0 and player.slam_cooldown <= 0 and (Input.is_key_pressed(KEY_SHIFT) or Input.is_action_pressed("pad_sprint")):
		slam()
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_action_pressed("pad_fire"):
		shoot()
	var old_round = waves.wave
	if waves.tick(dt,pack.size()):
		var model = R.boss(waves.wave) if old_round!=waves.wave else ""
		spawn(arena.spawn_point(player.position),model if model else R.roll(waves.wave))
	if old_round!=waves.wave:
		health_pack_ready = true
		sound.play("round",-11)
	simulate(dt,bounds)
	if player.revived:
		sound.play("revive")
		player.revived = false
		message("Second Chance   /   Revived")
	ended = player.hp <= 0
	if ended:
		sound.music.stop()
		sound.play("death")
		finish()
		options.open("over")

func slam():
	if player.loader_time <= 0 or player.slam_cooldown > 0: return
	player.slam_cooldown = Gun.LOADER.slam_interval
	var radius = Gun.LOADER.slam_radius
	sound.play("pump",-7,.7)
	effects.shake = -player.aim*.17
	effects.slam_ring(player.position,radius)
	for enemy in pack.duplicate():
		if player.position.distance_squared_to(enemy.position) <= radius*radius and clear_path(player.position,enemy.position):
			strike(enemy,Gun.LOADER.slam_damage,player.position.direction_to(enemy.position))

func strike(enemy,damage,direction):
	if player.insta_time > 0 and not enemy.boss:
		damage = enemy.hp
	effects.impact(enemy.position+Vector3.UP,damage)
	if "Frost Rounds" in player.perks:
		enemy.slow = Catalog.LIST["Frost Rounds"].duration
	enemy.hit(damage,direction)
	if enemy.hp == 0:
		remove_enemy(enemy,true)

func shoot():
	var gun = player.firing_weapon
	if not gun.fire():
		if gun.rounds==0 and gun.remaining<=0: sound.play("empty")
		return
	var stats = gun.stats
	var origin = player.position+Vector3.UP
	player.visual.fire()
	effects.blast(origin,player.aim,stats)
	var hits = {}
	for i in stats.pellets:
		var angle = randf_range(-stats.spread,stats.spread)
		if stats.pellets > 1:
			angle = lerpf(-stats.spread,stats.spread,float(i)/(stats.pellets-1))
		var dir = player.aim.rotated(Vector3.UP,angle)
		var nearest = null
		var distance = stats.reach
		var bounds = arena.bounds()
		for axis in [0,2]:
			if abs(dir[axis]) > .001:
				var edge = bounds[1][axis]+.5 if dir[axis]>0 else bounds[0][axis]-.5
				distance = minf(distance,(edge-origin[axis])/dir[axis])
		distance = arena.ray_limit(origin,dir,distance)
		var pierce = stats.get("pierce",false)
		var second = null
		var second_distance = distance
		for enemy in pack:
			var offset = enemy.position-player.position
			var along = offset.dot(dir)
			if along > 0 and along < second_distance and offset.cross(dir).length() <= .56*enemy.spec.size:
				if along < distance:
					second = nearest if pierce else null
					second_distance = distance if pierce else along
					distance = along
					nearest = enemy
				else:
					second = enemy
					second_distance = along
		if second:
			hits[second] = hits.get(second,0)+stats.damage
			distance = second_distance
		effects.trace(origin,dir,distance,stats.color)
		if nearest:
			hits[nearest] = hits.get(nearest,0)+stats.damage
	if not hits.is_empty(): sound.play("hit",-11)
	for enemy in hits:
		strike(enemy,hits[enemy],player.aim)

func aim_point(mouse):
	var center = camera.unproject_position(Vector3.UP)
	var right = camera.unproject_position(Vector3.UP+Vector3.RIGHT)-center
	var down = camera.unproject_position(Vector3.UP+Vector3.BACK)-center
	return Vector3((mouse.x-center.x)/right.x,0,(mouse.y-center.y)/down.y)





