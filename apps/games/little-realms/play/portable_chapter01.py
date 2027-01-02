"""Build a downloadable launch file. The whole game is the exact same Godot PCK.
Only the shared JS/Wasm engine is loaded remotely, with no GitHub sign-in.
"""
from pathlib import Path
from base64 import b64encode
import sys
release=Path(__file__).resolve().parents[1]/'releases'/'chapter01-r1'
engine='https://dungvo.github.io/apps/games/astral-oath-saga/releases/lab-03/index'
html=(release/'index.html').read_text().replace('../../../astral-oath-saga/releases/lab-03/index',engine)
pck=b64encode((release/'chapter01.bin').read_bytes()).decode('ascii')
assert "fetch('chapter01.bin')" in html
html=html.replace("fetch('chapter01.bin')", "fetch('data:application/octet-stream;base64,"+pck+"')")
# Godot 4.4 probes for a PWA even on file://. A local file has no
# service-worker registration; Chromium otherwise rejects that query.
html=html.replace('<script src=',"""<script>
if(location.protocol==='file:' && 'serviceWorker' in navigator){
  navigator.serviceWorker.getRegistration=async()=>undefined;
}
</script>
<script src=""",1)
Path(sys.argv[1]).write_text(html)
