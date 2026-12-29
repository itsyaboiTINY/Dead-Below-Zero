extends Node3D

var hp := 100
var speed := 6.5
var flash := 0.0
var torso

static func box(parent, pos, dimensions, tint, lit = true):
	var piece := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(tint)
	if not lit:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material = mat
	piece.mesh = mesh
	parent.add_child(piece)
	piece.position = pos
	return piece

var visual

func build(hero):
	visual=preload("res://actors/visual.gd").new()
	add_child(visual)
	var id="Survivor" if hero else get("kind").trim_prefix("The ")
	torso=visual.setup(self,id)

func hurt(amount):
	hp=maxi(0,hp-amount)
	flash=.1

func _process(dt):
	if flash>0: flash-=dt
	if visual: visual.animate(dt)
