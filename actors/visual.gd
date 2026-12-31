extends Node3D
const MODELS = {"Pistol":"Pistol","SMG":"SMG","Assault rifle":"Rifle","Harpoon rifle":"Rifle","Pump shotgun":"Pump","LMG":"LMG"}
const LENGTHS = {"Pistol":.85,"SMG":1.06,"Pump":1.32,"Rifle":1.26,"LMG":1.35}
static var templates = {}
static var blob_mesh
static var overlays = {}
var actor
var hero = false
var body
var chest
var head
var arms = []
var legs = []
var rest
var last
var phase = 0.
var clock = 0.
var stride = 0.
var gun
var model = ""
var key = ""
var bolt
var mag
var equip = 0.
var recoil = 0.
var attack = 0.
var down = 0.
var marker
var tint = ""
var last_state = ""
var tip = 1.55
var foot = false
var lod = 0.
var audio

# Cache scene parts once. Instances share their imported meshes and materials.
static func part(path,id):
	if not templates.has(id):
		var library = load(path).instantiate()
		for obj in library.get_children():
			for child in obj.get_children():
				child.owner = obj
				if path.ends_with("cast.glb"):
					var fabric=child.mesh.surface_get_material(0)
					fabric.emission_enabled=false
					fabric.disable_fog=true
			var packed = PackedScene.new()
			packed.pack(obj)
			templates[obj.name] = packed
		library.free()
	return templates[id].instantiate()

static func shade(color):
	if not overlays.has(color):
		var mat = StandardMaterial3D.new()
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color=Color(color)
		if mat.albedo_color.a<1:
			mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		overlays[color]=mat
	return overlays[color]

func setup(owner_actor,id):
	actor=owner_actor
	audio=actor.get_parent().sound
	hero=id=="Survivor"
	body=part("res://maps/cast.glb",id)
	add_child(body)
	chest=body.get_node(id+"_Torso")
	head=body.get_node(id+"_Head")
	rest=head.position
	for s in ["L","R"]:
		arms.append(body.get_node(id+"_Arm"+s))
		legs.append(body.get_node(id+"_Leg"+s))
	for node in body.get_children():
		if not hero and not actor.boss:
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	last=actor.position
	phase=float(get_instance_id()%47)
	if not blob_mesh:
		blob_mesh=CylinderMesh.new()
		blob_mesh.height=.005
		blob_mesh.top_radius=.57
		blob_mesh.bottom_radius=.57
		blob_mesh.radial_segments=14
		blob_mesh.material=shade("08152875")
	marker=MeshInstance3D.new()
	marker.mesh=blob_mesh
	marker.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	marker.position=Vector3(.035,.075,.065)
	marker.scale.z=.81
	add_child(marker)
	if hero:
		update_gun()
		equip=0.
	return chest

var rotor

func update_gun():
	var w=actor.firing_weapon
	var next=w.title+str(w.tier)
	if key==next: return
	if gun:
		gun.queue_free()
		audio.play("switch",-11)
	key=next
	model="LMG" if w==actor.minigun else MODELS[w.title]
	gun=part("res://maps/arms.glb",model)
	body.add_child(gun)
	bolt=gun.get_node(model+"_Bolt")
	mag=gun.get_node(model+"_Mag")
	gun.get_node(model+"_Core").material_override=shade(w.stats.color)
	tip=.46+LENGTHS[model]
	rotor=null
	if w==actor.minigun:
		rotor=Node3D.new()
		gun.add_child(rotor)
		rotor.position.z=-1.14
		for i in 6:
			var offset=Vector3(.11,0,0).rotated(Vector3.FORWARD,i*TAU/6)
			actor.box(rotor,offset,Vector3(.065,.065,.83),"475569")
			actor.box(rotor,offset+Vector3.FORWARD*.38,Vector3(.07,.07,.06),w.stats.color,false)
		tip=.46+1.55
	gun.position=Vector3(0,.93,-.46)
	equip=.24

func fire():
	update_gun()
	recoil=1.

func animate_weapon(dt):
	update_gun()
	var w=actor.firing_weapon
	if rotor: rotor.rotate_z(dt*recoil*24.)
	var load_time=clampf(w.remaining/w.stats.reload,0,1)
	var reload_arc=sin(PI*load_time)
	equip=maxf(0,equip-dt)
	recoil=maxf(0,recoil-dt*(2.1 if model=="Pump" else 8.))
	var lift=sin(PI*equip/.24)
	var kick=pow(recoil,3)
	gun.position=Vector3(.15*reload_arc,.93+.22*reload_arc-.21*lift,-.46+.19*kick+.16*lift)
	gun.rotation=Vector3(.26*kick+.56*reload_arc-.75*lift,.72*reload_arc+.56*lift,.6*reload_arc)
	bolt.position.z=.29*sin(PI*recoil) if model=="Pump" else .085*kick
	mag.position=Vector3(-.27,-.42,.21)*pow(reload_arc,4)
	arms[0].rotation.x=.22*kick+.58*reload_arc-.9*lift
	arms[1].rotation.x=.21*kick-.77*reload_arc-.82*lift
	arms[1].rotation.y=-.46*reload_arc

var loader
var boots = []
var rams = []

