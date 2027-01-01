"""Build the independent VB01 sample, never touch Journey saves or release packs."""
from pathlib import Path
import struct, hashlib, gzip
root = Path(__file__).resolve().parents[1]
src = root/'godot'
config = (src/'project.godot').read_text().replace('Meadow.tscn','GroveLight.tscn').replace('Đại đồng cỏ','VB01').replace('"4.8", "Mobile"', '"4.4", "GL Compatibility"').replace('="mobile"', '="gl_compatibility"').replace('msaa_3d=1','msaa_3d=0')
files = [(b'project.godot',config.encode())]
for name in ['GroveLight.tscn','grove_light.gd','grove_art.gd','grove_paint.gdshader','scout_cute.gdshader','ScoutCute.glb']:
    files.append((name.encode(), (src/name).read_bytes()))
files.append((b'.godot/global_script_class_cache.cfg',b'list=[]\n'))
def pad(x):return x+b'\0'*(-len(x)%4)
header=struct.pack('<4sIIIIIQ64xI',b'GDPC',2,4,4,0,0,0,len(files))
offset=len(header)+sum(40+len(pad(n)) for n,_ in files)
body=bytearray()
for name,data in files:
 name=pad(name)
 header+=struct.pack('<I',len(name))+name+struct.pack('<QQ16sI',offset+len(body),len(data),hashlib.md5(data).digest(),0)
 body+=pad(data)
assert len(header)==offset
out = root/'releases/vb01-r4/journey.bin'
out.parent.mkdir(parents=True,exist_ok=True)
out.write_bytes(gzip.compress(header+body,mtime=0))
