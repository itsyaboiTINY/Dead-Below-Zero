extends SceneTree
const Records = preload("res://records.gd")

func _initialize():
	var path = "user://dbz_records_test_%d_%d.json" % [OS.get_process_id(),Time.get_ticks_usec()]
	var r = Records.new(path)
	assert(r.top.is_empty() and r.total_kills == 0)
	var file = FileAccess.open(path,FileAccess.WRITE)
	file.store_string("{broken")
	file.close()
	r = Records.new(path)
	assert(r.top.is_empty())
	assert(not r.submit(-1,1,2,3,"Normal"))
	for i in 12:
		assert(r.submit(100*i,12-i,2,12.75-i,["Normal","Casual","Hardcore"][i%3]))
	r = Records.new(path)
	assert(r.best_round == 12 and r.best_score == 1100 and r.total_kills == 24 and r.longest == 12.75)
	assert(r.top.size()==10 and r.top[0].difficulty=="Hardcore")
	for i in 10:
		assert(r.top[i].score==1100-100*i)
	assert(r.submit(1100,4,1,31.5,"Normal"))
	assert(Records.new(path).top[0].round==4)
	file=FileAccess.open(path,FileAccess.WRITE)
	file.store_string('{"version":1,"top":"bad"}')
	file.close()
	r=Records.new(path)
	assert(r.total_kills==24 and r.top[0].round==1)
	assert(r.submit(1400,14,9,21.5,"Casual"))
	assert(Records.new(path).total_kills==33)
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(path+suffix):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("PASS fresh, corrupt, recovery, safe writes, top ten, ties, total kills, best score, completed rounds and longest time")
	quit()
