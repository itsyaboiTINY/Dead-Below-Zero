"""Procedural modular Arctic cast. Run with Blender background mode."""
import bpy, os, math, json, struct
from mathutils import Vector, Quaternion
from math import sin,cos,pi
root=os.path.dirname(os.path.abspath(__file__))
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version=0
mat=bpy.data.materials.new("Polar fabrics")
mat.use_nodes=True
nt=mat.node_tree
c=nt.nodes.new('ShaderNodeVertexColor')
c.layer_name="Color"
p=nt.nodes.get("Principled BSDF")
nt.links.new(c.outputs['Color'],p.inputs['Base Color'])
nt.links.new(c.outputs['Color'],p.inputs['Emission Color'])
p.inputs['Emission Strength'].default_value=.28
p.inputs['Roughness'].default_value=.73
ink='162039';black='101426';trim='596780';ice='9ec4ca';bone='fce4bf';steel='879ab2';rust='943245';sand='bc8a68';blood='e42833'
palette={
'Survivor':('ff8225','ffba42','62faff'),
'Walker':('672540','a5334c','ff1738'),
'Runner':('bf1e29','fa4020','ffb51e'),
'Armored':('34475e','7e93a2','ff5743'),
'Exploder':('705629','e68012','ffce22'),
'Spitter':('28574c','68ae45','bffa32'),
'Lurker':('47216c','994bd6','ec94ff'),
'Captain':('124166','08a8d2','69fff6'),
'Behemoth':('4b3642','cb4e20','ffac2e'),
'Howler':('6a164c','d42691','ff8ce6')}
V=[]; F=[]; C=[]
def ring(pos,dims,col,levels,n=8,rot=None,box=False):
    base=len(V)
    for h,s in levels:
        for j in range(n):
            a=(j+.5)*2*pi/n
            x,y=cos(a),sin(a)
            if box:
                x,y=[(1,.68),(.68,1),(-.68,1),(-1,.68),(-1,-.68),(-.68,-1),(.68,-1),(1,-.68)][j]
            q=Vector((x*s*dims[0]/2,y*s*dims[1]/2,h*dims[2]))
            V.append(Vector(pos)+(rot@q if rot else q))
    F.append(tuple(reversed(range(base,base+n))))
    for k in range(len(levels)-1):
        lo=base+k*n
        for j in range(n):
            a=lo+j;b=lo+(j+1)%n
            F.append((a,b,b+n,a+n))
    F.append(tuple(range(len(V)-n,len(V))))
    C.extend([tuple((int(col[i:i+2],16)/255.)**2.2 for i in (0,2,4))+(1.,)]*(len(V)-base))
def panel(pos,dims,col,rot=None):
    ring(pos,dims,col,[(-.5,.91),(-.36,1),(.36,1),(.5,.88)],8,rot,True)
def oval(pos,dims,col):
    ring(pos,dims,col,[(-.5,.5),(-.28,.91),(.09,1),(.36,.8),(.5,.39)],10)
def rod(a,b,d,col,tip=1,n=8):
    a,b=Vector(a),Vector(b)
    ring((a+b)*.5,(d,d,(a-b).length),col,[(-.5,1),(.5,tip)],n,(b-a).to_track_quat('Z','Y'))
def finish(part,pivot):
    name=k+'_'+part
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata([v-Vector(pivot) for v in V],[],F)
    layer=mesh.color_attributes.new(name="Color",type='FLOAT_COLOR',domain='POINT')
    for i,rgb in enumerate(C): layer.data[i].color=rgb
    mesh.materials.append(mat)
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    obj.parent=parent
    obj.location=pivot
    V.clear(); F.clear(); C.clear()
