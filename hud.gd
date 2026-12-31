extends Control

const ICE = Color("71e6ff")
const DARK = Color("081521f5")
const GOLD = Color("ffc069")
const PAPER = Color("effaff")
const FADED = Color("9eb7c9")
const LINE = Color("354b5f")
const ALERT = Color("ff6d64")

func label(x,y,value,size=18,tint=PAPER):
	draw_string(ThemeDB.fallback_font,Vector2(x,y).round(),value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,tint)

func width(value,size):
	return ceilf(ThemeDB.fallback_font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x)

func center(x,y,value,size=18,tint=PAPER):
	label(x-width(value,size)*.5,y,value,size,tint)

func slab(x,y,w,h,tint=DARK,cut=7):
	var r = x+w
	var b = y+h
	draw_colored_polygon(PackedVector2Array([Vector2(x+cut,y),Vector2(r,y),Vector2(r,b-cut),Vector2(r-cut,b),Vector2(x,b),Vector2(x,y+cut)]),tint)

func stripe(x,y,w,h,tint):
	draw_rect(Rect2(x,y,w,h),tint)

func badge(pos,value,tint,size=15):
	var w = width(value,size)+24
	pos.x = clampf(pos.x,12+w*.5,1268-w*.5)
	var x = roundf(pos.x-w*.5)
	var y = roundf(pos.y-size*.5-6)
	slab(x,y,w,size+12,DARK,5)
	stripe(x,y+5,3,size+7,tint)
	center(pos.x,pos.y+size*.36,value,size,tint)

func header(game,p):
	stripe(0,0,1280,57,DARK)
	stripe(0,56,1280,1,LINE)
	for x in [253,469,823,1012]:
		stripe(x,10,1,36,LINE)
	var axis = Vector2(31,28)
	for i in 6:
		var d = Vector2.UP.rotated(i*TAU/6)
		draw_line(axis,axis+d*16,ICE,2,true)
		for s in [-1,1]:
			draw_line(axis+d*8,axis+d*8+d.rotated(s*.79)*7,ICE,1.6,true)
	label(60,35,"DEAD BELOW ZERO",18,PAPER)
	var area = "STARTING YARD"
	if p.position.x < -9: area = "MAINTENANCE BAY"
	if p.position.x > 9: area = "STORAGE YARD"
	label(273,24,area,16)
	var live = game.arena.powered
	stripe(274,34,7,7,ICE if live else GOLD)
	label(288,43,"POWER ONLINE" if live else "POWER OFF  /  WEST",12,ICE if live else GOLD)
	slab(486,6,156,45,Color("2e2d2b"))
	label(503,34,"ROUND",15,GOLD)
	center(602,39,"%02d" % game.waves.wave,29,GOLD)
	center(692,36,"%02d" % (game.waves.pending+game.pack.size()),22,PAPER)
	label(723,34,"HOSTILES",14,FADED)
	label(844,23,"ESC   SETTINGS",13,ICE)
	label(844,43,"N   DAMAGE TEXT",12,FADED)
	label(1035,34,"PTS",15,ICE)
	var score = "%07d" % game.points
	label(1255-width(score,27),38,score,27,PAPER)

