"""Build a single offline page from a trusted Godot 4.4.1 Web export."""
import argparse
from base64 import b64encode
import gzip
from pathlib import Path

LOADER = """async function readChapterFile(file) {
    const tag = document.getElementById(file);
    if (!tag) throw new Error('Không tìm thấy ' + file);
    const data = atob(tag.textContent.trim());
    tag.remove();
    const bytes = new Uint8Array(data.length);
    for (let i=0;i<data.length;i++) bytes[i]=data.charCodeAt(i);
    const body = new Blob([bytes]).stream().pipeThrough(new DecompressionStream('gzip'));
    const type = file.endsWith('.wasm') ? 'application/wasm' : 'application/octet-stream';
    return new Response(body, {headers:{'Content-Type':type}});
}
"""


def replace_once(source, key, new):
    if source.count(key) != 1:
        raise ValueError(f"Unexpected export format for {key}")
    return source.replace(key, new)


def build(root):
    def encoded(name, compress=False):
        data = (root / name).read_bytes()
        if compress:
            data = gzip.compress(data, 6, mtime=0)
        return b64encode(data).decode()

    html = (root / "index.html").read_text(encoding="utf8")
    js = (root / "index.js").read_text(encoding="utf8")
    html = html.replace('<html lang="en">', '<html lang="vi">')
    html = html.replace("<title>Astral Oath Saga</title>", "<title>Tinh Thệ Ký • Làng Bến Sương</title>")
    for name in ("index.png", "index.apple-touch-icon.png", "index.icon.png"):
        html = html.replace('"'+name+'"', '"data:image/png;base64,'+encoded(name)+'"')
    for name in ("index.audio.worklet.js", "index.audio.position.worklet.js"):
        old = chr(96) + "${loadPath}." + name[6:] + chr(96)
        new = 'URL.createObjectURL(new Blob([atob("'+encoded(name)+'")],{type:"application/javascript"}))'
        js = replace_once(js, old, new)
    js = LOADER + replace_once(js, "return fetch(file).then", "return readChapterFile(file).then")
    if "</script" in js.lower():
        raise ValueError("Unexpected closing script tag")
    payload = "".join(
        f'<script type="application/octet-stream" id="{name}">{encoded(name, True)}</script>'
        for name in ("index.pck", "index.wasm"))
    return replace_once(html, '<script src="index.js"></script>', payload + "<script>" + js + "</script>")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("export_dir", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    if args.output.resolve() == (args.export_dir / "index.html").resolve():
        parser.error("Select an output distinct from the Web export")
    args.output.write_text(build(args.export_dir), encoding="utf8")
