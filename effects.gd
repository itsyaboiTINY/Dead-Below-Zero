extends Node3D
const Body = preload("res://actors/body.gd")
var shake := Vector3.ZERO
var numbers := []
var show_damage := true
func blast(origin,dir,stats):
	shake=-dir*stats.kick
	var game=get_parent()
	var rig=game.player.visual
	game.sound.play(rig.model.to_lower(),-9)
	var muzzle=origin+dir*rig.tip
	var flare=Body.box(self,muzzle,Vector3(.16,.17,.49),stats.color,false)
	flare.look_at(muzzle+dir)
	for side in [-1,1]:
		var jet=Body.box(flare,Vector3(.115*side,0,-.05),Vector3(.058,.07,.41),"fff4bc",false)
		jet.rotation.y=-.62*side
	var light = OmniLight3D.new()
	light.light_color = Color("ffb542")
	light.light_energy = .8 if game.quality else 0.
	light.omni_range = 2.25
	flare.add_child(light)
	fade(flare,.078)

func slam_ring(at,radius):
	var ring = MeshInstance3D.new()
	var mesh = TorusMesh.new()
	mesh.inner_radius = radius-.12
	mesh.outer_radius = radius
	mesh.rings = 36
	mesh.ring_segments = 6
	mesh.material = preload("res://actors/visual.gd").shade("65eaff")
	ring.mesh = mesh
	add_child(ring)
	ring.position = at+Vector3.UP*.16
	ring.scale = Vector3.ONE*.25
	var pulse = create_tween()
	pulse.tween_property(ring,"scale",Vector3.ONE,.16)
	pulse.tween_callback(ring.queue_free)

func fade(node,time):
	var tween = create_tween()
	tween.tween_property(node,"scale",Vector3.ZERO,time)
	tween.tween_callback(node.queue_free)

func trace(origin,dir,distance,tint):
	var start = minf(get_parent().player.visual.tip,distance*.6)
	var ray = Body.box(self,origin+dir*(distance+start)*.5,
		Vector3(.038,.038,distance-start),tint,false)
	ray.look_at(ray.position+dir)
	var tween = create_tween()
	tween.tween_property(ray,"scale",Vector3(.01,.01,1),.085)
	tween.tween_callback(ray.queue_free)

func impact(pos,damage):
	if show_damage:
		numbers.append({pos=pos,amount=damage,life=.58})
	for i in 7:
		var chip = Body.box(self,pos,Vector3.ONE*.13,"ff435c" if i%2 else "ffc493",false)
		var delta = Vector3(randf_range(-.7,.7),randf_range(.15,1),randf_range(-.7,.7))
		create_tween().tween_property(chip,"position",pos+delta,.21)
		fade(chip,.23)

func advance(dt,camera,home):
	camera.position = home + shake
	shake *= -0.72
	for n in numbers:
		n.life -= dt
		n.pos.y += dt*3.
	while not numbers.is_empty() and numbers[0].life <= 0:
		numbers.pop_front()



func tone(kind):
	get_parent().sound.play(kind.trim_prefix("The ").to_lower(),-6)

