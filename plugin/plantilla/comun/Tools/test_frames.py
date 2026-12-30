"""Tests for frames.py: python Tools/test_frames.py. They make a small video and are skipped without ffmpeg."""
import contextlib
import io
import pathlib
import shutil
import subprocess
import sys
import tempfile
import unittest
from unittest import mock

import frames


@unittest.skipUnless(shutil.which("ffmpeg"), "ffmpeg is not installed")
class FramesTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.root = pathlib.Path(temporary.name).resolve()
        self.video = self.root / "mi niño 1.mp4"
        subprocess.run(["ffmpeg", "-loglevel", "error", "-f", "lavfi", "-i", "testsrc=size=320x180:rate=10:duration=4", str(self.video)], check=True)

    def run_tool(self, *arguments):
        output = io.StringIO()
        with mock.patch.multiple(frames, PROJECT=self.root, FRAMES=self.root / "out"), mock.patch.object(sys, "argv", ["frames.py", str(self.video), *arguments]), contextlib.redirect_stdout(output):
            frames.main()
        return output.getvalue(), sorted(path.name for path in (self.root / "out" / "mi-niño-1").iterdir())

    def test_overview_and_moment(self):
        text, names = self.run_tool()
        self.assertIn("4.0 segundos", text)
        self.assertIn("vista-hoja.png", names)
        self.assertAlmostEqual(24, len(names) - 1, delta=1)
        self.assertEqual(names, self.run_tool()[1], "A second run replaces the first one.")
        _, names = self.run_tool("--at", "1.5", "--seconds", "1")
        self.assertAlmostEqual(8, len([name for name in names if name.startswith("momento-0001_5-")]) - 1, delta=1)

    def test_a_moment_after_the_end_is_refused(self):
        with self.assertRaises(SystemExit):
            self.run_tool("--at", "9")


if __name__ == "__main__":
    unittest.main()
