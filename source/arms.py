"""Five original polar-service weapons. Run in Blender 5 from the project source directory."""
import bpy, os, math, json, struct
from mathutils import Vector
from math import pi
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version=0
folder=os.path.dirname(os.path.realpath(__file__))
scene=bpy.context.scene
black='162133'
steel='64768A'
silver='B3C7D9'
white='ECFBFC'
gold='FBAC36'
ice='6AF9FF'
rubber='25313F'
def color(hexcode):
    return tuple((int(hexcode[i:i+2],16)/255)**2.2 for i in [0,2,4])+(1.,)
def material(name,emissive=False):
    m=bpy.data.materials.new(name)
    m.use_nodes=True
    n=m.node_tree
    bs=n.nodes.get("Principled BSDF")
    if emissive:
        bs.inputs["Base Color"].default_value=color(ice)
        bs.inputs["Emission Color"].default_value=color(ice)
        bs.inputs["Emission Strength"].default_value=.7
    else:
        v=n.nodes.new('ShaderNodeVertexColor')
        v.layer_name='COLOR_0'
        n.links.new(v.outputs["Color"],bs.inputs["Base Color"])
        bs.inputs["Metallic"].default_value=.17
        bs.inputs["Roughness"].default_value=.47
    return m
paint=material('Polar enamel')
core=material('Phase indicator',True)
def part(pos,size,c,section='Body',rot=(0,0,0),cyl=False,bevel=.009):
    if cyl:
        bpy.ops.mesh.primitive_cylinder_add(vertices=12,radius=.5,depth=1)
    else:
        bpy.ops.mesh.primitive_cube_add(size=1)
    o=bpy.context.object
    o.location=pos
    o.scale=size
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    o.rotation_euler=rot
    if bevel:
        b=o.modifiers.new("Edge wear",'BEVEL')
        b.width=min(bevel,min(size)*.25)
        b.segments=1
        bpy.ops.object.modifier_apply(modifier=b.name)
    if section=='Core':
        o.data.materials.append(core)
    else:
        o.data.materials.append(paint)
        attr=o.data.color_attributes.new(name="COLOR_0",type="BYTE_COLOR",domain="POINT")
        rgb=color(c)
        for a in attr.data: a.color=rgb
    parts[section].append(o)
def slab(y,z,w,l,h,c,section='Body',x=0,t=0,b=.009):
    part((x,y,z),(w,l,h),c,section,(t,0,0),bevel=b)
def pipe(a,b,z,r,c,section='Body'):
    part((0,(a+b)/2,z),(2*r,2*r,b-a),c,section,(pi/2,0,0),True,.005)
