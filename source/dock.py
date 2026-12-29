"""Dead Below Zero | North quay. Coordinates X, game Z, elevation in metres.
Regenerate with blender -b -P source/dock.py. Mesh islands grouped by assembly."""
import bpy, math, random, json, struct
from pathlib import Path
from math import sin,cos,tau
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version=0
root=Path(__file__).resolve().parent
rng=random.Random(859)
rr=rng.uniform
steel='324453'; tar='1b2936'; paint='597181'; edge='8095a0'; rust='a35235'; red='b84636'
yellow='eaa343'; ice='c4d1db'; snow='deebef'; amber='ffb746'
mats=[]
for i,label in enumerate(('Powder & concrete','Oxidised iron','Signal glass')):
    m=bpy.data.materials.new(label)
    m.use_nodes=True
    n=m.node_tree
    c=n.nodes.new('ShaderNodeVertexColor')
    c.layer_name='Tint'
    b=n.nodes.get('Principled BSDF')
    b.inputs['Roughness'].default_value=[.92,.62,.33][i]
    b.inputs['Metallic'].default_value=[0,.26,.05][i]
    n.links.new(c.outputs['Color'],b.inputs['Base Color'])
    if i==2:
        b.inputs['Emission Color'].default_value=(1,.33,.035,1)
        b.inputs['Emission Strength'].default_value=1.6
    mats.append(m)
verts=[];faces=[];cols=[];ids=[]
def flush(name):
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],faces)
    for m in mats: mesh.materials.append(m)
    mesh.polygons.foreach_set('material_index',ids)
    colors=mesh.color_attributes.new(name='Tint',type='BYTE_COLOR',domain='POINT')
    colors.data.foreach_set('color_srgb',cols)
    mesh.update()
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    for a in (verts,faces,cols,ids): a.clear()
def face(indices,mat):
    faces.append(indices)
    ids.append(mat)
def shape(coords,h,c,t=0,m=0,b=0,yrot=0,pivot=(0,0)):
    # clockwise on the X/Z diagram yields an up-facing top in Blender
    rings=[]
    cx=sum(x for x,z in coords)/len(coords)
    cz=sum(z for x,z in coords)/len(coords)
    rgb=[int(c[j:j+2],16)/255 for j in [0,2,4]]+[1]
    for level,factor in ([(h-t/2,1),(h+t/2-b,1),(h+t/2,0)] if b else ([(h-t/2,1),(h+t/2,1)] if t else [(h,1)])):
        ring=[]
        for x,z in coords:
            if not factor:
                x+=math.copysign(b,cx-x);z+=math.copysign(b,cz-z)
            a=x-pivot[0];u=level-pivot[1]
            ring.append(len(verts))
            verts.append((pivot[0]+a*cos(yrot)+u*sin(yrot),-z,pivot[1]-a*sin(yrot)+u*cos(yrot)))
            cols.extend(rgb)
        if rings:
            last=rings[-1]
            for i in range(len(ring)): face((last[i-1],last[i],ring[i],ring[i-1]),m)
        rings.append(ring)
    face(rings[-1],m)
    if t: face(rings[0][::-1],m)
def plate(x,z,h,w,d,c,t=0,b=0,r=0,m=1,tilt=0,pivot=(0,0)):
    a=w/2;u=d/2
    q=[(-a,-u),(-a,u),(a,u),(a,-u)]
    if b:
        q=[(-a+b,-u),(-a,-u+b),(-a,u-b),(-a+b,u),(a-b,u),(a,u-b),(a,-u+b),(a-b,-u)]
    shape([(x+i*cos(r)-j*sin(r),z+i*sin(r)+j*cos(r)) for i,j in q],h,c,t,m,b,tilt,pivot)
def cone(x,z,h,a,b,t,c,m=1,n=16):
    idx=len(verts)
    rgb=[int(c[j:j+2],16)/255 for j in [0,2,4]]+[1]
    for height,r in ((h-t/2,a),(h+t/2,b)):
        for i in range(n):
            verts.append((x+r*cos(tau*i/n),-z+r*sin(tau*i/n),height))
            cols.extend(rgb)
    for i in range(n):
        j=(i+1)%n
        face([idx+i,idx+j,idx+j+n,idx+i+n],m)
    face(list(range(idx+n,idx+2*n)),m)
    face(list(range(idx,idx+n))[::-1],m)
