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
scene.name = "Civil Image Bureau — operator furniture"
rng = random.Random(42)


def collection(name):
    c = bpy.data.collections.new(name)
    scene.collection.children.link(c)
    return c


def mat(name, color, rough=.54, metal=0, image=None):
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

    def tex(source,y):
        node=tree.nodes.new("ShaderNodeTexImage")
        node.location=(-680,y)
        node.image=bpy.data.images.load(str(maps/source))
        if source.endswith('.png'):
            node.image.colorspace_settings.name="Non-Color"
        node.image.pack()
        return node.outputs[0]

    if image:
        tree.links.new(tex(image,370),bs.inputs["Base Color"])
    if image == "Walnut.jpg":
        split=tree.nodes.new("ShaderNodeSeparateColor")
        split.location=(-260,0)
        tree.links.new(tex("Finish.png",40),split.inputs[0])
        tree.links.new(split.outputs[1],bs.inputs["Roughness"])
        tree.links.new(split.outputs[2],bs.inputs["Metallic"])
        normal=tree.nodes.new("ShaderNodeNormalMap")
        normal.location=(-260,-250)
        tree.links.new(tex("Pores.png",-290),normal.inputs["Color"])
        tree.links.new(normal.outputs[0],bs.inputs["Normal"])
    return material


wood=mat("Walnut | shellac",(.14,.056,.025),image="Walnut.jpg")
stained=mat("Dark moulding",(.053,.018,.009),.39)
brass=mat("Aged brass",(.30,.155,.055),.37,.78)
bright=mat("Polished edges",(.54,.304,.125),.27,.72)
shadow=mat("Recess",(.009,.005,.003),.72)
enamel=mat("Blackened steel",(.029,.020,.014),.36,.63)
printed=mat("Bureau stationery",(.46,.29,.12),image="Bureau.jpg")
oxblood=mat("Lacquered oxblood",(.103,.012,.009),.24)
felt=mat("Stamp ink",(.062,.004,.012),.85)
cream=mat("Ivory stoneware",(.43,.285,.156),.27)
coffee=mat("Cold coffee",(.022,.007,.003),.11)
manila=mat("Expanding file",(.34,.173,.068),.75)
kraft=mat("Pressboard",(.14,.049,.018),.7)
stock=[mat("Bureau stock "+str(i),c,.86) for i,c in enumerate(
    [(.51,.369,.204),(.385,.247,.111),(.617,.48,.276)])]

parent=None
parts=collection("Desk")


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
    ob.empty_display_size=.06
    ob.location=(x,y,z)
    ob.rotation_euler.z=radians(angle)
    return ob


def box(name,loc,size,material=wood,r=.006,vertical=False):
    w,d,h=[v/2 for v in size]
    p=[(u*w,v*d,t*h) for t in [-1,1] for u,v in [(-1,-1),(1,-1),(1,1),(-1,1)]]
    f=[(3,2,1,0),(4,5,6,7)]+[(i,(i+1)%4,(i+1)%4+4,i+4) for i in range(4)]
    ob=mesh(name,p,f,material,loc)
    if material == wood:
        layer=ob.data.uv_layers.new(name="Finish")
        for face in ob.data.polygons:
            offset=rng.uniform(.39,.61),rng.uniform(.40,.60)
            for i in face.loop_indices:
                a,b,c=p[ob.data.loops[i].vertex_index]
                s,t=[(a,b),(a,c),(b,c)][max(range(3),key=lambda j:abs(face.normal[2-j]))]
                if vertical and abs(face.normal.z)<.5:
                    s,t=t,s
                layer.data[i].uv=(offset[0]+s/5.15,offset[1]+t/3.2)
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
    o=mesh(name,sum(rings,[]),join_rings(rings),m,loc)
    for poly in list(o.data.polygons)[:-2]:
        poly.use_smooth=True
    if front:
        o.rotation_euler.x=pi/2
    return o


def pipe(name,coords,r,m):
    data=bpy.data.curves.new(name,"CURVE")
    data.dimensions="3D"
    data.bevel_depth=r
    data.bevel_resolution=2
    data.resolution_u=5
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


