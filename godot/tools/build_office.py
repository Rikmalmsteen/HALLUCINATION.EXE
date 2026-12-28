"""Blender 4.3, background only. Pass -- MAP_DIRECTORY after this script."""
import bpy
import sys
import random
from math import sin, cos, pi, radians
from pathlib import Path
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
maps = Path(sys.argv[sys.argv.index("--")+1]).resolve()
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version = 0
scene = bpy.context.scene
scene.name = "Civil Image Bureau — records room"
rng = random.Random(42)


def collection(name):
    c = bpy.data.collections.new(name)
    scene.collection.children.link(c)
    return c


def mat(name, color, rough=.54, metal=0, image="Grime.jpg"):
    material = bpy.data.materials.new(name)
    material.use_nodes = True
    tree = material.node_tree
    bs = tree.nodes.get("Principled BSDF")
    bs.location = (150,260)
    tree.nodes.get("Material Output").location=(480,260)
    material.diffuse_color = (*color,1)
    bs.inputs["Base Color"].default_value = (*color,1)
    bs.inputs["Roughness"].default_value = rough
    bs.inputs["Metallic"].default_value = metal

    if image:
        node=tree.nodes.new("ShaderNodeTexImage")
        node.location=(-680,240)
        node.image=bpy.data.images.load(str(maps/image),check_existing=True)
        if not node.image.packed_file:
            node.image.pack()
        if image=="Grime.jpg":
            mix=tree.nodes.new("ShaderNodeMix")
            mix.location=(-340,220)
            mix.data_type="RGBA"
            mix.blend_type="MULTIPLY"
            mix.inputs[0].default_value=1
            mix.inputs[6].default_value=material.diffuse_color
            tree.links.new(node.outputs[0],mix.inputs[7])
            tree.links.new(mix.outputs[2],bs.inputs["Base Color"])
        else:
            tree.links.new(node.outputs[0],bs.inputs["Base Color"])
    return material


wood=mat("Mahogany",(.138,.058,.021),.43)
brass=mat("Label brass",(.46,.29,.12),.34,.72)
dark=mat("Bronzed trim",(.068,.045,.022),.41,.63)
steel=mat("Nickel",(.4,.374,.319),.28,.72,None)
black=mat("Recess",(.009,.007,.004),.67,0,None)
iron=mat("Service pipes",(.085,.079,.053),.51,.52,None)
panel=mat("Olive enamel",(.12,.134,.078),.53,.28)
worn=mat("Peeled drawer fronts",(.096,.117,.066),.46,.17,"Patina.jpg")
wall=mat("Distemper",(.37,.27,.15),.88,0,"Distemper.jpg")
plinth=mat("Skirting",(.044,.045,.031),.65)
board=mat("Pressed cork",(.27,.118,.049),.88)
printed=mat("Registry",(.62,.42,.23),.81,0,"Registry.jpg")
kraft=mat("Acid board",(.336,.186,.078),.81)
manila=mat("Manila",(.52,.336,.16),.82)
oxblood=mat("Lacquered pins",(.32,.021,.014),.29,0,None)
ivory=mat("Form 8 housing",(.574,.433,.273),.42)
taupe=mat("Form 8 underbody",(.21,.156,.098),.46)
bakelite=mat("Bakelite",(.043,.024,.013),.28)
hood=mat("Smoke",(.071,.034,.014),.21,.29)
glaze=mat("Bottle green ceramic",(.055,.078,.042),.38)
leaf=[mat("Pothos "+str(i),c,.63,0,None) for i,c in enumerate(
      [(.054,.114,.021),(.033,.081,.017),(.101,.139,.032),(.059,.108,.041)])]
bulb=mat("Tube",(.98,.85,.58),.3,0,None)
bs=bulb.node_tree.nodes.get("Principled BSDF")
bs.inputs["Emission Color"].default_value=(1,.735,.356,1)
bs.inputs["Emission Strength"].default_value=1.05
parent=None
parts=collection("Shell")


def mesh(name,verts,faces,material,loc=(0,0,0),uvs=None):
    data=bpy.data.meshes.new(name)
    data.from_pydata(verts,[],faces)
    data.materials.append(material)
    data.update()
    ob=bpy.data.objects.new(name,data)
    parts.objects.link(ob)
    ob.parent=parent
    ob.location=loc
    if uvs:
        layer=data.uv_layers.new(name="Finish")
        for loop in data.loops:
            layer.data[loop.index].uv=uvs[loop.vertex_index]
    return ob


