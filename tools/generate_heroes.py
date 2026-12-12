#!/usr/bin/env python3
"""Generate editable Blender hero sources and animated GLB assets for PERANG SARUNG."""
from __future__ import annotations
import argparse, math, os, sys, shutil, zipfile
import bpy
from mathutils import Vector

HEROES = [
("bima","Bima","Penjaga",(0.12,.34,.72),(.76,.12,.13),(.98,.72,.20),(.055,.035,.025),(.55,.34,.22),0,0),
("sari","Sari","Pendukung",(.84,.32,.14),(.24,.18,.62),(.98,.78,.36),(.075,.035,.02),(.72,.49,.34),1,1),
("jaka","Jaka","Pelari",(.16,.48,.36),(.82,.58,.18),(.88,.84,.66),(.045,.028,.02),(.61,.40,.28),2,2),
("ayu","Ayu","Pengamat",(.70,.28,.48),(.20,.42,.64),(.96,.76,.25),(.09,.045,.025),(.76,.55,.42),3,3),
("bayu","Bayu","Penjaga",(.22,.42,.58),(.64,.18,.12),(.90,.72,.30),(.045,.03,.02),(.54,.34,.22),4,4),
("citra","Citra","Pendukung",(.72,.40,.18),(.18,.48,.35),(.98,.82,.40),(.065,.035,.02),(.70,.48,.34),5,5),
("raka","Raka","Pelari",(.36,.38,.68),(.78,.20,.20),(.90,.80,.42),(.035,.025,.018),(.60,.38,.26),6,0),
("naya","Naya","Pengamat",(.78,.35,.52),(.25,.38,.70),(.98,.76,.31),(.10,.05,.03),(.76,.55,.42),7,2),
("damar","Damar","Penjaga",(.36,.30,.22),(.56,.25,.15),(.83,.72,.45),(.04,.028,.02),(.48,.29,.19),8,4),
("kirana","Kirana","Pendukung",(.66,.30,.72),(.16,.52,.58),(.95,.79,.43),(.07,.035,.02),(.74,.53,.40),9,1),
("galang","Galang","Pelari",(.18,.50,.58),(.76,.42,.16),(.94,.82,.40),(.035,.023,.015),(.57,.37,.25),10,5),
("intan","Intan","Pengamat",(.75,.30,.28),(.24,.42,.68),(.98,.78,.34),(.08,.04,.025),(.73,.51,.38),11,3),
]
PARTS=[]; COLLECTION=None; MATERIALS={}

def rgba(c): return (*c,1.0)
def mat(name,color,metallic=0.0,roughness=.68):
    if name in MATERIALS: return MATERIALS[name]
    m=bpy.data.materials.new(name); m.diffuse_color=rgba(color); m.use_nodes=True
    bs=m.node_tree.nodes.get("Principled BSDF")
    if bs:
        bs.inputs["Base Color"].default_value=rgba(color); bs.inputs["Metallic"].default_value=metallic; bs.inputs["Roughness"].default_value=roughness
    MATERIALS[name]=m; return m
def woven_mat(name,color,roughness=.84):
    if name in MATERIALS: return MATERIALS[name]
    m=mat(name,color,roughness=roughness)
    nodes=m.node_tree.nodes; links=m.node_tree.links
    bs=nodes.get("Principled BSDF")
    texcoord=nodes.new("ShaderNodeTexCoord")
    weave=nodes.new("ShaderNodeTexWave")
    weave.wave_type="BANDS"; weave.bands_direction="X"
    weave.inputs["Scale"].default_value=54.0
    weave.inputs["Distortion"].default_value=2.8
    weave.inputs["Detail"].default_value=2.0
    ramp=nodes.new("ShaderNodeValToRGB")
    base=tuple(max(0.0,min(1.0,v)) for v in color)
    low=tuple(v*.78 for v in base)
    high=tuple(min(1.0,v*1.08+.025) for v in base)
    ramp.color_ramp.elements[0].color=rgba(low)
    ramp.color_ramp.elements[1].color=rgba(high)
    grain=nodes.new("ShaderNodeTexNoise")
    grain.inputs["Scale"].default_value=185.0
    grain.inputs["Detail"].default_value=2.0
    grain.inputs["Roughness"].default_value=.72
    bump=nodes.new("ShaderNodeBump")
    bump.inputs["Strength"].default_value=.12
    bump.inputs["Distance"].default_value=.018
    links.new(texcoord.outputs["Generated"],weave.inputs["Vector"])
    links.new(weave.outputs["Fac"],ramp.inputs["Fac"])
    links.new(ramp.outputs["Color"],bs.inputs["Base Color"])
    links.new(texcoord.outputs["Generated"],grain.inputs["Vector"])
    links.new(grain.outputs["Fac"],bump.inputs["Height"])
    links.new(bump.outputs["Normal"],bs.inputs["Normal"])
    MATERIALS[name]=m
    return m
def move_obj(o):
    for c in list(o.users_collection): c.objects.unlink(o)
    COLLECTION.objects.link(o)
def finish(o,bone,m,smooth=True):
    bpy.context.view_layer.objects.active=o; o.select_set(True)
    bpy.ops.object.transform_apply(location=True,rotation=True,scale=True); o.select_set(False)
    if m: o.data.materials.append(m)
    if smooth and hasattr(o.data,"polygons"):
        for p in o.data.polygons: p.use_smooth=True
    g=o.vertex_groups.new(name=bone)
    if len(o.data.vertices): g.add(list(range(len(o.data.vertices))),1.0,"REPLACE")
    o["deform_bone"]=bone; move_obj(o); PARTS.append(o); return o
def sphere(n,loc,scale,bone,m,rot=None,segments=24,rings=16):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segments,ring_count=rings,radius=1,location=loc)
    o=bpy.context.object; o.name=n; o.scale=scale
    if rot is not None: o.rotation_euler=rot
    return finish(o,bone,m)
