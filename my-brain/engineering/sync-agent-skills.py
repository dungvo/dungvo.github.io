#!/usr/bin/env python3
"""Copy a pinned, reviewed local Agent Skills pack without overwriting files."""
import argparse
import hashlib
import json
import os
from pathlib import Path, PurePosixPath
import re
import sys

ROOT = Path(__file__).resolve().parents[2]
LOCK = ".agents/agent-skills.lock.json"
EXTRAS = {
    "core": {"dungvo-continuous-improvement"},
    "game": {"dungvo-continuous-improvement", "dungvo-game-development",
             "dungvo-game-art-vfx", "dungvo-visual-regression"},
    "data": {"dungvo-continuous-improvement", "dungvo-data-engineering"},
}
EXTRAS["all"] = EXTRAS["game"] | EXTRAS["data"]


def safe_path(root, rel):
    if not isinstance(rel, str) or "\\" in rel:
        raise ValueError(f"Unsafe path: {rel!r}")
    posix = PurePosixPath(rel)
    if posix.is_absolute() or ".." in posix.parts or posix.as_posix() != rel:
        raise ValueError(f"Unsafe path: {rel}")
    if not (rel.startswith(".agents/skills/") or
            rel == ".agents/third-party/agent-skills/LICENSE" or rel == LOCK):
        raise ValueError(f"Outside pack: {rel}")
    path = root
    for part in posix.parts:
        path = path / part
        if path.is_symlink():
            raise ValueError(f"Symlinks not allowed in pack: {path}")
    return path


def git_blob_sha(content):
    return hashlib.sha1(b"blob " + str(len(content)).encode() + b"\x00" + content).hexdigest()


def load_verified():
    manifest = json.loads(safe_path(ROOT, LOCK).read_text(encoding="utf-8"))
    if (manifest.get("schema") != 1 or manifest.get("profile") != "all"
            or not re.fullmatch(r"[0-9a-f]{40}", manifest.get("upstream_commit", ""))
            or manifest.get("source") != "https://github.com/addyosmani/agent-skills"):
        raise ValueError("Expected canonical schema 1, pinned upstream, all profile")
    seen = set()
    payload = {}
    for item in manifest["files"]:
        rel = item["path"]
        if rel in seen or rel == LOCK:
            raise ValueError(f"Duplicate or recursive lock entry: {rel}")
        seen.add(rel)
        if item["mode"] not in ("100644", "100755") or item["origin"] not in ("upstream", "dungvo"):
            raise ValueError(f"Unsupported mode/origin: {rel}")
        path = safe_path(ROOT, rel)
        data = path.read_bytes()
        if git_blob_sha(data) != item["sha"]:
            raise ValueError(f"Git blob hash mismatch: {rel}")
        payload[rel] = data
    if ".agents/third-party/agent-skills/LICENSE" not in payload:
        raise ValueError("Missing upstream license")
    for name in EXTRAS["all"]:
        if f".agents/skills/{name}/SKILL.md" not in payload:
            raise ValueError(f"Missing overlay: {name}")
    return manifest, payload


def plan(manifest, payload, target, profile):
    chosen = [item for item in manifest["files"]
              if item["origin"] == "upstream" or
              PurePosixPath(item["path"]).parts[2] in EXTRAS[profile]]
    target_manifest = dict(manifest, profile=profile, files=chosen)
    wanted = [(i["path"], payload[i["path"]], i["mode"]) for i in chosen]
    wanted.append((LOCK, (json.dumps(target_manifest, ensure_ascii=False, indent=2)
                         + "\n").encode("utf-8"), "100644"))
    additions = []
    conflicts = []
    for rel, data, mode in wanted:
        path = safe_path(target, rel)
        if path.exists():
            if not path.is_file() or path.read_bytes() != data:
                conflicts.append(rel)
        else:
            # Detect file/dir collisions before writing anything.
            for parent in path.parents:
                if parent == target:
                    break
                if parent.exists() and not parent.is_dir():
                    conflicts.append(rel)
                    break
            else:
                raise ValueError(f"Target escaped: {rel}")
            if rel not in conflicts:
                additions.append((path, data, mode, rel))
    if conflicts:
        raise ValueError("Conflicting files; review manually, no writes: " + ", ".join(conflicts))
    return wanted, additions


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--target", type=Path)
    parser.add_argument("--profile", choices=sorted(EXTRAS), default="core")
    parser.add_argument("--apply", action="store_true", help="Write new files; default is dry-run")
    parser.add_argument("--verify-source", action="store_true", help="Verify canonical pack only")
    args = parser.parse_args()
    if args.verify_source and (args.target or args.apply):
        parser.error("--verify-source cannot be combined with --target or --apply")
    if not args.verify_source and args.target is None:
        parser.error("--target is required unless --verify-source is used")
    try:
        manifest, payload = load_verified()
        print(f"Verified {len(payload)} source files at {manifest['upstream_commit']}")
        if args.verify_source:
            return 0
        target = args.target.resolve(strict=True)
        if not target.is_dir() or not (target / ".git").exists():
            raise ValueError("Target must be an existing Git worktree")
        if ROOT == target:
            raise ValueError("Use --verify-source for the canonical repo")
        wanted, additions = plan(manifest, payload, target, args.profile)
        print(f"{args.profile}: {len(additions)} new, {len(wanted)-len(additions)} identical")
        for path, data, mode, rel in additions:
            print(f"{'COPY' if args.apply else 'WOULD COPY'} {rel}")
            if args.apply:
                path = safe_path(target, rel)  # Re-check for symlinks before write.
                path.parent.mkdir(parents=True, exist_ok=True)
                with path.open("xb") as output:
                    output.write(data)
                if mode == "100755":
                    path.chmod(path.stat().st_mode | 0o111)
        print("Review git status/diff; AGENTS.md and existing files were not changed.")
        return 0
    except (OSError, ValueError, KeyError, TypeError) as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
