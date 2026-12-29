extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	seed(837)
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	current_scene.set_physics_process(false)
	var a = current_scene.arena
	for shop in a.shops:
		if shop.item=="Gate": a.unlock(shop)
	var failed=0
	for i in 240:
		var start = Vector3(randf_range(-15,15),0,randf_range(-8,8))
		var goal = Vector3(randf_range(-15,15),0,randf_range(-8,8))
		for b in a.blocks:
			if b.has_point(Vector2(start.x,start.z)): start.x=0
			if b.has_point(Vector2(goal.x,goal.z)): goal.x=0
		var pos=start
		a.rebuild(goal)
		for j in 500:
			var next = a.waypoint(pos,goal)
			pos = a.constrain(pos,pos.move_toward(next,.1))
			if pos.distance_to(goal)<.8: break
		if pos.distance_to(goal)>=.8:
			if failed<5: print(start," to ",goal," stuck ",pos)
			failed+=1
	print("240 routes / failed ",failed)
	assert(failed==0)
	quit()
