"""Tests for measure.py: python Tools/test_measure.py"""
import pathlib
import random
import struct
import tempfile
import unittest
import wave
import zlib

import measure


def png(rows, filters, channels=3):
    """Writes a picture with a chosen filter in each row, as a real encoder does."""
    packed, before = b"", bytes(len(rows[0]))
    for row, kind in zip(rows, filters):
        out = bytearray()
        for i, value in enumerate(row):
            left, corner = (row[i - channels], before[i - channels]) if i >= channels else (0, 0)
            above = before[i]
            guess = left + above - corner
            paeth = min((left, above, corner), key=lambda option: abs(guess - option))
            out.append((value - (0, left, above, (left + above) // 2, paeth)[kind]) & 255)
        packed += bytes([kind]) + out
        before = row

    def chunk(kind, data):
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))
    header = struct.pack(">IIBBBBB", len(rows[0]) // channels, len(rows), 8, {3: 2, 4: 6}[channels], 0, 0, 0)
    return b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header) + chunk(b"IDAT", zlib.compress(packed)) + chunk(b"IEND", b"")


class MeasureTests(unittest.TestCase):
    def test_every_png_filter_is_read(self):
        source = random.Random(1)
        for channels in (3, 4):
            rows = [bytes(source.randrange(256) for _ in range(7 * channels)) for _ in range(5)]
            self.assertEqual(rows, [bytes(row) for row in measure.read_png(png(rows, range(5), channels))[3]])

    def test_black_and_burnt_parts(self):
        rows = [bytes([0] * 6 + [255] * 6)] * 2
        average, black, burnt = measure.measure_image(png(rows, (0, 2)))
        self.assertEqual((50, 50), (black, burnt))
        self.assertAlmostEqual(127.5, average, 0)
        self.assertEqual(100, measure.measure_image(png(rows, (0, 2)), (2, 0, 2, 2))[2])
        with self.assertRaises(SystemExit):
            measure.measure_image(png(rows, (0, 2)), (3, 0, 2, 2))

    def test_sound_levels(self):
        with tempfile.TemporaryDirectory() as folder:
            path = pathlib.Path(folder) / "a.wav"
            with wave.open(str(path), "wb") as file:
                file.setnchannels(1)
                file.setsampwidth(2)
                file.setframerate(1000)
                file.writeframes(struct.pack("<1000h", *([16384, -16384] * 499 + [32767, 0])))
            seconds, peak, level, clipped, jump = measure.measure_sound(path)
        self.assertEqual((1, 1), (seconds, clipped))
        self.assertAlmostEqual(0, peak, 2)
        self.assertAlmostEqual(-6, level, 1)
        self.assertAlmostEqual(0.5, jump, 2)

    def test_contrast(self):
        self.assertAlmostEqual(21, measure.contrast("#ffffff", "#000000"), 1)
        self.assertAlmostEqual(4.5, measure.contrast("#767676", "#ffffff"), 1)


if __name__ == "__main__":
    unittest.main()
