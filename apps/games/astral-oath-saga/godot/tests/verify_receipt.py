"""Check a published Map 1 build and the receipt for the corresponding source."""
import hashlib
import json
from pathlib import Path
import subprocess
import sys
import tempfile
from urllib.request import urlopen

GAME = Path(__file__).resolve().parents[2]
RECEIPT = GAME / "runtime" / "map01-harbor" / "session.json"
PREVIEW = "https://dungvo.github.io/apps/games/astral-oath-saga/map-1/"


def git(*args):
    return subprocess.check_output(["git", *args], cwd=GAME, text=True).strip()


def new_receipt():
    if not RECEIPT.exists():
        return None
    # Don't couple ordinary development CI to an older published version.
    changed = git("diff", "--name-only", "HEAD^", "HEAD", "--", str(RECEIPT))
    if not changed:
        return None
    data = json.loads(RECEIPT.read_text(encoding="utf-8"))
    if data["result"] != git("rev-parse", "HEAD^"):
        raise ValueError("Review the exact tested parent before adding this receipt")
    return data


def verify_source(data):
    repo = Path(git("rev-parse", "--show-toplevel"))
    with tempfile.TemporaryDirectory() as tmp:
        dest = Path(tmp) / "tested"
        git("worktree", "add", "--detach", str(dest), data["result"])
        try:
            checkout = dest / GAME.relative_to(repo)
            media = (GAME / data["new_media"]).resolve()
            relative = media.relative_to(GAME / "runtime")
            target = checkout / "runtime" / relative
            target.parent.mkdir(parents=True, exist_ok=True)
            with target.open("xb") as fh:
                fh.write(media.read_bytes())
            try:
                subprocess.run([sys.executable, "-B", "production.py", "--check", str(RECEIPT)],
                               cwd=checkout, check=True)
            finally:
                target.unlink()
        finally:
            git("worktree", "remove", str(dest))


def verify_public_build(data):
    with urlopen(PREVIEW + "build-info.json", timeout=45) as response:
        info = json.load(response)
    if info["source"] != data["result"]:
        raise ValueError("Pages is serving a different game version")
    checksums = (RECEIPT.parent / "web-checksums.txt").read_text().splitlines()
    for row in checksums:
        expected, filename = row.split()
        if not filename.startswith("index.") or Path(filename).name != filename:
            raise ValueError("Unexpected export path")
        with urlopen(PREVIEW + filename, timeout=90) as response:
            digest = hashlib.file_digest(response, "sha256").hexdigest()
        if digest != expected:
            raise ValueError(f"Published file has wrong digest: {filename}")
        print("Pages SHA256 OK", filename, flush=True)
