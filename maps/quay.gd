extends Node3D
const Art=preload("res://actors/visual.gd")
var lamps=[]
var steam=[]
var snow=CPUParticles3D.new()
var moon=DirectionalLight3D.new()
var climate=Environment.new()
var time=0.
var fixtures={}
var setting=1

func prop(parent,id,pos):
	var model=MeshInstance3D.new()
	model.mesh=fixtures[id]
	model.position=pos
	parent.add_child(model)
	return model

func _ready():
	var parts=preload("res://maps/fixtures.glb").instantiate()
	for part in parts.get_children(): fixtures[part.name]=part.mesh
	parts.free()
	add_child(preload("res://maps/dock.glb").instantiate())
	moon.rotation_degrees=Vector3(-49,-32,0)
	moon.light_color=Color("86b2f9")
	moon.light_energy=.64
	moon.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	moon.directional_shadow_max_distance=52
	moon.shadow_opacity=.68
	add_child(moon)
	var env=WorldEnvironment.new()
	env.environment=climate
	climate.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	climate.ambient_light_color=Color("a1b9e3")
	climate.ambient_light_energy=.37
	climate.fog_light_color=Color("7295bd")
	climate.fog_density=.00135
	climate.fog_sky_affect=.18
	add_child(env)
	var mist=QuadMesh.new()
	mist.size=Vector2(.85,1.05)
	var mat=StandardMaterial3D.new()
	var tex=GradientTexture2D.new()
	tex.fill=GradientTexture2D.FILL_RADIAL
	tex.fill_from=Vector2(.5,.5)
	tex.fill_to=Vector2(.5,.99)
	tex.gradient=Gradient.new()
	tex.gradient.colors=PackedColorArray([Color("bfdaf22a"),Color("a4cced00")])
	mat.albedo_texture=tex
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mist.material=mat
	for x in [-14,14]:
		for z in [-8,8]:
			var lamp=OmniLight3D.new()
			lamp.position=Vector3(x*.91,2.6,z*.87)
			lamp.light_color=Color("ff7e21")
			lamp.omni_range=8.5
			add_child(lamp)
			lamps.append(lamp)
			var vapor=CPUParticles3D.new()
			vapor.position=Vector3(x*1.2,1,z*.64)
			vapor.lifetime=2.9
			vapor.amount=18
			vapor.preprocess=3
			vapor.gravity=Vector3(.55,.35,0)
			vapor.direction=Vector3.UP
			vapor.initial_velocity_min=.65
			vapor.initial_velocity_max=1.1
			vapor.mesh=mist
			vapor.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(vapor)
			steam.append(vapor)
	snow.lifetime=5
	snow.preprocess=5
	snow.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	snow.emission_box_extents=Vector3(24,.1,16)
	snow.position.y=9
	snow.gravity=Vector3(.55,-1,0)
	snow.mesh=BoxMesh.new()
	snow.mesh.size=Vector3(.044,.072,.044)
	snow.mesh.material=Art.shade("e3f7ffba")
	snow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(snow)
	var fill=OmniLight3D.new()
	fill.position=Vector3(0,6,0)
	fill.light_color=Color("ccecff")
	fill.omni_range=13
	fill.light_energy=2.6
	add_child(fill)
	build_yard()

func preset(index):
	setting=index
	snow.amount=[150,370,650][index]
	moon.shadow_enabled=index>0
	climate.fog_enabled=index>0
	for v in steam: v.visible=index>0
	for lamp in lamps: lamp.visible=index>0

func _process(dt):
	time+=dt
	for i in lamps.size():
		lamps[i].light_energy=3.15+.08*sin(time*7.+i)+.36*pow(maxf(0.,cos(time*4.+i)),14)

const Body = preload("res://actors/body.gd")
const Gun = preload("res://weapons/arsenal.gd")
const Catalog = preload("res://perks/catalog.gd")

var powered = false
var shops = []
var blocks = []
var routes = {}
var last_cell = null
var gates = {}
var entries = []

func bounds():
	return [Vector3(-15.1 if gates[-1].open else -8.4,0,-8.1),
		Vector3(15.1 if gates[1].open else 8.4,0,8.1)]

const HEALTH_PACK_POS = Vector3(2.5,0,6.3)
const LOADER_POS = Vector3(0,0,-7.2)

func build_yard():
	for side in [-1,1]:
		var barrier = Node3D.new()
		add_child(barrier)
		barrier.position.x = 9*side
		for z in range(-8,9):
			prop(barrier,"Fence",Vector3(0,0,z))
		gates[side] = {open=false, mesh=barrier}
		station("Gate",9*side,0,400,side)
		for sign_z in [-1,1]:
			var center = Vector3(9*side,0,3.65*sign_z)
			blocks.append(Rect2(center.x-.97,center.z-1.6,1.94,3.2))
			prop(self,"Block",center)
		for z in [-8,8]:
			entry(2.7*side,z,0)
			entry(12*side,z,side)
	station("SMG",-6,-7.8,500)
	station("Pump shotgun",6,-7.8,700)
	station("Assault rifle",-14.8,-3,950,-1)
	station("Harpoon rifle",-14.8,-7, Gun.STATS["Harpoon rifle"].price,-1)
	station("LMG",14.8,-3,1450,1)
	station("Ammo",5,7.8,150)
	station("Mystery",-5,7.8,650)
	station("Pistol",0,7.8,0)

	machine("Power",-14.7,0,-1)
	machine("The Overclocker",14.7,0,1)
	for side in [-1,1]:
		var names = ["Cold Blooded","Quick Hands","Adrenaline","Salvager"] if side<0 else ["Overdrive","Second Chance","Deep Pockets","Frost Rounds"]
		for i in 4:
			machine(names[i],side*[14.7,14.7,10.3,10.3][i],[3.5,7.4,-7.4,7.4][i],side)

