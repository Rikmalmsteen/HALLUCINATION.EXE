import bpy, math
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
from mathutils import Vector
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)

def mat(name, color, roughness=.8, metallic=0):
 m=bpy.data.materials.new(name); m.diffuse_color=(*color,1); m.use_nodes=True
 p=m.node_tree.nodes.get('Principled BSDF'); p.inputs['Base Color'].default_value=(*color,1); p.inputs['Roughness'].default_value=roughness; p.inputs['Metallic'].default_value=metallic
 return m
plastic=mat('Aged nicotine plastic',(0.49,.42,.29)); edge=mat('Worn bezel',(0.64,.55,.39)); shade=mat('Black green glass surround',(.055,.075,.061)); keys=mat('Dusty keycaps',(.48,.44,.34)); dark=mat('Recesses',(.09,.09,.07)); lamp=mat('Bruised magenta',(.48,.025,.13),.35)
def block(name,loc,scale,material,bevel=.04):
 bpy.ops.mesh.primitive_cube_add(size=1,location=loc); o=bpy.context.object; o.name=name; o.dimensions=scale; bpy.ops.object.transform_apply(location=False,rotation=False,scale=True); o.data.materials.append(material)
 if bevel:
  mod=o.modifiers.new('Soft moulded edge','BEVEL'); mod.width=bevel; mod.segments=2
  mod=o.modifiers.new('Weighted normals','WEIGHTED_NORMAL'); mod.keep_sharp=True
 return o
def knob(name,loc,radius,depth,material):
 bpy.ops.mesh.primitive_cylinder_add(vertices=16,radius=radius,depth=depth,location=loc,rotation=(math.pi/2,0,0)); o=bpy.context.object; o.name=name; o.data.materials.append(material); mod=o.modifiers.new('Rim','BEVEL'); mod.width=.012; mod.segments=2; o.modifiers.new('Normals','WEIGHTED_NORMAL'); return o
# Blender uses Z up. Negative Y faces the player; the interactive screen sits at Y=-0.515.
block('Body',(0.14,.08,1.85),(2.78,1.08,1.57),plastic,.13)
block('Neck',(.14,.08,1.12),(1.05,.82,.22),plastic,.06)
block('Pedestal',(.14,.02,1.035),(1.48,1.03,.12),edge,.055)
# The screen opening surrounds, never covers, Godot's SubViewport quad.
block('Bezel top',(-.02,-.52,2.52),(2.22,.16,.17),edge,.06)
block('Bezel bottom',(-.02,-.52,1.18),(2.22,.16,.17),edge,.06)
block('Bezel left',(-1.10,-.52,1.85),(.16,.16,1.28),edge,.06)
block('Bezel right',(1.06,-.52,1.85),(.16,.16,1.28),edge,.06)
block('Control panel',(1.27,-.50,1.85),(.30,.19,1.36),plastic,.04)
knob('Main dial',(1.27,-.64,2.19),.115,.11,edge)
knob('Small dial',(1.27,-.64,1.89),.065,.09,edge)
block('Switch',(1.27,-.62,1.62),(.16,.09,.09),keys,.018)
block('Status lamp',(1.27,-.62,1.39),(.15,.06,.065),lamp,.018)
for i in range(4): block('Vent', (1.27,-.609,2.37+i*.055),(.21,.02,.025),dark,.006)
# Separate, gently sloping keyboard unit.
block('Keyboard housing',(0,-.96,1.03),(1.85,.57,.13),plastic,.05)
for row in range(3):
 for col in range(12):
  block('Keycap',(-.78+col*.14,-.78-row*.14,1.115),(.105,.105,.065),keys,.012)
block('Space bar',(-.17,-1.23,1.115),(.57,.105,.065),edge,.012)
# One material per object keeps the model editable and Blender-ready.
bpy.ops.wm.save_as_mainfile(filepath=str(ROOT / 'art/source/workstation.blend'))
bpy.ops.export_scene.gltf(filepath=str(ROOT / 'assets/workstation/workstation.glb'),export_format='GLB',export_apply=True)