def pivot(name,x,y,z,angle):
    ob=bpy.data.objects.new(name,None)
    parts.objects.link(ob)
    ob.parent=parent
    ob.empty_display_size=.06
    ob.location=(x,y,z)
    ob.rotation_euler.z=radians(angle)
    return ob


def box(name,loc,size,material=wood,r=.006):
    w,d,h=[v/2 for v in size]
    p=[(u*w,v*d,t*h) for t in [-1,1] for u,v in [(-1,-1),(1,-1),(1,1),(-1,1)]]
    f=[(3,2,1,0),(4,5,6,7)]+[(i,(i+1)%4,(i+1)%4+4,i+4) for i in range(4)]
    ob=mesh(name,p,f,material,loc)
    if material not in (black,bulb,steel,oxblood):
        layer=ob.data.uv_layers.new(name="Finish")
        for face in ob.data.polygons:
            offset=rng.uniform(.39,.61),rng.uniform(.40,.60)
            for i in face.loop_indices:
                a,b,c=p[ob.data.loops[i].vertex_index]
                s,t=[(a,b),(a,c),(b,c)][max(range(3),key=lambda j:abs(face.normal[2-j]))]
                if material in (worn,wall) and abs(face.normal.y)>.9:
                    layer.data[i].uv=(.5+s/(2*w)*.999,.5+t/(2*h)*.999)
                    continue
                layer.data[i].uv=(offset[0]+s*.85,offset[1]+t*.85)
    if r:
        mod=ob.modifiers.new("Edge radius","BEVEL")
        mod.width=min(r,w*.88,d*.88,h*.88)
        mod.segments=3 if r>.007 else 2
        mod.harden_normals=True
        ob.modifiers.new("Normals","WEIGHTED_NORMAL").keep_sharp=True
    return ob


def join_rings(loops):
    n=len(loops[0])
    faces=[]
    for j in range(len(loops)-1):
        for i in range(n):
            a=j*n+i
            b=j*n+(i+1)%n
            faces.append((a,b,b+n,a+n))
    start=(len(loops)-1)*n
    return faces+[tuple(reversed(range(n))),tuple(range(start,start+n))]


def turned(name,loc,profile,m,n=32,front=False):
    rings=[[(r*cos(2*pi*i/n),r*sin(2*pi*i/n),z) for i in range(n)] for r,z in profile]
    coords=[(.5+v[0]*2,.5+v[1]*2+.32*v[2]) for ring in rings for v in ring]
    o=mesh(name,sum(rings,[]),join_rings(rings),m,loc,coords)
    for poly in list(o.data.polygons)[:-2]:
        poly.use_smooth=True
    if front:
        o.rotation_euler.x=pi/2
    return o


def pipe(name,coords,r,m):
    data=bpy.data.curves.new(name,"CURVE")
    data.dimensions="3D"
    data.bevel_depth=r
    data.bevel_resolution=1
    data.resolution_u=3
    data.use_fill_caps=True
    curve=data.splines.new("BEZIER")
    curve.bezier_points.add(len(coords)-1)
    for pt,xyz in zip(curve.bezier_points,coords):
        pt.co=xyz
        pt.handle_left_type=pt.handle_right_type="AUTO"
    data.materials.append(m)
    ob=bpy.data.objects.new(name,data)
    parts.objects.link(ob)
    ob.parent=parent
    return ob


def print_rect(name,loc,w,h,rect,front=False):
    a,b,c,d=rect
    uvs=[(u/1024,1-v/1024) for u,v in [(a,d),(c,d),(c,b),(a,b)]]
    verts=[(-w/2,-h/2,0),(w/2,-h/2,0),(w/2,h/2,0),(-w/2,h/2,0)]
    ob=mesh(name,verts,[(0,1,2,3)],printed,loc,uvs)
    if front:
        ob.rotation_euler.x=pi/2
    return ob



def card(x,y,z,w,h,i):
    v=432+84*i
    print_rect("Inventory card",(x,y,z),w,h,(663,v+2,1020,v+74),True)


# Architecture. Front is open for the operator and the studio cameras.
box("Rear",(0,2.31,1.66),(8.2,.12,3.32),wall,0)
box("Floor",(0,.1,-.05),(8.2,7,.1),plinth,0)
box("Soffit",(0,.2,3.385),(8.2,5.1,.13),plinth,0)
for x in (-4.1,3.03):
    box("Return",(x,.05,1.66),(5,.12,3.32),wall,0).rotation_euler.z=pi/2
    box("Corner",(x+(.078 if x<0 else -.078),2.186,1.66),(.09,.1,3.3),iron)