def drift(x,z,w,d,h,c):
    a=rr(-.22,.22)
    q=[]
    for i in range(9):
        f=rr(.72,1.)
        u=w*f*cos(i*tau/9);v=-d*f*sin(i*tau/9)
        q.append((x+u*cos(a)-v*sin(a),z+v*cos(a)+u*sin(a)))
    shape(q,h,c)
plate(0,0,-1,90,70,'102937',1)
for i in range(195):
    x=rr(-24,24);z=rr(-14,14)
    if abs(z)>9 or abs(x)>16: drift(x,z,rr(.2,1.25),rr(.07,.32),-.485+i*.0002,rng.choice(['1b384a','294359','344f5e']))
flush('Ice floes')
plate(0,0,-.5,32,18,steel,.92)
plate(0,0,-.05,32,18,'adbdc8',.1,m=0)
for x in range(-14,16,4):
    for z in [-7.5,-4.5,-1.5,1.5,4.5,7.5]:
        color=rng.choice(['bccbd5','c0cfd7','beccd6']) if abs(x)<10 else ('93a9b8' if x<0 else 'abb5b9')
        plate(x,z,.001,3.96,2.96,color,m=0)
for s in [-1,1]:
    for x in [-7.65,7.65]:
        plate(x,4.3*s,.002,.29,7.8,paint)
        for i in range(39):plate(x,s*(.53+i*.2),.003,.23,.088,steel)
    for x in [-13,-11]:
        plate(x,s*4.4,.002,.09,8.6,steel)
        plate(x+.04,s*4.4,.003,.03,8.6,edge)
    for z in [-5.8,-2,2,5.8]:
        plate(12,z,.002,4.8,.095,'ebcd7a')
        for x in [9.65,14.35]:
            plate(x,z+.27*s,.003,.09,.54,'ebcd7a')
    for i in range(22):
        plate(-12,s*(.5+i*.35),.002,1.7,.055,'7f939d')
    for x in range(-7,8):
        plate(x,s*6.45,.003,.68,.11,'e3c985')
    for x in [-6.9,6.9]:
        plate(x,4*s,.003,.1,5,'ead29a')
for i in range(220):
    x=rr(-15.5,15.5); z=rr(-8.55,8.55)
    w=min(rr(.25,2.3),16-abs(x));d=min(rr(.1,.95),9-abs(z))
    c=rng.choice([ice,'cad7df','becfd9']) if abs(x)<8 else rng.choice(['b0c0ce','b8c9d6','a2b5c1'])
    drift(x,z,w,d,.004+i*.000025,c)
for i in range(125):
    s=rng.choice([-1,1])
    x=rr(-15.25,15.25);z=s*rr(7.65,8.52)
    drift(x,z,min(15.9-abs(x),rr(.4,2)),min(.82,8.9-abs(z)),.010+i*.00003,rng.choice([ice,snow,'d0dfe8']))
for sign in [-1,1]:
    for j in range(96):
        z=-8.45+j*.175
        x=sign*(4.15+1.15*sin(z*.34))
        for rail in [-.62,.62]:
            if rng.random()<.32:continue
            plate(x+rail,z,.015,.28,.074,rng.choice(['b1c1cc','a8bbca','9dafbf']),r=-sign*.37*cos(z*.34)+rr(-.1,.1),m=0)
for i in range(440):
    x=rr(-15.6,15.6);z=rr(-8.6,8.6)
    plate(x,z,.016+i*.000005,rr(.023,.39),rr(.015,.055),rng.choice([ice,'d0e1e8','a9bbc8']),r=rr(-.5,.1),m=0)
flush('Frosted loading apron')
for s in [-1,1]:
    for axis in [0,1]:
        for k in range(-15 if not axis else -8,16 if not axis else 9,2):
            def curb(u,v,h,w,d,c,t=0,b=0,r=0,m=1):
                x,z=(k+u,8.84*s+v) if not axis else (15.84*s-v,k+u)
                plate(x,z,h,w,d,c,t,b,r+axis*math.pi/2,m)
            curb(0,0,.14,1.98,.32,tar,.28,.04)
            curb(0,0,.28,1.88,.25,steel,.06,.015)
            for i in range(5):curb(-.69+.34*i,0,.313,.16,.225,yellow if (k%6) else edge,r=.49)
            if k%4 in [0,1]:
                curb(0,0,.37,.45,.32,tar,.11,.025)
                curb(0,0,.45,.32,.23,amber,.07,.014,m=2)