specs=[
('Pistol',.85,.18,.62,'FFB32F'),
('SMG',1.06,.235,.8,'31C3CA'),
('Pump',1.32,.22,.43,'F16C30'),
('Rifle',1.26,.205,.95,'E6EAE7'),
('LMG',1.35,.306,1.1,'A9CA53')]
for name,tip,width,end,accent in specs:
    pistol=name=='Pistol'
    pump=name=='Pump'
    heavy=name=='LMG'
    parts={k:[] for k in ['Body','Mag','Bolt','Core']}
    root=bpy.data.objects.new(name,None)
    root.empty_display_size=.2
    scene.collection.objects.link(root)
    # Palm, knurled grip and open trigger bow
    slab(-.023,-.094,.113,.145,.305,rubber,t=-.22,b=.023)
    for i in range(4): slab(-.02-i*.009,-.055-i*.042,.12,.149,.013,black,t=-.22)
    slab(.135,-.082,.047,.164,.025,steel)
    slab(.212,-.011,.045,.025,.163,steel,t=-.15)
    slab(.103,-.01,.027,.025,.085,gold,t=.27)
    slab((end-.115)/2,.052,width*.88,end+.115,.135,black,b=.025)
    if not pistol:
        slab(-.26,.06,.129,.34,.085,silver)
        slab(-.398,.042,.174,.208,.145,rubber,b=.031)
        slab(-.505,.012,.179,.06,.213,black,b=.017)
        slab(-.39,.116,.136,.139,.026,accent)
    # Separate receiver, floating rails and reciprocating mechanism
    sliding='Bolt' if pistol else 'Body'
    slab((end-.118)/2,.145,width,end+.118,.132,accent,sliding,b=.031)
    for sign in [-1,1]:
        slab(end*.47,.125,.026,end*.82,.066,steel,sliding,x=sign*(width/2-.002))
        slab(.096,.224,.026,.273,.025,ice,'Core',sign*width*.32)
        slab(.01,.144,.029,.039,.041,black,sliding,x=sign*.5*width)
    slab(.12,.219,width*.37,.37,.019,black,sliding)
    slab(-.053,.238,width*.74,.05,.048,rubber,sliding)
    if not pump and not pistol:
        slab(.177,.24,.122,.114,.047,black)
        pipe(.068,.29,.291,.062,rubber)
        pipe(.083,.109,.291,.068,silver)
        pipe(.267,.298,.291,.067,gold)
        slab(.328,.217,.093,.16,.022,steel,'Bolt')
        slab(.33,.204,.047,.07,.047,black,'Bolt',width*.55)
    if pump:
        pipe(.345,1.17,.005,.061,steel)
        slab(.744,.016,.19,.445,.173,black,'Bolt',b=.038)
        for j in range(7): slab(.57+j*.055,.016,.207,.032,.19,accent if j in (0,6) else steel,'Bolt',b=.013)
        for i in range(3):
            part((-.112,.036+i*.092,.118),(.061,.061,.207),gold,'Mag',cyl=True)
            part((-.112,.036+i*.092,.208),(.064,.064,.03),'E34236','Mag',cyl=True)
    elif pistol:
        slab(-.06,-.239,.129,.173,.065,silver,'Mag',t=-.22)
        slab(-.066,-.276,.134,.177,.025,black,'Mag',t=-.22)
    elif heavy:
        part((0,.403,-.119),(.352,.352,.305),rubber,'Mag',(0,pi/2,0),True)
        for s in [-1,1]:
            part((s*.155,.403,-.119),(.284,.284,.02),accent,'Mag',(0,pi/2,0),True)
            part((s*.167,.403,-.119),(.15,.15,.024),black,'Mag',(0,pi/2,0),True)
    else:
        angle=.19 if name=='Rifle' else -.092
        slab(.363,-.142,.12,.19,.348,rubber,'Mag',t=angle,b=.021)
        slab(.363+.14*angle,-.283,.128,.2,.054,accent,'Mag',t=angle)
        for s in [-1,1]: slab(.36,-.132,.017,.092,.248,steel,'Mag',x=.058*s,t=angle)
    if not pump:
        for j in range(4 if not heavy else 8):
            slab(end-.077-j*.053,.21,width*.71,.028,.025,black,sliding)
    pipe(end-.05,tip-.069,.145,.062 if heavy or pump else .047,black)
    pipe(tip-.165,tip-.109,.145,.067,silver)
    pipe(tip-.111,tip-.085,.145,.069,ice,'Core')
    pipe(tip-.089,tip-.003,.145,.072 if heavy else .06,steel)
    pipe(tip-.008,tip,.145,.039,black)
    if pump or heavy:
        slab(tip-.214,.222,.051,.043,.081,black)
        slab(tip-.214,.263,.029,.028,.023,gold)
    # One draw surface per functional part. All origins share the grip.
    for key,meshes in parts.items():
        bpy.ops.object.select_all(action='DESELECT')
        for o in meshes: o.select_set(True)
        bpy.context.view_layer.objects.active=meshes[0]
        if len(meshes)>1: bpy.ops.object.join()
        obj=bpy.context.object
        bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
        obj.name=name+'_'+key
        obj.data.name=obj.name
        obj.parent=root
    root.location.x=(specs.index((name,tip,width,end,accent))-2)*.8
bpy.ops.object.select_all(action='DESELECT')
bpy.ops.wm.save_as_mainfile(filepath=folder+'/arms.blend')
for obj in scene.objects:
    if obj.type=='EMPTY': obj.location.x=0
path=folder+'/../maps/arms.glb'
bpy.ops.export_scene.gltf(filepath=path,export_format='GLB',export_vertex_color='MATERIAL')
with open(path,'rb') as f:
    f.seek(12)
    size=struct.unpack('<I',f.read(4))[0]
    f.read(4)
    gltf=json.loads(f.read(size))
nodes=gltf['nodes']
roots=gltf['scenes'][0]['nodes']
assert len(roots)==5
for i in roots:
    obj=nodes[i]
    children=[nodes[j] for j in obj['children']]
    assert len(children)==4
    print(obj['name'],[p['name'] for p in children],obj.get('translation',[0,0,0]))
    for p in children:
        mesh=gltf['meshes'][p['mesh']]
        assert len(mesh['primitives'])==1
        if not p['name'].endswith('_Core'): assert 'COLOR_0' in mesh['primitives'][0]['attributes']
print('Verified GLB',os.path.getsize(path),'bytes')