for z,h in [(1.479,.045),(1.514,.015),(.09,.18),(3.25,.134)]:
    box("Dado",(0,2.216,z),(8.16,.065,h),plinth)
    for x in (-4.04,2.97):
        box("Return trim",(x,.12,z),(.068,4.23,h),plinth)
for i in range(3):
    x=2.76-.113*i
    r=[.038,.017,.024][i]
    z=3.03+.077*i
    pipe("Supply",[(x,2.107,0),(x,2.107,1.61),(x,2.107,z-.15),(x-.035,2.107,z-.036),
                   (x-.145,2.107,z),(1.24,2.107,z),(-1.6,2.107,z)],r,iron)
    for k in (.59,1.69,2.07,2.75):
        turned("Ferrule",(x,2.107,k),[(r,0),(r+.009,.004),(r+.009,.041),(r,.046)],dark,14)
for x in [-1.52,1.06]:
    box("Stud",(x,2.208,2.36),(.061,.058,1.71),iron)
box("Fuse box",(-1.57,2.118,2.485),(.29,.146,.4),panel,.022)
for i in range(6):
    box("Louvre",(-1.57,2.041,2.568-.024*i),(.175,.014,.012),dark,.005)
pipe("Lead",[(-1.57,2.164,2.54),(-1.57,2.164,2.95),(-1.47,2.164,3.043),(-1.02,2.16,3.06)],.015,iron)

# Pendant trough, ceramic tombstones, two fluorescent tubes.
parts=collection("Fluorescent")
parent=pivot("Fitting",-.08,.10,2.81,3)
box("Ballast",(0,0,.097),(2.12,.315,.112),iron,.018)
box("Skirt",(0,0,.052),(2.22,.393,.061),panel,.014)
box("Enamel reflector",(0,0,.021),(2.13,.342,.019),ivory)
box("Fold",(0,-.196,.024),(2.214,.019,.025),dark)
for side in (-1,1):
    x=side*1.04
    box("Cap",(x,0,-.026),(.066,.345,.098),taupe,.012)
    turned("Flex",(x*.77,0,.14),[(.007,0),(.007,.44)],black,10)
    turned("Anchor",(x*.77,0,.15),[(.032,0),(.022,.034)],brass,12)
    for y in (-.11,.11):
        turned("Contact",(x*.93,y,-.04),[(.036,-.048),(.036,.048)],steel,16).rotation_euler.y=pi/2
for y in (-.11,.11):
    turned("T12",(0,y,-.04),[(.031,-.934),(.031,.934)],bulb,24).rotation_euler.y=pi/2
parent=None

parts=collection("NoticeBoard")
parent=pivot("Staff notices",-2.845,2.182,2.306,0)
box("Cork",(0,0,0),(2.027,.073,1.327),board)
for s in (-1,1):
    box("Stile",(s*1.025,-.014,0),(.058,.096,1.387),wood,.008)
    box("Rail",(0,-.014,s*.665),(2.01,.096,.058),wood,.008)
    box("Liner",(s*.989,-.058,0),(.012,.012,1.28),brass)
    box("Liner",(0,-.058,s*.63),(1.97,.012,.012),brass)
forms=[(3,3,317,469),(332,3,646,469),(3,488,497,1020),(663,3,1021,419)]
for i,(kind,x,z,w,h,a) in enumerate([
        (0,-.704,.21,.391,.59,4),(1,.697,.173,.353,.55,-6),
        (0,.217,.18,.39,.61,6),(1,-.6,-.283,.39,.509,-6),
        (2,-.164,.041,.687,.732,-5),(3,.47,-.104,.391,.455,10)]):
    board_root=parent
    parent=pivot("Notice %02d"%i,x,-.045-i*.006,z,0)
    parent.rotation_euler.y=radians(a)
    box("Paper",(0,0,0),(w,.004,h),manila,.001)
    print_rect("Staff document",(0,-.003,0),w,h,forms[kind],True)
    for u in ([-.41,.41] if kind==2 else [rng.uniform(-.12,.12)]):
        turned("Pin",(u*w,-.003,h*.438),[(.015,0),(.011,.013),(.018,.021),(.015,.031)],
               oxblood if i%2==0 else brass,14,True)
    parent=board_root
parent=None

