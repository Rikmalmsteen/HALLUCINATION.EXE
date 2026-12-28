"""Build a self-contained Blender layout for art review from the three sources."""
from math import radians, tan
from pathlib import Path
import sys
import bpy
from mathutils import Vector

source = Path(__file__).resolve().parents[1] / "art" / "source"
output = Path(sys.argv[sys.argv.index("--") + 1]).resolve()
output.parent.mkdir(parents=True, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.name = "C.I.B.   /   Station 04"


def append_asset(file, label, z=0.0, scale=1.0):
    # Append rather than link so the review file travels without dependencies.
    root = bpy.data.collections.new(label)
    scene.collection.children.link(root)
    control = bpy.data.objects.new(label, None)
    root.objects.link(control)
    control.empty_display_size = 0.1
    control.location.z = z
    control.scale = (scale,) * 3
    with bpy.data.libraries.load(str(source/file), link=False) as (available, asset):
        asset.collections = available.collections
    for collection in asset.collections:
        root.children.link(collection)
        for obj in collection.objects:
            if not obj.parent:
                obj.parent = control


append_asset("office.blend", "01  Records room")
append_asset("desk.blend", "02  Desk and stationery")
append_asset("workstation.blend", "03  Terminal", .98, .49)
bpy.data.collections["Printout"].hide_render = True
bpy.data.collections["Printout"].hide_viewport = True

rig = bpy.data.collections.new("04  Studio")
scene.collection.children.link(rig)


def fixture(name, loc, target, data):
    obj = bpy.data.objects.new(name, data)
    rig.objects.link(obj)
    obj.location = loc
    obj.rotation_euler = (Vector(target)-obj.location).to_track_quat('-Z', 'Y').to_euler()
    return obj


def light(name, loc, target, power, size, height, color):
    data = bpy.data.lights.new(name, 'AREA')
    data.shape = 'RECTANGLE'
    data.size = size
    data.size_y = height
    data.color = color
    data.energy = power
    fixture(name, loc, target, data)


light("Key", (-1.54,-2.14,3.12), (0,0,1.56), 131, 1.83, .67, (1,.82,.59))
light("Rim", (1.32,.48,3.05), (0,.05,1.72), 48, .6, .69, (.87,.94,1))
light("Pendant", (-.08,.1,2.685), (0,.19,.88), 17, 1.74, .19, (1,.82,.56))
light("Cabinet", (1.46,-.49,2.78), (1.74,1.48,1.74), 39, .87, .59, (1,.74,.45))
light("Printer", (-1.73,.17,2.78), (-2.43,1.46,1.54), 46, .8, .48, (1,.78,.51))
light("Fill", (.47,-3.23,1.65), (0,0,1.51), 37, 2.8, .8, (1,.81,.62))
scene.world = bpy.data.worlds.new("After hours")
scene.world.color = (.058,.049,.032)
camera = bpy.data.cameras.new("Operator")
camera.sensor_fit = 'VERTICAL'
camera.lens = camera.sensor_height/(2*tan(radians(36.5)/2))
scene.camera = fixture("Operator", (.62,-3.64,2.18), (0,-.08,1.727), camera)
scene.render.resolution_x = 1920
scene.render.resolution_y = 1080
scene.render.resolution_percentage = 100
scene.render.engine = 'CYCLES'
scene.cycles.samples = 48
scene.cycles.use_denoising = False
scene.cycles.max_bounces = 3
scene.view_settings.view_transform = 'AgX'
scene.view_settings.look = 'AgX - Medium High Contrast'
for area in bpy.context.screen.areas if bpy.context.screen else []:
    if area.type == 'VIEW_3D':
        view = area.spaces.active
        view.overlay.show_overlays = False
        view.shading.color_type = 'MATERIAL'
        view.region_3d.view_perspective = 'CAMERA'
        view.region_3d.view_camera_zoom = 11
bpy.context.view_layer.update()
for image in bpy.data.images:
    if image.source == 'FILE':
        assert image.packed_file, image.name
assert not any(obj.library for obj in scene.objects)
bpy.ops.wm.save_as_mainfile(filepath=str(output), compress=True)
