"""Publish only allowlisted Graphify output to a dedicated branch, never rewrite main."""
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile

def git(*args, env=None):
    return subprocess.check_output(["git", *args], env=env).decode().strip()

def main(folder):
    folder = Path(folder).resolve()
    branch = "refs/heads/graphify-data"
    files = ["graph.json", "metadata.json", "GRAPH_REPORT.md"]
    if (folder / "graph.html").is_file():
        files.append("graph.html")
    new_meta = json.loads((folder / "metadata.json").read_text())
    if not new_meta.get("commit"):
        raise ValueError("Missing source commit")
    parent = None
    if git("ls-remote", "--heads", "origin", branch):
        git("fetch", "--no-tags", "origin", branch)
        parent = git("rev-parse", "FETCH_HEAD")
        old_meta = json.loads(git("show", parent + ":metadata.json"))
        if old_meta.get("commit") == new_meta["commit"]:
            print("Snapshot already published for this source commit")
            return
        old_graph = json.loads(git("show", parent + ":graph.json"))
        (folder / "previous.json").write_text(json.dumps({"metadata": old_meta, "graph": old_graph}), encoding="utf-8")
        files.append("previous.json")
    with tempfile.TemporaryDirectory() as tmp:
        env = dict(os.environ, GIT_INDEX_FILE=str(Path(tmp) / "index"))
        git("read-tree", "--empty", env=env)
        for name in files:
            blob = git("hash-object", "-w", str(folder / name))
            git("update-index", "--add", "--cacheinfo", "100644", blob, name, env=env)
        tree = git("write-tree", env=env)
        args = ["commit-tree", tree, "-m", "Publish AI Studio graph " + new_meta["commit"][:12]]
        if parent:
            args += ["-p", parent]
        commit = git(*args)
        # Fast-forward only: a concurrent publisher cannot overwrite a newer snapshot.
        git("push", "origin", commit + ":" + branch)
        print("Published graph data commit", commit)

if __name__ == "__main__":
    main(sys.argv[1])
