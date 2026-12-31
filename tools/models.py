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

# Curved panels and tapered locks, coordinates in character-local space.
navy,teal,skin,cream,hair,gold='233045','157879','ffd2a9','fff4d8','442332','ffb544'
def tube(c,points,r,n=7):
    from mathutils import Vector
    vs=[]
    for j,p in enumerate(points):
        axis=(Vector(points[min(j+1,len(points)-1)])-Vector(points[max(0,j-1)])).normalized()
        u=axis.cross(Vector((0,0,1))).normalized()
        if u.length<.1:u=Vector((1,0,0))
        v=u.cross(axis)
        for i in range(n):
            a=i*2*m.pi/n
            vs.append(tuple(Vector(p)+(m.cos(a)*u+m.sin(a)*v)*r))
    fs=[]
    for j in range(len(points)-1):
        for i in range(n):
            x=j*n+i
            y=j*n+(i+1)%n
            fs.append((x,x+n,y+n,y))
    mesh('piping',vs,fs,c)

def pouch(c,x,y,z,w,h,d):
    shape(c,[(y+h*t,x,z,w*scale,d*scale) for t,scale in [(-1,.6),(-.88,.9),(-.6,1),(.65,1),(.91,.88),(1,.59)]],20)

shape(teal,[(.782,0,0,.17,.12),(.818,0,0,.19,.132),(.851,0,0,.203,.147),(.889,.004,0,.197,.14),(.905,.002,0,.204,.148),(.94,-.006,0,.19,.127),(1.075,0,0,.168,.121),(1.182,0,0,.194,.14),(1.252,0,0,.191,.115),(1.31,0,0,.091,.078)],24)
pouch('104e59',0,.803,0,.191,.03,.134)
oval(skin,0,1.33,0,.079,.14,.075)
oval('b54b28',0,1.27,.068,.238,.093,.187)
oval('e98336',0,1.23,.116,.209,.107,.14)
oval(gold,0,1.291,.012,.21,.064,.18)
tube('ed8d33',[(-.175,1.3,-.067),(-.09,1.245,-.14),(.015,1.242,-.152),(.15,1.283,-.1)],.025)
tube('f7dfae',[(0,.808,-.131),(0,.898,-.15),(0,1.056,-.126),(0,1.187,-.145),(0,1.27,-.125)],.006)
for s in [-1,1]:
    tube('60322c',[(s*.125,.88,-.106),(s*.147,1.035,-.091),(s*.159,1.21,-.102),(s*.169,1.278,.014),(s*.132,1.14,.19)],.025)
    tube(cream,[(s*.049,1.26,-.15),(s*.056,1.176,-.146),(s*.058,1.1,-.135)],.006)
    oval(gold,s*.058,1.1,-.135,.009,.016,.01,8)
    oval('ad6740',s*.15,1.08,-.097,.029,.029,.019)
    tube('145462',[(s*.032,.933,-.134),(s*.105,.914,-.117),(s*.125,.87,-.117)],.009)
# rounded backpack, flap, two clasps and brass campus pin
pouch('582e34',0,1.01,.208,.188,.216,.096)
pouch('bd5e32',0,1.015,.231,.18,.203,.092)
pouch('e49446',0,1.113,.235,.19,.103,.106)
pouch('833d29',0,.917,.298,.129,.073,.044)
for s in [-1,1]:
    tube('592635',[(s*.097,1.165,.315),(s*.097,1.07,.337),(s*.096,1.003,.311)],.018)
    box('ffdb82',s*.097,1.049,.35,.04,.026,.014)
oval('ffd469',0,1.12,.34,.038,.039,.009)
oval(teal,0,1.12,.348,.025,.025,.006)
group('torso')
# rounded jaw, brow, cheeks and curved smile
shape(skin,[(-.189,0,-.066,.044,.059),(-.17,0,-.055,.098,.1),(-.132,0,-.04,.159,.139),(-.081,0,-.022,.197,.169),(-.022,0,0,.212,.199),(.073,0,0,.215,.198),(.16,0,0,.184,.164),(.221,0,0,.089,.093)],28)
for s in [-1,1]:
    oval(skin,s*.204,-.027,.005,.036,.058,.029)
    oval('f39581',s*.122,-.078,-.157,.025,.008,.005)
    tube('532337',[(s*.044,.041,-.196),(s*.082,.055,-.183),(s*.128,.047,-.156)],.006)