def box(n,loc,scale,bone,m,bevel=.035,rot=None):
    bpy.ops.mesh.primitive_cube_add(size=1,location=loc); o=bpy.context.object; o.name=n; o.scale=scale
    if rot is not None: o.rotation_euler=rot
    bpy.context.view_layer.objects.active=o; bpy.ops.object.transform_apply(location=False,rotation=True,scale=True)
    if bevel:
        b=o.modifiers.new("Rounded_Edges","BEVEL"); b.width=bevel; b.segments=3
        bpy.ops.object.modifier_apply(modifier=b.name)
    return finish(o,bone,m)
def segment(n,a,b,r,bone,m):
    va,vb=Vector(a),Vector(b); d=vb-va
    return sphere(n,(va+vb)*.5,(r,r,d.length*.62),bone,m,d.to_track_quat("Z","Y").to_euler())
def cone(n,loc,r1,r2,depth,bone,m,vertices=48):
    bpy.ops.mesh.primitive_cone_add(vertices=vertices,radius1=r1,radius2=r2,depth=depth,location=loc)
    o=bpy.context.object; o.name=n; return finish(o,bone,m)
def ring(n,loc,major,minor,bone,m):
    bpy.ops.mesh.primitive_torus_add(major_segments=40,minor_segments=8,major_radius=major,minor_radius=minor,location=loc)
    o=bpy.context.object; o.name=n; return finish(o,bone,m)
def cloth_panel(name,bone,material,x_center=.20,y_front=-.365,z_top=1.22,z_bottom=.66,width_top=.19,width_bottom=.34,rows=16,cols=10):
    verts=[]; faces=[]
    for row in range(rows+1):
        t=row/rows
        width=width_top+(width_bottom-width_top)*t
        for col in range(cols+1):
            u=col/cols
            wave=math.sin(u*math.tau*4.0+t*1.35)*(.009+.006*t)
            x=x_center+(u-.5)*width+math.sin(t*math.pi)*.012
            y=y_front-wave-.018*math.sin(t*math.pi)
            z=z_top+(z_bottom-z_top)*t+.009*math.cos(u*math.tau*4.0)*t
            verts.append((x,y,z))
    for row in range(rows):
        for col in range(cols):
            a=row*(cols+1)+col
            b=a+1
            c=a+(cols+1)+1
            d=a+(cols+1)
            faces.append((a,b,c,d))
    mesh=bpy.data.meshes.new(name+"_Mesh")
    mesh.from_pydata(verts,[],faces); mesh.update()
    obj=bpy.data.objects.new(name,mesh); COLLECTION.objects.link(obj)
    solid=obj.modifiers.new("Woven_Fabric_Thickness","SOLIDIFY")
    solid.thickness=.014; solid.offset=-.25
    bevel=obj.modifiers.new("Soft_Fabric_Edges","BEVEL")
    bevel.width=.004; bevel.segments=2
    bpy.context.view_layer.objects.active=obj; obj.select_set(True)
    bpy.ops.object.modifier_apply(modifier=solid.name)
    bpy.ops.object.modifier_apply(modifier=bevel.name)
    obj.select_set(False)
    return finish(obj,bone,material,True)

def new_collection(hero_id):
    global COLLECTION,PARTS
    COLLECTION=bpy.data.collections.new("HERO_"+hero_id.upper()); bpy.context.scene.collection.children.link(COLLECTION); PARTS=[]
def make_rig(hero_id):
    data=bpy.data.armatures.new("RigData_"+hero_id); rig=bpy.data.objects.new("Rig_"+hero_id,data); COLLECTION.objects.link(rig)
    bpy.context.view_layer.objects.active=rig; rig.select_set(True); bpy.ops.object.mode_set(mode="EDIT")
    spec={"root":((0,0,.04),(0,0,.55),None),"hips":((0,0,.88),(0,0,1.18),"root"),
          "sarong_tail":((.20,-.315,1.22),(.22,-.32,.82),"hips"),
          "spine":((0,0,1.08),(0,0,1.58),"hips"),"chest":((0,0,1.48),(0,0,1.82),"spine"),
          "neck":((0,0,1.80),(0,0,1.98),"chest"),"head":((0,0,1.94),(0,0,2.32),"neck"),
          "jaw":((0,-.12,2.04),(0,-.18,2.12),"head"),
          "eye.L":((-.078,-.17,2.15),(-.078,-.24,2.15),"head"),
          "eye.R":((.078,-.17,2.15),(.078,-.24,2.15),"head"),
          "eyelid.L":((-.078,-.20,2.18),(-.078,-.25,2.18),"head"),
          "eyelid.R":((.078,-.20,2.18),(.078,-.25,2.18),"head")}
    for side,s in (("L",-1),("R",1)):
        spec.update({
          f"upper_arm.{side}":((s*.34,0,1.72),(s*.52,0,1.43),"chest"),
          f"forearm.{side}":((s*.52,0,1.43),(s*.62,-.005,1.14),f"upper_arm.{side}"),
          f"hand.{side}":((s*.62,-.005,1.14),(s*.63,-.025,1.0),f"forearm.{side}"),
          f"thigh.{side}":((s*.16,0,1.04),(s*.17,0,.57),"hips"),
          f"shin.{side}":((s*.17,0,.57),(s*.17,0,.15),f"thigh.{side}"),
          f"foot.{side}":((s*.17,0,.16),(s*.17,-.20,.08),f"shin.{side}")})
    created={}
    for name,(head,tail,parent_name) in spec.items():
        b=data.edit_bones.new(name); b.head=head; b.tail=tail
        if parent_name: b.parent=created[parent_name]
        if name=="root": b.use_deform=False
        created[name]=b
    bpy.ops.object.mode_set(mode="OBJECT"); rig.show_in_front=True; data.display_type="STICK"; rig["hero_id"]=hero_id
    return rig
