"""Blender 4.3: generate the Civil Image Bureau workstation, facing -Y, Z up.

Run in a fresh background session. The source retains separate parts and modifiers.
The GLB contains only the machine. The screen mesh and its UVs drive picking in Godot.
"""
import math
from mathutils import Matrix
from math import cos, sin, pi, exp
from pathlib import Path
import sys

import bpy
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.name = "CIB 04"
bpy.context.preferences.filepaths.save_version = 0


def group(name):
    coll = bpy.data.collections.new(name)
    scene.collection.children.link(coll)
    return coll


def surface(name, color, rough=.55, metal=0):
    m = bpy.data.materials.new(name)
    m.diffuse_color = (*color, 1)
    m.use_nodes = True
    bs = m.node_tree.nodes.get("Principled BSDF")
    bs.inputs["Base Color"].default_value = (*color, 1)
    bs.inputs["Roughness"].default_value = rough
    bs.inputs["Metallic"].default_value = metal
    return m


shell = surface("Oxidized ABS", (.47, .31, .155), .45)
rim = surface("Bakelite", (.29, .176, .081), .54)
cream = surface("Ivory", (.605, .453, .26), .4)
rubber = surface("Gasket", (.036, .021, .011), .75)
dark = surface("Cavity", (.008, .004, .003), .82)
green = surface("Cathode", (.012, .023, .008), .18, .24)
steel = surface("Worn brass", (.22, .143, .075), .41, .68)
red = surface("Ruby", (.24, .011, .045), .25, .28)
pink = surface("Filament", (.87, .007, .163), .22)
bs = pink.node_tree.nodes.get("Principled BSDF")
bs.inputs["Emission Color"].default_value = (1, .003, .18, 1)
bs.inputs["Emission Strength"].default_value = 4


def mesh(name, verts, faces, mat, smooth=True):
    geo = bpy.data.meshes.new(name)
    geo.from_pydata(verts, [], faces)
    geo.materials.append(mat)
    geo.update()
    ob = bpy.data.objects.new(name, geo)
    parts.objects.link(ob)
    for poly in geo.polygons:
        poly.use_smooth = smooth
    return ob


def bevel(ob, width, segments=2):
    if width:
        b = ob.modifiers.new("Mould radius", "BEVEL")
        b.width = width
        b.segments = segments
        b.harden_normals = True
        b.limit_method = 'ANGLE'
        b.angle_limit = .45
        ob.modifiers.new("Face normals", "WEIGHTED_NORMAL").keep_sharp = True
    return ob


def loft(name, loops, mat, caps=False, reverse=False, bands=None):
    """Stitch matching sections. Optional material changes follow the tool profile."""
    n = len(loops[0])
    faces = []
    for row in range(len(loops)-1):
        for i in range(n):
            a = row*n + i
            b = row*n + (i+1) % n
            faces.append((a, a+n, b+n, b))
    if caps:
        faces.extend([tuple(range(n)), tuple(reversed(range(len(loops)*n-n, len(loops)*n)))])
    if reverse:
        faces = [f[::-1] for f in faces]
    ob = mesh(name, [v for ring in loops for v in ring], faces, mat)
    if bands:
        for index, m in bands.items():
            ob.data.materials.append(m)
            for poly in list(ob.data.polygons)[index*n:(index+1)*n]:
                poly.material_index = len(ob.data.materials)-1
    return ob


def perimeter(n):
    for i in range(n):
        yield (1, 2*i/n-1)
    for i in range(n):
        yield (1-2*i/n, 1)
    for i in range(n):
        yield (-1, 1-2*i/n)
    for i in range(n):
        yield (2*i/n-1, -1)


def squircle(u, v, power):
    k = (1 + abs(u*v)**power)**(-1/power)
    return u*k, v*k


# Coordinates for the fascia are (horizontal, elevation, depth towards player).
def front(z):
    return .625 - .092*(z-2)


def brow(x):
    return .198*exp(-((x+.85)/.72)**2) - .04*exp(-((x-.54)/.38)**2) \
        - .286/(1+exp((x+1.047)*31))


