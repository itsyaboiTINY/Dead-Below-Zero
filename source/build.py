import bpy, os, random
from math import radians
bpy.ops.wm.read_factory_settings(use_empty=True)
random.seed(17)
def part(name,x,z,h,w,d,t,color,cone=None):
    if cone:
        bpy.ops.mesh.primitive_cone_add(vertices=10,radius1=w,radius2=cone,depth=t)
    else:
        bpy.ops.mesh.primitive_cube_add(size=1)
    o=bpy.context.object
    o.name=name
    o.location=(x,-z,h)
    if not cone: o.scale=(w,d,t)
    m=bpy.data.materials.get(color) or bpy.data.materials.new(color)
    m.diffuse_color=tuple((int(color[i:i+2],16)/255)**2.2 for i in (0,2,4))+(1,)
    m.use_nodes=True
    m.node_tree.nodes.get("Principled BSDF").inputs["Base Color"].default_value=m.diffuse_color
    o.data.materials.append(m)
    return o
steel='243c57'
snow='a1bfd5'
red='bd4334'
part('Sea',0,0,-1,90,70,1,'112a44')
part('Quay',0,0,-.5,32,18,.92,steel)
part('Snow',0,0,-.05,32,18,.1,snow)
for i in range(115):
    part('Frost',random.uniform(-15,15),random.uniform(-8,8),.003,random.uniform(.15,1.5),.08,.004,'bfd8e6').rotation_euler.z=.3
for s in [-1,1]:
    for i in range(-15,16,2):
        part('Curb',i,s*8.85,.14,1.93,.3,.28,steel)
        part('Stripe',i,s*8.85,.29,.6,.31,.03,'ffb740')
    for i in range(-8,9,2):
        part('Rail',s*15.85,i,.16,.3,1.95,.32,steel)
    for z in [-6,1,7]:
        part('Freight',s*17.5,z,.6,2.4,4.6,2,red if z==1 else steel)
        for j in range(10):
            part('Rib',s*17.5,z-2+j*.44,1.62,2.3,.12,.07,'7897ab')
for i in range(4):
    part('Tower',13,-10,.65+i*1.3,1.45-i*.2,1,1.3,red if i%2 else snow,1.25-i*.2)
part('Beacon',13,-10,5.65,.85,1,.9,'ffce56',.85)
part('Cap',13,-10,6.45,1.15,1,.7,steel,.08)
for x,angle in [(-11,9),(-4,-14)]:
    part('Split hull',x,-11,.1,6.8,3.3,2,steel).rotation_euler.y=radians(angle)
    part('Cargo',x,-11,1.35,3,2,1,red).rotation_euler.y=radians(angle)
part('Bridge',-13,-11,2,2,3,2,snow)
part('Windows',-13,-9.45,2.4,1.9,.1,.5,steel)
bpy.context.preferences.filepaths.save_version=0
root=os.path.dirname(os.path.abspath(__file__))
bpy.ops.wm.save_as_mainfile(filepath=root+'/quay.blend')
bpy.ops.export_scene.gltf(filepath=root+'/../maps/quay.glb',export_format='GLB')

