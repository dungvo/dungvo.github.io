"""Read the production board and optionally stage a clean Godot Web build."""
from session_gate import receipt, verify
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parent


def choose(cards):
    ids, done, active, ready = set(), set(), [], []
    for card in cards:
        key, state = card["id"], card["status"]
        # Dependencies must come first, which also rules out cycles.
        if key in ids or not set(card["needs"]) <= ids:
            raise ValueError(f"{key}: duplicate or invalid dependency order")
        ids.add(key)
        eligible = set(card["needs"]) <= done
        if state in ("doing", "done") and not eligible:
            raise ValueError(f"{key}: incomplete dependency")
        if state in ("doing", "blocked") and not card["next"].strip():
            raise ValueError(f"{key}: missing next action")
        if state == "done":
            proof = card["evidence"]
            if not isinstance(proof, list) or not any(p.strip() for p in proof):
                raise ValueError(f"{key}: missing evidence")
            receipt(card)
            done.add(key)
        elif state == "doing":
            active.append(card)
        elif state == "ready":
            if eligible:
                ready.append(card)
        elif state != "blocked":
            raise ValueError(f"{key}: invalid state")
    if len(active) > 1:
        raise ValueError("Finish or block the active card first")
    if active or ready:
        return (active or ready)[0]
    return "complete" if ids and done == ids else "blocked"


def build():
    engine = os.environ.get("GODOT", "godot")
    version = subprocess.check_output([engine, "--version"], text=True).strip()
    if version.split(".")[:4] != ["4", "4", "1", "stable"]:
        raise SystemExit(f"Need Godot 4.4.1 stable, found {version}")
    stage = Path(tempfile.mkdtemp(prefix="aos-web-"))
    print(stage, flush=True)
    project = shutil.copytree(ROOT / "godot", stage / "godot",
                              ignore=shutil.ignore_patterns(".godot", ".git"))
    web = stage / "web"
    web.mkdir()
    for args in (["--import"], ["--export-release", "Web", str(web / "index.html")]):
        subprocess.run([engine, "--headless", "--path", str(project), *args],
                       check=True, timeout=600)
    for ext in ("html", "js", "pck", "wasm"):
        if not (web / f"index.{ext}").stat().st_size:
            raise SystemExit(f"Empty {ext}")
    print(f"Staged only. Test with python3 -m http.server --bind 127.0.0.1 -d {web}")


if __name__ == "__main__":
    cards = json.loads((ROOT / "production.json").read_text(encoding="utf8"))
    if len(sys.argv) == 3 and sys.argv[1] == "--check":
        active = choose(cards)
        if not isinstance(active, dict):
            raise SystemExit("No eligible card")
        data = json.loads(Path(sys.argv[2]).read_text(encoding="utf8"))
        print("Evidence checks passed:", verify(data, active["id"], current=True))
        raise SystemExit(0)
    print(json.dumps(choose(cards),
                     ensure_ascii=False, indent=2), flush=True)
    if sys.argv[1:] == ["--build"]:
        build()
    elif sys.argv[1:]:
        raise SystemExit("Usage: python3 production.py [--build | --check REPORT.json]")
