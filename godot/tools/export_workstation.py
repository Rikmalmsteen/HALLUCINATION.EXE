"""Run in a separate Blender process on the edited workstation.blend.

Only this transient copy is collapsed. Rebuild the static cavity shading on export
so moving a key or replacing the controls does not require repainting a lightmap.
"""
import math
from pathlib import Path
import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree


def static_dirt(obj):
    geo = obj.data
    bvh = BVHTree.FromObject(obj,bpy.context.evaluated_depsgraph_get())
    tint = geo.color_attributes.new(name="Contact",type='BYTE_COLOR',domain='POINT')
    geo.color_attributes.active_color = tint
    # Cosine-weighted hemisphere, fixed seed across exports.
    probes = []
    for i in range(24):
        r = math.sqrt((i+.5)/24)
        angle = i*2.39996323
        probes.append(Vector((r*math.cos(angle),r*math.sin(angle),math.sqrt(1-r*r))))
    for vert,col in zip(geo.vertices,tint.data):
        axis = vert.normal.to_track_quat('Z','Y')
        start = vert.co+vert.normal*.002
        blocked = 0
        for direction in probes:
            d = bvh.ray_cast(start,axis @ direction,.144)[3]
            if d is not None:
                blocked += 1-.64*d/.144
        ao = max(.13,1-1.6*blocked/len(probes))
        col.color = (ao,ao**1.08,ao**1.28,1)


def simplify_material(m):
    # glTF uses one albedo sampler multiplied by base colour and vertex AO.
    tree = m.node_tree
    bs = tree.nodes.get("Principled BSDF")
    for key in ["Base Color","Normal"]:
        for link in list(bs.inputs[key].links):
            tree.links.remove(link)
    tex = next((node for node in tree.nodes if node.type == 'TEX_IMAGE'),None)
    if tex and m.name != "Cathode":
        mix = tree.nodes.new("ShaderNodeMix")
        mix.data_type = "RGBA"
        mix.blend_type = "MULTIPLY"
        mix.inputs[0].default_value = 1
        mix.inputs[6].default_value = m.diffuse_color
        tree.links.new(tex.outputs[0],mix.inputs[7])
        tree.links.new(mix.outputs[2],bs.inputs["Base Color"])


bpy.ops.object.select_all(action="DESELECT")
for ob in bpy.context.scene.objects:
    if ob.type == "MESH" and ob.name != "Phosphor":
        ob.select_set(True)
bpy.context.view_layer.objects.active = bpy.data.objects["Fascia"]
bpy.ops.object.convert(target="MESH")
bpy.ops.object.join()
cabinet = bpy.context.active_object
cabinet.name = "Cabinet"
cabinet.data.name = "Cabinet"
bpy.context.view_layer.update()
static_dirt(cabinet)
bpy.data.objects["Phosphor"].select_set(True)
for m in bpy.data.materials:
    if m.use_nodes:
        simplify_material(m)
target = Path(__file__).resolve().parents[1]/"assets"/"workstation"/"workstation.glb"
target.parent.mkdir(parents=True,exist_ok=True)
bpy.ops.export_scene.gltf(filepath=str(target),export_format="GLB",use_selection=True,
                          export_yup=True,export_vertex_color="ACTIVE",
                          export_materials="EXPORT",export_cameras=False,export_lights=False)
