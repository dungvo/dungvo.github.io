"""Regenerate same-origin Studio manifest after adding files."""
from pathlib import Path
import json
root=Path(__file__).resolve().parent
excluded={".git","__pycache__","node_modules",".DS_Store","SOURCE-VERSION.txt"}
files=sorted(p.relative_to(root).as_posix() for p in root.rglob("*") if p.is_file() and not excluded.intersection(p.relative_to(root).parts) and not p.name.endswith((".zip",".pyc")) and not p.name.startswith("."))
if "download-manifest.json" not in files: files.append("download-manifest.json")
(root/"download-manifest.json").write_text(json.dumps({"version":"2.1","files":sorted(files)},indent=2)+"\n",encoding="utf-8")
print(f"{len(files)} files")
