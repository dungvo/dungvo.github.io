import json
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path


class SessionTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        shutil.copy(Path(__file__).with_name("session.py"), self.root)
        folder = self.root / "001-demo"
        folder.mkdir()
        for file in ("spec.md", "plan.md"):
            (folder / file).write_text("demo")
        data = dict(version=1, feature="001-demo", map="M1", branch="test", pr=1,
                    current="T001", source="a"*40, next="start", verified="test",
                    blockers="none", journal=[], tasks=[
                        dict(id=k, title=k, status="ready") for k in ("T001", "T002")])
        self.state = self.root / "state.json"
        self.state.write_text(json.dumps(data))
        self.cli("sync")

    def cli(self, *args, ok=True):
        proc = subprocess.run([sys.executable, "session.py", *args], cwd=self.root,
                              text=True, capture_output=True)
        self.assertEqual(proc.returncode == 0, ok, proc.stderr)
        return proc.stdout

    def test_flow(self):
        self.cli("plan", "--task", "T001", "--idea", "idea", "--plan", "work", "--accept", "pass")
        self.assertIn("doing", self.cli("status"))
        self.cli("handoff", "--task", "T001", "--status", "done", "--source", "b"*40,
                 "--evidence", "test pass", "--blockers", "none", "--next-task", "T002", "--action", "go")
        self.assertIn("T002", self.cli("check"))
        self.assertIn("[x] T001", (self.root/"001-demo/tasks.md").read_text())

    def test_stale(self):
        current = self.root / "CURRENT.md"
        current.write_text("old")
        self.cli("check", ok=False)
        self.cli("sync")
        self.cli("check")

    def test_guards(self):
        initial = self.state.read_bytes()
        self.cli("plan", "--task", "T002", "--idea", "x", "--plan", "y", "--accept", "z", ok=False)
        self.cli("handoff", "--task", "T001", "--status", "done", "--evidence", "x",
                 "--blockers", "none", "--next-task", "T002", "--action", "go", ok=False)
        self.assertEqual(self.state.read_bytes(), initial)


if __name__ == "__main__":
    unittest.main()
