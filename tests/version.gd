extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	change_scene_to_file("res://menu.tscn")
	await process_frame
	await process_frame
	var ui = current_scene.options
	assert(current_scene.sound.samples.music.resource_path=="res://audio/music.wav")
	var version = "v" + str(ProjectSettings.get_setting("application/config/version"))
	for page in ["title", "credits", "settings"]:
		ui.open(page)
		var found = false
		for child in ui.panel.get_children():
			if child is Label and child.text.contains(version) and child.is_visible_in_tree():
				found = true
		if not found:
			push_error("Missing version on " + page)
			quit(1)
			return
		print("PASS ", page, " ", version)
	quit()
