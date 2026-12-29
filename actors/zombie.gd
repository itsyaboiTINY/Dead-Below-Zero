extends "res://actors/body.gd"
const R = preload("res://actors/roster.gd")
var kind
var spec
var boss = false
var stagger := Vector3.ZERO
var max_hp
var slow := 0.
var buff := 0.
var rage := 0.
var cooldown := 0.
var state := ""
var timer := 0.
var heading := Vector3.ZERO
var cue
var struck = false
var patrol := Vector3.ZERO
var patrol_time := 0.

func setup(wave,model="Walker"):
	kind = model
	spec = R.TYPES[kind]
	boss = kind in R.BOSSES
	build(false)
	scale = Vector3.ONE*spec.size
	max_hp = roundi(spec.hp*(1+maxi(0,wave-spec.start)*R.HP_GROWTH))
	hp = max_hp
	speed = spec.speed*minf(1.45,1+maxi(0,wave-spec.start)*R.SPEED_GROWTH)
func hit(amount, direction):
	hurt(amount)
	if kind=="The Captain":
		if rage<=0: get_parent().effects.tone(kind)
		rage = R.RAGE
	stagger = direction*(.45 if boss else 3.8)
	torso.rotation.x = -.5

	if hp <= 0:
		if is_instance_valid(cue):
			cue.queue_free()
		var fall = create_tween().set_parallel()
		fall.tween_property(self,"rotation:x",-1.55,.29).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		fall.tween_property(self,"position",position+direction*.55,.29)
		fall.tween_property(self,"scale",Vector3.ZERO,.28).set_delay(.31)
		fall.chain().tween_callback(queue_free)

func warn(action,duration,dir,length):
	state = action
	timer = duration
	heading = dir if dir.length_squared()>.01 else Vector3.FORWARD
	if length>0:
		cue = box(get_parent(),position+heading*length*.5+Vector3.UP*.13,Vector3(.18,.06,length),spec.color,false)
		cue.look_at(cue.position+heading)
		if action=="Charge":
			for side in [-1,1]:
				box(cue,Vector3(side*1.18,0,0),Vector3(.034,.025,length),"ff9952",false)
				for j in 5:
					var arrow=box(cue,Vector3(side*.185,.04,length*.5-1.7-j*1.92),Vector3(.09,.04,.48),"ffda74",false)
					arrow.rotation.y=side*.71
	else:
		cue = Node3D.new()
		get_parent().add_child(cue)
		cue.position = position
		var radius = R.BUFF_RADIUS if action=="Howl" else spec.reach
		for i in 24:
			var dot_pos = Vector3(radius,.12,0).rotated(Vector3.UP,i*TAU/24)
			box(cue,dot_pos,Vector3(.23,.09,.23),spec.color,false)
	if boss:
		get_parent().effects.tone(kind)
		if action=="Howl":
			var ring=MeshInstance3D.new()
			ring.mesh=TorusMesh.new()
			ring.mesh.inner_radius=R.BUFF_RADIUS-.1
			ring.mesh.outer_radius=R.BUFF_RADIUS
			ring.mesh.material=visual.shade("fd7dffbd")
			cue.add_child(ring)
			ring.position.y=.12
			ring.scale=Vector3.ONE*.2
			ring.create_tween().tween_property(ring,"scale",Vector3.ONE,duration)

func resolve(player):
	cue.queue_free()
	cooldown = spec.wait
	var game = get_parent()
	match state:
		"Blast","Slam":
			if position.distance_to(player.position)<=spec.reach and game.clear_path(position,player.position):
				player.bite(spec.power)
			if state=="Blast":
				game.effects.impact(position+Vector3.UP,spec.power)
				hit(hp,Vector3.ZERO)
		"Spit": game.launch(position,heading,spec.power)
		"Leap","Charge":
			timer = spec.reach/16.
			state = "Dash"
			struck = false
			return
		"Howl": game.howl(self)
	state = ""

func chase(dt,player,neighbors,goal=null,visible_target=true):
	torso.rotation.x = move_toward(torso.rotation.x,0,dt*4)
	cooldown -= dt
	rage -= dt
	buff -= dt
	slow -= dt
	if state!="":
		timer -= dt
		if state=="Dash":
			position += heading*16.*dt
			if not struck and position.distance_to(player.position)<1.2 and visible_target:
				player.bite(spec.power)
				struck = true
			if timer<=0:
				state = "Recover"
				timer = 1.25 if boss else .55
		elif timer<=0:
			if state=="Recover":
				state = ""
			else:
				resolve(player)
		return
	var distance = position.distance_to(player.position)
	var toward = position.direction_to(player.position)
	var move = toward if goal==null else position.direction_to(goal)
	if move.length_squared()>.01:
		look_at(position+move)
	if kind=="The Howler" and cooldown<=0:
		warn("Howl",1.15,toward,0)
		return
	if visible_target and cooldown<=0 and distance<=spec.reach:
		match kind:
			"Armored": warn("Slam",.52,toward,0)
			"Exploder": warn("Blast",spec.wait,toward,0)
			"Spitter": warn("Spit",.68,toward,spec.reach)
			"Lurker": warn("Leap",.56,toward,spec.reach)
			"The Behemoth": warn("Charge",1.25,toward,spec.reach)
			_:
				if stagger.length()<1:
					visual.attack=1.
					player.bite(spec.power)
					cooldown = spec.wait if kind!="The Howler" else cooldown
		if state!="":
			return
	if kind=="The Howler" and visible_target and distance<1.4:
		if player.immunity<=0: visual.attack=1.
		player.bite(spec.power)
	if kind=="Spitter" and visible_target and distance<6.:
		move = -toward if distance<3. else Vector3.ZERO
	elif distance<.88:
		move = Vector3.ZERO
	var pace = speed
	if slow>0: pace *= preload("res://perks/catalog.gd").LIST["Frost Rounds"].value
	if buff>0: pace *= R.BUFF_SPEED
	if rage>0: pace *= 2.45
	if kind=="Runner" and distance<4: pace *= 1.25
	for other in neighbors:
		if other != self:
			var offset = position-other.position
			if offset.length_squared()<.81:
				move += offset.normalized()*(.9-offset.length())*4
	position += (move.limit_length()*pace+stagger)*dt
	stagger = stagger.move_toward(Vector3.ZERO,dt*24)