def outline(u, v, power, w, h, cx, cz, style):
    a, b = squircle(u, v, power)
    x = cx + a*w - .015*b + .022*sin(4*b)*a*style
    z = cz + h*b + style*(max(b, 0)**3*brow(x) + .038*a - .033*sin(a*4)*min(b, 0)**4)
    return x, z


# Keep the middle of the tube nearly flat for text. Roll the corners into the gasket.
N = 24
CX, CZ = -.314, 2.035
W, H = .916, .733


def tube(u, v):
    x, z = outline(u, v, 4.6, W, H, CX, CZ, .19)
    r2 = ((x-CX)/W)**2 + ((z-CZ)/H)**2
    return (x, -front(z) + .014 + .102*r2, z)


def glass():
    grid = [(i, j) for j in range(N+1) for i in range(N+1)]
    verts = [tube(2*i/N-1, 2*j/N-1) for i, j in grid]
    faces = []
    for j in range(N):
        for i in range(N):
            a = j*(N+1)+i
            faces.append((a, a+1, a+N+2, a+N+1))
    ob = mesh("Phosphor", verts, faces, green)
    uv = ob.data.uv_layers.new(name="Terminal")
    for loop in ob.data.loops:
        i, j = grid[loop.vertex_index]
        uv.data[loop.index].uv = (i/N, j/N)
    return ob


def fascia():
    # The first turn grips the tube, the next two form the sculpted return.
    loops = [[tube(u, v) for u, v in perimeter(N)]]
    for dw, dh, depth, power, warp in [
            (.012, .012, -.115, 4.6, .19), (.019, .019, -.096, 4.6, .2),
            (.036, .036, -.092, 4.7, .22), (.042, .042, -.093, 4.7, .23),
            (.062, .064, -.048, 4.8, .26), (.068, .069, -.035, 4.9, .28),
            (.083, .082, -.026, 5, .31), (.117, .117, -.023, 5.1, .38),
            (.128, .127, -.015, 5.1, .41), (.161, .166, .057, 5.2, .5),
            (.173, .176, .066, 5.3, .52), (.187, .19, .068, 5.3, .55),
            (.205, .206, .06, 5.4, .58), (.234, .228, .015, 5.6, .63)]:
        section = []
        for u, v in perimeter(N):
            x, z = outline(u, v, power, W+dw, H+dh, CX, CZ, warp)
            section.append((x, -front(z)-depth, z))
        loops.append(section)
    # This continuous annulus also forms the area under the dials.
    for inset, depth in [(.085, .002), (.047, -.003), (.02, -.02),
                         (.005, -.046), (0, -.083), (0, -.194),
                         (.008, -.204), (.008, -.218), (.001, -.225)]:
        section = []
        for u, v in perimeter(N):
            x, z = outline(u, v, 9, 1.57-inset-.105*max(-v, 0)**5, 1.095-inset, 0, 2.01, 1)
            section.append((x, -front(z)-depth, z))
        loops.append(section)
    return loft("Fascia", loops, shell, bands={0:dark, 1:rubber, 2:rubber, 3:dark,
                                              4:rim, 5:rim, 20:rim, 21:rubber, 22:rim})


def housing():
    loops = []
    for d, w, h, center, shape in [
            (None, 1.569, 1.094, 2.01, 1), (.19, 1.558, 1.084, 2.01, .97),
            (.05, 1.551, 1.07, 2.01, .92), (-.18, 1.532, 1.055, 2.015, .8),
            (-.41, 1.51, 1.022, 2.025, .58), (-.53, 1.49, .96, 2.026, .43),
            (-.65, 1.46, .843, 2.022, .32), (-1.20, 1.34, .675, 2.02, .15),
            (-1.35, 1.295, .578, 2.023, .08), (-1.51, 1.21, .316, 2.044, .02),
            (-1.60, 1.16, .168, 2.04, 0), (-1.63, 1.046, .13, 2.04, 0),
            (-1.64, .971, .095, 2.04, 0)]:
        section = []
        for u, v in perimeter(N):
            x, z = outline(u, v, 7+2*shape, w-.105*max(-v, 0)**5*shape, h, 0, center, shape)
            section.append((x, -d if d is not None else -front(z)+.225, z))
        loops.append(section)
    ob = loft("Hump", loops, shell)
    # Close the rear without a pole at the centre of the front panel.
    mesh("Rear cap", loops[-1], [list(reversed(range(N*4)))], shell, False)
    return ob


