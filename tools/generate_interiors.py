#!/usr/bin/env python3
"""Create a reusable furnished Nusantara home interior in Blender and export GLB."""
import argparse
import os
import sys
import bpy


def material(name, color, roughness=0.72, metallic=0.0):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color, 1.0)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = (*color, 1.0)
        bsdf.inputs["Roughness"].default_value = roughness
        bsdf.inputs["Metallic"].default_value = metallic
    return mat


def cube(name, location, dimensions, mat, bevel=0.035):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=location)
    obj = bpy.context.object
    obj.name = name
    obj.dimensions = dimensions
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if bevel:
        mod = obj.modifiers.new("Soft furniture edges", "BEVEL")
        mod.width = bevel
        mod.segments = 3
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.modifier_apply(modifier=mod.name)
    obj.data.materials.append(mat)
    return obj


def cylinder(name, location, radius, depth, mat, vertices=24):
    bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth, location=location)
    obj = bpy.context.object
    obj.name = name
    obj.data.materials.append(mat)
    bevel = obj.modifiers.new("Rounded edges", "BEVEL")
    bevel.width = min(radius * 0.12, 0.035)
    bevel.segments = 2
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.modifier_apply(modifier=bevel.name)
    return obj


def make_furniture():
    wood = material("Warm teak wood", (0.34, 0.18, 0.085), 0.62)
    dark_wood = material("Dark timber", (0.14, 0.075, 0.04), 0.68)
    fabric = material("Natural woven upholstery", (0.43, 0.31, 0.20), 0.92)
    cushion = material("Cream cushions", (0.77, 0.69, 0.54), 0.94)
    ceramic = material("Glazed ceramic", (0.72, 0.78, 0.77), 0.24)
    steel = material("Brushed steel", (0.36, 0.41, 0.43), 0.34, 0.72)
    glass = material("Smoky glass", (0.10, 0.24, 0.27), 0.16, 0.24)

    # Bedroom set: bed frame, legs, mattress, blanket, pillows and side table.
    cube("Bed timber frame", (-3.35, 0.28, 2.55), (2.45, 0.42, 2.85), wood)
    for x in (-4.35, -2.35):
        for z in (1.38, 3.72):
            cube("Bed leg", (x, 0.14, z), (0.16, 0.28, 0.16), dark_wood, 0.025)
    cube("Mattress", (-3.35, 0.56, 2.55), (2.27, 0.28, 2.65), cushion, 0.09)
    cube("Bed blanket", (-3.35, 0.73, 2.05), (2.20, 0.09, 1.52), fabric, 0.055)
    for x in (-3.90, -2.80):
        cube("Pillow", (x, 0.77, 3.45), (0.90, 0.16, 0.48), cushion, 0.10)
    cube("Headboard", (-3.35, 1.03, 3.95), (2.55, 1.35, 0.16), wood, 0.045)
    cube("Bedside table", (-4.85, 0.48, 3.15), (0.78, 0.82, 0.72), wood, 0.045)
    cube("Bedside drawer", (-4.85, 0.55, 2.77), (0.66, 0.18, 0.035), dark_wood, 0.012)
    cylinder("Bedside lamp base", (-4.85, 0.94, 3.15), 0.13, 0.08, steel)
    cube("Bedside lamp shade", (-4.85, 1.16, 3.15), (0.28, 0.24, 0.28), cushion, 0.04)

    # Living area: sofa, cushions, coffee table and a small media cabinet.
    cube("Sofa base", (-2.65, 0.36, -2.65), (3.5, 0.55, 1.05), fabric, 0.12)
    cube("Sofa back", (-2.65, 1.0, -3.05), (3.5, 1.25, 0.34), fabric, 0.12)
    for x in (-3.75, -2.65, -1.55):
        cube("Sofa cushion", (x, 0.78, -2.55), (0.92, 0.20, 0.82), cushion, 0.12)
    for x in (-4.45, -0.85):
        cube("Sofa arm", (x, 0.80, -2.65), (0.38, 0.82, 1.10), wood, 0.09)
    cube("Coffee table top", (-2.55, 0.55, -0.65), (2.15, 0.14, 1.18), wood)
    for x in (-3.35, -1.75):
        for z in (-1.03, -0.27):
            cube("Coffee table leg", (x, 0.28, z), (0.12, 0.54, 0.12), dark_wood, 0.018)
    cube("Media cabinet", (1.05, 0.52, -3.30), (2.65, 0.92, 0.72), wood, 0.05)
    cube("Television screen", (1.05, 1.45, -3.34), (2.20, 1.30, 0.08), glass, 0.035)

    # Dining set: timber table and four chairs.
    cube("Dining table top", (1.15, 0.92, 0.10), (2.55, 0.16, 1.55), wood, 0.05)
    for x in (0.12, 2.18):
        for z in (-0.48, 0.68):
            cube("Dining table leg", (x, 0.48, z), (0.13, 0.88, 0.13), dark_wood, 0.02)
    for x in (0.30, 2.00):
        for z in (-1.04, 1.24):
            cube("Dining chair seat", (x, 0.52, z), (0.78, 0.16, 0.72), wood, 0.045)
            cube("Dining chair back", (x, 1.02, z + (0.27 if z < 0 else -0.27)), (0.76, 0.96, 0.13), wood, 0.045)
            for leg_x in (-0.26, 0.26):
                for leg_z in (-0.24, 0.24):
                    cube("Dining chair leg", (x + leg_x, 0.26, z + leg_z), (0.10, 0.52, 0.10), dark_wood, 0.018)

    # Kitchen counter, sink and wall shelving.
    cube("Kitchen counter", (4.25, 0.82, -0.65), (1.85, 1.62, 4.70), wood, 0.05)
    cube("Counter stone top", (4.25, 1.66, -0.65), (2.00, 0.12, 4.85), ceramic, 0.035)
    cube("Sink basin", (4.18, 1.75, -1.65), (0.92, 0.08, 0.76), steel, 0.06)
    cylinder("Sink tap", (4.18, 1.94, -2.00), 0.035, 0.34, steel, 16)
    cube("Wall cabinet", (4.55, 2.48, 1.65), (0.62, 1.00, 2.55), wood, 0.045)
    cube("Cabinet glass panel", (4.21, 2.48, 1.65), (0.045, 0.72, 2.10), glass, 0.015)
    cube("Refrigerator", (4.10, 1.15, 3.25), (1.20, 2.25, 1.10), ceramic, 0.08)

    # Small realistic dressing details.
    cube("Rug", (-0.30, 0.045, -1.85), (4.65, 0.06, 3.10), fabric, 0.03)
    cube("Entry shoe rack", (-4.85, 0.45, -3.75), (0.72, 0.82, 0.40), dark_wood, 0.035)
    for i in range(3):
        cube("Shoe rack shelf", (-4.85, 0.25 + i * 0.22, -3.75), (0.78, 0.035, 0.43), wood, 0.01)

    # Separate named furniture groups make the single GLB easy to inspect and reuse.
    for obj in list(bpy.context.scene.objects):
        if obj.type == "MESH":
            obj["asset_collection"] = "NusantaraHomeInterior"


def generate(output):
    os.makedirs(os.path.dirname(output), exist_ok=True)
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    make_furniture()
    bpy.ops.object.select_all(action="SELECT")
    bpy.context.view_layer.objects.active = bpy.context.selected_objects[0]
    bpy.ops.export_scene.gltf(filepath=output, export_format="GLB", use_selection=True, export_apply=True, export_materials="EXPORT")
    if not os.path.isfile(output) or os.path.getsize(output) < 10000:
        raise RuntimeError("Furniture GLB did not export correctly")
    print("INTERIOR_ASSET", output, os.path.getsize(output))


if __name__ == "__main__":
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    parser = argparse.ArgumentParser()
    parser.add_argument("--output", default="assets/interiors/rumah_nusantara.glb")
    generate(os.path.abspath(parser.parse_args(args).output))