for k,(coat,edge,accent) in palette.items():
    parent=bpy.data.objects.new(k,None)
    bpy.context.collection.objects.link(parent)
    hero=k=='Survivor'
    heavy=k in ('Armored','Behemoth')
    brute=k=='Behemoth'
    lean=k in ('Runner','Lurker')
    hood=k in ('Spitter','Lurker','Howler')
    w=.84 if heavy else .54 if lean else .66
    for s,side in [(-1,'R'),(1,'L')]:
        x=s*w*.263
        rod((x,0,.78),(x,.055,.44),w*.39,ink if hero or heavy else coat,.83)
        rod((x,.05,.45),(x,0,.13),w*.34,trim,.82)
        panel((x,.127,.427),(.187,.106,.18),edge if heavy else black)
        panel((x,.055,.12),(.238,.395,.194),ink)
        panel((x,.062,.046),(.245,.398,.09),black)
        rod((x,.02,.2),(x,.02,.254),.235,sand if hero else coat)
        if hero or heavy: panel((x+s*.124,.01,.607),(.087,.19,.195),trim)
        finish('Leg'+side,(x,0,.75))
        x=s*(w*.5+.041)
        tip=Vector((s*.108,.72 if s==1 else .44,1.01)) if hero else Vector((x*1.05,.53 if lean else .42,.93 if heavy else 1.16+s*.13))
        elbow=Vector((x*1.14,.18,.96 if hero else .99))
        shoulder=Vector((x,0,1.28))
        rod(shoulder,elbow,w*.39,coat,.85)
        oval(shoulder,(w*.46,.398,.33),edge)
        rod(elbow,tip,w*.34,coat,.64)
        rod(elbow.lerp(tip,.59),elbow.lerp(tip,.81),w*.317,ink)
        rod(elbow.lerp(tip,.79),elbow.lerp(tip,.85),w*.32,accent)
        oval(tip,(.171,.221,.175),black if hero or heavy else ice)
        if heavy:
            panel((x+s*.094,0,1.396),(.448 if brute else .362,.55,.376),trim if brute else edge)
            for i in (-1,1):panel((x+s*.094,i*.135,1.587),(.318,.061,.027),accent)
            panel(tuple(tip),(.32,.39,.31),ink)
            if brute:rod((x,.187,1.44),(x*1.44,.68,1.68),.22,accent,.06)
        if k=='Captain' and s==1:
            rod(tip+Vector((0,-.6,.11)),tip+Vector((0,.75,-.04)),.094,sand)
            panel(tip+Vector((.021,.609,0)),(.5,.22,.14),steel)
            rod(tip+Vector((0,.609,0)),tip+Vector((.39,.609,0)),.212,accent,.05)
        if k=='Lurker':
            for i in [-1,0,1]:
                rod(tip+Vector((i*.061,0,0)),tip+Vector((i*.135,.49,-.12)),.086,accent,.035)
        if k=='Runner':
            rod(shoulder+Vector((0,-.08,0)),shoulder+Vector((s*.23,-.55,.28)),.174,edge,.04)
        finish('Arm'+side,shoulder)
    ring((0,0,1.026),(w,.488,.801),coat,[(-.5,.81),(-.36,.88),(-.19,.81),(.29,1),(.44,.922),(.5,.65)],10)
    panel((0,0,.784),(w*.899,.474,.112),black)
    panel((0,.242,.785),(.125,.048,.079),steel)
    for s in (-1,1):
        panel((s*w*.365,.185,.838),(.135,.118,.16),trim)
        rod((s*w*.27,.199,.91),(s*w*.305,.175,1.362),.079,ink)
    if hero:
        panel((0,-.27,1.094),(.492,.239,.52),ink)
        panel((0,-.396,1.106),(.39,.06,.31),trim)
        rod((-.21,-.28,1.322),(.21,-.28,1.322),.155,black)
        for s in [-1,1]:
            rod((s*.147,-.28,1.322),(s*.173,-.28,1.322),.158,accent)
        panel((0,.246,1.141),(.36,.077,.285),ink)
        for x in [-.116,0,.116]:panel((x,.292,1.113),(.1,.06,.209),trim)
        rod((-.299,-.237,1.256),(-.32,-.237,1.657),.026,black)
    elif heavy:
        panel((0,0,1.156),(w,.633,.47),ink)
        for h in [.993,1.113,1.233]:
            panel((0,.314,h),(.625,.086,.111),edge)
        for x in [-.169,0,.169]:panel((x,-.308,1.245),(.104,.113,.266),accent)
    elif k in ['Spitter','Exploder']:
        for s in [-1,1]:
            if k=='Exploder':
                a=s*.194
                rod((a,-.292,.821),(a,-.292,1.556),.356,edge)
                for h in [1.,1.395]:rod((a,-.292,h),(a,-.292,h+.089),.374,black)
                rod((a,-.292,1.556),(a,-.292,1.68),.259,accent,.64)
            else:
                oval((s*.18,-.281,1.278),(.425,.434,.55),edge)
                for i in [-1,1]:oval((s*(.187+i*.078),-.36,1.49),(.153,.154,.142),accent)
    elif k=='Howler':
        for i in range(-2,3):
            a=Vector((i*.123,-.217,1.087))
            b=Vector((i*.322,-.456,2.04-abs(i)*.13))
            rod(a,b,.138,coat,1.54)
            rod(a.lerp(b,.68),b,.155,edge,1.94)
            rod(a.lerp(b,.91),b,.293,accent)
            rod(b,b+(b-a)*.016,.202,black)
    elif k=='Captain':
        panel((0,-.24,1.05),(.629,.145,.644),ink)
        for s in [-1,1]:
            panel((s*.334,0,1.453),(.23,.33,.096),bone)
            for h in [1.024,1.155,1.284]:oval((s*.122,.238,h),(.073,.06,.073),bone)
    else:
        for i in range(3):
            rod((-.187,.217,1.006+i*.107),(.139,.247,1.125+i*.088),.052,bone if i==1 else blood)
        panel((0,-.229,1.145),(.395,.076,.4),edge)
    oval((0,0,1.409),(w*1.055,.673,.252),bone if hero else edge)
    finish('Torso',(0,0,.767))
    y=.073 if hero else .189 if lean else .117
    oval((0,y,1.645),(.511,.51,.515),ink if hero or heavy else ice)
    panel((0,y+.211,1.631),(.44,.134,.127),black)
    if hero or heavy:
        panel((0,y+.276,1.647),(.376,.058,.082),accent)
        panel((0,y+.23,1.521),(.24,.15,.167),trim)
    else:
        for s in [-1,1]:oval((s*.109,y+.271,1.637),(.117,.065,.079),accent)
        panel((0,y+.245,1.505),(.221,.11,.096),blood)
    if hero:
        oval((0,y-.042,1.794),(.574,.556,.32),coat)
        panel((0,y+.166,1.802),(.478,.324,.097),edge)
        for s in [-1,1]:panel((s*.249,y,1.663),(.109,.236,.23),black)
        panel((0,y+.066,1.951),(.116,.183,.04),accent)
    elif k=='Captain':
        panel((0,y+.201,1.765),(.662,.434,.084),black)
        rod((0,y,1.729),(0,y,1.957),.643,ink,1.17,12)
        rod((0,y,1.952),(0,y,2.003),.762,accent,1,12)
        rod((0,y,2.003),(0,y,2.033),.607,edge,.8,12)
        panel((0,y+.353,1.881),(.129,.082,.11),bone)
    elif heavy:
        panel((0,y,1.789),(.604,.627,.247),edge)
        panel((0,y,1.915),(.116,.49,.048),accent)
        if brute:
            for s in [-1,1]:rod((s*.272,y+.095,1.805),(s*.395,y+.578,1.998),.196,bone,.06)
    elif hood:
        oval((0,y-.113,1.744),(.623,.551,.478),coat)
        if k=='Spitter':rod((0,y+.248,1.506),(0,y+.602,1.54),.17,accent,1.68)
        if k=='Lurker':rod((0,y-.15,1.795),(0,y-.754,1.688),.341,edge,.04)
        if k=='Howler':rod((0,y+.24,1.517),(0,y+.442,1.544),.248,accent,1.33)
    elif k=='Runner':
        for i in range(5):rod((0,y-i*.088,1.76),(0,y-i*.135,2.-i*.043),.147,edge,.24)
    elif k=='Walker':
        oval((-.062,y-.08,1.812),(.47,.418,.195),coat)
        panel((.081,y+.052,1.867),(.232,.187,.087),rust)
        rod((-.212,y+.082,1.642),(-.257,y+.207,1.366),.107,rust,.18)
    else:
        rod((0,y,1.75),(0,y,1.907),.544,black,.83)
        rod((0,y,1.907),(0,y,1.95),.39,accent,.86)
    finish('Head',(0,y,1.42))
bpy.ops.wm.save_as_mainfile(filepath=root+'/cast.blend')
out=root+'/../maps/cast.glb'
bpy.ops.export_scene.gltf(filepath=out,export_format='GLB',export_vertex_color='ACTIVE')
with open(out,'rb') as fp:
    fp.seek(12)
    length=struct.unpack('<I',fp.read(4))[0]
    fp.seek(20)
    doc=json.loads(fp.read(length))
assert len(doc['nodes'])==70
assert all('COLOR_0' in m['primitives'][0]['attributes'] for m in doc['meshes'])
print('CHECK',len(doc['meshes']),len(doc['materials']),doc['nodes'][0],doc['nodes'][6])