def hair(style,skin,hair_m,accent):
    sphere("HairCap",(0,0,2.22),(.255,.245,.17),"head",hair_m)
    sphere("HairFront",(0,-.19,2.17),(.23,.075,.09),"head",hair_m)
    if style in (0,4,6,8,10):
        for s in (-1,1): sphere("HairTemple",(s*.205,-.005,2.11),(.075,.105,.16),"head",hair_m)
    if style in (1,3,5,7,9,11):
        for s in (-1,1): segment("LongHairSide",(s*.19,.035,2.18),(s*.22,.06,1.77),.095,"head",hair_m)
    if style in (2,6,10,11): sphere("SweptFringe",(.07,-.22,2.20),(.19,.08,.08),"head",hair_m,(0,0,-.25))
    if style in (3,5,7,9): segment("BackHair",(0,.17,2.15),(0,.22,1.63),.15,"head",hair_m)
    if style in (3,7):
        sphere("PonytailTie",(0,.24,1.95),(.10,.10,.075),"head",accent); segment("Ponytail",(0,.24,1.95),(0,.34,1.53),.07,"head",hair_m)
    if style in (9,10): sphere("HairBun",(0,.20,2.29),(.12,.12,.12),"head",hair_m)
    if style in (4,8): box("HeadBand",(0,0,2.18),(.48,.30,.075),"head",accent,.03)
    if style in (6,10):
        for i in range(5): sphere("HairTexture",(-.16+i*.08,-.06,2.32+(.025 if i%2 else 0)),(.07,.075,.095),"head",hair_m)