def desktop():
    # The veneer rolls down each edge. Map the wear band onto the actual roundover.
    loops=[]
    coords=[]
    for z,inset,uv_offset in [
            (.871,.015,.103),(.874,.006,.094),(.881,0,.086),(.946,0,.024),
            (.958,.002,.014),(.969,.007,.005),(.976,.016,-.007),(.980,.03,-.03)]:
        row=[]
        for k,(i,j) in enumerate([(1,1),(-1,1),(-1,-1),(1,-1)]):
            for step in range(11):
                a=(k+step/10)*pi/2
                cx,cy=i*1.854,j*.754
                row.append((cx+(.106-inset)*cos(a),cy+(.106-inset)*sin(a),z))
                coords.append((.5+(cx+(.106+uv_offset)*cos(a))/4.16,
                               .5+(cy+(.106+uv_offset)*sin(a))/2))
        loops.append(row)
    slab=mesh("Writing surface",sum(loops,[]),join_rings(loops),wood,uvs=coords)
    for f in list(slab.data.polygons)[:-2]:
        f.use_smooth=True
    box("Underlip",(0,0,.858),(3.826,1.636,.04),stained,.018)
    box("Stringing",(0,0,.843),(3.785,1.601,.008),brass,.003)
    box("Rear modesty panel",(0,.594,.54),(1.96,.069,.616),wood,.015)
    box("Lower rail",(0,.573,.242),(1.96,.087,.051),stained,.012)
    box("Pencil drawer",(0,-.618,.771),(1.816,.19,.127),wood,.014)
    box("Lip",(0,-.721,.728),(.64,.033,.024),stained,.009)
    turned("Key plate",(0,-.72,.779),[(.038,0),(.04,.005),(.036,.011)],brass,24,True)
    turned("Keyhole",(0,-.732,.784),[(.011,0),(.01,.002)],shadow,16,True)
    box("Slot",(0,-.733,.77),(.011,.005,.022),shadow,.002)


