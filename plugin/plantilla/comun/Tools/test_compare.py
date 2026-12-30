"""Tests for compare.py: python Tools/test_compare.py"""
import pathlib
import unittest

import compare


class CompareTests(unittest.TestCase):
    def test_pairs_are_shown_side_by_side_with_safe_names(self):
        root = pathlib.Path(__file__).resolve().parent
        text = compare.page([root / "mi niña #1 & <a>.png", root / "b.png", root / "c.png", root / "d.png"], root / "Logs")
        self.assertEqual(2, text.count('class="pair"'))
        self.assertIn('src="../mi%20ni%C3%B1a%20%231%20%26%20%3Ca%3E.png"', text)
        self.assertIn("mi niña #1 &amp; &lt;a&gt;.png", text)
        self.assertNotIn("<a>", text)


if __name__ == "__main__":
    unittest.main()