# Dot matrix teleprinter. Profile coordinates are (depth, height) pairs.
def casting(name,x,width,profile,m,bevel):
    loops=[[(u,y,z) for y,z in profile] for u in (-width/2,width/2)]
    ob=mesh(name,sum(loops,[]),join_rings(loops),m,(x,0,0))
    layer=ob.data.uv_layers.new(name="Finish")
    for face in ob.data.polygons:
        for i in face.loop_indices:
            u,v,t=ob.data.vertices[ob.data.loops[i].vertex_index].co
            layer.data[i].uv=(v,t) if abs(face.normal.x)>.8 else (u,.6*v+.8*t)
    b=ob.modifiers.new("Moulded radius","BEVEL")
    b.width=bevel
    b.segments=4
    b.harden_normals=True
    ob.modifiers.new("Weighted","WEIGHTED_NORMAL").keep_sharp=True


def spindle(name,x,y,z,w,r,m):
    ob=turned(name,(x,y,z),[(r,-w/2),(r,w/2)],m,20)
    ob.rotation_euler.y=pi/2
    return ob


parts=collection("Printer")
parent=pivot("Teleprinter",-2.412,1.52,1.137,16)
box("Stand",(0,0,-.575),(1.54,.898,1.112),wood,.03)
box("Cap",(0,0,-.046),(1.66,1.01,.092),wood,.029)
box("Lip",(0,-.463,-.103),(1.585,.034,.018),brass)
for i in range(3):
    box("Tray",(0,-.455,-.266-i*.308),(1.476,.057,.283),plinth,.009)
    box("Grip",(0,-.504,-.227-i*.308),(.405,.082,.043),brass)
for u in [-.563,.563]:
    for v in [-.32,.32]:
        turned("Foot",(u,v,0),[(.065,0),(.072,.048)],black,16)
casting("Lower shell",0,1.418,[(-.39,.042),(.404,.042),(.434,.227),(-.467,.227)],taupe,.034)
box("Case seam",(0,-.012,.227),(1.389,.875,.035),bakelite,.015)
casting("Lid",0,1.451,[(-.472,.241),(.45,.241),(.45,.46),(.374,.511),
                          (-.137,.511),(-.327,.441),(-.472,.341)],ivory,.024)
for x in (-.632,.632):
    casting("Shoulders",x,.185,[(-.314,.402),(.39,.429),(.366,.568),
                                     (.254,.601),(.04,.588),(-.217,.51)],ivory,.021)
    for i in range(9):
        box("Cooling slit",(x,.05+i*.021,.590+i*.0012),(.119,.01,.004),bakelite,.002)
    spindle("Knob",x*1.168,.116,.451,.084,.093,bakelite)
    spindle("Knob centre",x*1.242,.116,.451,.013,.064,taupe)
    for j in range(20):
        a=j*2*pi/20
        spindle("Knurl",x*1.174,.116+.091*cos(a),.451+.091*sin(a),.053,.007,dark)
box("Tractor channel",(0,.159,.521),(1.093,.361,.037),black)
spindle("Platen",0,.125,.539,1.067,.06,bakelite)
spindle("Bale",0,.046,.587,1.091,.011,steel)
for x in [-.44,-.211,.136,.44]:
    spindle("Roller",x,.046,.587,.059,.022,black)
casting("Smoked shield",0,1.082,[(-.311,.439),(.023,.501),(-.022,.589),
                                   (-.16,.557),(-.289,.496)],hood,.014)
spindle("Window moulding",0,-.303,.481,1.072,.009,brass)
box("Discharge slot",(-.121,-.474,.299),(.949,.027,.063),black,.014)
box("Edge",(-.121,-.491,.342),(.97,.032,.019),taupe)
box("Control recess",(.514,-.478,.302),(.322,.029,.087),bakelite)
for i,m in enumerate([oxblood,taupe,ivory]):
    box("Feed key",(.42+i*.092,-.502,.303),(.074,.042,.063),m,.01)
for i in range(17):
    box("Vent",(-.567+i*.023,-.444,.157),(.011,.013,.065),black,.003).rotation_euler.x=.396
box("Badge",(.492,-.447,.162),(.266,.023,.074),dark)
card(.492,-.461,.162,.237,.053,6)


def ribbon(name,center,width,profile,front_uv):
    # Fixed UV distance along the curve keeps the page moving over the rollers.
    verts,uv,faces=[],[],[]
    for i,(y,z,t) in enumerate(profile):
        for side in (-1,1):
            verts.append((center+side*width*.5,y,z))
            uv.append((.5+.5*side,1-t) if front_uv else ((581+side*68)/1024,1-(490+234*t)/1024))
        j=i*2
        if j:
            faces.append((j,j+1,j-1,j-2))
    sheet=mesh(name,verts,faces,printed,uvs=uv)
    for f in sheet.data.polygons:
        f.use_smooth=True
    return sheet