func status(game,p):
	stripe(0,654,1280,66,DARK)
	stripe(0,654,1280,1,LINE)
	var tint = ALERT if p.hp<=p.max_hp*.3 else ICE
	stripe(21,673,18,6,tint)
	stripe(27,667,6,18,tint)
	label(50,686,"%03d" % p.hp,25,tint)
	label(110,684,"/ %d HP" % p.max_hp,14,FADED)
	for i in 10:
		stripe(22+i*24,697,21,10,LINE)
		stripe(22+i*24,697,21*clampf(10.*p.hp/p.max_hp-i,0,1),10,tint)
	stripe(280,664,1,46,LINE)
	for i in game.Catalog.LIMIT:
		var x = 300+i*47
		if i<p.perks.size():
			var perk = game.Catalog.LIST[p.perks[i]]
			var ink = Color(perk.color)
			slab(x,668,39,39,ink,8)
			slab(x+2,670,35,35,ink.darkened(.78),7)
			center(x+19,694,perk.icon,19,ink)
		else:
			slab(x,668,39,39,LINE)
			slab(x+1,669,37,37,DARK)
			center(x+19,693,"-",16,FADED)
	if p.minigun_time > 0 or p.insta_time > 0:
		var instant = p.insta_time > 0
		var time_left = p.insta_time if instant else p.minigun_time
		var duration = game.Gun.INSTA_SECONDS if instant else game.Gun.MINIGUN_SECONDS
		var timer_color = ALERT if time_left < 3 else (Color("ff86db") if instant else GOLD)
		label(514,682,("INSTA-KILL" if instant else "MINIGUN")+"   %.1f s" % time_left,18,timer_color)
		stripe(514,695,200,6,LINE)
		stripe(514,695,200*time_left/duration,6,timer_color)
	else:
		label(514,681,"1 / 2   SWITCH      E   USE",13,PAPER)
		label(514,703,"SHIFT   SLAM     R   RELOAD" if p.loader_time>0 else "SHIFT   RUN        R   RELOAD",12,FADED)
	stripe(736,664,1,46,LINE)
	for i in 2:
		var active = p.slot==i
		var y = 680+i*27
		var color = GOLD if active else FADED
		slab(756,y-17,26,22,color if active else LINE,4)
		center(769,y, str(i+1),15,DARK if active else PAPER)
		if i>=p.inventory.size():
			label(796,y,"EMPTY SLOT",14,FADED)
			continue
		var w = p.inventory[i]
		label(796,y,w.title.to_upper(),16 if active else 14,color)
		var tier = Color(w.stats.color) if w.tier else FADED
		label(954,y,"T%d" % w.tier,14,tier)
		if w.remaining>0:
			label(994,y-2,"RELOADING",12,GOLD)
			stripe(994,y+2,82,3,LINE)
			stripe(994,y+2,82*(1-w.remaining/w.stats.reload),3,GOLD)
		else:
			stripe(994,y-8,82,5,LINE)
			stripe(994,y-8,82.*w.rounds/w.stats.mag,5,color)
		var count = "%02d" % w.rounds
		var size = 22 if active else 16
		label(1183-width(count,size),y,count,size,ALERT if not w.rounds else color)
		label(1190,y,"/ %03d" % w.reserve,15,FADED)

func world_labels(game,cam):
	for shop in game.arena.shops:
		if not game.arena.available(shop) or shop.item in game.Catalog.LIST:
			continue
		var pos = cam.unproject_position(shop.pos+Vector3.UP)
		pos.y += 22 if shop.pos.z > 6 else -22
		if shop.item=="Gate": pos.x += shop.side*52
		var caption = shop.item.to_upper()+"  "+(str(shop.price) if shop.price else "FREE")
		if shop.item=="Power": caption = "POWER ON" if game.arena.powered else "POWER"
		if shop.item=="The Overclocker": caption = "OVERCLOCKER"
		badge(pos,caption,Color(shop.tint),13)
	for n in game.effects.numbers:
		var pos = cam.unproject_position(n.pos)
		draw_string_outline(ThemeDB.fallback_font,pos,str(n.amount),HORIZONTAL_ALIGNMENT_LEFT,-1,22,6,Color("111728"))
		label(pos.x,pos.y,str(n.amount),22,GOLD)