func machine(item,x,z,side):
	var rack = Node3D.new()
	var id = "Dynamo" if item=="Power" else ("Forge" if item=="The Overclocker" else "Cabinet")
	prop(rack,id,Vector3.ZERO)
	add_child(rack)
	rack.position = Vector3(x,0,z)
	var data = Catalog.LIST.get(item,{price=0,icon="ON" if item=="Power" else "III",color="ffd444"})
	if id=="Cabinet": Body.box(rack,Vector3(0,1.55,0),Vector3(1.04,.1,.8),data.color,false)
	var icon = Label3D.new()
	icon.text = data.icon if id=="Cabinet" else ""
	icon.font_size = 48
	icon.pixel_size = .014
	icon.modulate = Color("0b1933")
	icon.outline_size = 0
	icon.rotation.x = -PI/2
	icon.position.y = 1.62
	rack.add_child(icon)
	shops.append({item=item,pos=rack.position,price=data.price,side=side,rack=rack,tint=data.color})

func entry(x,z,side):
	# Offset the painted spawn chevron from nearby weapon racks.
	var p = Vector3(x,0,z)
	entries.append({pos=p,side=side})
	for s in [-1,1]:
		var stripe = Body.box(self,p+Vector3(.21*s,.035,0),Vector3(.56,.04,.14),"ff5165",false)
		stripe.rotation.y = -.52*s*sign(z)

func station(item,x,z,price,side=0):
	var rack = Node3D.new()
	add_child(rack)
	rack.position = Vector3(x,0,z)
	var tint = "ffb349" if item=="Gate" else ("cf82ff" if item=="Mystery" else "60f9ff")
	var id={"Mystery":"Cache","Ammo":"Ammo","Gate":"Gate"}.get(item,"Rack")
	prop(rack,id,Vector3.ZERO)
	if Gun.STATS.has(item):
		var gun=Art.part("res://maps/arms.glb",Art.MODELS[item])
		rack.add_child(gun)
		gun.position=Vector3(-.36,.99,0)
		gun.rotation=Vector3(0,-PI/2,PI/2)
		gun.scale=Vector3.ONE*.72
		price = Gun.STATS[item].price
	shops.append({item=item,pos=rack.position,price=price,side=side,rack=rack,tint=tint})

func available(shop):
	if shop.item == "Gate":
		return not gates[shop.side].open
	return shop.side == 0 or gates[shop.side].open

func unlock(shop):
	var gate = gates[shop.side]
	gate.open = true
	last_cell = null
	shop.rack.hide()
	create_tween().tween_property(gate.mesh,"position:y",-1.2,.28)

func nearby(pos):
	var closest = null
	var radius = 2.15
	for shop in shops:
		var d = shop.pos.distance_to(pos)
		if available(shop) and d <= radius:
			closest = shop
			radius = d
	return closest

func constrain(old,pos):
	for b in blocks:
		if b.has_point(Vector2(pos.x,pos.z)):
			if old.x < b.position.x or old.x >= b.end.x:
				pos.x = old.x
			else:
				pos.z = old.z
	return pos

func ray_limit(origin,dir,limit):
	for b in blocks:
		var box = AABB(Vector3(b.position.x+.35,-1,b.position.y+.35),Vector3(1.3,4,2.5))
		var contact = box.intersects_ray(origin,dir)
		if contact != null:
			limit = minf(limit,origin.distance_to(contact))
	return limit

# Share a reverse breadth-first search across all pursuing enemies.
func rebuild(target):
	var cell = Vector2i(roundi(target.x),roundi(target.z))
	if last_cell == cell:
		return
	last_cell = cell
	routes.clear()
	var limits = bounds()
	if abs(cell.x)==9 and abs(cell.y) in [2,3,4,5]:
		cell.y = signi(cell.y)*(1 if abs(cell.y)==2 else 6)
	var queue = [cell]
	routes[cell] = cell
	var i = 0
	while i < queue.size():
		var at = queue[i]
		i += 1
		for step in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
			var n = at + step
			if routes.has(n) or abs(n.y)>8 or n.x<limits[0].x or n.x>limits[1].x:
				continue
			if abs(n.x)==9 and abs(n.y) in [2,3,4,5]:
				continue
			routes[n] = at
			queue.append(n)

func waypoint(pos,target):
	var distance = pos.distance_to(target)
	if distance<.1:
		return target
	var direct = true
	for b in blocks:
		var volume = AABB(Vector3(b.position.x,-1,b.position.y),Vector3(b.size.x,2,b.size.y))
		if volume.intersects_segment(pos,target) != null:
			direct = false
			break
	if direct:
		return target
	var cell = Vector2i(roundi(pos.x),roundi(pos.z))
	if not routes.has(cell):
		cell.y = signi(cell.y)*(1 if abs(cell.y)<=3 else 6)
	var n = routes.get(cell,cell)
	return Vector3(n.x,0,n.y)

func spawn_point(hero):
	var valid = []
	for point in entries:
		if point.side != 0 and not gates[point.side].open:
			continue
		if point.pos.distance_to(hero) >= 6:
			valid.append(point.pos)
	return valid.pick_random()








