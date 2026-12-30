"""Runs inside Blender, started by run.py. Builds simple models from the layout, saves pictures and FBX files.

Unity and Blender use different axes. A point (x, y, z) of the layout is (x, z, y) here, and a turn to the right
is a negative turn. The export settings undo the change, so a model lands in Unity exactly where the layout says.
"""
import argparse
import json
import math
import pathlib
import sys

import bpy
from mathutils import Matrix

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import layout as layouts
import textures

PROJECT = layouts.PROJECT
DESIGN = PROJECT / "Docs" / "diseno"
CHARACTERS = layouts.ART / "Characters"
TEXTURES = layouts.ART / "Textures"
# Watts of a Blender light for each unit of intensity in the layout. It is an estimate: compare the preview with the first
# picture from Unity and change it until both look equally bright.
WATTS_PER_INTENSITY = 40


def to_blender(vector):
    return (vector[0], vector[2], vector[1])


def linear(color):
    """#rrggbb as the linear values that Blender materials and lights use."""
    values = [int(color[i:i + 2], 16) / 255 for i in (1, 3, 5)]
    return tuple(v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4 for v in values)


def material(color, texture="", roughness=0.7):
    """Unity paints the model again from this name, so both programs show the same colour and texture."""
    name = f"M_{color.lstrip('#')}" + (f"_{texture}" if texture else "")
    found = bpy.data.materials.get(name)
    if found:
        return found
    made = bpy.data.materials.new(name)
    made.use_nodes = True  # Blender 5 may warn that this is no longer needed. It does no harm.
    shader = next(node for node in made.node_tree.nodes if node.type == "BSDF_PRINCIPLED")
    shader.inputs["Base Color"].default_value = (*linear(color), 1)
    shader.inputs["Roughness"].default_value = roughness
    if texture:
        image = made.node_tree.nodes.new("ShaderNodeTexImage")
        image.image = bpy.data.images.load(str(textures.write(texture, TEXTURES)), check_existing=True)
        # The sockets of a mix node change between versions; those of vector math do not.
        multiply = made.node_tree.nodes.new("ShaderNodeVectorMath")
        multiply.operation = "MULTIPLY"
        multiply.inputs[1].default_value = linear(color)
        made.node_tree.links.new(image.outputs["Color"], multiply.inputs[0])
        made.node_tree.links.new(multiply.outputs["Vector"], shader.inputs["Base Color"])
    return made


def unwrap(mesh):
    """Projects each face from the side it looks at. One metre is one whole texture."""
    uv = (mesh.uv_layers.active or mesh.uv_layers.new(name="UVMap")).data
    for face in mesh.polygons:
        side = max(range(3), key=lambda axis: abs(face.normal[axis]))
        across, up = ((1, 2), (0, 2), (0, 1))[side]
        for corner in face.loop_indices:
            point = mesh.vertices[mesh.loops[corner].vertex_index].co
            uv[corner].uv = (point[across], point[up])


def finish(obj, name, color, bevel, texture):
    """Fixes the scale into the mesh, rounds the edges and paints it."""
    obj.name = name
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if bevel > 0:
        modifier = obj.modifiers.new("Bevel", "BEVEL")
        modifier.width = bevel
        modifier.segments = 3
        modifier.limit_method = "ANGLE"
        bpy.ops.object.modifier_apply(modifier=modifier.name)
    bpy.ops.object.shade_smooth_by_angle(angle=math.radians(40))
    obj.data.materials.clear()
    obj.data.materials.append(material(color, texture))
    if texture:
        unwrap(obj.data)
    return obj


def solid(name, shape, size, color, base=(0, 0, 0), texture=""):
    """A shape with the middle of its base at the given point. size and base use the axes of the layout."""
    x, y, z = base
    center = to_blender((x, y + size[1] / 2, z))
    if shape == "cylinder":
        bpy.ops.mesh.primitive_cylinder_add(vertices=32, radius=0.5, depth=1, location=center)
    elif shape == "sphere":
        bpy.ops.mesh.primitive_uv_sphere_add(segments=32, ring_count=16, radius=0.5, location=center)
    else:
        bpy.ops.mesh.primitive_cube_add(size=1, location=center)
    obj = bpy.context.active_object
    obj.scale = to_blender(size)
    return finish(obj, name, color, 0 if shape == "sphere" else min(size) * 0.06, texture)


