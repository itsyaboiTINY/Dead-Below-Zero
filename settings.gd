extends Control
const Session=preload("res://session.gd")
const ICE=Color("78e9fc")
const GOLD=Color("ffc167")
const WHITE=Color("eef7fc")
const MUTED=Color("a8c0ce")
const DARK=Color("071625f5")
var game
var sound
var page=""
var title_screen=false
var buttons=[]
var values=[]
var current=1
var selected
var panel

func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	game=get_parent()
	title_screen=game.has_method("play")
	sound=game.sound
	size=Vector2(1280,720)
	hide()
	current=sound.settings.get_value("video","preset",1)
	game.apply_preset(current)

func rect(x,y,w,h,tint):
	var node=ColorRect.new()
	node.position=Vector2(x,y)
	node.size=Vector2(w,h)
	node.color=tint
	node.mouse_filter=Control.MOUSE_FILTER_IGNORE
	panel.add_child(node)

func text(value,x,y,pt=18,color=WHITE):
	var node=Label.new()
	node.position=Vector2(x,y)
	node.text=value
	node.add_theme_font_size_override("font_size",pt)
	node.modulate=color
	panel.add_child(node)
	return node

func style(tint,edge):
	var box=StyleBoxFlat.new()
	box.bg_color=tint
	box.border_width_left=4
	box.border_color=edge
	box.content_margin_left=19
	return box

func action(caption,x,y,w,callback):
	var b=Button.new()
	b.position=Vector2(x,y)
	b.size=Vector2(w,44)
	b.text=caption
	b.alignment=HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_size_override("font_size",17)
	b.add_theme_stylebox_override("normal",style(Color("142d42"),Color("355971")))
	b.add_theme_stylebox_override("hover",style(Color("25445d"),ICE))
	b.add_theme_stylebox_override("pressed",style(Color("4a5c64"),GOLD))
	b.add_theme_stylebox_override("focus",style(Color("214361"),GOLD))
	b.add_theme_color_override("font_focus_color",GOLD)
	b.add_theme_color_override("font_hover_color",ICE)
	b.pressed.connect(callback)
	panel.add_child(b)
	buttons.append(b)
	return b

func primary_focused():
	return buttons.is_empty() or get_viewport().gui_get_focus_owner() in [null,buttons[0]]

func open(next):
	if panel:
		remove_child(panel)
		panel.queue_free()
	panel=Control.new()
	panel.size=size
	add_child(panel)
	page=next
	buttons=[]
	values=[]
	selected=null
	show()
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	if not title_screen: get_tree().paused=page!="over"
	rect(0,0,1280,720,Color("04112039") if page=="title" else Color("03111fc1"))
	if page=="title":
		rect(0,0,512,720,DARK)
		rect(510,0,2,720,Color("406683"))
		rect(58,58,56,5,GOLD)
		text("QUAY   07     /     ARCTIC SURVIVAL",58,82,15,ICE)
		text("DEAD BELOW",54,105,58)
		text("ZERO",53,162,72,ICE)
		action("PLAY",58,278,390,game.play)
		action("DIFFICULTY     /     "+Session.difficulty.to_upper(),58,331,390,open.bind("difficulty"))
		action("HIGH SCORES",58,384,390,open.bind("scores"))
		action("SETTINGS",58,437,390,open.bind("settings"))
		action("CONTROLS",58,490,390,open.bind("controls"))
		action("CREDITS",58,543,390,open.bind("credits"))
		action("QUIT",58,596,390,get_tree().quit)
		text("v" + str(ProjectSettings.get_setting("application/config/version")) + "     /     LOCAL ARCADE",58,666,14,MUTED)
	else:
		rect(240,43,800,634,DARK)
		rect(240,43,800,4,GOLD if page=="over" else ICE)
		var headings={"pause":"PAUSED","over":"GAME OVER","scores":"HIGH SCORES","controls":"CONTROLS","credits":"CREDITS","difficulty":"DIFFICULTY","settings":"SETTINGS"}
		text(headings[page],292,72,35,GOLD if page=="over" else WHITE)
		text("DBZ    /    v" + str(ProjectSettings.get_setting("application/config/version")),873,88,14,ICE)
		rect(292,132,696,1,Color("324e60"))
		match page:
			"pause","over":
				text(Session.difficulty.to_upper()+"      /      ROUND  %02d" % game.waves.wave,292,161,19,ICE)
				text("%07d" % game.score,288,197,54,GOLD)
				text("POINTS EARNED",292,268,15,MUTED)
				var info=[["CLEARED",str(game.completed())],["KILLS",str(game.kills)],["TIME",Session.duration(game.elapsed)]]
				for i in 3:
					text(info[i][0],292+i*224,317,15,MUTED)
					text(info[i][1],292+i*224,342,29)
				if page=="pause":
					action("RESUME",292,417,696,toggle)
					action("SETTINGS",292,472,696,open.bind("settings"))
				action("RESTART",292,527,696,game.leave.bind(true))
				action("MAIN MENU",292,582,696,game.leave.bind(false))
			"difficulty":
				var descriptions=["Reduced health, speed and damage. More time between spawns.","Original enemy statistics and spawn timing.","Stronger, faster enemies and shorter spawn intervals."]
				for i in 3:
					var mode=Session.LEVELS.keys()[i]
					var b=action(mode.to_upper(),292,180+i*119,696,choose.bind(mode))
					if mode==Session.difficulty: selected=b
					text(descriptions[i],295,231+i*119,16,MUTED)
			"settings": build_settings()
			"scores": scores()
			"controls":
				var rows=[["MOVE","W A S D","Left stick"],["AIM","Mouse","Right stick"],["FIRE","Left mouse","Right trigger"],["SPRINT","Hold Shift","Hold left stick click"],["RELOAD","R","X"],["INTERACT","E","A"],["SWAP","1 / 2 or wheel","Y"],["PAUSE","Escape","Start"],["DAMAGE TEXT","N","Keyboard only"],["MENU","Arrows / Enter / Esc","D-pad / A / B"]]
				for i in rows.size():
					for j in 3: text(rows[i][j],[292,544,754][j],164+i*39,17,ICE if j==0 else WHITE)
			"credits":
				text("DEAD BELOW ZERO",292,190,28,ICE)
				text("Original characters, weapons and industrial scenery",292,259)
				text("Created with Blender 5.3 and procedural Python tools",292,292,17,MUTED)
				text("Original music and sound design",292,351)
				text("Cold Start / OpenAI Sound     Other audio / Python and NumPy",292,384,17,MUTED)
				text("Powered by Godot Engine 4.4.1",292,445)
				text("See Godot-licenses.txt and ASSET-LICENSES.md for notices.",292,478,16,MUTED)
		if page not in ["over","pause"]: action("BACK",292,598,696,back)
	if Session.save_warning: text("Local save unavailable",735,645,14,GOLD)
	if selected==null: selected=buttons[0]
	selected.grab_focus()