def animations(rig):
    clips={
    "Idle":[(1,{}),(16,{"spine":(.015,0,0),"chest":(-.025,0,0),"head":(0,.025,0)}),(30,{"eyelid.L":(1.0,0,0),"eyelid.R":(1.0,0,0)}),(33,{}),(48,{"spine":(.015,0,0),"chest":(-.025,0,0),"head":(0,-.025,0)}),(64,{})],
    "Run":[(1,{"upper_arm.L":(.62,0,.05),"upper_arm.R":(-.62,0,-.05),"thigh.L":(-.62,0,0),"thigh.R":(.62,0,0),"shin.L":(.42,0,0),"spine":(.08,0,0)}),(9,{"upper_arm.L":(-.62,0,-.05),"upper_arm.R":(.62,0,.05),"thigh.L":(.62,0,0),"thigh.R":(-.62,0,0),"shin.R":(.42,0,0),"spine":(.08,0,0)}),(17,{"upper_arm.L":(.62,0,.05),"upper_arm.R":(-.62,0,-.05),"thigh.L":(-.62,0,0),"thigh.R":(.62,0,0),"shin.L":(.42,0,0),"spine":(.08,0,0)})],
    "Walk":[(1,{"upper_arm.L":(.32,0,.025),"upper_arm.R":(-.32,0,-.025),"thigh.L":(-.34,0,0),"thigh.R":(.34,0,0)}),(12,{"upper_arm.L":(-.32,0,-.025),"upper_arm.R":(.32,0,.025),"thigh.L":(.34,0,0),"thigh.R":(-.34,0,0)}),(24,{"upper_arm.L":(.32,0,.025),"upper_arm.R":(-.32,0,-.025),"thigh.L":(-.34,0,0),"thigh.R":(.34,0,0)})],
    "Sprint":[(1,{"upper_arm.L":(.92,0,.10),"upper_arm.R":(-.92,0,-.10),"thigh.L":(-.88,0,0),"thigh.R":(.88,0,0),"shin.L":(.58,0,0),"spine":(.16,0,0),"chest":(-.06,0,0)}),(6,{"upper_arm.L":(-.92,0,-.10),"upper_arm.R":(.92,0,.10),"thigh.L":(.88,0,0),"thigh.R":(-.88,0,0),"shin.R":(.58,0,0),"spine":(.16,0,0),"chest":(-.06,0,0)}),(11,{"upper_arm.L":(.92,0,.10),"upper_arm.R":(-.92,0,-.10),"thigh.L":(-.88,0,0),"thigh.R":(.88,0,0),"shin.L":(.58,0,0),"spine":(.16,0,0),"chest":(-.06,0,0)})],
    "Jump":[(1,{}),(5,{"hips":(.08,0,0),"upper_arm.L":(-.45,0,-.25),"upper_arm.R":(-.45,0,.25),"thigh.L":(-.35,0,0),"thigh.R":(-.35,0,0)}),(10,{"hips":(.12,0,0),"upper_arm.L":(-1.2,0,-.38),"upper_arm.R":(-1.2,0,.38),"thigh.L":(-.55,0,0),"thigh.R":(-.55,0,0),"shin.L":(.45,0,0),"shin.R":(.45,0,0)}),(16,{"hips":(.05,0,0),"upper_arm.L":(-.8,0,-.25),"upper_arm.R":(-.8,0,.25),"thigh.L":(-.38,0,0),"thigh.R":(-.38,0,0)}),(22,{})],
    "Fall":[(1,{"upper_arm.L":(-.55,0,-.6),"upper_arm.R":(-.55,0,.6),"thigh.L":(.18,0,0),"thigh.R":(-.18,0,0),"spine":(.12,0,0)}),(10,{"upper_arm.L":(-.75,0,-.8),"upper_arm.R":(-.75,0,.8),"thigh.L":(.28,0,0),"thigh.R":(-.28,0,0),"spine":(.16,0,0)}),(20,{"upper_arm.L":(-.55,0,-.6),"upper_arm.R":(-.55,0,.6),"thigh.L":(.18,0,0),"thigh.R":(-.18,0,0),"spine":(.12,0,0)})],
    "Land":[(1,{"upper_arm.L":(-.45,0,-.18),"upper_arm.R":(-.45,0,.18),"thigh.L":(-.22,0,0),"thigh.R":(-.22,0,0)}),(4,{"hips":(.24,0,0),"spine":(-.28,0,0),"chest":(-.12,0,0),"upper_arm.L":(.32,0,-.18),"upper_arm.R":(.32,0,.18),"thigh.L":(-.82,0,0),"thigh.R":(-.82,0,0),"shin.L":(.88,0,0),"shin.R":(.88,0,0)}),(10,{"hips":(.08,0,0),"spine":(-.08,0,0),"thigh.L":(-.18,0,0),"thigh.R":(-.18,0,0)}),(16,{})],
    "Revive":[(1,{"hips":(.22,0,0),"spine":(-.14,0,0),"upper_arm.L":(-.8,0,-.2),"upper_arm.R":(-.95,0,.2),"forearm.R":(-.3,0,0),"thigh.L":(-.85,0,0),"thigh.R":(.2,0,0),"shin.L":(.8,0,0)}),(15,{"hips":(.22,0,0),"spine":(-.08,0,0),"upper_arm.L":(-.45,0,-.15),"upper_arm.R":(-.55,0,.15),"forearm.R":(-.65,0,0),"thigh.L":(-.85,0,0),"thigh.R":(.2,0,0),"shin.L":(.8,0,0)}),(30,{"hips":(.22,0,0),"spine":(-.14,0,0),"upper_arm.L":(-.8,0,-.2),"upper_arm.R":(-.95,0,.2),"forearm.R":(-.3,0,0),"thigh.L":(-.85,0,0),"thigh.R":(.2,0,0),"shin.L":(.8,0,0)}),(45,{"hips":(.22,0,0),"spine":(-.08,0,0),"upper_arm.L":(-.45,0,-.15),"upper_arm.R":(-.55,0,.15),"forearm.R":(-.65,0,0),"thigh.L":(-.85,0,0),"thigh.R":(.2,0,0),"shin.L":(.8,0,0)}),(60,{})],
    "Victory":[(1,{}),(8,{"upper_arm.L":(-1.15,0,-.48),"upper_arm.R":(-1.15,0,.48),"chest":(-.08,0,0),"head":(-.12,0,0)}),(16,{"upper_arm.L":(-1.45,0,-.62),"upper_arm.R":(-1.45,0,.62),"chest":(-.12,0,0),"head":(-.16,0,0)}),(26,{"upper_arm.L":(-.85,0,-.35),"upper_arm.R":(-.85,0,.35),"head":(.08,0,0)}),(40,{})],

    "SarungAction":[(1,{}),(5,{"upper_arm.R":(.55,0,-.15),"forearm.R":(-.35,0,0),"spine":(0,0,-.12)}),(9,{"upper_arm.R":(1.55,0,-.22),"forearm.R":(-.72,0,.08),"chest":(0,0,-.16),"hips":(0,0,-.10)}),(14,{"upper_arm.R":(-.30,0,.05),"forearm.R":(.15,0,0),"spine":(0,0,.06)}),(20,{})],
    "SarungCombo2":[(1,{}),(5,{"upper_arm.L":(.58,0,.18),"forearm.L":(-.42,0,0),"spine":(0,0,.16),"hips":(0,0,.12)}),(9,{"upper_arm.L":(1.52,0,.22),"forearm.L":(-.78,0,-.08),"chest":(0,0,.15),"hips":(0,0,.18)}),(14,{"upper_arm.L":(-.28,0,-.05),"forearm.L":(.12,0,0),"spine":(0,0,-.05)}),(20,{})],
    "SarungCombo3":[(1,{}),(4,{"upper_arm.R":(-.92,0,-.30),"upper_arm.L":(-.72,0,.24),"spine":(.06,0,-.18),"hips":(0,0,-.16)}),(8,{"upper_arm.R":(1.82,0,-.35),"forearm.R":(-.95,0,.12),"upper_arm.L":(-.48,0,.18),"chest":(-.08,0,-.22),"hips":(0,0,-.20)}),(13,{"upper_arm.R":(-.45,0,.05),"forearm.R":(.18,0,0),"spine":(0,0,.08),"hips":(0,0,.06)}),(19,{})],
    "Dodge":[(1,{"hips":(.05,0,.18),"spine":(.18,0,.28),"chest":(.10,0,.12),"upper_arm.L":(-.62,0,-.30),"upper_arm.R":(-.62,0,.30),"thigh.L":(-.55,0,0),"thigh.R":(-.42,0,0)}),(5,{"hips":(.05,0,.28),"spine":(.22,0,.42),"chest":(.15,0,.18),"upper_arm.L":(-.85,0,-.45),"upper_arm.R":(-.82,0,.45),"thigh.L":(-.72,0,0),"thigh.R":(-.62,0,0),"shin.L":(.65,0,0),"shin.R":(.52,0,0)}),(11,{"hips":(0,0,.12),"spine":(.10,0,.20),"chest":(.05,0,.10),"upper_arm.L":(-.42,0,-.20),"upper_arm.R":(-.42,0,.20),"thigh.L":(.12,0,0),"thigh.R":(-.12,0,0)}),(18,{})],
    "Guard":[(1,{"upper_arm.L":(-.78,0,-.36),"upper_arm.R":(-.78,0,.36),"forearm.L":(-.42,0,0),"forearm.R":(-.42,0,0),"spine":(-.07,0,0),"chest":(-.04,0,0)}),(8,{"upper_arm.L":(-.92,0,-.42),"upper_arm.R":(-.92,0,.42),"forearm.L":(-.54,0,0),"forearm.R":(-.54,0,0),"spine":(-.09,0,0),"chest":(-.05,0,0)}),(16,{"upper_arm.L":(-.78,0,-.36),"upper_arm.R":(-.78,0,.36),"forearm.L":(-.42,0,0),"forearm.R":(-.42,0,0),"spine":(-.07,0,0),"chest":(-.04,0,0)}),(24,{"upper_arm.L":(-.78,0,-.36),"upper_arm.R":(-.78,0,.36),"forearm.L":(-.42,0,0),"forearm.R":(-.42,0,0),"spine":(-.07,0,0),"chest":(-.04,0,0)})],
    "Skill":[(1,{}),(8,{"upper_arm.L":(-.85,0,-.25),"upper_arm.R":(-.85,0,.25),"forearm.L":(-.25,0,0),"forearm.R":(-.25,0,0)}),(18,{"upper_arm.L":(-1.25,0,-.35),"upper_arm.R":(-1.25,0,.35),"forearm.L":(-.45,0,0),"forearm.R":(-.45,0,0),"chest":(-.08,0,0)}),(26,{})],
    "Ultimate":[(1,{}),(8,{"upper_arm.L":(-.95,0,-.4),"upper_arm.R":(-.95,0,.4),"spine":(-.08,0,0)}),(17,{"upper_arm.L":(-1.65,0,-.55),"upper_arm.R":(-1.65,0,.55),"forearm.L":(-.35,0,0),"forearm.R":(-.35,0,0),"head":(-.12,0,0)}),(26,{"upper_arm.L":(-1.25,0,-.45),"upper_arm.R":(-1.25,0,.45)}),(36,{})],
    "Hit":[(1,{}),(3,{"spine":(.10,0,.26),"chest":(.05,0,.18),"upper_arm.L":(-.2,0,-.15),"upper_arm.R":(-.2,0,.15)}),(8,{})],
    "Blink":[(1,{}),(3,{"eyelid.L":(1.0,0,0),"eyelid.R":(1.0,0,0)}),(6,{})],
    "Talk":[(1,{}),(6,{"jaw":(.20,0,0),"head":(-.025,0,0)}),(10,{}),(14,{"jaw":(.17,0,0)}),(18,{})],
    "Knockdown":[(1,{}),(8,{"hips":(0,0,.42),"spine":(0,0,.55),"chest":(0,0,.18),"head":(.15,0,0),"upper_arm.L":(-.55,0,-.25),"upper_arm.R":(-.55,0,.25),"thigh.L":(.2,0,0),"thigh.R":(.2,0,0)}),(20,{"hips":(0,0,.42),"spine":(0,0,.55),"chest":(0,0,.18),"head":(.15,0,0),"upper_arm.L":(-.55,0,-.25),"upper_arm.R":(-.55,0,.25),"thigh.L":(.2,0,0),"thigh.R":(.2,0,0)})],
    "Death":[(1,{}),(7,{"hips":(0,0,.55),"spine":(.18,0,.65),"chest":(.08,0,.35),"head":(.22,0,0),"upper_arm.L":(-.9,0,-.35),"upper_arm.R":(-.75,0,.55),"thigh.L":(.25,0,0),"thigh.R":(-.35,0,0)}),(18,{"hips":(0,0,1.05),"spine":(.24,0,1.25),"chest":(.16,0,.72),"head":(.18,0,.15),"upper_arm.L":(-1.05,0,-.55),"upper_arm.R":(-.9,0,.7),"forearm.L":(-.28,0,0),"forearm.R":(-.24,0,0),"thigh.L":(.48,0,0),"thigh.R":(-.28,0,0),"shin.L":(.55,0,0),"shin.R":(.24,0,0)}),(36,{"hips":(0,0,1.05),"spine":(.24,0,1.25),"chest":(.16,0,.72),"head":(.18,0,.15),"upper_arm.L":(-1.05,0,-.55),"upper_arm.R":(-.9,0,.7),"forearm.L":(-.28,0,0),"forearm.R":(-.24,0,0),"thigh.L":(.48,0,0),"thigh.R":(-.28,0,0),"shin.L":(.55,0,0),"shin.R":(.24,0,0)})],
    "SwimIdle":[(1,{"spine":(.16,0,0),"upper_arm.L":(-.70,0,-.12),"upper_arm.R":(-.70,0,.12),"thigh.L":(-.14,0,0),"thigh.R":(-.14,0,0)}),(12,{"spine":(.12,0,0),"upper_arm.L":(-.35,0,-.25),"upper_arm.R":(-.35,0,.25),"thigh.L":(.14,0,0),"thigh.R":(.14,0,0)}),(24,{"spine":(.16,0,0),"upper_arm.L":(-.70,0,-.12),"upper_arm.R":(-.70,0,.12),"thigh.L":(-.14,0,0),"thigh.R":(-.14,0,0)})],
    "Swim":[(1,{"spine":(.20,0,0),"upper_arm.L":(-1.12,0,-.25),"upper_arm.R":(-.18,0,.20),"thigh.L":(.28,0,0),"thigh.R":(-.28,0,0),"shin.L":(.25,0,0)}),(7,{"spine":(.20,0,0),"upper_arm.L":(-.18,0,-.20),"upper_arm.R":(-1.12,0,.25),"thigh.L":(-.28,0,0),"thigh.R":(.28,0,0),"shin.R":(.25,0,0)}),(13,{"spine":(.20,0,0),"upper_arm.L":(-1.12,0,-.25),"upper_arm.R":(-.18,0,.20),"thigh.L":(.28,0,0),"thigh.R":(-.28,0,0),"shin.L":(.25,0,0)})]}
    cloth_amplitudes={"Walk":.055,"Run":.11,"Sprint":.15,"Jump":.09,"Fall":.10,"Land":.12,"Revive":.035,"Victory":.07,"SarungAction":.13,"SarungCombo2":.14,"SarungCombo3":.17,"Dodge":.19,"Guard":.035,"Skill":.09,"Ultimate":.12,"Hit":.10,"Swim":.08}
    for clip_name,amplitude in cloth_amplitudes.items():
        if clip_name not in clips: continue
        keys=clips[clip_name]
        last_frame=max(frame for frame,_pose in keys)
        for frame,pose in keys:
            progress=(frame-1)/max(1,last_frame-1)
            swing=math.sin(progress*math.tau)
            flutter=math.sin(progress*math.tau+0.8)
            pose["sarong_tail"]=(amplitude*swing,amplitude*.22*flutter,amplitude*.72*flutter)

    rig.animation_data_create()
    for clip,keys in clips.items():
        action=bpy.data.actions.new(clip); rig.animation_data.action=action
        for frame,pose in keys:
            for bone in rig.pose.bones:
                bone.rotation_mode="XYZ"; bone.rotation_euler=pose.get(bone.name,(0,0,0))
                bone.keyframe_insert(data_path="rotation_euler",frame=frame,group=bone.name)
        for curve in getattr(action,"fcurves",[]):
            for point in curve.keyframe_points:
                point.interpolation="BEZIER"; point.handle_left_type="AUTO_CLAMPED"; point.handle_right_type="AUTO_CLAMPED"
    rig.animation_data.action=bpy.data.actions.get("Idle")
