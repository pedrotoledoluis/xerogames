"""Tests for layout.py: python Tools/blender/test_layout.py"""
import copy
import unittest

import layout
import textures


KINDS = {"prop": {"solid": True}, "exit": {"solid": True, "min": 1, "max": 1, "reach": 1.2}, "coin": {"min": 1, "reach": 0.7}, "guard": {"vectors": ["patrol"]}}


class LayoutTests(unittest.TestCase):
    def setUp(self):
        self.plan = copy.deepcopy({
            "zone": "Test", "floor": [6, 6], "floorColor": "#111111", "wallColor": "#222222", "ambient": "#333333",
            "spawn": [-2, 0, -2], "camera": {"position": [0, 5, -5], "pitch": 45, "fieldOfView": 40},
            "objects": [
                {"name": "Coin", "kind": "coin", "mesh": "Coin", "shape": "sphere", "position": [2, 0, 0], "size": [0.3, 0.3, 0.3], "color": "#ffffff"},
                {"name": "Exit", "kind": "exit", "mesh": "Exit", "shape": "box", "position": [0, 0, 2.9], "size": [1, 2, 0.2], "color": "#ffffff"}]})

    def wall(self, **changes):
        return {"name": "Wall", "kind": "prop", "mesh": "Wall", "shape": "box", "position": [0, 0, 0], "yaw": 0, "size": [0.4, 2, 6], "color": "#ffffff", **changes}

    def check(self, folder):
        return layout.check(self.plan, folder, KINDS)

    def test_a_good_layout_has_no_problems(self):
        self.assertEqual([], self.check("Test"))

    def test_a_wall_across_the_room_is_reported(self):
        self.plan["objects"].append(self.wall())
        self.assertIn("Coin: the player cannot get there", self.check("Test"))

    def test_the_turn_of_an_object_counts(self):
        self.plan["objects"].append(self.wall(size=[0.4, 2, 4.4], position=[0, 0, -1]))
        self.assertEqual([], self.check("Test"))
        self.plan["objects"][-1].update(position=[0, 0, 1], yaw=90, size=[0.4, 2, 6])
        self.assertIn("Exit: the player cannot get there", self.check("Test"))

    def test_mistakes_are_named(self):
        self.plan["objects"][0].update(color="yellow", texture="gold")
        self.plan["objects"].append(self.wall(mesh="Coin", kind="tree"))
        text = " ".join(self.check("Other"))
        for part in ("zone must be 'Other'", "Coin: color", "Coin: texture", "Wall: kind", "two sizes"):
            self.assertIn(part, text)

    def test_the_rules_of_each_kind_are_checked(self):
        self.plan["objects"][0].update(kind="guard")
        text = " ".join(self.check("Test"))
        self.assertIn("Coin: a guard needs patrol", text)
        self.assertIn("at least 1 of kind coin", text)
        self.plan["objects"].append({**self.plan["objects"][1], "name": "Exit_2"})
        self.assertIn("at most 1 of kind exit", " ".join(self.check("Test")))

    def test_the_patterns_repeat_without_a_seam(self):
        for name, make in textures.PATTERNS.items():
            value = make()
            for step in range(16):
                self.assertAlmostEqual(value(0.999999, step / 16), value(0, step / 16), 3, name)
            self.assertTrue(textures.png(name).startswith(b"\x89PNG"))

    def test_the_layouts_of_the_game_are_fine(self):
        for zone in layout.zones():
            self.assertEqual([], layout.check(layout.load(zone), zone), zone)


if __name__ == "__main__":
    unittest.main()