# One articulated cargo frame, parked at the dock or following the pilot.
func build_loader():
	loader = Node3D.new()
	add_child(loader)
	loader.top_level = true
	actor.box(loader,Vector3(0,.76,.1),Vector3(1.32,.38,.86),"253746")
	actor.box(loader,Vector3(0,1.38,.48),Vector3(1.18,1.1,.42),"cc6b22")
	for side in [-1,1]:
		var boot = Node3D.new()
		loader.add_child(boot)
		boots.append(boot)
		boot.position.x = side*.48
		actor.box(boot,Vector3(0,.38,0),Vector3(.39,.62,.48),"718698")
		actor.box(boot,Vector3(0,.16,-.13),Vector3(.52,.3,.86),"203342")
		actor.box(loader,Vector3(side*.66,1.53,.06),Vector3(.47,.49,.96),"ff982a")
		actor.box(loader,Vector3(side*.66,1.79,.06),Vector3(.13,.03,.7),"172330")
		var ram = Node3D.new()
		loader.add_child(ram)
		rams.append(ram)
		ram.position = Vector3(side*.84,1.26,-.47)
		actor.box(ram,Vector3.ZERO,Vector3(.28,.75,.32),"8296aa")
		actor.box(ram,Vector3(0,-.35,-.1),Vector3(.48,.46,.62),"ed812a")
		actor.box(ram,Vector3(0,-.3,-.42),Vector3(.38,.09,.04),"68ffff",false)

func animate_loader(step):
	var game = actor.get_parent()
	var mounted = actor.loader_time > 0 and actor.hp > 0
	var parked = game.loader_ready() and not game.ended
	if not mounted and not parked:
		if loader: loader.hide()
		return
	if not loader: build_loader()
	loader.show()
	loader.global_transform = actor.global_transform if mounted else Transform3D(Basis(Vector3.UP,PI),game.arena.LOADER_POS)
	var slam = clampf(1.-(game.Gun.LOADER.slam_interval-actor.slam_cooldown)/.32,0,1) if mounted else 0.
	for i in 2:
		var swing = step*(1 if i==0 else -1) if mounted else 0.
		boots[i].position.y = maxf(0,swing)*.22
		boots[i].position.z = swing*.28
		rams[i].position.y = 1.26-.5*slam
		rams[i].position.z = -.47-swing*.1-.22*slam

func animate(dt):
	clock+=dt
	if not hero and actor.hp==0: return
	if not hero and not actor.boss and actor.get_parent().quality<2:
		lod+=dt
		if lod<(.032 if actor.get_parent().quality==1 else .049): return
		dt=lod
		lod=0.
	var delta=actor.position-last
	last=actor.position
	var velocity=delta.length()/maxf(dt,.001)
	stride=lerpf(stride,clampf(velocity*.27,0.,1.),minf(dt*13.,1.))
	phase+=dt*(4.+minf(velocity,10.)*1.75)
	var step=sin(phase)*stride
	var hurt=actor.flash*3.2
	body.position.y=abs(step)*.092+.018*sin(clock*3.+phase*.07)
	body.rotation.z=hurt*.6+.035*step
	if not hero and actor.rage>0:
		body.rotation.z+=.055*sin(clock*25.)
	var local=actor.basis.inverse()*delta.normalized()
	for i in 2:
		var swing=step*(1 if i==0 else -1)
		legs[i].rotation.x=-.86*swing*local.z
		legs[i].rotation.z=.7*swing*local.x
	head.position=rest+Vector3(0,.026*sin(clock*3.),-.08*stride)
	head.rotation.x=-.13*stride+hurt
	if hero:
		animate_loader(step)
		if actor.hp<=0:
			down=minf(1.,down+dt*1.8)
			body.rotation.x=-1.49*down*down
			body.position.y=.23*down
			arms[0].rotation.x=-down
			return
		chest.rotation.x=-.12*stride+hurt
		if stride>.42 and foot!=(step>0):
			foot=step>0
			audio.play("step",-17)
		animate_weapon(dt)
		return
	var state=actor.state
	var accent=""
	if actor.slow>0: accent="48ceffa0"
	if actor.buff>0: accent="fd55ec92"
	if actor.rage>0: accent="ff3300ad"
	if actor.flash>0: accent="ffbf8580"
	if accent!=tint:
		tint=accent
		for part_node in body.get_children():
			part_node.material_overlay=shade(tint) if tint else null
	if state!=last_state:
		if state!="" and not actor.boss: audio.voice("roar",-13)
		last_state=state
	attack=maxf(0,attack-dt*3.)
	var wind=0.
	match state:
		"Charge","Leap","Recover":
			body.position.y-=.19
			wind=-.62
		"Slam","Howl","Blast":
			wind=1.16
			body.rotation.z+=.08*sin(clock*26)
		"Dash":
			wind=.52
			if actor.kind=="Lurker": body.position.y+=.55*sin(PI*clampf(actor.timer*16./actor.spec.reach,0.,1.))
		"Spit": head.rotation.x=.4*sin(clock*12.)
	body.rotation.x=-.12*stride+wind*.21-.34*attack
	for i in 2:
		arms[i].rotation.x=wind+.42*step*(1 if i==0 else -1)+.72*sin(attack*PI)
		arms[i].rotation.z=(.15+wind*.43)*(1 if i==0 else -1)
	head.rotation.y=.15*sin(clock*2.4+phase*.07)