flush('Quay edge signals')
for s in [-1,1]:
    for z,c in zip([-6,1,7],[paint,red,steel]):
        x=s*17.5
        plate(x,z,.6,2.4,4.6,c,2,.07)
        for j in range(15):
            plate(x,z-2+j*.28,1.62,2.22,.14,rust if j==5 else c,.092,.022)
        for side in [-1,1]:
            plate(x+side*1.14,z,1.65,.12,4.56,edge,.15,.025)
            plate(x,z+side*2.2,1.65,2.35,.12,steel,.15,.025)
            for side2 in [-1,1]:
                plate(x+side*1.1,z+side2*2.18,1.72,.21,.21,yellow,.09,.02)
                plate(x+side*1.1,z+side2*2.18,1.77,.11,.08,tar)
        for i in range(19): drift(x+rr(-.58,.58),z+rr(-1.65,1.65),rr(.19,.6),rr(.16,.6),1.68+i*.001,ice if i<10 else snow)
    flush('West freight' if s<0 else 'East freight')
for i in range(4):
    cone(13,-10,.65+i*1.3,1.45-i*.2,1.25-i*.2,1.3,red if i%2 else snow)
    cone(13,-10,i*1.3,1.49-i*.2,1.49-i*.2,.09,steel)
    for angle in [0,.95,-.95]:
        plate(13+sin(angle)*(1.37-i*.2),-10+cos(angle)*(1.37-i*.2),.65+i*1.3,.3,.18,tar,.48,.035,-angle)
for h,r,t,c in [(5.17,1.26,.21,steel),(5.32,1.18,.09,snow),(5.77,.78,.86,amber),(5.87,1.19,.075,steel),(6.22,1.1,.14,tar)]:
    cone(13,-10,h,r,r,t,c,2 if c==amber else 1)
for i in range(10):
    for r,h,t in [(.82,5.78,.92),(1.14,5.6,.58)]:
        a=tau*i/10
        plate(13+r*cos(a),-10+r*sin(a),h,.088,.088,steel,t)
cone(13,-10,6.6,1.11,.19,.69,red)
cone(13,-10,7.12,.11,.054,.57,tar)
flush('Sector lighthouse')
for x,angle in [(-11,9),(-4,-14)]:
    def wreck(u,v,h,w,d,c,t,b=.025):
        plate(x+u,-11+v,h,w,d,c,t,b,tilt=math.radians(angle),pivot=(x,.1))
    wreck(0,0,.1,6.8,3.3,steel,2,.22)
    wreck(0,0,.48,6.81,3.32,rust,.32,.08)
    wreck(0,0,1.08,6.61,3.19,paint,.12)
    for side in [-1,1]:
        wreck(0,side*1.5,1.21,6.47,.1,ice,.18)
        for j in range(8): wreck(-2.8+j*.78,side*1.66,.8,.44,.08,tar,.22)
    wreck(0,0,1.55,3,2,red,.87,.07)
    for j in range(10):wreck(-1.32+j*.29,0,2,.12,1.92,rust,.088)
    wreck(0,.68,2.05,2.95,.5,snow,.09)