def horizontal(w, length, cy, z, p=6, slope=0, samples=16):
    section = []
    for u, v in perimeter(samples):
        x, y = squircle(u, v, p)
        y = cy + y*length
        section.append((x*w, y, z + slope*y))
    return section


def foot():
    rings = [horizontal(w, l, .049, z, 5.8) for z, w, l in [
        (0, 1.075, .82), (.03, 1.106, .837), (.043, 1.13, .86),
        (.065, 1.137, .87), (.13, 1.112, .85), (.151, 1.08, .83),
        (.164, .987, .76), (.203, .94, .72), (.392, .828, .626),
        (.456, .768, .58), (.47, .75, .576), (.49, .745, .572), (.53, .74, .57)]]
    loft("Swivel plinth", rings, shell, True, True, {0:rubber, 1:rim, 9:rim, 10:dark, 11:rubber})
    loft("Neck", [horizontal(w, l, .03, z) for z, w, l in [
        (.50, .72, .557), (.56, .775, .58), (.65, .799, .6), (.95, .896, .63),
        (1.14, 1.01, .665)]], rim, True, True)


# The keyboard is the chin of the same housing; it flares out beneath the glass.
SLOPE = .393
DECK = 1.31


def keyboard():
    loops = []
    for w, length, cy, z, slope in [
            (1.328, .882, -.48, .624, .061), (1.374, .916, -.48, .63, .065),
            (1.403, .954, -.48, .659, .088), (1.413, .97, -.48, .693, .099),
            (1.417, .98, -.48, DECK-.082, SLOPE), (1.416, .978, -.48, DECK-.046, SLOPE),
            (1.402, .967, -.48, DECK-.02, SLOPE), (1.37, .941, -.48, DECK, SLOPE)]:
        loops.append(horizontal(w, length, cy, z, 12, slope))
    loft("Keyboard apron", loops, shell, True, True, {0:rim})


parts = group("01   Cabinet")
fascia()
housing()
foot()
keyboard()
parts = group("02   Tube")
glass()

# Small parts use their local +Z axis as the facing / axis of rotation.
DIAL = pi/2 - math.atan(.092)
TILT = math.atan(SLOPE)
face_normal = Vector((0, -sin(DIAL), cos(DIAL)))
deck_normal = Vector((0, -sin(TILT), cos(TILT)))


def on_face(x, z, offset=0):
    return Vector((x, -front(z), z)) + offset*face_normal


def on_deck(x, y, offset=0):
    return Vector((x, y, DECK+SLOPE*y)) + offset*deck_normal


def place(ob, loc, tilt):
    ob.location = loc
    ob.rotation_euler.x = tilt
    return ob


def block(name, loc, size, mat, radius=.009, tilt=0, taper=1):
    w, d, h = [v/2 for v in size]
    loops = [[(i*w*k, j*d*k, z) for i,j in [(-1,-1),(1,-1),(1,1),(-1,1)]]
             for z,k in [(-h, 1), (h, taper)]]
    ob = loft(name, loops, mat, True, True)
    return place(bevel(ob, radius, 3 if radius>.012 else 2), loc, tilt)


def turn(name, loc, profile, mat, tilt=0, count=32, bands=None, flutes=0):
    loops = []
    for r, z in profile:
        ring = []
        for i in range(count):
            angle = 2*pi*i/count
            radius = r - (flutes if i%2 else 0)
            ring.append((cos(angle)*radius, sin(angle)*radius, z))
        loops.append(ring)
    ob = loft(name, loops, mat, True, True, bands)
    for p in list(ob.data.polygons)[-2:]:
        p.use_smooth = False
    if flutes:
        for p in ob.data.polygons:
            p.use_smooth = False
    return place(ob, loc, tilt)


