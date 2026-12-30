"""Draws the small grey patterns that give a surface its texture. Plain Python: it needs neither Blender nor Unity.

Each pattern repeats without a seam, covers one square metre and is multiplied by the colour of the object, so one image
serves every colour. To add one, write a function that returns a value from 0 to 1 and list it in PATTERNS.
"""
import math
import random
import struct
import zlib

SIZE = 256


def noise(cells_x, cells_y, seed):
    """Soft random values that repeat after one image."""
    source = random.Random(seed)
    grid = [[source.random() for _ in range(cells_x)] for _ in range(cells_y)]

    def value(u, v):
        x, y = u * cells_x, v * cells_y
        left, top = int(x), int(y)
        fx, fy = (0.5 - 0.5 * math.cos(math.pi * part) for part in (x - left, y - top))
        row, below = grid[top % cells_y], grid[(top + 1) % cells_y]
        upper = row[left % cells_x] * (1 - fx) + row[(left + 1) % cells_x] * fx
        lower = below[left % cells_x] * (1 - fx) + below[(left + 1) % cells_x] * fx
        return upper * (1 - fy) + lower * fy
    return value


def wood():
    """Four boards per metre, with the grain along them."""
    grain, board = noise(4, 64, 1), random.Random(2)
    tones = [board.uniform(0.8, 1.0) for _ in range(4)]

    def value(u, v):
        place = v * 4
        edge = min(place % 1, 1 - place % 1)
        return tones[int(place) % 4] * (0.72 + 0.28 * grain(u, v)) * (0.55 if edge < 0.03 else 1)
    return value


def cloth():
    """Threads that cross."""
    wear = noise(6, 6, 3)
    return lambda u, v: 0.84 + 0.08 * math.sin(u * 2 * math.pi * 32) * math.sin(v * 2 * math.pi * 32) + 0.08 * wear(u, v)


def stone():
    """Large soft stains with small ones on top."""
    large, small = noise(5, 5, 4), noise(24, 24, 5)
    return lambda u, v: 0.66 + 0.22 * large(u, v) + 0.12 * small(u, v)


PATTERNS = {"wood": wood, "cloth": cloth, "stone": stone}


def png(name):
    """The bytes of a grey PNG image."""
    value = PATTERNS[name]()
    rows = b"".join(b"\0" + bytes(max(0, min(255, round(255 * value(x / SIZE, y / SIZE)))) for x in range(SIZE)) for y in range(SIZE))

    def chunk(kind, data):
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))
    header = struct.pack(">IIBBBBB", SIZE, SIZE, 8, 0, 0, 0, 0)
    return b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header) + chunk(b"IDAT", zlib.compress(rows, 9)) + chunk(b"IEND", b"")


def write(name, folder):
    """Writes T_<name>.png and returns its path."""
    path = folder / f"T_{name}.png"
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(png(name))
    return path