func scores():
	var r=Session.records
	text("BEST SCORE     %07d           MOST CLEARED     %d" % [r.best_score,r.best_round],292,155,18,GOLD)
	text("TOTAL KILLS    %d                LONGEST RUN     %s" % [r.total_kills,Session.duration(r.longest)],292,189,17,ICE)
	var cols=[292,350,500,631,747,864]
	for i in 6: text(["#","MODE","SCORE","CLEARED","KILLS","TIME"][i],cols[i],246,14,MUTED)
	if r.top.is_empty(): text("Play a round to post your first score.",292,301)
	for i in r.top.size():
		var row=r.top[i]
		var data=[str(i+1),row.difficulty,"%07d" % row.score,str(int(row.round)),str(int(row.kills)),Session.duration(row.seconds)]
		for j in 6: text(data[j],cols[j],276+i*30,16,GOLD if i==0 else WHITE)

func choose(mode):
	Session.difficulty=mode
	Session.store(sound.settings)
	open("title")

func build_settings():
	text("GRAPHICS",292,156,15,ICE)
	for i in 3:
		var b=action(["LOW","MEDIUM","HIGH"][i],292+i*236,186,222,select.bind(i))
		if i==current: selected=b
	select(current)
	for i in 6:
		var y=271+i*49
		var key=sound.CHANNELS[i] if i<4 else ["left","right"][i-4]
		text(key.to_upper() if i<4 else key.to_upper()+" DEAD ZONE",292,y,16,ICE if i>=4 else WHITE)
		var bar=HSlider.new()
		bar.position=Vector2(493,y)
		bar.size=Vector2(399,24)
		bar.max_value=100 if i<4 else 90
		bar.value=sound.settings.get_value("mix" if i<4 else "input",key)
		bar.value_changed.connect(change.bind(i))
		panel.add_child(bar)
		values.append(text(str(int(bar.value))+"%",921,y,16))

func select(index):
	current=index
	game.apply_preset(current)
	sound.settings.set_value("video","preset",current)
	for i in 3:
		buttons[i].text=(">  " if i==index else "")+["LOW","MEDIUM","HIGH"][i]

func change(value,i):
	if i<4: sound.volume(i,value)
	else:
		sound.settings.set_value("input",["left","right"][i-4],int(value))
		Session.update_pad(sound.settings)
	values[i].text=str(int(value))+"%"

func toggle():
	if not visible:
		open("pause")
	else:
		hide()
		page=""
		get_tree().paused=false
		Input.set_default_cursor_shape(Input.CURSOR_CROSS)

func back():
	if page=="settings": Session.store(sound.settings)
	if page=="pause": toggle()
	elif page=="over": game.leave(false)
	elif page!="title": open("title" if title_screen else "pause")

func _input(event):
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pad_pause"):
		get_viewport().set_input_as_handled()
		if not visible: toggle()
		elif page=="over" and event.is_action_pressed("pad_pause"): return
		else: back()

func _exit_tree():
	if page=="settings": Session.store(sound.settings)
	if not title_screen and is_inside_tree(): get_tree().paused=false
