"""Run in background on desk.blend. Collapse only this in-memory copy."""
import bpy
from pathlib import Path

target=Path(__file__).resolve().parents[1]/"assets"/"desk"/"desk.glb"
target.parent.mkdir(parents=True,exist_ok=True)
bpy.context.view_layer.update()
for group in ["Desk","Stationery"]:
    bpy.ops.object.select_all(action="DESELECT")
    objects=[o for o in bpy.data.collections[group].objects if o.type in ('MESH','CURVE')]
    for obj in objects:
        obj.select_set(True)
    bpy.context.view_layer.objects.active=objects[0]
    bpy.ops.object.parent_clear(type="CLEAR_KEEP_TRANSFORM")
    bpy.ops.object.convert(target="MESH")
    bpy.ops.object.join()
    item=bpy.context.active_object
    item.name=group
    item.data.name=group
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    for layer in list(item.data.uv_layers):
        if layer.name != 'Finish':
            item.data.uv_layers.remove(layer)
    assert len(item.data.uv_layers)==1
    item.data.calc_loop_triangles()
    print(group,len(item.data.loop_triangles),"triangles")
bpy.ops.object.select_all(action="DESELECT")
for name in ["Desk","Stationery"]:
    bpy.data.objects[name].select_set(True)
bpy.ops.export_scene.gltf(filepath=str(target),export_format="GLB",use_selection=True,
                          export_yup=True,export_materials="EXPORT",export_tangents=False,
                          export_cameras=False,export_lights=False)
