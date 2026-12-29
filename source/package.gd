extends SceneTree
const OUT = "res://../DeadBelowZero-M4-Windows/"
var pack = PCKPacker.new()

func _initialize():
	assert(pack.pck_start(OUT+"DeadBelowZero.pck")==OK)
	for folder in ["","audio/","actors/","maps/","perks/","weapons/",".godot/imported/"]:
		for file in DirAccess.get_files_at("res://"+folder):
			if file.get_extension() in ["gd","godot","tscn","scn","import","glb","sample","res","ctex"]:
				var path = "res://"+folder+file
				assert(pack.add_file(path,path)==OK)
	assert(pack.flush()==OK)
	var credits = FileAccess.open(OUT+"Godot-licenses.txt",FileAccess.WRITE)
	credits.store_line(Engine.get_license_text())
	for entry in Engine.get_copyright_info():
		credits.store_line(str(entry))
	var licenses = Engine.get_license_info()
	for title in licenses:
		credits.store_line(title)
		credits.store_line(licenses[title])
	credits.close()
	print("PASS packed runtime data")
	quit()

