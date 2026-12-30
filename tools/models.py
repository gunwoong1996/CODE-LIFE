"""Blender 4.3 - generate the student and the academy masonry."""
import bpy as b
import math as m
import os
b.ops.wm.read_factory_settings(use_empty=True)
materials={}
def material(c):
    if c not in materials:
        a=b.data.materials.new(c)
        a.diffuse_color=[(v/255)**2.2 for v in bytes.fromhex(c)]+[1]
        materials[c]=a
    return materials[c]

def mesh(name,verts,faces,color,smooth=True):
    data=b.data.meshes.new(name)
    data.from_pydata([(x,-z,y) for x,y,z in verts],[],faces)
    obj=b.data.objects.new(name,data)
    b.context.collection.objects.link(obj)
    data.materials.append(material(color))
    for f in data.polygons: f.use_smooth=smooth
    return obj

def shape(c,rows,n=14):
    vs=[]
    for y,x,z,w,d in rows:
        for i in range(n):
            a=2*m.pi*i/n
            vs.append((x+w*m.cos(a),y,z+d*m.sin(a)))
    fs=[]
    for k in range(len(rows)-1):
        for i in range(n):
            j=k*n+i
            l=k*n+(i+1)%n
            fs.append((j,j+n,l+n,l))
    fs.extend([tuple(range(n)),tuple(reversed(range(len(vs)-n,len(vs))))])
    mesh('cloth',vs,fs,c)

def oval(c,x,y,z,w,h,d,n=12):
    shape(c,[(y+h*m.sin(i*.51),x,z,w*m.cos(i*.51),d*m.cos(i*.51)) for i in range(-3,4)],n)

def box(c,x,y,z,w,h,d):
    vs=[(x+i*w/2,y+j*h/2,z+k*d/2) for j in [-1,1] for i,k in [(-1,-1),(1,-1),(1,1),(-1,1)]]
    mesh('trim',vs,[(0,1,2,3),(7,6,5,4)]+[(i,i+4,(i+1)%4+4,(i+1)%4) for i in range(4)],c,False)

def group(name):
    b.ops.object.select_all(action='DESELECT')
    objects=[o for o in b.context.scene.objects if not o.name.startswith('CL_')]
    for o in objects:o.select_set(True)
    b.context.view_layer.objects.active=objects[0]
    b.ops.object.join()
    objects[0].name='CL_'+name

def save(name):
    b.ops.export_scene.gltf(filepath=os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'game', 'models', name+'.glb'),export_format='GLB',export_yup=True)
    b.ops.object.select_all(action='SELECT')
    b.ops.object.delete()

navy,teal,skin,cream,hair,gold='233048','147b81','ffcca6','fff1d1','432737','f4ae42'
shape(teal,[(.79,0,0,.201,.138),(.86,0,0,.225,.15),(1.08,0,0,.18,.13),(1.26,0,0,.23,.13),(1.32,0,0,.105,.1)])
oval(skin,0,1.33,0,.09,.14,.08)
oval('164456',0,.8,0,.21,.057,.147)
oval(gold,0,1.29,.05,.25,.08,.19)
oval('e47c30',0,1.23,.145,.206,.124,.126)
box(cream,0,1.046,-.154,.014,.377,.014)
for s in [-1,1]:
    oval(navy,s*.152,1.1,-.088,.036,.215,.036)
    oval(cream,s*.07,1.18,-.135,.008,.092,.009)
# Satchel with pocket, clasp, and leather edging
box('592d25',0,1.002,.208,.375,.39,.171)
box('bc612d',0,1.002,.223,.362,.375,.166)
box('e99640',0,1.129,.248,.388,.14,.153)
box('88402b',0,.924,.307,.284,.132,.048)
for s in [-1,1]:
    box('673831',s*.109,1.061,.332,.038,.146,.021)
    box('ffdd75',s*.109,1.04,.348,.046,.036,.015)
