extends RefCounted

const BOSSES = ["The Captain","The Behemoth","The Howler"]
const TYPES = {
	"Walker": {start=1,weight=50,hp=60,speed=1.8,power=15,reward=100,color="542347",size=1.,reach=1.04,wait=.8},
	"Runner": {start=2,weight=24,hp=44,speed=4.5,power=10,reward=100,color="ed512e",size=.83,reach=1.12,wait=.52},
	"Armored": {start=3,weight=14,hp=175,speed=1.35,power=30,reward=175,color="617291",size=1.18,reach=1.5,wait=1.6},
	"Exploder": {start=4,weight=12,hp=70,speed=2.9,power=42,reward=125,color="ff9526",size=1.,reach=2.8,wait=.95},
	"Spitter": {start=6,weight=13,hp=80,speed=2.25,power=18,reward=150,color="75ed41",size=.94,reach=8.,wait=2.6},
	"Lurker": {start=7,weight=12,hp=95,speed=2.65,power=24,reward=175,color="c080ff",size=.91,reach=5.,wait=2.4},
	"The Captain": {start=5,weight=0,hp=1150,speed=2.15,power=30,reward=1500,color="39deff",size=1.48,reach=1.6,wait=1.1},
	"The Behemoth": {start=10,weight=0,hp=2200,speed=1.45,power=48,reward=2250,color="ff7731",size=1.72,reach=11.,wait=4.2},
	"The Howler": {start=15,weight=0,hp=1650,speed=1.95,power=22,reward=2500,color="f675ff",size=1.43,reach=1.55,wait=7.}
}
const ACTIVE_CAP = 55
const HP_GROWTH = .055
const SPEED_GROWTH = .026
const BOSS_INTERVAL = 5
const RAGE = 2.3
const BUFF_RADIUS = 6.
const BUFF_TIME = 4.
const BUFF_SPEED = 1.45
const SUMMON_COUNT = 3
const SPIT_SPEED = 6.8

static func roll(wave):
	var total = 0
	for k in TYPES:
		if TYPES[k].start<=wave:
			total += TYPES[k].weight
	var pick = randi_range(1,total)
	for k in TYPES:
		if TYPES[k].start<=wave:
			pick -= TYPES[k].weight
			if pick<=0:
				return k
	return "Walker"

static func boss(wave):
	if wave<=0 or wave%BOSS_INTERVAL!=0:
		return ""
	return BOSSES[(int(wave/BOSS_INTERVAL)-1)%BOSSES.size()]
