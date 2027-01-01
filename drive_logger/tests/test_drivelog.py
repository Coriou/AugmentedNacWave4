"""python3 -m unittest discover tests"""
import importlib.machinery
import importlib.util
import sys
import tempfile
import unittest
from pathlib import Path

sys.dont_write_bytecode = True
loader = importlib.machinery.SourceFileLoader("drivelog", str(Path(__file__).resolve().parent.parent / "drivelog"))
drivelog = importlib.util.module_from_spec(importlib.util.spec_from_loader("drivelog", loader))
loader.exec_module(drivelog)


class Reading(unittest.TestCase):
    def read(self, *texts):
        with tempfile.TemporaryDirectory() as d:
            paths = []
            for i, t in enumerate(texts):
                paths.append(Path(d) / f"{i}.log")
                paths[-1].write_text(t)
            return drivelog.read_drive(paths)

    def test_last_clock_wins_across_files(self):
        rows, _ = self.read("# clock 1000 5000\n1000 368 0000\n", "# clock 2000 902000\n2000 368 0064\n")
        self.assertEqual(rows, [(901.0, 368, "0000"), (902.0, 368, "0064")])

    def test_cut_last_line_is_dropped(self):
        rows, _ = self.read("# clock 0 0\n1000 368 0000\n2000 368 09")
        self.assertEqual(rows, [(1.0, 368, "0000")])

    def test_episode_after_reverse(self):
        rows, notes = self.read("# clock 0 0\n0 378 07\n0 406 01\n0 368 0000\n5000 406 00\n6000 368 01f4\n7000 378 02\n"
                                "9000 368 0000\n12000 378 07\n")
        (start, length, top, stopped, reverse, camera), = drivelog.episodes(rows, notes)
        self.assertEqual((start, length, top, stopped, reverse, camera), (7.0, 5.0, 5.0, 3.0, True, False))

    def test_fast_ends_an_episode_and_forgets_the_old_state(self):
        rows, notes = self.read("# clock 0 0\n0 368 0064\n1000 378 02\n# fast 3000\n# slow 9000\n9000 368 0064\n9000 378 07\n")
        self.assertEqual([e[:2] for e in drivelog.episodes(rows, notes)], [[1.0, 2.0]])


if __name__ == "__main__":
    unittest.main()