def build_hero(hero):
    hero_id,name,role,primary,sarong_col,accent_col,hair_col,skin_col,style,gear=hero
    new_collection(hero_id); rig=make_rig(hero_id)
    skin=mat("Skin",skin_col,roughness=.57)
    skin_bs=skin.node_tree.nodes.get("Principled BSDF")
    if skin_bs and "Subsurface Weight" in skin_bs.inputs:
        skin_bs.inputs["Subsurface Weight"].default_value=.2
        skin_bs.inputs["Subsurface Radius"].default_value=(1.0,.48,.3)
    if skin_bs and "Specular IOR Level" in skin_bs.inputs:
        skin_bs.inputs["Specular IOR Level"].default_value=.32
    top=woven_mat("Top_Cloth",primary,.78)
    sarong=woven_mat("Sarong_Cloth",sarong_col,.86); accent=mat("Embroidery",accent_col,.12,.48)
    hair_m=mat("Hair",hair_col,roughness=.9); pants=woven_mat("Trousers",(.075,.095,.12),.87)
    shoe=mat("Footwear",(.035,.045,.055),roughness=.62); dark=mat("Seam_Detail",tuple(c*.48 for c in sarong_col),roughness=.82)
    sphere("Torso_Main",(0,0,1.55),(.345,.235,.43),"chest",top); sphere("Lower_Torso",(0,0,1.27),(.30,.21,.22),"spine",top)
    sphere("Chest_Panel",(0,-.205,1.57),(.235,.045,.23),"chest",top); sphere("Neck",(0,0,1.94),(.12,.12,.16),"neck",skin)
    ring("Collar_Piping",(0,0,1.85),.14,.022,"chest",accent); ring("Shirt_Hem",(0,0,1.20),.285,.018,"spine",accent)
    sphere("Face",(0,-.005,2.12),(.235,.205,.275),"head",skin,segments=40,rings=28)
    sphere("Nose_Bridge",(0,-.188,2.145),(.032,.035,.095),"head",skin,segments=24,rings=16)
    for side in (-1,1):
        sphere("Cheek",(side*.125,-.155,2.055),(.075,.035,.062),"head",skin,segments=20,rings=12)
        sphere("Lower_Eyelid",(side*.078,-.203,2.128),(.043,.012,.012),"head",skin,segments=16,rings=8)
        sphere("Nostril",(side*.022,-.258,2.075),(.012,.008,.009),"head",dark,segments=12,rings=8)
    sphere("Lower_Lip",(0,-.211,2.012),(.052,.013,.012),"jaw",mat("Lip_Tone",(.32,.12,.105),roughness=.62),segments=20,rings=12)
    eye=mat("Eye_Dark",(.018,.014,.012),roughness=.35)
    for s in (-1,1):
        sphere("Ear",(s*.235,0,2.12),(.055,.075,.09),"head",skin)
        white=mat("Eye_White",(.92,.87,.78),roughness=.4)
        iris=mat("Eye_Iris",(.18,.095,.045),roughness=.36)
        pupil=mat("Eye_Pupil",(.012,.009,.008),roughness=.25)
        sphere("EyeWhite",(s*.078,-.190,2.15),(.038,.020,.030),f"eye.{ 'L' if s<0 else 'R' }",white,segments=20,rings=12)
        sphere("Iris",(s*.078,-.210,2.15),(.020,.012,.021),f"eye.{ 'L' if s<0 else 'R' }",iris,segments=16,rings=10)
        sphere("Pupil",(s*.078,-.220,2.15),(.010,.008,.013),f"eye.{ 'L' if s<0 else 'R' }",pupil,segments=12,rings=8)
        sphere("EyeCatchlight",(s*.072,-.228,2.161),(.005,.004,.006),f"eye.{ 'L' if s<0 else 'R' }",white,segments=8,rings=6)
        box("Eyebrow",(s*.078,-.202,2.205),(.095,.027,.024),"head",hair_m,.01,(0,0,s*.08))
        sphere("UpperEyelid",(s*.078,-.207,2.181),(.047,.018,.012),f"eyelid.{ 'L' if s<0 else 'R' }",skin,segments=16,rings=8)
    sphere("Nose",(0,-.211,2.09),(.042,.055,.065),"head",skin)
    box("Mouth",(0,-.203,2.025),(.085,.018,.014),"jaw",dark,.006)
    sphere("LowerJaw",(0,-.125,2.025),(.13,.09,.055),"jaw",skin)
    sphere("Chin",(0,-.08,1.99),(.11,.115,.065),"head",skin)
    hair(style,skin,hair_m,accent)
    for side,s in (("L",-1),("R",1)):
        sphere("Shoulder_Pad",(s*.36,0,1.72),(.18,.22,.18),f"upper_arm.{side}",top)
        segment("Upper_Arm",(s*.37,0,1.69),(s*.51,-.005,1.43),.115,f"upper_arm.{side}",skin)
        sphere("Sleeve_Cuff",(s*.50,-.003,1.46),(.115,.13,.105),f"upper_arm.{side}",accent)
        segment("Forearm",(s*.51,-.005,1.43),(s*.62,-.025,1.14),.088,f"forearm.{side}",skin)
        sphere("Wrist_Band",(s*.62,-.025,1.13),(.105,.10,.075),f"hand.{side}",accent)
        sphere("Palm",(s*.63,-.035,1.04),(.085,.07,.105),f"hand.{side}",skin)
        for f in range(4):
            dx=(f-1.5)*.035; segment("Finger",(s*.63+dx,-.045,1.025),(s*.63+dx,-.055,.965),.018,f"hand.{side}",skin)
        sphere("Thumb",(s*.55,-.055,1.045),(.026,.03,.06),f"hand.{side}",skin)
    cone("Sarong_Wrap",(0,0,.96),.405,.285,.72,"hips",sarong)
    ring("Sarong_Waist_Band",(0,0,1.305),.294,.036,"hips",accent); ring("Sarong_Hem_Border",(0,0,.61),.397,.028,"hips",accent)
    ring("Sarong_Middle_Weave",(0,0,.83),.367,.012,"hips",dark)
    for p in range(16):
        a=math.tau*p/16; sphere("Sarong_Pleat",(math.sin(a)*.355,math.cos(a)*.355,.96),(.014,.014,.29),"hips",dark,(0,0,a),12,8)
    # Repeating front-panel geometry gives each woven sarong a recognisable motif.
    for row in range(4):
        for column in range(5):
            px=-.22+column*.11
            pz=.72+row*.115
            box("Sarong_Diamond_%d_%d"%(row,column),(px,-.337,pz),(.052,.018,.052),"hips",accent,.008,(0,math.radians(45),0))
    for seam_x in [-.29,.29]:
        box("Sarong_Seam",(seam_x,-.326,.94),(.018,.014,.47),"hips",accent,.006)
    box("Sarong_Knot",(.20,-.31,1.24),(.18,.10,.15),"hips",accent,.035,(0,0,-.25))
    cloth_panel("Sarong_Draped_Front","sarong_tail",sarong,.20,-.366,1.20,.66,.19,.34,18,12)
    for fold_index in range(5):
        fold_x=.20+(-.13+fold_index*.065)
        offset=(fold_index-2)*.003
        segment("Sarong_Fabric_Fold",(fold_x+offset,-.392,1.13),(fold_x-offset,-.405,.72),.008,"sarong_tail",dark)
    cloth_panel("Sarong_Embroidered_Hem","sarong_tail",accent,.20,-.407,.705,.665,.335,.348,2,12)
    for stitch_index in range(13):
        stitch_u=stitch_index/12.0
        stitch_x=.20+(.335*(stitch_u-.5))
        sphere("Sarong_Hem_Stitch",(stitch_x,-.417,.684),(.008,.006,.008),"sarong_tail",dark,segments=8,rings=6)
    for side,s in (("L",-1),("R",1)):
        sphere("Thigh_Trousers",(s*.16,0,.55),(.145,.16,.39),f"thigh.{side}",pants)
        sphere("Knee_Panel",(s*.17,-.13,.55),(.10,.045,.105),f"thigh.{side}",accent)
        segment("Shin",(s*.17,0,.52),(s*.17,0,.16),.105,f"shin.{side}",pants)
        ring("Ankle_Trim",(s*.17,0,.18),.105,.018,f"shin.{side}",accent)
        box("Shoe",(s*.17,-.075,.095),(.22,.39,.17),f"foot.{side}",shoe,.055)
        box("Shoe_Sole",(s*.17,-.075,.035),(.225,.40,.045),f"foot.{side}",dark,.018)
    if gear==0:
        box("Chest_Badge",(.16,-.253,1.62),(.12,.025,.12),"chest",accent,.018)
        ring("Shoulder_Trim",(.36,0,1.78),.14,.018,"upper_arm.R",accent)
    elif gear==1:
        box("Utility_Pack",(0,.225,1.49),(.34,.20,.42),"spine",accent,.06)
        box("Pack_Flap",(0,-.265,1.71),(.18,.025,.11),"chest",accent,.015)
    elif gear==2:
        segment("CrossBody_Sash",(-.25,-.23,1.78),(.25,-.23,1.28),.035,"chest",accent)
        sphere("Compass_Pendant",(.12,-.255,1.36),(.07,.035,.08),"spine",accent)
    elif gear==3:
        box("Shoulder_Scarf",(-.27,-.23,1.52),(.16,.06,.55),"chest",sarong,.04,(0,0,-.20))
        box("Scarf_Pin",(-.27,-.27,1.77),(.10,.035,.09),"chest",accent,.02)
    elif gear==4:
        sphere("Woven_Shoulder_Guard",(.36,-.01,1.78),(.18,.20,.12),"upper_arm.R",accent)
        box("Forearm_Weave",(-.58,-.09,1.30),(.12,.055,.21),"forearm.L",accent,.025)
    elif gear==5:
        box("Sport_Vest_Panel",(0,-.239,1.55),(.26,.035,.42),"chest",accent,.025)
        for b in range(3): sphere("Vest_Button",(0,-.265,1.42+b*.11),(.018,.012,.018),"chest",dark,segments=12,rings=8)
    bpy.ops.object.select_all(action="DESELECT")
    for o in PARTS: o.select_set(True)
    bpy.context.view_layer.objects.active=PARTS[0]; bpy.ops.object.join()
    body=bpy.context.object; body.name="HeroMesh_"+hero_id; body.parent=rig
    mod=body.modifiers.new("Hero_Armature","ARMATURE"); mod.object=rig; mod.use_deform_preserve_volume=True
    body["hero_id"]=hero_id; body["hero_name"]=name; body["hero_role"]=role
    animations(rig); rig["hero_name"]=name; rig["role"]=role
    return rig,body