func _draw():
	var game = get_parent()
	var p = game.player
	var waves = game.waves
	var cam = game.camera
	world_labels(game,cam)
	if not game.ended:
		if p.loader_time > 0:
			var slam = "SLAM  %.1fs" % p.slam_cooldown if p.slam_cooldown > 0 else "SLAM  SHIFT / L3"
			badge(Vector2(1020,623),"LOADER  %.1fs    ARMOR  %d    %s" % [p.loader_time,p.plating,slam],ICE)
		elif game.loader_ready():
			var dock = cam.unproject_position(game.arena.LOADER_POS)
			badge(dock+Vector2(0,22),"LOADER  /  FREE",ICE,13)
	if game.health_pack_ready and not game.ended:
		var pack_pos = cam.unproject_position(game.arena.HEALTH_PACK_POS)
		var green = Color("70ffac")
		slab(pack_pos.x-18,pack_pos.y-15,36,30,DARK,5)
		stripe(pack_pos.x-11,pack_pos.y-3,22,6,green)
		stripe(pack_pos.x-3,pack_pos.y-11,6,22,green)
		badge(pack_pos+Vector2(0,-32),"HEALTH  +%d" % p.PACK_HEAL,green,13)
	if game.drop_time > 0 and not game.ended:
		var pos = cam.unproject_position(game.drop_pos)
		var tint = ALERT if game.drop_time < 3 else (Color("ff86db") if game.insta_drop else GOLD)
		draw_circle(pos,19,DARK)
		draw_arc(pos,19,-PI/2,TAU*game.drop_time/game.DROP_SECONDS-PI/2,40,tint,3,true)
		for i in 6:
			draw_circle(pos+Vector2.RIGHT.rotated(i*TAU/6+game.drop_time)*10,3,tint)
		var pickup = "INSTA-KILL" if game.insta_drop else "MINIGUN"
		badge(pos+Vector2(0,36 if pos.y<120 else -36),pickup+"  %ds" % ceili(game.drop_time),tint)
	if p.immunity>.4 and not game.ended:
		var attention = clampf((p.immunity-.4)*4.,0.,1.)
		var hit = game.hit_dir
		var origin = cam.unproject_position(p.position+Vector3.UP)
		var d = Vector2(hit.x,hit.z*.86).normalized()
		if d.length_squared()>.1:
			var angle = d.angle()
			draw_arc(origin,49,angle-.61,angle+.61,18,Color(1,.22,.15,attention),5,true)
			draw_colored_polygon(PackedVector2Array([origin+d*66,origin+d.rotated(.16)*51,origin+d.rotated(-.16)*51]),Color(1,.36,.19,attention))
		stripe(0,0,1280,720,Color(1,.1,.1,.105*attention))
	header(game,p)
	status(game,p)
	if game.ended: return
	var boss_live = is_instance_valid(game.boss)
	if boss_live:
		var z = game.boss
		var action = "ENRAGED" if z.rage>0 else z.state.to_upper()
		var ink = Color(z.spec.color)
		slab(470,63,340,43,DARK,8)
		center(640,86,z.kind.to_upper()+"   "+action,16,ink)
		stripe(480,94,320,6,LINE)
		stripe(480,94,320.*z.hp/z.max_hp,6,ink)
	if game.pack.is_empty() and waves.pending == 0:
		badge(Vector2(640,86),"ROUND %02d   IN   %.1f SEC" % [waves.wave+1,maxf(0,waves.delay)],ICE,18)
	elif waves.banner > 0:
		badge(Vector2(640,187 if boss_live else 86),"ROUND   %02d" % waves.wave,GOLD,22)
	var shop = game.arena.nearby(p.position)
	var prompt_y = 495 if p.position.z>3.5 else 550
	if game.notice_time > 0:
		badge(Vector2(640,prompt_y),game.notice,GOLD,17)
	elif game.at_loader():
		badge(Vector2(640,prompt_y),"[E / A]  Pilot loader   /   20s   /   Sprint to slam",ICE,17)
	elif shop != null:
		badge(Vector2(640,prompt_y),game.Shop.offer(game,shop).text,ICE,17)
	if not p.firing_weapon.rounds and p.firing_weapon.remaining<=0:
		badge(Vector2(640,prompt_y-40),"EMPTY   /   Find ammo or the free pistol",GOLD,15)

