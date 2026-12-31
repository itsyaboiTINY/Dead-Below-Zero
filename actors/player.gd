extends "res://actors/body.gd"
const Gun = preload("res://weapons/arsenal.gd")
const Catalog = preload("res://perks/catalog.gd")
var inventory = [Gun.new()]
var slot := 0
var minigun = Gun.minigun()
var minigun_time := 0.0
var insta_time := 0.0
var loader_time := 0.0
var plating := 0
var slam_cooldown := 0.0

func board_loader():
	loader_time = Gun.LOADER.duration
	plating = Gun.LOADER.armor
	slam_cooldown = 0
var firing_weapon:
	get: return minigun if minigun_time > 0 else weapon
var weapon:
	get: return inventory[slot]
	set(value): inventory[slot] = value
var perks = []
var max_hp := 100
var immunity := 0.0
var aim := Vector3.FORWARD
var revived := false

func _ready():
	build(true)

func equip(index):
	if index >= 0 and index < inventory.size():
		slot = index

func find_gun(model):
	for i in inventory.size():
		if inventory[i].title == model:
			return i
	return -1

func acquire(model):
	var i = find_gun(model)
	if i >= 0:
		equip(i)
		weapon.refill()
		return
	var gun = Gun.new(model)
	gun.configure(perks)
	gun.refill()
	if inventory.size() < 2:
		inventory.append(gun)
		slot = 1
	else:
		weapon = gun

func add_perk(item):
	if item in perks or perks.size() >= Catalog.LIMIT:
		return false
	perks.append(item)
	var factor = Catalog.LIST[item].value
	match item:
		"Cold Blooded":
			hp += int(max_hp*(factor-1))
			max_hp = int(max_hp*factor)
		"Adrenaline": speed *= factor
	for gun in inventory:
		gun.configure(perks)
	return true

func step(dt, movement, target, bounds, sprint=false):
	insta_time = maxf(0,insta_time-dt)
	if loader_time > 0:
		loader_time = maxf(0,loader_time-dt)
		slam_cooldown = maxf(0,slam_cooldown-dt)
		if loader_time == 0: plating = 0
	if minigun_time > 0:
		minigun_time = maxf(0,minigun_time-dt)
		minigun.tick(dt)
	for gun in inventory:
		gun.tick(dt)
	immunity -= dt
	var pace = Gun.LOADER.pace if loader_time > 0 else (1.55 if sprint else 1.0)
	position += movement.limit_length() * speed * dt * pace
	position = position.clamp(bounds[0],bounds[1])
	target.y = 0
	if position.distance_to(target) > .01:
		aim = position.direction_to(target)
		look_at(target)

const PACK_HEAL = 35

func use_health_pack():
	if hp <= 0 or hp >= max_hp: return 0
	var restored = mini(PACK_HEAL,max_hp-hp)
	hp += restored
	return restored

func bite(amount):
	if immunity <= 0:
		if plating > 0:
			var absorbed = mini(plating,floori(amount*Gun.LOADER.absorb))
			plating -= absorbed
			amount -= absorbed
			if plating == 0: loader_time = 0
		hurt(amount)
		immunity = .65
		if hp == 0 and "Second Chance" in perks:
			perks.erase("Second Chance")
			hp = max_hp
			immunity = Catalog.LIST["Second Chance"].value
			revived = true