def join(parts, name):
    """One mesh with its origin on the floor, in the middle."""
    bpy.ops.object.select_all(action="DESELECT")
    for part in parts:
        part.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    if len(parts) > 1:
        bpy.ops.object.join()
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    joined = bpy.context.active_object
    joined.name = name
    return joined


def export(obj, path):
    path.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    # Unity reads the axes of the file and turns every model half a turn, so the front goes out facing the other way.
    turn = Matrix.Rotation(math.pi, 4, "Z")
    obj.data.transform(turn)
    bpy.ops.export_scene.fbx(filepath=str(path), use_selection=True, object_types={"MESH"}, axis_forward="Z", axis_up="Y",
                             bake_space_transform=True, apply_unit_scale=True, apply_scale_options="FBX_SCALE_ALL",
                             mesh_smooth_type="FACE", add_leaf_bones=False, bake_anim=False)
    obj.data.transform(turn)  # back to how it was, for the pictures
    obj.data.calc_loop_triangles()
    points = [vertex.co for vertex in obj.data.vertices]
    size = [max(point[axis] for point in points) - min(point[axis] for point in points) for axis in (0, 2, 1)]
    print(f"WROTE {path.relative_to(PROJECT)}: {size[0]:.2f} x {size[1]:.2f} x {size[2]:.2f} m (width, height, depth), {len(obj.data.loop_triangles)} triangles")


def camera(position, target=None, pitch=None, field_of_view=40):
    data = bpy.data.cameras.new("Camera")
    data.sensor_fit = "VERTICAL"
    data.angle = math.radians(field_of_view)
    obj = bpy.data.objects.new("Camera", data)
    bpy.context.collection.objects.link(obj)
    obj.location = to_blender(position)
    if target is not None:
        ahead = [t - p for t, p in zip(target, position)]
        pitch = math.degrees(math.atan2(-ahead[1], math.hypot(ahead[0], ahead[2])))
        yaw = math.atan2(ahead[0], ahead[2])
    else:
        yaw = 0
    obj.rotation_euler = (math.radians(90 - pitch), 0, -yaw)
    bpy.context.scene.camera = obj


def light(position, color, watts, size=0.5):
    data = bpy.data.lights.new("Light", "POINT")
    data.color = linear(color)
    data.energy = watts
    data.shadow_soft_size = size
    obj = bpy.data.objects.new("Light", data)
    bpy.context.collection.objects.link(obj)
    obj.location = to_blender(position)


