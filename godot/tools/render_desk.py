"""Blender Cycles studio views, run in a separate process on the source file."""
import bpy
import sys
from pathlib import Path
from mathutils import Vector

args=sys.argv[sys.argv.index("--")+1:]
out=Path(args[0]).resolve()
out.mkdir(parents=True,exist_ok=True)
draft="draft" in args
s=bpy.context.scene
s.render.engine="CYCLES"
s.cycles.samples=4 if draft else 36
s.cycles.use_light_tree=False
s.cycles.max_bounces=3
s.cycles.use_denoising=False
s.cycles.sample_clamp_indirect=1.5
s.render.resolution_x=760 if draft else 1320
s.render.resolution_y=480 if draft else 834
s.render.resolution_percentage=100
s.view_settings.view_transform="AgX"
s.view_settings.look="AgX - Medium High Contrast"
s.world=bpy.data.worlds.new("Studio")
s.world.color=(.093,.074,.044)
bpy.ops.mesh.primitive_plane_add(size=200,location=(0,0,-.002))
floor=bpy.data.materials.new("Slate")
floor.use_nodes=True
floor.node_tree.nodes.get("Principled BSDF").inputs["Base Color"].default_value=(.022,.025,.014,1)
bpy.context.object.data.materials.append(floor)


def aim(obj,target):
    obj.rotation_euler=(Vector(target)-obj.location).to_track_quat('-Z','Y').to_euler()


def softbox(pos,power,size,depth,tint):
    bpy.ops.object.light_add(type="AREA",location=pos)
    lamp=bpy.context.object
    lamp.data.energy=power
    lamp.data.shape="RECTANGLE"
    lamp.data.color=tint
    lamp.data.size=size
    lamp.data.size_y=depth
    aim(lamp,(0,0,.7))


softbox((-2.5,-3.9,5.4),265,3.8,2.1,(1,.86,.69))
softbox((3.9,-1.7,3.2),164,2.3,1.9,(.86,.94,1))
softbox((.4,1.55,3.3),104,2.8,.24,(1,.77,.48))
softbox((-.7,-4,.95),61,2.9,.75,(1,.85,.66))
# A small filter blends the grain while retaining sharp print.
s.use_nodes=True
nodes=s.node_tree.nodes
filter_node=nodes.new("CompositorNodeBlur")
filter_node.filter_type="GAUSS"
filter_node.size_x=1
filter_node.size_y=1
s.node_tree.links.new(nodes.get("Render Layers").outputs[0],filter_node.inputs[0])
s.node_tree.links.new(filter_node.outputs[0],nodes.get("Composite").inputs[0])
bpy.ops.object.camera_add()
cam=bpy.context.object
s.camera=cam
for name,pos,target,lens in [
    ('tre-quarti',(-3.74,-6.8,3.5),(0,0,.57),62),
    ('timbro',(1.83,-1.64,1.97),(1.142,-.204,1.059),59),
    ('piano',(.31,-3.4,6.6),(0,0,.85),54),
    ('frontale',(0,-7.3,2.45),(0,0,.61),56)]:
    if len(args)>2 and name not in args[2:]:
        continue
    cam.location=pos
    cam.data.lens=lens
    aim(cam,target)
    s.render.filepath=str(out/(name+'.png'))
    bpy.ops.render.render(write_still=True)
