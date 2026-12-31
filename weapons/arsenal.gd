extends RefCounted

const MINIGUN_SECONDS = 12.0
const INSTA_SECONDS = 15.0
const INSTA_KILLS_REQUIRED = 10
const LOADER = {first_round=2,return_rounds=3,duration=20.,armor=60,absorb=.5,pace=.85,
	slam_radius=3.25,slam_damage=120,slam_interval=3.}

# Temporary gear stays outside the Mystery pool.
static func minigun():
	var gun = new("LMG")
	gun.title = "Minigun"
	gun.stats.merge({damage=95,interval=.05,spread=.042,kick=.045,color="ffae39",unlimited=true},true)
	return gun

const STATS = {
	"Harpoon rifle": {mag=5, stock=40, damage=160, interval=.65, reload=2., pellets=1, spread=0., reach=38., kick=.16, pitch=.72, price=1250, pierce=true},
	"Pistol": {mag=12, stock=72, damage=35, interval=.24, reload=1.1, pellets=1, spread=0., reach=34., kick=.055, pitch=1.3, price=0},
	"SMG": {mag=32, stock=160, damage=26, interval=.073, reload=1.35, pellets=1, spread=.032, reach=21., kick=.034, pitch=1.7, price=500},
	"Pump shotgun": {mag=6, stock=42, damage=34, interval=.73, reload=2.1, pellets=8, spread=.21, reach=12., kick=.18, pitch=.65, price=700},
	"Assault rifle": {mag=30, stock=150, damage=54, interval=.125, reload=1.6, pellets=1, spread=.012, reach=36., kick=.075, pitch=1., price=950},
	"LMG": {mag=80, stock=240, damage=62, interval=.105, reload=3.4, pellets=1, spread=.05, reach=33., kick=.095, pitch=.8, price=1450}
}

const Catalog = preload("res://perks/catalog.gd")
const TIERS = [
	{price=0,damage=1.,mag=1.,color="ffe9a3"},
	{price=5000,damage=1.5,mag=1.25,color="56ffff"},
	{price=10000,damage=2.,mag=1.5,color="ff6aff"},
	{price=15000,damage=3.,mag=2.,color="ff762e"}
]
var tier := 0
var title
var stats
var rounds
var reserve
var cooldown := 0.0
var remaining := 0.0

func _init(model="Pistol"):
	title = model
	configure([])
	refill()

func configure(perks):
	stats = STATS[title].duplicate()
	var mod = TIERS[tier]
	stats.damage = roundi(stats.damage*mod.damage)
	stats.mag = ceili(stats.mag*mod.mag)
	stats.color = mod.color
	if "Quick Hands" in perks:
		stats.reload *= Catalog.LIST["Quick Hands"].value
	if "Overdrive" in perks:
		stats.interval /= Catalog.LIST.Overdrive.value
	if "Deep Pockets" in perks:
		stats.stock = int(stats.stock*Catalog.LIST["Deep Pockets"].value)

func upgrade(perks):
	if tier >= TIERS.size()-1:
		return false
	tier += 1
	configure(perks)
	refill()
	return true

func refill():
	rounds = stats.mag
	reserve = stats.stock
	remaining = 0.

func reload_mag():
	if remaining <= 0 and rounds < stats.mag and reserve > 0:
		remaining = stats.reload

func tick(dt):
	cooldown = maxf(0,cooldown-dt)
	if remaining > 0:
		remaining = maxf(0,remaining-dt)
		if remaining == 0:
			var count = mini(stats.mag-rounds,reserve)
			rounds += count
			reserve -= count

func fire():
	if remaining > 0 or cooldown > 0 or rounds == 0:
		return false
	if not stats.get("unlimited",false):
		rounds -= 1
	cooldown = stats.interval
	if rounds == 0:
		reload_mag()
	return true


