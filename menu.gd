extends Node3D
const Session=preload("res://session.gd")
var sound=preload("res://sound.gd").new()
var arena=preload("res://maps/quay.gd").new()
var camera=Camera3D.new()
var options=preload("res://settings.gd").new()
var ended=true

func _ready():
	add_child(sound)
	add_child(arena)
	add_child(camera)
	camera.position=Vector3(2,10,11)
	camera.look_at(Vector3(7,0,-4))
	camera.fov=51
	add_child(options)
	options.open("title")
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)

func apply_preset(index):
	arena.preset(index)
	RenderingServer.directional_shadow_atlas_set_size([512,1024,2048][index],true)

func play():
	Session.tracking=true
	get_tree().change_scene_to_file("res://main.tscn")
