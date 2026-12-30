"""Turns a picture, a sound or two colours into numbers, so that a check has evidence. Plain Python, nothing to install.

  python Tools/measure.py image Docs/capturas/Room01-win-start.png              brightness, black and burnt parts
  python Tools/measure.py image Docs/capturas/Room01-win-start.png --area 0,620,1280,100   only that part, in pixels: left, top, width, height
  python Tools/measure.py sound Assets/Game/Audio                               length, level and mistakes of every .wav
  python Tools/measure.py contrast "#ffffff" "#2a2a3a"                          contrast between a text and its background

The numbers do not decide if something is beautiful or sounds good. They only find what is surely wrong.
"""
import argparse
import array
import math
import pathlib
import struct
import sys
import wave
import zlib

BLACK = 5
BURNT = 250
CHANNELS = {0: 1, 2: 3, 4: 2, 6: 4}


def read_png(data):
    """Width, height, channels and rows of an 8 bit PNG without interlacing, which is what Unity and Blender write."""
    if data[:8] != b"\x89PNG\r\n\x1a\n":
        sys.exit("No es una imagen PNG.")
    place, packed, header = 8, b"", None
    while place < len(data):
        length, kind = struct.unpack(">I4s", data[place:place + 8])
        body = data[place + 8:place + 8 + length]
        if kind == b"IHDR":
            header = struct.unpack(">IIBBBBB", body)
        elif kind == b"IDAT":
            packed += body
        place += 12 + length
    width, height, depth, color, _, _, interlaced = header
    if depth != 8 or interlaced or color not in CHANNELS:
        sys.exit("Solo se miden imágenes PNG de 8 bits por canal, sin paleta ni entrelazado.")
    count = CHANNELS[color]
    raw, line, rows, before = zlib.decompress(packed), width * count, [], bytearray(width * count)
    for y in range(height):
        start = y * (line + 1)
        row = bytearray(raw[start + 1:start + 1 + line])
        unfilter(raw[start], row, before, count)
        rows.append(row)
        before = row
    return width, height, count, rows


def unfilter(kind, row, up, step):
    """Undoes in place the filter that PNG applies to each row."""
    if kind == 1:
        for i in range(step, len(row)):
            row[i] = (row[i] + row[i - step]) & 255
    elif kind == 2:
        for i, above in enumerate(up):
            row[i] = (row[i] + above) & 255
    elif kind == 3:
        for i, above in enumerate(up):
            row[i] = (row[i] + ((row[i - step] if i >= step else 0) + above) // 2) & 255
    elif kind == 4:
        for i, above in enumerate(up):
            left, corner = (row[i - step], up[i - step]) if i >= step else (0, 0)
            to_left, to_above, to_corner = abs(above - corner), abs(left - corner), abs(left + above - 2 * corner)
            closest = left if to_left <= to_above and to_left <= to_corner else above if to_above <= to_corner else corner
            row[i] = (row[i] + closest) & 255


def measure_image(data, area=None):
    """Average brightness from 0 to 255, and the percentage that is almost black and almost white."""
    width, height, count, rows = read_png(data)
    left, top, wide, high = area or (0, 0, width, height)
    if left < 0 or top < 0 or wide <= 0 or high <= 0 or left + wide > width or top + high > height:
        sys.exit(f"La zona no cabe en la imagen, que mide {width} x {height}.")
    total = black = burnt = 0
    for row in rows[top:top + high]:
        part = row[left * count:(left + wide) * count]
        light = part[::count] if count < 3 else [(54 * r + 183 * g + 19 * b) >> 8 for r, g, b in zip(part[::count], part[1::count], part[2::count])]
        total += sum(light)
        black += sum(value <= BLACK for value in light)
        burnt += sum(value >= BURNT for value in light)
    pixels = wide * high
    return total / pixels, 100 * black / pixels, 100 * burnt / pixels


def decibels(value):
    return 20 * math.log10(value) if value > 0 else -120.0


def measure_sound(path):
    """Seconds, peak and average level in dB below the maximum, clipped samples, and the jump from the end to the start."""
    with wave.open(str(path), "rb") as file:
        if file.getsampwidth() != 2:
            sys.exit(f"{path.name}: solo se miden archivos .wav de 16 bits.")
        seconds, channels = file.getnframes() / file.getframerate(), file.getnchannels()
        samples = array.array("h", file.readframes(file.getnframes()))
    if not samples:
        sys.exit(f"{path.name}: está vacío.")
    peak = max(max(samples), -min(samples)) / 32768
    level = math.sqrt(sum(value * value for value in samples) / len(samples)) / 32768
    clipped = sum(abs(value) >= 32767 for value in samples)
    return seconds, decibels(peak), decibels(level), clipped, abs(samples[0] - samples[-channels]) / 32768


def contrast(first, second):
    """The contrast of WCAG 2: from 1, the same colour, to 21, black on white."""
    def light(color):
        values = [int(color.lstrip("#")[i:i + 2], 16) / 255 for i in (0, 2, 4)]
        red, green, blue = (v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4 for v in values)
        return 0.2126 * red + 0.7152 * green + 0.0722 * blue
    low, high = sorted((light(first), light(second)))
    return (high + 0.05) / (low + 0.05)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    kinds = parser.add_subparsers(dest="kind", required=True)
    image = kinds.add_parser("image")
    image.add_argument("path", type=pathlib.Path)
    image.add_argument("--area", type=lambda text: [int(part) for part in text.split(",")])
    kinds.add_parser("sound").add_argument("path", type=pathlib.Path)
    colors = kinds.add_parser("contrast")
    colors.add_argument("text")
    colors.add_argument("background")
    args = parser.parse_args()
    if args.kind == "contrast":
        print(f"Contraste {contrast(args.text, args.background):.1f} a 1")
        return
    if not args.path.exists():
        sys.exit(f"No existe: {args.path}")
    if args.kind == "image":
        average, black, burnt = measure_image(args.path.read_bytes(), args.area)
        print(f"{args.path.name}: brillo medio {average:.0f} de 255, casi negro {black:.1f} %, quemado {burnt:.1f} %")
        return
    files = sorted(args.path.glob("*.wav")) if args.path.is_dir() else [args.path]
    if not files:
        sys.exit("No hay archivos .wav.")
    for path in files:
        seconds, peak, level, clipped, jump = measure_sound(path)
        print(f"{path.name}: {seconds:.2f} s, pico {peak:.1f} dB, nivel medio {level:.1f} dB, muestras cortadas {clipped}, salto al repetir {100 * jump:.1f} %")


if __name__ == "__main__":
    main()