def dial(x, z, radius, angle, large):
    def at(offset=0):
        return on_face(x, z, offset*radius)

    def cut(name, steps, mat, n=48, **kw):
        return turn(name, at(), [(a*radius, b*radius) for a,b in steps], mat, DIAL, n, **kw)

    cut("Panel bushing", [(1.09,-.04),(1.095,.055),(1.03,.12),(.91,.13)], rim, bands={2:dark})
    cut("Skirt", [(.94,.066),(.98,.16),(.97,.22),(.93,.26)], rubber)
    cut("Knurl", [(.91,.212),(.96,.27),(.96,.79),(.91,.83)], rim,
        92 if large else 60, flutes=.012 if large else .009)
    cut("Porcelain cap", [(.913,.79),(.926,.85),(.90,.91),(.80,.952),(.18,.971)], cream)
    t = Vector((sin(angle), cos(angle)*cos(DIAL), cos(angle)*sin(DIAL)))
    mark = block("Index", at(.967)+t*radius*.562, (.062*radius,.67*radius,.04*radius),
                 rubber, .003)
    mark.rotation_euler = (Matrix.Rotation(DIAL, 3, 'X') @ Matrix.Rotation(-angle, 3, 'Z')).to_euler()
    # Ink follows the face, including the break below the dial.
    span = 2.26 if large else 1.66
    def arc(th, r):
        return on_face(x+radius*r*sin(th), z+radius*r*cos(th)*sin(DIAL), .014)
    loops = [[arc(span*(2*i/48-1),r) for i in range(49)] for r in [1.32,1.359]]
    mesh("Scale", loops[0]+loops[1], [(i,i+1,i+50,i+49) for i in range(48)], rubber, False)
    steps = 20 if large else 8
    for i in range(steps+1):
        a = span*(2*i/steps-1)
        w = .014 if i%4==0 else .009
        h = 1.48 if i%4==0 else 1.403
        mesh("Graduation", [arc(a-w,1.245),arc(a+w,1.245),arc(a+w,h),arc(a-w,h)],
             [(0,1,2,3)], rubber, False)


def power_lamp():
    loops = []
    for w,h,t in [(.19,.084,-.01),(.189,.083,.012),(.17,.067,.017),
                  (.156,.058,.013),(.135,.049,.024),(.056,.035,.048),(.024,.024,.052)]:
        row = []
        for u,v in perimeter(10):
            a,b = squircle(u,v,3.4)
            row.append(on_face(1.165 + a*w+b*.008, 1.206+b*h*(1+.21*a)+a*.19*w, t))
        loops.append(row)
    body = loft("Presence jewel", loops, rim, reverse=True,
                bands={1:rubber,2:dark,3:red,4:red,5:red})
    mesh("Lamp core", loops[-1], [list(range(40))], pink)


parts = group("03   Operator controls")
dial(1.131, 2.31, .213, .084, True)
dial(1.137, 1.855, .111, -.17, False)
for x in [1.022,1.26]:
    block("Switch well", on_face(x,1.527,.019), (.246,.193,.055), rubber,.025,DIAL)
    block("Switch rocker", on_face(x,1.527,.077), (.222,.17,.126), rim,.019,DIAL,.91)
    block("Finger pad", on_face(x,1.529,.139), (.198,.15,.026), cream,.012,DIAL,.97)
power_lamp()
parts = group("04   Keyboard")
key = surface("Nicotine", (.403,.283,.159), .47)
ball = surface("Resin", (.306,.188,.095), .265)
block("Tray", on_deck(-.333,-1.062,.003), (1.884,.734,.028), rim,.013,TILT)
block("Key well", on_deck(-.333,-1.062,.016), (1.814,.705,.014), dark,.006,TILT)

