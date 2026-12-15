import unittest
from scripts.version import choose


class Versions(unittest.TestCase):
    def test_first(self):
        self.assertEqual(choose("0.3.0", ["v0.3.0-beta.1"], []), "0.3.0")

    def test_patch(self):
        self.assertEqual(choose("0.3.0", ["v0.3.9", "v0.3.10"], []), "0.3.11")

    def test_repeat(self):
        self.assertEqual(choose("0.3.0", ["v0.3.1"], ["v0.3.1"]), "0.3.1")

    def test_new_series(self):
        self.assertEqual(choose("0.4.0", ["v0.3.9"], []), "0.4.0")
