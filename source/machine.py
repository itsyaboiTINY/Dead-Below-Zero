import bpy, os
bpy.ops.wm.read_factory_settings(use_empty=True)
root=os.path.dirname(os.path.abspath(__file__))
for name,x,h,w,d,t in [('Base',0,.15,1.18,.9,.3),('Cabinet',0,.8,1,.73,1.15),('Hood',0,1.42,1.15,.93,.17),('Pipe L',-.55,.75,.14,.52,1.1),('Pipe R',.55,.75,.14,.52,1.1)]:
    bpy.ops.mesh.primitive_cube_add(size=1, location=(x,0,h))
    obj=bpy.context.object
    obj.name=name
    obj.dimensions=(w,d,t)
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    mod=obj.modifiers.new("Cut edges",'BEVEL')
    mod.width=.055
    m=bpy.data.materials.new(name)
    m.use_nodes=True
    m.node_tree.nodes.get('Principled BSDF').inputs['Base Color'].default_value=(.04,.095,.19,1) if x==0 else (.2,.35,.45,1)
    obj.data.materials.append(m)
bpy.ops.wm.save_as_mainfile(filepath=root+'/machine.blend')
bpy.ops.export_scene.gltf(filepath=root+'/../maps/machine.glb',export_apply=True)