# Slightly different shades where keys have been replaced.
for j, widths in enumerate([[1]*10, [1.36]+[1]*7+[1.64], [1.55]+[1]*7+[1.45], [1.22, .62, 5.94, .94, 1.28]]):
    x = -1.233
    y = -.816-j*.159
    for i, units in enumerate(widths):
        w = units*.18
        center = x+w/2
        x += w
        if j==3 and i in (1,3):
            block("Space guide", on_deck(center,y,.025), (w+.003,.175,.035), shell,.003,TILT)
            continue
        tone = rim if units>1 and units<2 or j==0 and i%3==1 else (key if (i+j*3)%5==0 else cream)
        block("Keycap", on_deck(center,y,.063), (w-.012,.16,.105), tone, .014,TILT,
              .975 if units>2 else .81)
block("Deck seam",on_deck(.663,-1.057,.001),(.008,.766,.005),rim,.001,TILT)
turn("Trackball retainer", on_deck(1.012,-.964), [(.235,-.011),(.232,.02),(.212,.04),
     (.202,.042),(.195,.034),(.188,.027)], rim, TILT, 48, {1:shell,3:rubber,4:dark})
turn("Trackball", on_deck(1.012,-.964), [(.187*cos(i*pi/26),.003+.187*sin(i*pi/26))
     for i in range(13)], ball, TILT, 40)
block("Mouse well", on_deck(1.01,-1.29,.004), (.557,.215,.025),rubber,.01,TILT)
for i in [-1,0,1]:
    block("Mouse key",on_deck(1.01+.181*i,-1.29,.053),(.17,.198,.117),
          key if i==0 else rim,.013,TILT,.84)


parts = group("05   Air and service")
bpy.context.view_layer.update()
casing = [bpy.data.objects[k] for k in ["Hump","Fascia","Keyboard apron"]]


def side_point(side, y, z, offset):
    # Project onto the loft so the lip of each slot follows the bulge.
    origin = Vector((side*2.,y,z))
    direction = Vector((-side,0,0))
    hits = [ob.ray_cast(origin,direction) for ob in casing[:2]]
    x = max(abs(hit[1].x) for hit in hits if hit[0])
    return (side*(x+offset),y,z)


def stamp(name, origin, w, h, at, inset=.008, power=4, panel=None, samples=4):
    # A thin cast lip casts a real shadow. The inner return simulates a deep hole.
    sections = []
    for gap, depth in [(0,.001),(.28,.009),(.7,.011),(1,.006)]:
        row = []
        for u,v in perimeter(samples):
            a,b = squircle(u,v,power)
            row.append(at(origin[0]+a*(w-gap*inset),origin[1]+b*(h-gap*inset),depth))
        sections.append(row)
    loft(name,sections,shell,bands={1:rim,2:rubber})
    if panel:
        # Keep the cover flush across the change in slope towards the back.
        loops = [sections[-1]]
        for k in (.68,.35,.075):
            loops.append([at(origin[0]+a*(w-inset)*k,origin[1]+b*(h-inset)*k,.006)
                          for a,b in (squircle(u,v,power) for u,v in perimeter(samples))])
        loft(name+" panel",loops,panel)
        mesh(name+" centre",loops[-1],[list(range(samples*4))],panel,False)
    else:
        mesh(name+" interior",sections[-1],[list(range(samples*4))],dark,False)


for i in range(4):
    stamp("Air intake", (1.108+.009*i,2.966-i*.071), .258-i*.003, .028,
          lambda x,z,d:(x,casing[1].ray_cast((x,-2,z),(0,1,0))[1].y-d-.003,z),.008,7,samples=6)
for i in range(5):
    stamp("Speaker",(-1.026+i*.071,.635),.024,.055,
          lambda x,z,d:(x,casing[2].ray_cast((x,-2,z),(0,1,0))[1].y-d,z),.006,3)
