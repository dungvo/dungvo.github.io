"""Prepare a first-party source mirror for Graphify; never execute inline scripts."""
import argparse
from html.parser import HTMLParser
from pathlib import Path
import json
import shutil
import subprocess
import tempfile
import unittest

EXCLUDED = {"vendor", "vendors", "node_modules", "assets", "dist", "build", "graphify-out", "__pycache__", ".git"}
CODE = {".js", ".mjs", ".cjs", ".jsx", ".ts", ".tsx", ".py", ".sql", ".json", ".sh", ".go", ".java", ".rs", ".cpp", ".c", ".cs", ".rb", ".php"}
JS_TYPES = {"", "module", "text/javascript", "application/javascript", "text/ecmascript", "application/ecmascript"}

class InlineScripts(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=False)
        self.scripts = []
        self.current = None

    def handle_starttag(self, tag, attrs):
        if tag != "script":
            return
        attrs = dict(attrs)
        if "src" not in attrs and (attrs.get("type") or "").strip().lower() in JS_TYPES:
            self.current = {"line": self.getpos()[0], "parts": []}

    def handle_data(self, data):
        if self.current is not None:
            self.current["parts"].append(data)

    def handle_endtag(self, tag):
        if tag == "script" and self.current is not None:
            code = "".join(self.current["parts"])
            if code.strip():
                self.scripts.append((self.current["line"], code))
            self.current = None

def prepare(source, target):
    source, target = source.resolve(), target.resolve()
    if target == source or source in target.parents:
        raise ValueError("Stage outside the source directory")
    target.mkdir(parents=True, exist_ok=False)
    tracked = subprocess.check_output(["git", "-C", str(source), "ls-files", "-z", "--", "."], text=True).split("\0")
    manifest = {"source_files": [], "inline_scripts": {}, "html_files": 0}
    for name in sorted(filter(None, tracked)):
        rel = Path(name)
        if any(p in EXCLUDED or p.startswith(".") for p in rel.parts) or rel.name.endswith((".min.js", ".min.css", ".map")):
            continue
        original = source / rel
        if not original.is_file() or original.is_symlink():
            continue
        if original.suffix.lower() in CODE:
            out = target / rel
            out.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(original, out)
            manifest["source_files"].append(rel.as_posix())
        elif original.suffix.lower() in {".html", ".htm"}:
            manifest["html_files"] += 1
            parser = InlineScripts()
            parser.feed(original.read_text(encoding="utf-8", errors="replace"))
            for i, (line, code) in enumerate(parser.scripts, 1):
                # Preserve line numbering; virtual path identifies its original HTML.
                virtual = Path("__inline__") / rel.parent / (rel.name + ".script-" + str(i) + ".js")
                out = target / virtual
                out.parent.mkdir(parents=True, exist_ok=True)
                out.write_text("\n" * (line - 1) + code, encoding="utf-8")
                manifest["inline_scripts"][virtual.as_posix()] = {"source": rel.as_posix(), "start_line": line}
    return manifest

class Tests(unittest.TestCase):
    def test_inline(self):
        p = InlineScripts()
        p.feed('<script src="remote.js"></script>\n<script type="application/json">{"x":1}</script>\n<script type="module">const a = 1 < 2;</script>\n<script>function test(){}</script>')
        self.assertEqual(p.scripts, [(3, "const a = 1 < 2;"), (4, "function test(){}")])
    def test_empty(self):
        p = InlineScripts()
        p.feed("<script> </script><script type='importmap'>{}</script>")
        self.assertEqual(p.scripts, [])

if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("--source", type=Path)
    p.add_argument("--target", type=Path)
    p.add_argument("--manifest", type=Path)
    p.add_argument("--test", action="store_true")
    a = p.parse_args()
    if a.test:
        unittest.main(argv=["prepare_graphify"], exit=True)
    if not all((a.source, a.target, a.manifest)):
        p.error("source, target, manifest required")
    result = prepare(a.source, a.target)
    a.manifest.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(f"Prepared {len(result['source_files'])} source files, {len(result['inline_scripts'])} inline scripts in {result['html_files']} HTML files")
