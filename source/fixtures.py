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
paint=material('Dockyard enamel')
core=material('Frost beacon',True)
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

import random
random.seed(707)
def block(x,y,z,w,d,h,c,a=0,edge=.02):
    part((x,y,z),(w,d,h),c,'Core' if c==ice else 'Body',(0,0,a),False,edge)
def disc(x,y,z,r,h,c):
    part((x,y,z),(r*2,r*2,h),c,'Core' if c==ice else 'Body',cyl=True,bevel=.013)
def plate(w,d,h,c,z):
    block(0,0,z,w,d,h,c,edge=.045)
def stripe(x,y,z,n):
    for i in range(n):
        block(x+(i-(n-1)/2)*.147,y,z,.079,.151,.012,gold,-.52,.002)
def boxbase(w,d,h,col):
    plate(w-.08,d-.08,h-.08,col,h*.5)
    plate(w,d,.122,black,.061)
    plate(w-.02,d-.01,.105,steel,h-.056)
    for s in [-1,1]:
        for t in [-1,1]:
            block(s*(w/2-.086),t*(d/2-.084),h*.51,.172,.168,h*.88,rubber)
            block(s*(w/2-.086),t*(d/2-.084),h-.026,.156,.152,.052,silver)
            disc(s*(w/2-.086),t*(d/2-.084),h-.003,.035,.006,black)
        block(0,s*(d/2-.036),h*.53,w-.42,.064,h*.47,rubber)
        block(0,s*(d/2-.018),h*.53,w-.56,.034,h*.25,black)
        for i in range(6):
            block((i-2.5)*.082,s*(d/2-.014),h*.53,.035,.026,h*.19,steel,-.18)
        for i in range(6):
            x=random.uniform(-w*.33,w*.33)
            block(x,s*(d/2-.039),random.choice([.158,h-.155]),random.uniform(.017,.104),.012,.012,'AC8060',0,.002)
rust='B64A26'
orange='EF721A'
blue='2A6981'
purple='AC52D2'
specs=['Cabinet','Dynamo','Forge','Cache','Ammo','Rack','Gate','Block','Fence']
for index,name in enumerate(specs):
    parts={'Body':[],'Core':[]}
    if name=='Cabinet':
        boxbase(1.18,.9,1.5,blue)
        for s in [-1,1]:
            for x in [-.341,.341]:
                block(x,s*.436,.87,.064,.024,.744,ice)
            block(0,s*.438,1.088,.505,.022,.168,steel)
            block(0,s*.439,1.09,.44,.022,.089,ice)
            block(0,s*.434,.369,.58,.028,.093,black)
        plate(1.04,.8,.069,black,1.465)
    elif name=='Block':
        boxbase(1.15,2.38,.9,rust)
        plate(1.08,2.25,.071,'BBD0DF',.924)
        for s in [-1,1]:
            block(0,s*.745,.939,1.125,.233,.041,black)
            stripe(0,s*.745,.954,6)
            for y in [-.47,.12,.53]:
                block(s*.535,y,.42,.078,.149,.764,steel)
            block(s*.508,0,.928,.102,.58,.036,rubber)
        for i in range(9):
            block(random.uniform(-.41,.41),random.uniform(-.56,.56),.96,.095,.034,.004,'E4F6FA',.3)
    elif name=='Fence':
        plate(.35,1,.15,black,.075)
        plate(.24,.98,.724,steel,.478)
        plate(.35,1,.132,black,.814)
        for i in range(4):
            block(0,(i-1.5)*.25,.89,.275,.12,.018,gold,.48)
        for s in [-1,1]:
            block(s*.124,0,.512,.033,.925,.13,rust)
    else:
        boxbase(1.8,.8,.735,{'Dynamo':orange,'Forge':rust,'Cache':purple,'Ammo':'718448','Rack':blue,'Gate':gold}[name])
        plate(1.51,.712,.096,black,.752)
        for s in [-1,1]:
            block(.819*s,0,.775,.147,.737,.123,steel)
            block(.819*s,0,.838,.104,.417,.012,ice)
        if name=='Dynamo':
            for x in [-.42,.42]:
                for r,z,c in [(.30,.799,orange),(.252,.825,black),(.211,.857,ice),(.164,.879,steel)]:
                    disc(x,0,z,r,.039,c)
                for i in range(3):
                    block(x,0,.899,.318,.03,.002,black,i*pi/3)
            block(0,0,.821,.156,.65,.106,gold)
        elif name=='Forge':
            for s in [-1,1]:
                for i in range(5):
                    x=s*(.26+i*.104)
                    block(x,0,.835,.073,.652,.108,orange if i%2 else silver)
                block(s*.454,0,.892,.461,.073,.015,ice)
            disc(0,0,.83,.224,.065,black)
            disc(0,0,.872,.165,.039,ice)
        elif name=='Cache':
            plate(1.447,.678,.073,purple,.825)
            for s in [-1,1]:
                block(s*.52,0,.858,.119,.716,.076,black)
                block(s*.52,0,.897,.079,.21,.005,ice)
            block(0,0,.865,.48,.48,.05,black,pi/4)
            for x,y in [(0,.17),(.1,.12),(.1,.03),(0,-.04),(0,-.19)]:
                disc(x,y,.895,.052,.01,ice)
        elif name=='Ammo':
            for i in range(7):
                x=(i-3)*.19
                block(x,0,.843,.132,.454,.108,gold)
                block(x,-.214,.85,.144,.054,.096,silver)
                block(x,.25,.846,.09,.142,.103,rust)
        elif name=='Gate':
            for s in [-1,1]:
                for k in range(2):
                    for t in [-1,1]:
                        block((.3+k*.215)*s,.104*t,.824,.123,.321,.079,gold,-s*t*.66)
            disc(0,0,.847,.156,.099,rust)
            block(0,0,.898,.191,.065,.004,ice)
        elif name=='Rack':
            for sign in [-1,1]:
                block(0,sign*.301,.827,1.409,.069,.056,ice)
                block(.621*sign,0,.829,.091,.54,.066,steel)
            for i in range(8):
                block((i-3.5)*.139,0,.808,.038,.485,.021,rubber)
    meshes=parts['Body']+parts['Core']
    bpy.ops.object.select_all(action='DESELECT')
    for obj in meshes: obj.select_set(True)
    bpy.context.view_layer.objects.active=meshes[0]
    bpy.ops.object.join()
    obj=bpy.context.object
    bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    obj.name=obj.data.name=name
    obj.location=(2.2*((index%3)-1),2.8*((index//3)-1),0)
bpy.ops.object.select_all(action='DESELECT')
bpy.ops.wm.save_as_mainfile(filepath=folder+'/fixtures.blend')
for obj in scene.objects: obj.location=(0,0,0)
path=folder+'/../maps/fixtures.glb'
bpy.ops.export_scene.gltf(filepath=path,export_format='GLB',export_vertex_color='MATERIAL')
with open(path,'rb') as f:
    f.seek(12)
    size=struct.unpack('<I',f.read(4))[0]
    f.read(4)
    g=json.loads(f.read(size))
roots=[g['nodes'][i] for i in g['scenes'][0]['nodes']]
assert set(o['name'] for o in roots)==set(specs)
for o in roots:
    prims=g['meshes'][o['mesh']]['primitives']
    assert len(prims)<=2 and 'COLOR_0' in prims[0]['attributes']
    print(o['name'],len(prims),sum(g['accessors'][p['indices']]['count']//3 for p in prims))
print('Verified GLB',os.path.getsize(path))
