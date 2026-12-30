"""Reads and checks Assets/Art/<zone>/layout.json. Plain Python: it needs neither Blender nor Unity."""
import json
import math
import pathlib
import re
from collections import deque

import textures

PROJECT = pathlib.Path(__file__).resolve().parents[2]
ART = PROJECT / "Assets" / "Art"
KINDS = PROJECT / "Assets" / "Game" / "Kinds"
SHAPES = ("box", "cylinder", "sphere")
CELL = 0.25
BODY_RADIUS = 0.35


def load(zone):
    return json.loads((ART / zone / "layout.json").read_text(encoding="utf-8"))


def read_kinds():
    """The kinds of object of this game by name: common.json first, then those of its type. Unity reads the same files."""
    found = {}
    for path in sorted(KINDS.glob("*.json"), key=lambda path: (path.name != "common.json", path.name)):
        found.update((kind["kind"], kind) for kind in json.loads(path.read_text(encoding="utf-8"))["kinds"])
    return found


def zones():
    return sorted(path.parent.name for path in ART.glob("*/layout.json"))


def is_vector(value, count=3):
    return isinstance(value, list) and len(value) == count and all(
        isinstance(v, (int, float)) and not isinstance(v, bool) for v in value)


def is_color(value):
    return isinstance(value, str) and re.fullmatch(r"#[0-9a-fA-F]{6}", value) is not None


def is_blocked(layout, kinds, x, z):
    """True when the body of the player does not fit at this point."""
    width, depth = layout["floor"]
    if abs(x) > width / 2 - BODY_RADIUS or abs(z) > depth / 2 - BODY_RADIUS:
        return True
    for item in layout["objects"]:
        if not kinds[item["kind"]].get("solid"):
            continue
        angle = math.radians(item.get("yaw", 0))
        dx, dz = x - item["position"][0], z - item["position"][2]
        # Unity turns clockwise seen from above.
        local_x = dx * math.cos(angle) - dz * math.sin(angle)
        local_z = dx * math.sin(angle) + dz * math.cos(angle)
        gap_x = max(0, abs(local_x) - item["size"][0] / 2)
        gap_z = max(0, abs(local_z) - item["size"][2] / 2)
        if math.hypot(gap_x, gap_z) < BODY_RADIUS:
            return True
    return False


def reachable(layout, kinds):
    """Every point of a fine grid that the player can walk to from the start."""
    start = (round(layout["spawn"][0] / CELL), round(layout["spawn"][2] / CELL))
    if is_blocked(layout, kinds, start[0] * CELL, start[1] * CELL):
        return set()
    seen, queue = {start}, deque([start])
    while queue:
        x, z = queue.popleft()
        for cell in ((x + 1, z), (x - 1, z), (x, z + 1), (x, z - 1)):
            if cell not in seen and not is_blocked(layout, kinds, cell[0] * CELL, cell[1] * CELL):
                seen.add(cell)
                queue.append(cell)
    return {(x * CELL, z * CELL) for x, z in seen}


def check(layout, folder, kinds=None):
    """Returns the list of problems, empty when the layout is fine."""
    kinds = kinds or read_kinds()
    problems = []
    if layout.get("zone") != folder:
        problems.append(f"zone must be '{folder}', the name of its folder")
    if not is_vector(layout.get("floor"), 2) or min(layout["floor"]) <= 1:
        return problems + ["floor needs two numbers larger than 1: width and depth"]
    if not is_vector(layout.get("spawn")):
        return problems + ["spawn needs three numbers"]
    for key in ("floorColor", "wallColor", "ambient"):
        if not is_color(layout.get(key)):
            problems.append(f"{key} must look like #aabbcc")
    camera = layout.get("camera") or {}
    if not is_vector(camera.get("position")) or not all(isinstance(camera.get(k), (int, float)) for k in ("pitch", "fieldOfView")):
        problems.append("camera needs position, pitch and fieldOfView")

    objects = layout.get("objects") or []
    names, meshes = set(), {}
    broken = False
    for item in objects:
        name = item.get("name", "?")
        if name in names:
            problems.append(f"{name}: the name is repeated")
        names.add(name)
        if item.get("kind") not in kinds:
            problems.append(f"{name}: kind must be one of {', '.join(kinds)}")
            broken = True
        if item.get("shape") not in SHAPES:
            problems.append(f"{name}: shape must be one of {', '.join(SHAPES)}")
        if not item.get("mesh") or not re.fullmatch(r"\w+", item["mesh"]):
            problems.append(f"{name}: mesh must be a plain name")
        if not is_color(item.get("color")):
            problems.append(f"{name}: color must look like #aabbcc")
        if item.get("texture", "") not in ("", *textures.PATTERNS):
            problems.append(f"{name}: texture must be one of {', '.join(textures.PATTERNS)}")
        if not is_vector(item.get("position")) or not is_vector(item.get("size")) or min(item["size"]) <= 0:
            problems.append(f"{name}: position and size need three numbers, and size must be positive")
            broken = True
            continue
        for field in kinds.get(item.get("kind"), {}).get("vectors", []):
            if not is_vector(item.get(field)):
                problems.append(f"{name}: a {item['kind']} needs {field}, with three numbers")
        # One model is shared by every object that names it, so the size has to match.
        shared = meshes.setdefault(item.get("mesh"), item["size"])
        if shared != item["size"]:
            problems.append(f"{name}: mesh {item['mesh']} is used with two sizes; give one of them another mesh name")
    for light in layout.get("lights") or []:
        if not is_vector(light.get("position")) or not is_color(light.get("color")) or not all(
                isinstance(light.get(k), (int, float)) for k in ("intensity", "range")):
            problems.append(f"light {light.get('name', '?')}: it needs position, color, intensity and range")

    used = [item.get("kind") for item in objects]
    for name, kind in kinds.items():
        if used.count(name) < kind.get("min", 0):
            problems.append(f"there must be at least {kind['min']} of kind {name}")
        if kind.get("max") and used.count(name) > kind["max"]:
            problems.append(f"there must be at most {kind['max']} of kind {name}")
    if broken:
        return problems

    points = reachable(layout, kinds)
    if not points:
        return problems + ["the player starts inside an object or outside the floor"]
    for item in objects:
        reach = kinds[item["kind"]].get("reach")
        if reach and not any(math.hypot(x - item["position"][0], z - item["position"][2]) < reach for x, z in points):
            problems.append(f"{item['name']}: the player cannot get there")
    return problems
