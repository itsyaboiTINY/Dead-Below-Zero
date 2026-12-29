extends RefCounted
const Catalog = preload("res://perks/catalog.gd")
const Gun = preload("res://weapons/arsenal.gd")

static func offer(game,shop):
	var p = game.player
	var gun = p.weapon
	var item = shop.item
	var price = shop.price
	var desc = item
	var error = ""
	if item=="Power":
		desc = "Activate power"
		if game.arena.powered: error = "Power online"
	elif item in Catalog.LIST or item=="The Overclocker":
		if not game.arena.powered:
			error = "Activate power in Maintenance Bay"
		elif item in Catalog.LIST:
			desc += "  /  "+Catalog.LIST[item].hint
			if item in p.perks: error = "Already active"
			elif p.perks.size()>=Catalog.LIMIT: error = "Four perks active"
		elif gun.tier>=Gun.TIERS.size()-1:
			error = "Maximum tier"
		else:
			price = Gun.TIERS[gun.tier+1].price
			desc += "  /  "+gun.title+" T"+str(gun.tier+1)
	elif item=="Gate":
		desc = "Open "+("Maintenance Bay" if shop.side<0 else "Storage Yard")
	else:
		var index = p.find_gun(item)
		if item=="Ammo" or index>=0:
			var target = gun if index<0 else p.inventory[index]
			desc = "Refill "+target.title
			if target.rounds==target.stats.mag and target.reserve==target.stats.stock:
				error = "Already full"
		elif p.inventory.size()==2:
			desc += "  /  Replace "+gun.title
		else:
			desc += "  /  Slot 2"
	return {price=price,error=error,text=error if error else "[E]  "+desc+"   "+(str(price)+" PTS" if price else "FREE")}

static func buy(game):
	var p = game.player
	var shop = game.arena.nearby(p.position)
	if shop==null: return
	var request = offer(game,shop)
	if request.error:
		game.message(request.error)
		return
	if game.points<request.price:
		game.message("Need %d more points" % (request.price-game.points))
		return
	game.points -= request.price
	var item = shop.item
	if item in Catalog.LIST:
		p.add_perk(item)
		game.message(item+" active")
		return
	match item:
		"Gate":
			game.arena.unlock(shop)
			game.message("Yard unlocked")
		"Ammo":
			p.weapon.refill()
			game.message("Ammo replenished")
		"Power":
			game.arena.powered = true
			game.message("Power online")
		"The Overclocker":
			p.weapon.upgrade(p.perks)
			game.message(p.weapon.title+"   T"+str(p.weapon.tier))
		_:
			if item=="Mystery":
				var pool = Gun.STATS.keys()
				pool.erase("Pistol")
				for gun in p.inventory:
					pool.erase(gun.title)
				item = pool.pick_random()
			p.acquire(item)
			game.message("Equipped   /   "+item)