ribbon("Fanfold",0,.875,[(.231,.896,0),(.282,.865,.12),(.304,.794,.32),
                         (.298,.74,.50),(.255,.631,.76),(.225,.494,1)],False)
parts=collection("Printout")
ribbon("Decision copy",-.124,.638,[(-.453,.285,0),(-.521,.288,.12),(-.571,.269,.226),
       (-.595,.219,.329),(-.604,.142,.468),(-.601,.022,.69),(-.582,-.08,.88),
       (-.566,-.141,1)],True)
parent=None

# Filing cabinet. The second drawer has grown a second pull.
parts=collection("FilingCabinet")
parent=pivot("Central registry",1.769,1.608,0,-8)
box("Carcass",(0,.013,1.15),(1.058,.936,2.284),panel,.023)
box("Blind",(0,-.466,1.164),(.992,.031,2.183),black)
box("Cornice",(0,0,2.291),(1.086,.976,.049),panel,.013)
box("Toe",(0,-.006,.061),(.989,.9,.122),plinth,.009)
for s in (-1,1):
    box("Fold",(s*.506,-.464,1.15),(.038,.041,2.236),panel)
for i in range(4):
    cabinet=parent
    parent=pivot("Series "+"ABCD"[i],0,-.486-[.0,.049,.004,0][i],1.979-.531*i,0)
    box("Runner",(0,.217,0),(.93,.463,.494),iron)
    box("Drawer",(0,-.025,0),(.962,.064,.514),worn,.011)
    box("Recess",(0,-.065,.124),(.398,.023,.129),dark)
    box("Brass frame",(0,-.079,.124),(.381,.019,.113),brass,.004)
    box("Inset",(0,-.091,.124),(.332,.012,.08),black,.002)
    card(0,-.099,.124,.314,.069,i)
    for s in (-1,1):
        turned("Rivet",(s*.179,-.089,.124),[(.007,0),(.006,.006)],steel,10,True)
    if i==0:
        turned("Lock",(-.393,-.057,.167),[(.035,0),(.037,.009),(.028,.021)],brass,24,True)
        box("Key",(-.393,-.081,.167),(.008,.009,.033),black)
    for offset,z,span in [(0,-.059,.128)]+([(-.235,-.174,.081)] if i==1 else []):
        for s in (-1,1):
            turned("Boss",(offset+s*span,-.057,z),
                   [(.036,0),(.036,.007),(.023,.011),(.021,.026)],brass,16,True)
        pipe("Pull",[(offset-span,-.073,z),(offset-span,-.121,z-.01),
             (offset-span*.84,-.15,z-.021),(offset,-.16,z-.023),
             (offset+span*.84,-.15,z-.021),(offset+span,-.121,z-.01),
             (offset+span,-.073,z)],.016,steel)
    parent=cabinet
for i in range(2):
    cabinet=parent
    parent=pivot("Archive "+str(i),-.204+i*.041,-.028+i*.009,2.315+i*.273,[-3,5][i])
    box("Container",(0,.012,.124),(.576,.664,.247),kraft if i else manila,.013)
    box("Overlap",(0,.012,.215),(.584,.673,.021),wood)
    box("Lid",(0,.012,.244),(.604,.692,.057),manila if i else kraft)
    box("Register",(0,-.325,.07),(.313,.011,.078),dark)
    card(0,-.333,.07,.307,.071,4+i)
    turned("Eyelet",(0,-.319,.16),[(.039,0),(.039,.008),(.032,.014)],brass,22,True)
    turned("Finger hole",(0,-.335,.16),[(.028,0),(.028,.003)],black,22,True)
    parent=cabinet
parent=pivot("Pothos",.302,-.071,2.316,0)
turned("Saucer",(0,0,0),[(.151,0),(.17,.043),(.166,.055)],glaze)
turned("Planter",(0,0,.043),[(.112,0),(.143,.214),(.159,.216),(.16,.249),(.149,.255)],glaze)
turned("Soil",(0,0,.298),[(.139,0),(.138,.006)],black)


