"""From little-realms run python3 play/build.py with Godot 4.8 on PATH."""
import subprocess, tempfile, shutil, base64, re
from pathlib import Path
root=Path(__file__).resolve().parent
src=root.parent/'godot'
with tempfile.TemporaryDirectory() as td:
 d=Path(td)
 for name in ['project.godot','Meadow.tscn','grass.gdshader','earth.gdshader','atlas.gd','explorer.gd','terrain.gd','trails.gd','yard.gd','meadow.gd','scout.res','trails.res']:
  shutil.copy(src/name,d)
 shutil.copy(root/'convert.gd',d)
 subprocess.run(['godot','--headless','--path',td,'--script','convert.gd'],check=True)
 (d/'convert.gd').unlink()
 for key in ['scout','trails']:
  (d/(key+'.res')).unlink()
  p=d/(key+'.tres')
  # Portable text mesh library, including older web runtimes.
  s=p.read_text().replace('format=4]', 'format=3]')
  s=re.sub(r'PackedByteArray\("([A-Za-z0-9+/=]+)"\)',lambda m:'PackedByteArray('+','.join(map(str,base64.b64decode(m[1])))+')',s)
  p.write_text(s)
 for p in d.glob('*.gd'):
  s=p.read_text().replace('.res")','.tres")').replace('const RADIUS = 3','const RADIUS = 2').replace('user://meadow.cfg','user://little_realms_006.cfg')
  s=s.replace(' if no_save:call_deferred("exercise")',' print("LITTLE_REALMS_READY")\n if no_save:call_deferred("exercise")')
  p.write_text(s)
 p=d/'project.godot'
 p.write_text(p.read_text().replace('"4.8", "Mobile"','"4.4", "GL Compatibility"').replace('="mobile"','="gl_compatibility"').replace('msaa_3d=1','msaa_3d=0').replace('size=2048','size=1024'))
 # Godot pack format v2, relative paths, absolute offsets, no encryption.
 import struct, hashlib, gzip
 files=[(p.name.encode(),p.read_bytes()) for p in sorted(d.iterdir()) if p.is_file() and not p.name.startswith('.')]
 def pad(x):return x+b'\0'*(-len(x)%4)
 header=struct.pack('<4sIIIIIQ64xI',b'GDPC',2,4,4,0,0,0,len(files))
 offset=len(header)+sum(40+len(pad(n)) for n,_ in files)
 body=bytearray()
 for name,data in files:
  name=pad(name)
  header+=struct.pack('<I',len(name))+name+struct.pack('<QQ16sI',offset+len(body),len(data),hashlib.md5(data).digest(),0)
  body+=pad(data)
 assert len(header)==offset
 (root/'lens006.bin').write_bytes(gzip.compress(header+body,mtime=0))
