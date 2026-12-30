"""Creates the sounds of the game from scratch. Plain Python, nothing to install.

  python Tools/audio/synthesize.py

Writes Assets/Game/Audio/*.wav (one channel, 16 bits). Change a recipe below and run it again.
"""
import math
import pathlib
import random
import struct
import wave

RATE = 32000
OUT = pathlib.Path(__file__).resolve().parents[2] / "Assets" / "Game" / "Audio"


def tone(start, end, seconds, fade=6.0, shape="sine"):
    """A note that slides from one frequency to another and fades out."""
    samples, phase = [], 0.0
    count = int(RATE * seconds)
    for i in range(count):
        t = i / RATE
        phase += 2 * math.pi * start * (end / start) ** (i / count) / RATE
        value = math.sin(phase)
        if shape == "soft square":
            value = math.tanh(3 * value)
        samples.append(value * min(1, t / 0.005) * math.exp(-t * fade))
    return samples


def mix(*parts):
    """Each part is (samples, volume, start in seconds)."""
    total = [0.0] * max(int(at * RATE) + len(samples) for samples, _, at in parts)
    for samples, volume, at in parts:
        first = int(at * RATE)
        for i, value in enumerate(samples):
            total[first + i] += value * volume
    return total


def ambience(seconds=8.0):
    """A soft drone. Every part repeats a whole number of times, so the loop has no click."""
    count = int(RATE * seconds)
    source = random.Random(7)
    waves = [(round(f * seconds) / seconds, 1 / (i + 1), source.random() * 6.28) for i, f in enumerate((55, 82.5, 110, 165))]
    waves += [(round(source.uniform(180, 700) * seconds) / seconds, 0.02, source.random() * 6.28) for _ in range(24)]
    swell = 2 / seconds
    return [sum(math.sin(2 * math.pi * f * i / RATE + p) * v for f, v, p in waves) * (0.75 + 0.25 * math.sin(2 * math.pi * swell * i / RATE))
            for i in range(count)]


def save(name, samples, peak, loop=False):
    if not loop:
        tail = min(len(samples), int(RATE * 0.01))
        for i in range(tail):
            samples[-1 - i] *= i / tail
    top = max(abs(value) for value in samples)
    data = struct.pack(f"<{len(samples)}h", *(int(value / top * peak * 32767) for value in samples))
    with wave.open(str(OUT / f"{name}.wav"), "wb") as file:
        file.setnchannels(1)
        file.setsampwidth(2)
        file.setframerate(RATE)
        file.writeframes(data)
    print(f"WROTE {name}.wav, {len(samples) / RATE:.2f} s")


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    save("pickup", mix((tone(660, 660, 0.25, 12), 1, 0), (tone(990, 990, 0.4, 9), 0.9, 0.08)), 0.7)
    save("hit", mix((tone(180, 60, 0.35, 9, "soft square"), 1, 0), (tone(420, 120, 0.15, 20), 0.5, 0)), 0.8)
    save("win", mix(*[(tone(f, f, 0.7, 5), 0.8, i * 0.13) for i, f in enumerate((523, 659, 784, 1047))]), 0.75)
    save("lose", mix(*[(tone(f, f * 0.94, 0.7, 5), 0.8, i * 0.22) for i, f in enumerate((392, 330, 262))]), 0.7)
    save("ambience", ambience(), 0.5, loop=True)


if __name__ == "__main__":
    main()
