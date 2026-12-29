extends RefCounted

const LEVELS={
	"Casual": {health=.78,speed=.85,damage=.7,delay=1.25},
	"Normal": {health=1.,speed=1.,damage=1.,delay=1.},
	"Hardcore": {health=1.25,speed=1.14,damage=1.4,delay=.76}
}
static var difficulty="Normal"
static var tracking=false
static var pad
static var records
static var config_path="user://presentation.cfg"
static var save_warning=false

static func prepare():
	if pad==null: pad=preload("res://controls.gd").new()
	if records==null: records=preload("res://records.gd").new()

static func duration(seconds):
	return "%02d:%02d:%02d" % [int(seconds)/3600,int(seconds/60)%60,int(seconds)%60]

static func number(cfg,group,key,default_value,maximum):
	var value=cfg.get_value(group,key,default_value)
	if typeof(value) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(value) or value<0 or value>maximum:
		value=default_value
	cfg.set_value(group,key,int(value))

static func load_options(cfg):
	prepare()
	if cfg.load(config_path)!=OK: cfg.clear()
	number(cfg,"video","preset",1,2)
	number(cfg,"input","left",20,90)
	number(cfg,"input","right",22,90)
	var mode=cfg.get_value("game","difficulty",difficulty)
	if mode is String and mode in LEVELS: difficulty=mode
	update_pad(cfg)

static func update_pad(cfg):
	pad.set_zones(cfg.get_value("input","left")*.01,cfg.get_value("input","right")*.01)

static func store(cfg):
	cfg.set_value("game","difficulty",difficulty)
	save_warning=cfg.save(config_path)!=OK