def drawer(cx,z,h,index):
    box("Drawer front",(cx,-.713,z),(.842,.073,h),wood,.012)
    box("Raised field",(cx,-.749,z),(.786,.016,h-.042),wood,.007)
    label_z=z+h/2-.066
    box("Label holder",(cx,-.761,label_z),(.25,.014,.078),brass,.006)
    box("Label recess",(cx,-.769,label_z),(.218,.006,.06),shadow,.002)
    u,v=(index%3)*340,740+(index//3)*100
    print_rect("Index card",(cx,-.773,label_z),.207,.052,(u+6,v+5,u+332,v+94),True)
    for i in [-1,1]:
        turned("Rivet",(cx+i*.116,-.768,label_z),[(.005,0),(.004,.004)],bright,10,True)
    level=z-.041
    for i in [-1,1]:
        turned("Rosette",(cx+i*.142,-.757,level),[(.028,0),(.029,.006),(.023,.011),(.017,.013)],brass,20,True)
    pipe("Bail pull",[(cx+i,y,level+d) for i,y,d in [
        (-.142,-.765,0),(-.138,-.797,-.003),(-.119,-.81,-.011),(0,-.815,-.014),
        (.119,-.81,-.011),(.138,-.797,-.003),(.142,-.765,0)]],.013,bright)


def pedestal(side):
    cx=1.388*side
    box("Recessed toe",(cx,0,.049),(.878,1.36,.098),stained,.018)
    box("Plinth",(cx,0,.115),(.966,1.502,.065),wood,.015)
    box("Foot bead",(cx,0,.147),(.94,1.469,.018),stained,.007)
    box("Case",(cx,.012,.492),(.904,1.419,.692),stained,.012)
    for i in [-1,1]:
        x=cx+i*.45
        box("Stile",(x,-.69,.494),(.055,.122,.69),wood,.01,True)
        box("Rear post",(x,.674,.494),(.055,.106,.69),wood,.01,True)
        box("Veneered end",(x,.004,.499),(.023,1.269,.644),wood,.008,True)
        for z in [.189,.796]:
            box("Side rail",(x+.011*i,.004,z),(.019,1.272,.056),wood,.007)
    if side<0:
        for i in range(3):
            drawer(cx,.718-i*.222,.212,i)
    else:
        drawer(cx,.718,.212,3)
        drawer(cx,.386,.432,4)


desktop()
pedestal(-1)
pedestal(1)


parts=collection("Stationery")
parent=pivot("Stamp",1.14,.017,.98,-9)
box("Rubber die",(0,0,.009),(.241,.123,.018),felt,.004)
box("Cushion",(0,0,.02),(.25,.13,.012),shadow,.004)
box("Foot",(0,0,.052),(.255,.138,.059),oxblood,.012)
print_rect("Seal legend",(0,-.0695,.05),.213,.036,(506,946,942,1015),True)
turned("Ferrule",(0,0,.08),[(.045,0),(.046,.008),(.04,.013),(.036,.024)],bright)
turned("Handle",(0,0,.1),[(.034,0),(.034,.009),(.025,.018),(.021,.036),(.022,.058),
       (.027,.078),(.045,.109),(.057,.128),(.06,.148),(.057,.168),(.048,.184),
       (.035,.196),(.02,.202),(.009,.203)],oxblood,40)
turned("Cap",(0,0,.303),[(.011,-.001),(.011,.001),(.009,.002)],brass,16)
parent=pivot("Ink pad",1.49,-.103,.98,7)
box("Ink tin",(0,0,.022),(.293,.209,.044),enamel,.016)
box("Rim",(0,0,.043),(.277,.192,.009),brass,.004)
box("Ink well",(0,0,.047),(.262,.178,.009),shadow,.004)
box("Felt",(0,0,.052),(.245,.159,.008),felt,.004)
parent=pivot("Attendance",1.072,-.457,.98,-11)
box("Board",(0,0,.012),(.464,.633,.024),kraft,.011)
for i in range(4):
    paper=box("Paper",(0,-.014,.025+i*.002),(.401,.566,.002),stock[i%3],.0004)
    paper.rotation_euler.z=.012*(i-3)
print_rect("Attendance form",(0,-.014,.033),.403,.568,(4,4,508,732))
box("Clip mounting plate",(0,.271,.032),(.231,.078,.016),brass,.005)
barrel=turned("Hinge",(-.094,.268,.051),[(.012,0),(.012,.188)],bright,16)
barrel.rotation_euler.y=pi/2
pipe("Clamp",[(-.086,.263,.052),(-.116,.225,.043),(-.109,.206,.039),
     (0,.204,.039),(.109,.206,.039),(.116,.225,.043),(.086,.263,.052)],.005,bright)
for side in [-1,1]:
    turned("Pin",(side*.102,.277,.04),[(.007,0),(.005,.004)],enamel,12)

for i in range(3):
    parent=pivot("File %02d"%(i+1),-1.385+.034*i,.30-.03*i,.98+i*.056,[-4,3,-8][i])
    folder=[kraft,manila,stained][i]
    box("Cover",(0,0,.004),(.665,.488,.008),folder,.003)
    box("Spine",(0,.24,.029),(.662,.015,.05),folder,.006)
    for j in range(10):
        leaf=box("Bundle",(rng.uniform(-.009,.009),rng.uniform(-.009,.002),.01+.004*j),
                 (.634,.455,.004),stock[rng.randrange(3)],.0007)
        leaf.rotation_euler.z=rng.uniform(-.018,.018)
    box("Tab",(-.201+.191*i,-.232,.026),(.146,.057,.006),manila,.002)
    box("Folder",(0,0,.052),(.665,.488,.008),folder,.003)
    if i==2:
        print_rect("Correction form",(.014,0,.057),.414,.587,(516,4,1019,732)).rotation_euler.z=pi/2+.033
        box("Binding tape",(-.174,0,.061),(.029,.493,.006),manila,.002)
        box("Tape return",(-.174,-.245,.03),(.029,.005,.056),manila,.002)

parent=pivot("Operator's cup",-1.126,-.345,.98,12)
turned("Coaster",(0,0,0),[(.148,0),(.152,.005),(.152,.012),(.147,.016)],kraft,40)
turned("Cup",(0,0,.016),[(.092,0),(.1,.005),(.105,.015),(.11,.2),(.111,.216),
       (.108,.223),(.102,.224),(.098,.218),(.096,.2),(.092,.04),(.082,.027)],cream,48)
rim=turned("Stained rim",(0,0,.016),[(.1104,.194),(.1109,.198)],stained,48)
# Leave the cup open.
import bmesh
bm=bmesh.new()
bm.from_mesh(rim.data)
bmesh.ops.delete(bm,geom=[f for f in bm.faces if len(f.verts)>4],context="FACES_ONLY")
bm.to_mesh(rim.data)
bm.free()
turned("Coffee",(0,0,.016),[(.096,.158),(.096,.165),(.091,.161)],coffee,48)
pipe("Cup handle",[(-.096,0,.199),(-.173,0,.191),(-.189,0,.14),(-.166,0,.09),(-.094,0,.07)],.016,cream)
print_rect("Inventory", (0,-.110,.138),.081,.027,(686,845,1013,935),True)

for area in bpy.context.screen.areas if bpy.context.screen else []:
    if area.type == 'VIEW_3D':
        region=area.spaces.active.region_3d
        region.view_location=(0,0,.62)
        region.view_distance=4.75
        region.view_rotation=Vector((.4,1,-.53)).to_track_quat('-Z','Y')
        area.spaces.active.shading.color_type='MATERIAL'
target=ROOT/'art/source/desk.blend'
target.parent.mkdir(parents=True,exist_ok=True)
bpy.ops.wm.save_as_mainfile(filepath=str(target),compress=True)