for sign in [1,-1]:
    def on_side(u,v,d):
        return side_point(sign, sign*u, v, d)
    for i in range(9):
        y = -.223+i*.129
        stamp("Fan slot",(sign*y,2.065+i*.009),.045,.384-i*.024,on_side,.012,5,samples=6)
    for i in range(4):
        for j in range(4):
            stamp("Perforation",(sign*(-.312+i*.077),1.248+j*.068),.027,.027,
                  on_side,.005,2,samples=3)
    # Access cover with perimeter seal and worn slotted fasteners.
    for depth, width, height, finish in [(.013,.335,.167,rubber),(.023,.321,.154,key)]:
        stamp("Access hatch",(sign*.404,1.478),width,height,
              lambda a,b,d:on_side(a,b,d+depth),.005,11,finish,8)
    for y in [.127,.68]:
        for z in [1.363,1.593]:
            pos = Vector(side_point(sign,y,z,.04))
            screw = turn("Cover fastener",pos,[(.023,-.01),(.021,.005),(.016,.01)],steel,count=12)
            screw.rotation_euler.y = sign*pi/2
            block("Slot",pos+Vector((.011*sign,0,0)),(.003,.028,.005),rubber,.001,.63)
    # Louvres in the shoulder, above the stepped side.
    for i in range(6):
        def crown(u,v,d):
            ob = casing[0]
            hit,point,normal,index = ob.ray_cast((u,v,4),(0,0,-1))
            return (u,v,point.z+d)
        stamp("Crown exhaust",(sign*1.065,-.208+i*.108),.152,.039,crown,.009,5)
    turn("Plinth screw", (sign*.91,-.671,.159),[(.04,-.018),(.039,.006),(.029,.013)],steel,.28,16)
    block("Slot", (sign*.91,-.675,.172),(.042,.008,.004),rubber,.002,.28)

# Flexible return cable with a single ribbed outer jacket.
parts = group("06   Strain relief")
path = [Vector((-1.17,.87,1.405)),Vector((-1.58,1.15,.023)),
        Vector((-1.04,1.632,.293)),Vector((-.45,.38,.514))]


def wire(t):
    a,b,c,d = path
    return a*(1-t)**3+3*b*t*(1-t)**2+3*c*t*t*(1-t)+d*t**3


rings = []
for k in range(25):
    for delta,r in [(0,.068),(.21,.081),(.77,.081),(.93,.067)]:
        t = (k+delta)/25
        axis = (wire(t+.001)-wire(t-.001)).normalized()
        a = axis.cross(Vector((0,1,0))).normalized()
        b = axis.cross(a)
        rings.append([wire(t)+r*(a*cos(i*pi/7)+b*sin(i*pi/7)) for i in range(14)])
loft("Conduit", rings, rubber, True, True)

# One small seamless, packed texture shared between Cycles and the real-time material.
# The fibres, dried drips, pinholes and scuffs have independent scales.
def patina():
    import numpy as np
    rng = np.random.default_rng(42)
    size = 1024
    def field(w,h):
        table = rng.standard_normal((h,w))
        def interp(count):
            u = np.arange(size)*count/size
            lo = u.astype(int)
            f = u-lo
            return lo,(lo+1)%count,f*f*(3-2*f)
        i,j,t = interp(w)
        rows = table[:,i]*(1-t)+table[:,j]*t
        i,j,t = interp(h)
        return rows[i,:]*(1-t[:,None])+rows[j,:]*t[:,None]

    grain = field(1024,1024)
    variation = .068*field(6,6)+.042*field(17,17)+.044*field(46,45)+.052*field(125,125)
    runoff = .56*field(102,10)+.25*field(192,23)+.2*grain
    v = .892+variation+.065*grain-.19*np.clip(runoff-.48,0,1.3)
    v -= .5*np.clip(field(460,460)+.26*grain-1.46,0,1.45)
    v -= .37*np.clip(field(248,191)+.44*grain-1.65,0,1.36)
    for i in range(1080):
        x,y = rng.integers(0,size,2)
        theta = rng.uniform(0,2*pi)
        length = int(3+rng.exponential(15))
        intensity = rng.uniform(.14,.46)*rng.choice([-1,1])
        bend = rng.uniform(-.005,.005)
        for t in range(length):
            a = (x+round(t*cos(theta+t*bend)))%size
            b = (y+round(t*sin(theta+t*bend)))%size
            stroke = intensity*(1-t/length)**.6
            v[b,a] += stroke
            v[(b+1)%size,a] -= stroke*.37

    pixels = np.ones((size,size,4),dtype=np.float32)
    pixels[:,:,0] = v+.02
    pixels[:,:,1] = v*1.04-.029
    pixels[:,:,2] = v*1.15-.135
    image = bpy.data.images.new("Age marks", width=size, height=size, alpha=False)
    image.pixels.foreach_set(np.clip(pixels,0,1).ravel())
    image.update()
    image.pack()
    return image