def preview():
    bpy.ops.object.camera_add(location=(4.6,-7.4,3.2),rotation=(math.radians(68),0,math.radians(30)))
    cam=bpy.context.object; cam.name="Preview_Camera"; bpy.context.scene.camera=cam
    bpy.ops.object.light_add(type="AREA",location=(1.5,-3.8,4.2))
    light=bpy.context.object; light.name="Preview_Key_Light"; light.data.energy=480; light.data.shape="DISK"; light.data.size=4
def render_portrait(path):
    os.makedirs(os.path.dirname(path),exist_ok=True)
    scene=bpy.context.scene
    camera=scene.camera
    if camera is None: raise RuntimeError("Portrait camera was not created")
    camera.location=(3.0,-7.6,2.75)
    target=Vector((0.0,0.0,1.20))
    camera.rotation_euler=(target-Vector(camera.location)).to_track_quat("-Z","Y").to_euler()
    camera.data.lens=58
    # Cycles CPU is deterministic and works on GitHub's headless Linux runners
    # without requiring an EGL/OpenGL display context.
    scene.render.engine="CYCLES"
    scene.cycles.device="CPU"
    scene.cycles.samples=20
    scene.cycles.use_denoising=True
    scene.render.resolution_x=512
    scene.render.resolution_y=512
    scene.render.resolution_percentage=100
    scene.render.image_settings.file_format="PNG"
    scene.render.image_settings.color_mode="RGBA"
    scene.render.film_transparent=False
    scene.view_settings.view_transform="AgX"
    scene.render.filepath=path
    bpy.ops.render.render(write_still=True)
    if not os.path.isfile(path) or os.path.getsize(path)<5000:
        raise RuntimeError("Character portrait was not rendered: "+path)


