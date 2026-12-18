"""Check session evidence against a local game checkout. No third-party modules."""
import json
import re
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parent


def require(ok, message):
    if not ok:
        raise ValueError(message)


def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT, text=True).strip()


def verify(report, card, current=False):
    require(report["card"] == card, "Wrong card")
    base, result = report["base"], report["result"]
    for sha in (base, result):
        require(re.fullmatch("[a-f0-9]{40}", sha), "Full commit SHA required")
    require(base != result, "No new commit")
    require(git("merge-base", base, result) == base, "Wrong baseline")
    if current:
        require(git("rev-parse", "HEAD") == result, "Test the latest gameplay commit")
        require(not git("status", "--porcelain", "--", "godot"), "Uncommitted game files")
    else:
        require(git("merge-base", result, "HEAD") == result, "Result outside history")
    changes = git("diff", "--relative", "--name-only", "--diff-filter=AM",
                  base, result, "--", "godot").splitlines()
    require(any(Path(p).suffix.lower() in {
        ".gd", ".tscn", ".tres", ".gdshader", ".png", ".webp", ".svg",
        ".ogg", ".wav", ".json", ".res", ".atlastex", ".godot", ".csv"
    } and not {"tests", "test", "lab", "docs"}.intersection(Path(p).parts)
        for p in changes), "No gameplay source or asset delta")
    for field in ("before", "after", "steps", "engine", "entry", "test", "regression"):
        require(isinstance(report[field], str) and report[field].strip(), field)
    require(report["before"].strip() != report["after"].strip(), "Identical outcome")
    require(report["kind"] in ("gameplay", "visual", "unblock"), "Invalid outcome type")
    features = report["effects"]
    require(isinstance(features, list) and all(isinstance(x, str) and x.strip() for x in features),
            "Describe visible effects")
    require(len({x.strip().casefold() for x in features}) >= (2 if report["kind"] == "visual" else 1),
            "Insufficient observable effects")
    for flag in ("main_scene", "runtime_pass", "regression_pass", "reviewed"):
        require(report[flag] is True, flag)
    def media(name):
        p = (ROOT / name).resolve()
        require(p.is_relative_to(ROOT / "runtime") and p.is_file(), "Missing runtime proof")
        require(p.suffix.lower() in (".png", ".jpg", ".jpeg", ".webp", ".mp4", ".webm"),
                "Expected in-game image or video")
        require(p.stat().st_size > 0, "Empty media")
        return git("hash-object", str(p))
    old, new = media(report["old_media"]), media(report["new_media"])
    require(old != new, "Reused media")
    previous = git("ls-tree", "-r", base, "--", "runtime").splitlines()
    require(all(row.split()[2] != new for row in previous), "After media already in baseline")
    return result


def receipt(card):
    paths = card["evidence"]
    require(isinstance(paths, list) and paths, "Missing evidence")
    path = (ROOT / paths[-1]).resolve()
    require(path.is_relative_to(ROOT / "runtime") and path.suffix == ".json", "Missing report")
    data = json.loads(path.read_text(encoding="utf8"))
    require(data.get("card_acceptance") == card["accept"], "Full card acceptance pending")
    verify(data, card["id"])
