"""Run with blender -b art/source/workstation.blend -P tools/render_workstation.py -- OUTPUT_DIR"""
import math
from pathlib import Path
import sys
import bpy
from mathutils import Vector

scene = bpy.context.scene
args = sys.argv[sys.argv.index("--") + 1:]
out = Path(args[0]).resolve()
out.mkdir(parents=True, exist_ok=True)
draft = "draft" in args
scene.render.engine = 'CYCLES'
scene.cycles.samples = 4 if draft else 22
scene.cycles.max_bounces = 3
scene.cycles.sample_clamp_indirect = 2.0
scene.cycles.use_light_tree = False
scene.cycles.use_denoising = False
scene.render.resolution_percentage = 100
scene.render.image_settings.file_format = 'PNG'
scene.render.resolution_x = 650 if draft else 1190
scene.render.resolution_y = 650 if draft else 1190
scene.world = bpy.data.worlds.new("Olive studio")
scene.world.color = (.054, .048, .027)
scene.view_settings.view_transform = 'AgX'
scene.view_settings.look = 'AgX - Medium High Contrast'


def point(obj, target=(0, 0, 1.65)):
    obj.rotation_euler = (Vector(target)-obj.location).to_track_quat('-Z', 'Y').to_euler()


def softbox(loc, power, color, size, height):
    bpy.ops.object.light_add(type='AREA', location=loc)
    ob = bpy.context.object
    ob.data.shape = 'RECTANGLE'
    ob.data.size = size
    ob.data.size_y = height
    ob.data.energy = power
    if loc[0] == 3.8:
        ob.visible_glossy = False
    ob.data.color = color
    point(ob)


# A shallow studio bowl avoids a visible horizon in orthographic views.
rings = [(4,-.006),(10,-.006),(11,.14),(12,.6),(12.8,1.6),(13,3.0),(13,12)]
verts = [(r*math.cos(j*math.pi/48),r*math.sin(j*math.pi/48),z) for r,z in rings for j in range(96)]
faces = [tuple(range(96))]
for k in range(len(rings)-1):
    for j in range(96):
        a,b = k*96+j, k*96+(j+1)%96
        faces.append((a,a+96,b+96,b))
geo = bpy.data.meshes.new("Sweep")
geo.from_pydata(verts,[],faces)
bowl = bpy.data.objects.new("Bowl",geo)
scene.collection.objects.link(bowl)
for polygon in geo.polygons:
    polygon.use_smooth = True
table = bpy.data.materials.new("Desk")
table.use_nodes = True
table.node_tree.nodes.get("Principled BSDF").inputs["Base Color"].default_value = (.048,.051,.023,1)
bowl.data.materials.append(table)
softbox((-4, -4.8, 6), 305, (1, .91, .81), 3.0, 1.65)
softbox((3.8, -3.4, 3.9), 139, (1, .95, .85), .93, 1.7)
softbox((2.1, 2, 5), 340, (1, .81, .49), 3.6, 1.25)
softbox((1.23, -3.1, 4.12), 76, (.87, .94, 1), 2.1, .19)
softbox((-3, .7, 3.1), 65, (.82, .92, 1), .64, 2.44)
softbox((-4,-5,1.15), 90, (1,.82,.65), .65, .71)
# Gentle bilateral filtering of CPU render grain while keeping the detail edges.
scene.use_nodes = True
tree = scene.node_tree
layer = tree.nodes.get("Render Layers")
denoise = tree.nodes.new("CompositorNodeBilateralblur")
denoise.iterations = 2
denoise.sigma_color = .16
denoise.sigma_space = 2.1
tree.links.new(layer.outputs[0], denoise.inputs[0])
tree.links.new(layer.outputs[0], denoise.inputs[1])
tree.links.new(denoise.outputs[0], tree.nodes.get("Composite").inputs[0])
bpy.ops.object.camera_add()
cam = bpy.context.object
scene.camera = cam
for name, pos, scale, target in [
        ("tre-quarti", (-6.01,-9.6,3.13), 4.38, (0,0,1.58)),
        ("frontale", (0,-11,3.02), 3.99, (0,0,1.63)),
        ("profilo", (11,0,1.91), 3.99, (0,0,1.63))]:
    if len(args)>2 and name not in args[2:]:
        continue
    cam.data.type = 'ORTHO'
    cam.data.ortho_scale = scale
    if name == 'tre-quarti':
        cam.data.type = 'PERSP'
        cam.data.lens = 94
    cam.location = pos
    point(cam, target)
    scene.render.filepath = str(out/(name+'.png'))
    bpy.ops.render.render(write_still=True)