box(cream,0,.932,.336,.081,.04,.015)
group('torso')
# Face around neck pivot
shape(skin,[(-.18,0,-.055,.06,.08),(-.129,0,-.025,.148,.149),(-.04,0,0,.199,.185),(.114,0,0,.206,.19),(.18,0,0,.143,.15)],20)
for s in [-1,1]:
    oval(skin,s*.193,-.021,.008,.034,.054,.027)
    oval('f39683',s*.115,-.075,-.146,.026,.009,.009)
    oval('321f2e',s*.077,-.087,-.147,.014,.003,.005)
    oval(hair,s*.081,.051,-.181,.042,.008,.009)
oval('8e4341',0,-.112,-.174,.029,.004,.004)
oval(hair,0,.102,.041,.238,.216,.211,20)
for i in range(17):
    a=i*2*m.pi/17
    x,z=.204*m.cos(a),.201*m.sin(a)
    low=-.145+.036*m.sin(i*12) if z>-.13 else .018+.04*m.cos(i*4)
    shape(['502c37','623442','482534'][i%3],[(low,x*1.06-.035,z*1.05,.003,.004),(.087,x,z,.063,.056),(.216,x*.72,z*.75,.079,.07),(.307,.012,0,.036,.04)],8)
shape(hair,[(.27,0,0,.047,.05),(.344,.042,0,.023,.025),(.359,.102,0,.002,.002)],8)
group('head')
for s in [-1,1]:
    oval('301e30',s*.08,-.021,-.173,.029,.048,.013)
    oval('895232',s*.08,-.032,-.182,.018,.027,.006)
    oval('ffffff',s*.074,-.006,-.186,.008,.011,.004)
group('eyes')
for name,c,rows in [
    ('thigh',navy,[(-.414,.086),(-.245,.092),(-.011,.11),(.065,.073)]),
    ('shin','33415d',[(-.323,.068),(-.22,.077),(-.01,.085),(.044,.054)]),
    ('arm',teal,[(-.302,.08),(-.1,.095),(.024,.091),(.08,.046)]),
    ('forearm','1c9192',[(-.244,.056),(-.185,.085),(-.04,.084),(.046,.066)])]:
    shape(c,[(y,0,0,r,r) for y,r in rows])
    if name=='shin':
        oval(cream,0,-.373,-.04,.092,.046,.151)
        oval('b9482e',0,-.335,-.038,.09,.065,.142)
        oval(cream,0,-.352,-.135,.079,.035,.064)
        oval(gold,0,-.288,0,.08,.026,.081)
    if name=='forearm':
        oval(skin,0,-.286,0,.058,.092,.064)
        oval(navy,0,-.235,0,.073,.042,.078)
    if name=='arm':oval(cream,0,-.142,0,.102,.034,.102)
    group(name)
save('student')
# Arcade trim, stone courses and banners
for s in [-1,1]:
    for x in [2.17,4,6,8.23]:
        box('efcb98',s*x,2.64,-8.24,.27,5.32,.41)
        for y in [.35,2.79,5.14]:box('fff2d3',s*x,y,-8.23,.42,.21,.55)
    for y in [.24,2.76,5.16]:
        box('ffffdf',s*5.35,y,-8.27,6.3,.17,.47)
    for x in [3,5,7]:
        for y in [.61,3.06]:
            box('d99861',s*x,y,-8.16,1.63,.13,.46)
    for y in [.4,3.42,5.22,8.07]:
        box('fff0c4',0,y,-7.95,4.49,.16,.39)
    box('fff0c4',s*1.84,2.45,-7.87,.35,5,.52)
    box('106676',s*2.42,4.12,-7.91,.73,2.1,.09)
    box('ffcd65',s*2.42,3.21,-7.85,.71,.08,.055)
    box('ffcd65',s*2.42,4.19,-7.85,.39,.11,.05)
    box('ffcd65',s*2.42,4.19,-7.85,.1,.45,.05)
for i in range(12):
    a=i*m.pi/6
    box('674334',.83*m.cos(a),6.68+.83*m.sin(a),-7.677,.065,.065,.06)
for i in range(8):
    box('287489',0,8.48+i*.39,-9.9,4.52-i*.53,.075,4.52-i*.53)
box('96542a',0,12,-9.9,.077,1.4,.077)
box('df6344',.61,12.4,-9.9,1.22,.61,.05)
group('academy')
save('academy')