tube('99404a',[(-.038,-.111,-.184),(-.018,-.119,-.185),(.005,-.12,-.185),(.024,-.117,-.184),(.038,-.109,-.182)],.0039)
oval('f7ac81',0,-.066,-.192,.01,.009,.009)
# Chestnut layered bob with a small tied crest
oval(hair,0,.102,.046,.246,.221,.241,24)
oval('542836',0,.018,.118,.234,.203,.171,20)
for i in range(22):
    a=i*m.tau/22
    x,z=.226*m.cos(a),.218*m.sin(a)
    front=z<-.127
    low=(.066+.036*m.sin(3*i)) if front else (-.152+.033*m.sin(i*17))
    c=['65303a','763b37','693235','582737'][i%4]
    shape(c,[(low,x*.91-.045,z*.99+.018,.002,.002),(low+.04,x-.024,z,.034,.034),(.105,x,z+.012,.056,.055),(.195,x*.9+.02,z*.87+.02,.071,.066),(.274,x*.57+.02,z*.49+.025,.069,.057),(.325,.02,.027,.038,.039)],10)
for s in [-1,1]:
    shape('6c3134',[(-.138,s*.179,-.115,.001,.002),(-.052,s*.204,-.1,.036,.034),(.114,s*.195,-.119,.069,.076),(.223,s*.121,-.109,.068,.059),(.287,.028,-.055,.045,.043)])
oval('502637',.038,.306,.165,.088,.07,.077)
oval(gold,.043,.335,.17,.084,.028,.073)
oval('673339',.05,.387,.188,.11,.078,.092,16)
for y in [.115,.148]:
    tube('ffd977',[(-.221,y,-.152),(-.155,y+.027,-.21)],.009)
group('head')
for s in [-1,1]:
    oval('fff8df',s*.083,-.023,-.179,.043,.051,.012)
    oval('361c2e',s*.079,-.022,-.188,.032,.048,.01)
    oval('b55d3e',s*.079,-.039,-.195,.022,.024,.006)
    oval('301f36',s*.079,-.015,-.2,.017,.026,.004)
    oval('ffffff',s*.069,-.003,-.206,.009,.012,.003)
    tube('301928',[(s*.043,.008,-.196),(s*.083,.026,-.193),(s*.107,.019,-.187),(s*.131,.009,-.165)],.006)
group('eyes')
for name,c,rows in [
    ('thigh',navy,[(-.43,.056),(-.395,.071),(-.339,.078),(-.313,.074),(-.15,.098),(-.023,.102),(.062,.083)]),
    ('shin','354460',[(-.328,.057),(-.275,.063),(-.263,.072),(-.234,.065),(-.124,.079),(-.033,.067),(.045,.062)]),
    ('arm',teal,[(-.311,.063),(-.281,.085),(-.21,.079),(-.142,.09),(-.06,.097),(.017,.091),(.066,.061),(.085,.023)]),
    ('forearm','1d8385',[(-.245,.053),(-.209,.064),(-.18,.085),(-.146,.08),(-.118,.087),(-.032,.08),(.034,.063)])]:
    shape(c,[(y,0,0,r,r) for y,r in rows],16)
    if name=='shin':
        pouch(cream,0,-.387,-.045,.083,.032,.151)
        oval('c74c34',0,-.346,-.042,.08,.068,.143)
        oval(cream,0,-.36,-.139,.067,.026,.053)
        for k in range(3):oval(cream,0,-.284-k*.008,-.057-k*.023,.043,.006,.008,8)
        pouch(gold,0,-.293,0,.074,.017,.078)
    if name=='forearm':
        oval(skin,0,-.28,0,.049,.066,.061)
        for finger in range(4):
            oval(skin,0,-.323+.003*abs(1-finger),-.038+finger*.024,.032,.038,.015,8)
        oval(skin,-.008,-.282,-.053,.026,.042,.023,8)
        pouch(navy,0,-.225,0,.065,.031,.071)
        pouch(gold,0,-.237,0,.066,.006,.072)
    if name=='arm':
        for y in [-.12,-.153]:pouch(cream,0,y,0,.093,.008,.094)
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
