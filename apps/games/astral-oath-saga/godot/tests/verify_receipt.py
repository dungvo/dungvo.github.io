"""Check a published Map 1 build and the receipt for the corresponding source."""
from contextlib import ExitStack
import hashlib
import json
from pathlib import Path
import subprocess
import sys
import tempfile
from urllib.request import urlopen

GAME = Path(__file__).resolve().parents[2]
PREVIEW = "https://dungvo.github.io/apps/games/astral-oath-saga/map-1/"


def git(*args):
    return subprocess.check_output(["git", *args], cwd=GAME, text=True).strip()


def new_receipt():
    # A release receipt ships beside its hashes. Leave ordinary development
    # independent of the currently published version.
    added = git("diff", "--relative", "--name-only", "--diff-filter=A",
                "HEAD^", "HEAD", "--", "runtime/map01-*/session.json")
    for name in added.splitlines():
        receipt = GAME / name
        if not (receipt.parent / "web-checksums.txt").is_file():
            continue
        data = json.loads(receipt.read_text(encoding="utf-8"))
        if data["result"] != git("rev-parse", "HEAD^"):
            raise ValueError("Review the exact tested parent before adding this receipt")
        data["_receipt_path"] = receipt
        return data
    return None


def verify_source(data):
    repo = Path(git("rev-parse", "--show-toplevel"))
    with tempfile.TemporaryDirectory() as tmp:
        dest = Path(tmp) / "tested"
        git("worktree", "add", "--detach", str(dest), data["result"])
        try:
            checkout = dest / GAME.relative_to(repo)
            with ExitStack() as cleanup:
                for name in ("old_media", "new_media"):
                    media = (GAME / data[name]).resolve()
                    relative = media.relative_to(GAME / "runtime")
                    target = checkout / "runtime" / relative
                    if target.exists():
                        if target.read_bytes() != media.read_bytes():
                            raise ValueError("Existing evidence differs from tested checkout")
                        continue
                    target.parent.mkdir(parents=True, exist_ok=True)
                    with target.open("xb") as fh:
                        cleanup.callback(target.unlink)
                        fh.write(media.read_bytes())
                subprocess.run([sys.executable, "-B", "production.py", "--check", str(data["_receipt_path"])],
                               cwd=checkout, check=True)
        finally:
            git("worktree", "remove", str(dest))


def verify_public_build(data):
    with urlopen(PREVIEW + "build-info.json", timeout=45) as response:
        info = json.load(response)
    if (info.get("game"), info.get("map"), info.get("engine")) != ("Astral Oath Saga", 1, "4.4.1"):
        raise ValueError("Unexpected game, map, or engine on the published preview")
    if info["source"] != data["result"]:
        raise ValueError("Pages is serving a different game version")
    if "ci_run" in data and info.get("run") != data["ci_run"]:
        raise ValueError("The published Web export is from a different CI run")
    checksums = (data["_receipt_path"].parent / "web-checksums.txt").read_text().splitlines()
    # A receipt for a subset must not pass as a verified release.
    filenames = [row.split()[1] for row in checksums]
    if not filenames or len(filenames) != len(set(filenames)) or set(filenames) != set(info["files"]):
        raise ValueError("Release receipt must cover each exported file exactly once")
    print("Checking published build", info["source"], "CI", info["run"], flush=True)
    for row in checksums:
        expected, filename = row.split()
        if not filename.startswith("index.") or Path(filename).name != filename:
            raise ValueError("Unexpected export path")
        with urlopen(PREVIEW + filename, timeout=90) as response:
            digest = hashlib.file_digest(response, "sha256").hexdigest()
        if digest != expected:
            raise ValueError(f"Published file has wrong digest: {filename}")
        print("Pages SHA256 OK", filename, flush=True)
