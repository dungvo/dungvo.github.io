#!/usr/bin/env python3
"""Integration checks for the local pack installer; no network or app build."""
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]
SCRIPT = ROOT / "my-brain/engineering/sync-agent-skills.py"


class SyncTests(unittest.TestCase):
    def invoke(self, *args, expected=0, script=SCRIPT):
        result = subprocess.run([sys.executable, str(script), *map(str, args)],
                                text=True, capture_output=True, check=False)
        self.assertEqual(result.returncode, expected, result.stdout + result.stderr)
        return result

    def repo(self, base, name):
        target = Path(base) / name
        target.mkdir()
        subprocess.run(["git", "init", "-q", str(target)], check=True)
        return target

    def test_verify_source(self):
        self.assertIn("Verified", self.invoke("--verify-source").stdout)

    def test_profiles_dry_run_install_repeat(self):
        with tempfile.TemporaryDirectory() as temp:
            expected_counts = {"core": 23, "data": 24, "game": 26, "all": 27}
            for profile, count in expected_counts.items():
                with self.subTest(profile=profile):
                    target = self.repo(temp, profile)
                    rules = target / "AGENTS.md"
                    rules.write_text("existing", encoding="utf-8")
                    self.invoke("--target", target, "--profile", profile)
                    self.assertFalse((target / ".agents").exists())
                    self.invoke("--target", target, "--profile", profile, "--apply")
                    lock = json.loads((target / ".agents/agent-skills.lock.json").read_text())
                    self.assertEqual(len(lock["files"]), count)
                    self.assertTrue(all((target / x["path"]).is_file() for x in lock["files"]))
                    self.assertEqual(rules.read_text(), "existing")
                    self.assertIn("0 new", self.invoke("--target", target, "--profile",
                                                       profile, "--apply").stdout)

    def test_conflict_no_partial_write(self):
        with tempfile.TemporaryDirectory() as temp:
            target = self.repo(temp, "conflict")
            path = target / ".agents/skills/test-driven-development/SKILL.md"
            path.parent.mkdir(parents=True)
            path.write_text("local skill")
            result = self.invoke("--target", target, "--apply", expected=1)
            self.assertIn("Conflicting files", result.stderr)
            self.assertEqual(path.read_text(), "local skill")
            self.assertFalse((target / ".agents/agent-skills.lock.json").exists())
            self.assertEqual(list((target / ".agents").rglob("SKILL.md")), [path])

    def test_tampered_source_rejected_without_mutating_canonical(self):
        with tempfile.TemporaryDirectory() as temp:
            copy = Path(temp)
            shutil.copytree(ROOT / ".agents", copy / ".agents")
            script = copy / "my-brain/engineering/sync-agent-skills.py"
            script.parent.mkdir(parents=True)
            shutil.copy2(SCRIPT, script)
            skill = copy / ".agents/skills/test-driven-development/SKILL.md"
            skill.write_bytes(skill.read_bytes() + b"\ntampered")
            result = self.invoke("--verify-source", expected=1, script=script)
            self.assertIn("hash mismatch", result.stderr)

    @unittest.skipUnless(hasattr(Path, "symlink_to"), "symlinks unavailable")
    def test_symlink_destination_rejected(self):
        with tempfile.TemporaryDirectory() as temp:
            target = self.repo(temp, "symlink")
            outside = Path(temp) / "outside"
            outside.mkdir()
            try:
                (target / ".agents").symlink_to(outside, target_is_directory=True)
            except OSError as exc:
                self.skipTest(f"symlink not permitted: {exc}")
            result = self.invoke("--target", target, "--apply", expected=1)
            self.assertIn("Symlinks not allowed", result.stderr)
            self.assertEqual(list(outside.iterdir()), [])


if __name__ == "__main__":
    unittest.main()
