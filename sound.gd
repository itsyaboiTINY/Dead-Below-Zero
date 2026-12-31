extends Node
const Session=preload("res://session.gd")
const CHANNELS=["Master","Music","Effects","Ambience"]
const DEFAULTS=[80,32,82,48]
var samples={}
var voices=[]
var settings=ConfigFile.new()
var empty_delay=0.
var voice_delay=0.
var groan=2.
var machinery
var music
var music_path = "res://audio/music.wav"
var last_reload=null
var rng=RandomNumberGenerator.new()

func _ready():
	Session.load_options(settings)
	for i in CHANNELS.size():
		var bus=CHANNELS[i]
		if AudioServer.get_bus_index(bus)<0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1,bus)
		Session.number(settings,"mix",bus,DEFAULTS[i],100)
		volume(i,settings.get_value("mix",bus,DEFAULTS[i]))
	for id in "pistol smg pump rifle lmg reload switch empty hit step buy round growl roar captain behemoth howler revive death power wind machinery music".split(" "):
		samples[id]=load(music_path if id=="music" else "res://audio/"+id+".wav")
	for i in 20:
		var v=AudioStreamPlayer.new()
		v.bus="Effects"
		add_child(v)
		voices.append(v)
	for id in ["wind","music","machinery"]:
		var loop=AudioStreamPlayer.new()
		loop.stream=samples[id]
		loop.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
		loop.stream.loop_end=loop.stream.get_length()*loop.stream.mix_rate
		loop.bus="Music" if id=="music" else "Ambience"
		loop.volume_db=-10
		if id=="music":
			music=loop
			if music_path=="res://audio/cold_start.wav":
				loop.volume_db=-5
		add_child(loop)
		if DisplayServer.get_name()!="headless": loop.play()
		if id=="machinery": machinery=loop

func volume(index,value):
	var bus=CHANNELS[index]
	var id=AudioServer.get_bus_index(bus)
	settings.set_value("mix",bus,value)
	AudioServer.set_bus_mute(id,value==0)
	AudioServer.set_bus_volume_db(id,linear_to_db(maxf(.001,value*.01)))

func play(id,db=-7.,pitch=1.):
	if DisplayServer.get_name()=="headless": return
	if id=="empty":
		if empty_delay>0: return
		empty_delay=.42
	for v in voices:
		if not v.playing:
			v.stream=samples[id]
			v.volume_db=db
			v.pitch_scale=pitch*rng.randf_range(.966,1.034)
			v.play()
			return

func voice(id,db):
	if voice_delay<=0:
		play(id,db)
		voice_delay=.72

func _process(dt):
	var game=get_parent()
	empty_delay-=dt
	voice_delay-=dt
	groan-=dt
	if game.ended: return
	var p=game.player
	if groan<0 and not game.pack.is_empty():
		groan=rng.randf_range(1.9,4.4)
		voice("growl",-14)
	var w=p.weapon
	if w.remaining>0:
		if last_reload!=w:
			play("reload",-9,clampf(1.35/w.stats.reload,.76,1.35))
			last_reload=w
	else: last_reload=null
	machinery.volume_db=-26+absf(p.position.x)*.88+(4 if game.arena.powered else 0)