def render(path, ambient, strength=0.6):
    scene = bpy.context.scene
    world = bpy.data.worlds.new("World")
    world.use_nodes = True
    background = next(node for node in world.node_tree.nodes if node.type == "BACKGROUND")
    background.inputs["Color"].default_value = (*linear(ambient), 1)
    background.inputs["Strength"].default_value = strength
    scene.world = world
    scene.render.engine = "BLENDER_EEVEE"
    # The default of Blender (AgX) greys the colours, and Unity shows them as they are.
    scene.view_settings.view_transform = "Standard"
    scene.render.resolution_x, scene.render.resolution_y = 1280, 720
    scene.render.image_settings.file_format = "PNG"
    scene.render.filepath = str(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.render.render(write_still=True)
    print(f"WROTE {path.relative_to(PROJECT)}")


def build_character():
    """A small figure that looks towards the front. Replace the shapes here to change the character."""
    look = json.loads((CHARACTERS / "player.json").read_text(encoding="utf-8"))
    height = look["height"]
    head = height * look["headShare"]
    boots = height * 0.12
    body = height - head * 0.92 - boots
    skin, hair = look["skinColor"], look["hairColor"]
    # The front of a model is +Z of the layout, which is the way it walks in Unity.
    parts = [solid("Body", "cylinder", [head * 0.85, body, head * 0.75], look["bodyColor"], (0, boots, 0), look.get("bodyTexture", "")),
             solid("Head", "sphere", [head, head, head], skin, (0, height - head, 0)),
             solid("Hair", "sphere", [head * 1.06, head * 0.7, head * 1.06], hair, (0, height - head * 0.62, -head * 0.1))]
    for side in (-1, 1):
        parts.append(solid("Boot", "box", [head * 0.32, boots, head * 0.5], look["bootsColor"], (side * head * 0.22, 0, head * 0.05)))
        parts.append(solid("Arm", "sphere", [head * 0.24, body * 0.75, head * 0.24], look["bodyColor"], (side * head * 0.5, boots + body * 0.2, 0)))
        parts.append(solid("Eye", "sphere", [head * 0.12, head * 0.18, head * 0.08], "#20202a", (side * head * 0.18, height - head * 0.68, head * 0.45)))
    return join(parts, "Player")


def character(version):
    player = build_character()
    export(player, CHARACTERS / "Player.fbx")
    # Front, side and back in one picture.
    for index, turn in enumerate((180, 90, 0)):
        copy = player.copy()
        bpy.context.collection.objects.link(copy)
        copy.location = to_blender(((index - 1) * 1.5, 0, 0))
        copy.rotation_euler = (0, 0, math.radians(turn))
    player.hide_render = True
    solid("Ground", "box", [12, 0.1, 8], "#4a5068", (0, -0.1, 0))
    light((-3, 4, -3), "#ffe2b8", 350, 1.5)
    light((3, 3, -2), "#a8c4ff", 180, 1.5)
    camera((0, 1.3, -5), target=(0, 0.6, 0), field_of_view=28)
    render(DESIGN / f"personaje-{version}.png", "#59617d")


def shell(plan):
    """Floor, walls and lights of the room."""
    width, depth = plan["floor"]
    height, thick = plan["wallHeight"], 0.2
    solid("Floor", "box", [width, thick, depth], plan["floorColor"], (0, -thick, 0))
    solid("Wall_Back", "box", [width + 2 * thick, height, thick], plan["wallColor"], (0, 0, (depth + thick) / 2))
    for side in (-1, 1):
        solid("Wall_Side", "box", [thick, height, depth], plan["wallColor"], (side * (width + thick) / 2, 0, 0))
    for source in plan.get("lights", []):
        light(source["position"], source["color"], source["intensity"] * WATTS_PER_INTENSITY)


def place(item):
    """Builds one object of the layout, turned around the middle of its base and in its place."""
    joined = join([solid(item["name"], item["shape"], item["size"], item["color"], texture=item.get("texture", ""))], item["name"])
    joined.rotation_euler = (0, 0, -math.radians(item.get("yaw", 0)))
    joined.location = to_blender(item["position"])


def room(zone, version):
    plan = layouts.load(zone)
    shell(plan)
    for item in plan["objects"]:
        place(item)
    if (CHARACTERS / "player.json").is_file():
        build_character().location = to_blender(plan["spawn"])
    view = plan["camera"]
    camera(view["position"], pitch=view["pitch"], field_of_view=view["fieldOfView"])
    render(DESIGN / f"{zone}-{version}.png", plan["ambient"])


def sample(zone, only, version):
    """The character next to one object, close up and with the light of the room, to approve the finish."""
    plan = layouts.load(zone)
    found = [item for item in plan["objects"] if item["mesh"] == only or (not only and item["kind"] == "prop")]
    if not found:
        sys.exit(f"Not in the layout: {only or 'an object of kind prop'}")
    item = found[0]
    shell(plan)
    place(item)
    x, _, z = item["position"]
    # The widest side also covers an object that is turned. The character stands towards the middle of the room.
    gap = (max(item["size"][0], item["size"][2]) / 2 + 0.6) * (-1 if x > 0 else 1)
    figure = build_character()
    figure.location = to_blender((x + gap, 0, z))
    figure.rotation_euler = (0, 0, math.pi)
    target = (x + gap / 2, 0.6, z)
    camera((target[0], 2.4, z - 4.5), target=target, field_of_view=36)
    render(DESIGN / f"{zone}-acabado-{version}.png", plan["ambient"])


def models(zone, only):
    wanted = {name for name in only.split(",") if name}
    done = set()
    for item in layouts.load(zone)["objects"]:
        name = item["mesh"]
        if name in done or (wanted and name not in wanted):
            continue
        done.add(name)
        export(join([solid(name, item["shape"], item["size"], item["color"], texture=item.get("texture", ""))], name), layouts.ART / zone / f"{name}.fbx")
    if wanted - done:
        sys.exit(f"Not in the layout: {', '.join(sorted(wanted - done))}")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("action", choices=("preview", "character", "sample", "models"))
    parser.add_argument("--zone", default="")
    parser.add_argument("--only", default="")
    parser.add_argument("--version", default="v1")
    args = parser.parse_args(sys.argv[sys.argv.index("--") + 1:])
    bpy.ops.wm.read_factory_settings(use_empty=True)
    if args.action == "character":
        character(args.version)
    elif args.action == "preview":
        room(args.zone, args.version)
    elif args.action == "sample":
        sample(args.zone, args.only, args.version)
    else:
        models(args.zone, args.only)


main()
