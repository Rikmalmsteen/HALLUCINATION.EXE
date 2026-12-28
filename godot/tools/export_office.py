"""Run in background on office.blend. Collapse only this in-memory copy."""
import bpy
from pathlib import Path

import math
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
        ao = max(.13,1-1.23*blocked/len(probes))
        col.color = (ao,ao**1.08,ao**1.28,1)


groups=["Shell","Fluorescent","NoticeBoard","Printer","FilingCabinet","Records","Chair","Printout"]
target=Path(__file__).resolve().parents[1]/"assets"/"office"/"office.glb"
target.parent.mkdir(parents=True,exist_ok=True)
bpy.context.view_layer.update()
for group in groups:
    bpy.ops.object.select_all(action="DESELECT")
    objects=[o for o in bpy.data.collections[group].objects if o.type in ('MESH','CURVE')]
    for obj in objects:
        obj.select_set(True)
    bpy.context.view_layer.objects.active=objects[0]
    bpy.ops.object.parent_clear(type="CLEAR_KEEP_TRANSFORM")
    bpy.ops.object.convert(target="MESH")
    if len(objects)>1:
        bpy.ops.object.join()
    item=bpy.context.active_object
    item.name=group
    item.data.name=group
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    for layer in list(item.data.uv_layers):
        if layer.name != 'Finish':
            item.data.uv_layers.remove(layer)
    if group not in ('Shell','Fluorescent','Printout'):
        bpy.context.view_layer.update()
        static_dirt(item)
    item.data.calc_loop_triangles()
    print(group,len(item.data.loop_triangles),"triangles")
bpy.ops.object.select_all(action="DESELECT")
for name in groups:
    bpy.data.objects[name].select_set(True)
bpy.ops.export_scene.gltf(filepath=str(target),export_format="GLB",use_selection=True,
                          export_yup=True,export_vertex_color="ACTIVE",export_materials="EXPORT",export_tangents=False,
                          export_cameras=False,export_lights=False)