def heart(base,tip,facing,width):
    axis=tip-base
    normal=Vector(facing).normalized()
    side=normal.cross(axis).normalized()
    normal=axis.cross(side).normalized()
    points=[]
    for t,r in [(0,0),(-.084,.58),(.044,.923),(.247,1),(.54,.72),(.81,.329),(1,0)]:
        for s in (-1,0,1):
            along=t if s else max(t,.012)
            points.append(base+axis*along+side*(s*r*width)+normal*width*(.36*sin(pi*t)-abs(s)*r*.25))
    faces=[]
    for k in range(6):
        for s in range(2):
            a=3*k+s
            faces.append((a,a+3,a+4,a+1))
    points[1]=base
    # glTF material is double-sided. Collapse the top and bottom points.
    faces[:2]=[(1,3,4),(1,4,5)]
    faces[-2:]=[(15,19,16),(16,19,17)]
    ob=mesh("Leaf",points,faces,rng.choice(leaf))
    for f in ob.data.polygons:
        f.use_smooth=True
    # A thin, raised midrib on the larger leaves.
    if width>.061:
        pipe("Vein",[points[j]+normal*.001 for j in (1,7,13,16)],.0016,leaf[2])


for j in range(15):
    a=j*2.39
    reach=rng.uniform(.134,.317)
    v=Vector((cos(a)*reach,sin(a)*reach,rng.uniform(.07,.302)))
    tip=v+Vector((0,0,.32))
    stem=tip-v*.45+Vector((0,0,.053))
    pipe("Stem",[(0,0,.287),stem*.76+Vector((0,0,.155)),stem],.004,leaf[0])
    heart(stem,tip-Vector((0,0,rng.uniform(.02,.102))),(cos(a),sin(a),1),rng.uniform(.054,.085))
for j,(x,y,length) in enumerate([(.095,-.55,.69),(.273,-.411,.515),(.311,-.22,.344),(-.084,-.516,.41)]):
    pts=[Vector((0,0,.29)),Vector((x*.55,y*.54,.423)),Vector((x,y,.23))]
    for k in range(1,10):
        pts.append(Vector((x+.036*sin(k*1.72+j),y-.048*k/9,.23-length*k/9)))
    pipe("Runner",pts,.006,leaf[1])
    for k,pt in enumerate(pts[1:]):
        s=(-1)**(j+k)
        tip=pt+Vector((s*rng.uniform(.042,.147),rng.uniform(-.091,.038),rng.uniform(-.201,-.112)))
        heart(pt,tip,(rng.uniform(-.71,.66),-1,rng.uniform(-.02,.69)),rng.uniform(.044,.075))
parent=None

parts=collection("Records")
for i in range(2):
    parent=pivot("Bound minutes",1.564+i*.04,.479,.98+.106*i,[-4,7][i])
    binding=bakelite if i else wood
    box("Block",(0,.013,.053),(.56,.376,.081),manila,.007)
    for z in (.008,.098):
        box("Board",(0,.0,z),(.595,.431,.016),binding,.007)
    box("Spine",(0,-.202,.053),(.59,.049,.103),binding,.024)
    for x in (-.232,-.205,.205,.232):
        box("Band",(x,-.21,.053),(.009,.039,.096),brass,.004)
    card(0,-.228,.054,.209,.048,4+i)
    parent=None

parts=collection("Chair")
parent=pivot("Visitor",-1.148,-1.305,0,16)
box("Seat",(0,0,.495),(.874,.789,.149),glaze,.07)
for side in [-1,1]:
    pipe("Frame",[(side*.354,.278,.01),(side*.354,.278,.395),
                   (side*.354,-.282,.404),(side*.354,-.34,.056)],.032,iron)
    pipe("Stile",[(side*.352,-.29,.434),(side*.352,-.315,.827),
                 (side*.352,-.391,1.147)],.029,wood)
box("Back",(0,-.39,.971),(.914,.127,.518),wood,.06).rotation_euler.x=.125
box("Pad",(0,-.442,.974),(.869,.095,.452),glaze,.045).rotation_euler.x=.125
for j in range(10):
    turned("Stud",(-.36+j*.08,-.517,1.143),[(.011,0),(.011,.005),(.007,.01)],brass,12,True)

for area in bpy.context.screen.areas if bpy.context.screen else []:
    if area.type=='VIEW_3D':
        region=area.spaces.active.region_3d
        region.view_location=(-.421,1.367,1.646)
        region.view_distance=6.5
        region.view_rotation=Vector((-.058,1,-.155)).to_track_quat('-Z','Y')
        area.spaces.active.shading.color_type='MATERIAL'
target=ROOT/'art/source/office.blend'
target.parent.mkdir(parents=True,exist_ok=True)
bpy.ops.wm.save_as_mainfile(filepath=str(target),compress=True)
