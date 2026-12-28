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
s.cycles.samples=7 if draft else 44
s.cycles.use_light_tree=True
s.cycles.max_bounces=3
s.cycles.use_denoising=False
s.cycles.sample_clamp_indirect=1.5
s.render.resolution_x=540 if draft else 1190
s.render.resolution_y=570 if draft else 1260
s.render.resolution_percentage=100
s.view_settings.view_transform="AgX"
s.view_settings.look="AgX - Medium High Contrast"
s.world=bpy.data.worlds.new("Studio")
s.world.color=(.093,.074,.044)

bpy.data.materials["Tube"].node_tree.nodes.get("Principled BSDF").inputs["Emission Strength"].default_value=0
# Study views in the room. Seating and ledgers travel with the desk in-game.
for name in ['Printout','Records','Chair','Fluorescent']:
    bpy.data.collections[name].hide_render=True

def aim(obj,target):
    obj.rotation_euler=(Vector(target)-obj.location).to_track_quat('-Z','Y').to_euler()


def softbox(pos,power,size,depth,tint,focus):
    bpy.ops.object.light_add(type="AREA",location=pos)
    lamp=bpy.context.object
    lamp.data.energy=power
    lamp.data.shape="RECTANGLE"
    lamp.data.color=tint
    lamp.data.size=size
    lamp.data.size_y=depth
    aim(lamp,focus)



softbox((-1.15,-.61,3.07),76,1.12,.54,(1,.775,.47),(-2.51,1.4,1.75))
softbox((-3.75,.39,2.4),24,.39,1.3,(.73,.88,1),(-2.3,1.5,1.44))
softbox((.36,.1,3.09),81,1.56,.52,(1,.815,.55),(1.72,1.49,1.85))
softbox((2.7,.74,2.794),18,.79,1.17,(.77,.91,.9),(1.74,1.4,2.01))
softbox((-.33,-2.81,1.13),36,4,1.7,(1,.749,.55),(0,1.1,1.95))
# A small filter blends the grain while retaining sharp print.
s.use_nodes=True
nodes=s.node_tree.nodes
filter_node=nodes.new("CompositorNodeBlur")
filter_node.filter_type="GAUSS"
filter_node.size_x=2
filter_node.size_y=2
s.node_tree.links.new(nodes.get("Render Layers").outputs[0],filter_node.inputs[0])
s.node_tree.links.new(filter_node.outputs[0],nodes.get("Composite").inputs[0])
bpy.ops.object.camera_add()
cam=bpy.context.object
s.camera=cam
for name,pos,target,lens in [
    ('stampante',(-.418,-2.016,2.766),(-2.511,1.436,1.862),59),
    ('archivio',(.507,-2.131,2.213),(1.79,1.287,1.981),61)]:
    if len(args)>2 and name not in args[2:]:
        continue
    cam.location=pos
    cam.data.lens=lens
    aim(cam,target)
    s.render.filepath=str(out/(name+'.png'))
    bpy.ops.render.render(write_still=True)