def export_glb(path,rig,body):
    bpy.ops.object.select_all(action="DESELECT"); rig.select_set(True); body.select_set(True); bpy.context.view_layer.objects.active=rig
    bpy.context.scene.frame_start=1; bpy.context.scene.frame_end=64
    props={p.identifier for p in bpy.ops.export_scene.gltf.get_rna_type().properties}
    opts={"filepath":path,"export_format":"GLB","use_selection":True,"export_apply":True,
          "export_animations":True,"export_animation_mode":"ACTIONS","export_force_sampling":True,
          "export_skins":True,"export_morph":False,"export_materials":"EXPORT","export_cameras":False,"export_lights":False}
    bpy.ops.export_scene.gltf(**{k:v for k,v in opts.items() if k in props})
def generate(out_dir):
    os.makedirs(out_dir,exist_ok=True); src=os.path.join(out_dir,"source"); os.makedirs(src,exist_ok=True)
    records=[]
    for hero in HEROES:
        bpy.ops.object.select_all(action="SELECT"); bpy.ops.object.delete(use_global=False)
        for c in list(bpy.data.collections): bpy.data.collections.remove(c)
        for datablocks in (bpy.data.meshes,bpy.data.curves,bpy.data.armatures,bpy.data.actions,bpy.data.materials,bpy.data.cameras,bpy.data.lights):
            for item in list(datablocks):
                if item.users==0: datablocks.remove(item)
        MATERIALS.clear()
        rig,body=build_hero(hero); preview()
        portrait=os.path.join(out_dir,"portraits",hero[0]+".png")
        render_portrait(portrait)
        bpy.ops.object.select_all(action="DESELECT")
        blend=os.path.join(src,hero[0]+".blend"); bpy.ops.wm.save_as_mainfile(filepath=blend,compress=True)
        glb=os.path.join(out_dir,hero[0]+".glb"); export_glb(glb,rig,body)
        if not os.path.isfile(glb) or os.path.getsize(glb)<20000: raise RuntimeError("Invalid generated GLB: "+glb)
        records.append((hero[0],os.path.getsize(glb),os.path.getsize(blend)))
        print("GENERATED",hero[0],"GLB",records[-1][1],"BLEND",records[-1][2],"PORTRAIT",os.path.getsize(portrait))
    source_zip=os.path.join(out_dir,"PERANG_SARUNG_BLENDER_SOURCES.zip")
    with zipfile.ZipFile(source_zip,"w",compression=zipfile.ZIP_DEFLATED,compresslevel=8) as archive:
        for hid,gs,bs in records:
            archive.write(os.path.join(src,hid+".blend"),arcname=hid+".blend")
    # Preserve editable Blender sources, but keep raw .blend files outside res://
    # so Godot does not invoke its separate Blender source importer.
    shutil.rmtree(src)
    with open(os.path.join(out_dir,"manifest.txt"),"w",encoding="utf-8") as f:
        f.write("PERANG SARUNG - Blender rigged hero assets\\n")
        f.write("12 Godot-ready GLB models with woven sarong panels, animated cloth tails and Guard, locomotion, swim and match-action clips.\\n")
        f.write("Matching 512x512 rendered portraits are in portraits/.\\n")
        f.write("Editable Blender sources: PERANG_SARUNG_BLENDER_SOURCES.zip\\n")
        for hid,gs,bs in records: f.write(f"{hid}.glb\\t{gs}\\t{hid}.blend in source ZIP\\t{bs}\\n")
    print("BLENDER_SOURCE_PACKAGE",source_zip,os.path.getsize(source_zip))
    print("HERO_ASSET_COUNT",len(records))
    if len(records)!=12: raise RuntimeError("Expected exactly 12 hero assets")
def main():
    argv=sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else []
    p=argparse.ArgumentParser(); p.add_argument("--output",default="assets/characters")
    generate(os.path.abspath(p.parse_args(argv).output))
if __name__=="__main__": main()