def weather(mat, texture, amount=1):
    tree = mat.node_tree
    def node(kind, x, y):
        n = tree.nodes.new("ShaderNode"+kind)
        n.location = (x,y)
        return n
    shader = tree.nodes.get("Principled BSDF")
    shader.location = (350,250)
    tree.nodes.get("Material Output").location = (710,250)
    image = node("TexImage",-725,190)
    image.image = texture
    mix = node("MixRGB",-371,255)
    mix.blend_type = "MULTIPLY"
    mix.inputs[0].default_value = amount
    mix.inputs[1].default_value = mat.diffuse_color
    tree.links.new(image.outputs[0],mix.inputs[2])
    ao = node("AmbientOcclusion",-366,0)
    ao.samples = 4
    ao.inputs["Distance"].default_value = .122
    grime = node("MixRGB",-57,247)
    grime.blend_type = "MULTIPLY"
    grime.inputs[0].default_value = .81
    tree.links.new(mix.outputs[0],grime.inputs[1])
    tree.links.new(ao.outputs[0],grime.inputs[2])
    tree.links.new(grime.outputs[0],shader.inputs["Base Color"])
    bump = node("Bump",-59,-119)
    bump.inputs["Strength"].default_value = .33*amount
    bump.inputs["Distance"].default_value = .0019
    tree.links.new(image.outputs[0],bump.inputs["Height"])
    tree.links.new(bump.outputs[0],shader.inputs["Normal"])


def box_uv(obj):
    # The source mesh UVs survive edits to the nodes and bevels.
    geo = obj.data
    uv = geo.uv_layers.new(name="Factory")
    for face in geo.polygons:
        n = obj.matrix_world.to_3x3() @ face.normal
        axis = max(range(3),key=lambda j:abs(n[j]))
        for li in face.loop_indices:
            p = obj.matrix_world @ geo.vertices[geo.loops[li].vertex_index].co
            u,v = [(p.y,p.z),(p.x,p.z),(p.x,p.y)][axis]
            uv.data[li].uv = (u*.658,v*.658)


if "draft" not in ARGS:
    bpy.context.view_layer.update()
    for part in scene.objects:
        if part.name != "Phosphor":
            box_uv(part)
    texture = patina()
    for m in [shell,rim,cream,rubber,key,ball,steel]:
        weather(m,texture)
    weather(green,texture,.26)
    # Phosphor retains the full undistorted UV range for the live SubViewport.
    for area in bpy.context.screen.areas if bpy.context.screen else []:
        if area.type == 'VIEW_3D':
            area.spaces.active.region_3d.view_location = (0,0,1.61)
            area.spaces.active.region_3d.view_distance = 6.35
            area.spaces.active.region_3d.view_rotation = Vector((.45,1,-.28)).to_track_quat('-Z','Y')
            area.spaces.active.shading.color_type = "MATERIAL"
    target = ROOT/"art"/"source"/"workstation.blend"
    target.parent.mkdir(parents=True,exist_ok=True)
    (target.parent/".gdignore").touch()
    bpy.ops.wm.save_as_mainfile(filepath=str(target),compress=True)