plate(-13,-11,2,2,3,snow,2,.09)
plate(-13,-11,3,2.25,3.18,tar,.24,.08)
plate(-13,-11,3.13,2.14,3.05,ice,.16,.065)
for j in range(5): plate(-13.76+j*.38,-9.48,2.45,.31,.12,amber if j==3 else tar,.42,.03,m=2 if j==3 else 1)
cone(-13,-11,4,.086,.068,1.8,steel)
plate(-13,-11,4.38,1.68,.1,tar,.1)
flush('Grounded freighter')
# Boiler wings on the landward margin, outside the rail.
for s in [-1,1]:
    x=s*10
    plate(x,11,.15,9.8,3.84,steel,1.1,.12)
    plate(x,11,.75,9.7,3.78,edge,.17,.05)
    plate(x,11.42,1.25,6.8,2.78,paint,1.18,.08)
    for j in range(19):
        plate(x-3.1+j*.34,11.42,1.84,.13,2.71,steel,.09,.02)
    for u in [-2,2]:
        plate(x+u,10.04,1.29,1.42,.14,tar,.74,.05)
        for j in range(6):
            plate(x+u,9.948,1.04+.097*j,1.32,.11,edge,.044,.01)
        plate(x+u,11.36,1.93,1.8,1.8,tar,.21,.07)
        cone(x+u,11.36,2.05,.76,.76,.12,edge)
        cone(x+u,11.36,2.13,.64,.64,.09,tar)
        for j in range(4):
            plate(x+u,11.36,2.19,1.16,.105,paint,.07,.025,r=j*tau/8)
        cone(x+u,11.36,2.24,.18,.18,.12,yellow)
    for j in range(2):
        z=9.34+j*.36
        plate(x,z,1.14,8.18,.27,rust if not j else paint,.27,.092)
        for u in [-3.65,-1.95,-.25,1.45,3.15]:
            plate(x+u,z,1.14,.17,.34,steel,.38,.06)
    for j in range(22):
        u=rr(-3.1,3.1)
        drift(x+u,rr(10.2,10.74),rr(.23,.63),rr(.14,.45),1.91+j*.001,ice if j<12 else snow)
    for u in [-4,4]:
        plate(x+u,10.9,1.25,1.1,1.4,yellow,.8,.07)
        for j in range(5):
            plate(x+u,10.45+j*.19,1.67,.84,.11,tar,.06,.02)
    flush('Boiler wing '+str(s))
# Fencing outside freight gaps; ice and painted caution signs.
for s in [-1,1]:
    for z in [-2.5,4]:
        plate(s*17.45,z,-.14,2.76,2.72,paint,.68,.08)
        for j in range(9):
            plate(s*16.34,z-1.18+j*.29,.72,.07,.07,steel,1.48)
        for h in [.45,.92,1.45]:
            plate(s*16.34,z,h,.08,2.5,edge,.08)
        for u in [17.06,18.11]:
            for v in [-.43,.48]:
                cone(s*u,z+v,.64,.39,.39,.96,red if u<18 else tar)
                cone(s*u,z+v,.8,.41,.41,.1,edge)
                cone(s*u,z+v,1.12,.38,.36,.07,ice)
        plate(s*16.38,z,1.5,.52,.82,yellow,.07,.02)
        plate(s*16.38,z-.11,1.54,.105,.34,tar)
        plate(s*16.38,z+.18,1.54,.105,.1,tar)
    for k in range(24):
        x=rr(-14.9,14.9)
        z=s*rr(8.46,8.6)
        r=rr(.21,.44)
        cone(x,z,.08,r,r*.48,rr(.19,.32),snow,0,7)
    for x in [-12,-6,3,11]:
        z=s*8.55
        for j in range(7):
            angle=rr(-.55,.55)
            ux=x+sin(angle)*.32; uz=z-s*cos(angle)*.32
            shape([(x-.027,z),(x+.027,z),(ux,uz)] if s>0 else [(x+.027,z),(x-.027,z),(ux,uz)],.023,paint)
            x=ux; z=uz
            if j%2==0:
                drift(x+.11,z,.08,.047,.026,edge)
flush('Service rail and frost damage')
bpy.ops.wm.save_as_mainfile(filepath=str(root/'dock.blend'))
path=root.parent/'maps'/'dock.glb'
bpy.ops.export_scene.gltf(filepath=str(path),export_format='GLB',export_vertex_color='ACTIVE')
raw=path.read_bytes()
data=json.loads(raw[20:20+struct.unpack_from('<I',raw,12)[0]])
primitives=[p for mesh in data['meshes'] for p in mesh['primitives']]
assert all('COLOR_0' in p['attributes'] for p in primitives)
print('CHECK',len(data['meshes']),'meshes',len(primitives),'draws',sum(data['accessors'][p['indices']]['count']//3 for p in primitives),'triangles',len(raw))

