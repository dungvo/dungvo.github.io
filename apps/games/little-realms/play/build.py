"""From little-realms run python3 play/build.py with Godot 4.8 on PATH."""
import sys, subprocess, tempfile, shutil, base64, re
from pathlib import Path
root=Path(__file__).resolve().parent
src=root.parent/'godot'
polish='--polish-r5' in sys.argv
foundation='--foundation-f01' in sys.argv
opening='--s01' in sys.argv
chapter01='--chapter01' in sys.argv
if sum([opening,polish,foundation,chapter01])>1:raise SystemExit('Choose one trial')
if any(arg.startswith('--polish') and arg!='--polish-r5' for arg in sys.argv):
 raise SystemExit('Use --polish-r5 for the current trial')
story='--story' in sys.argv or polish or foundation or opening or chapter01
p03='--p03' in sys.argv or story
p02='--p02' in sys.argv or story
p01='--p01' in sys.argv or story
p00='--p00' in sys.argv or p01 or p02 or p03
with tempfile.TemporaryDirectory() as td:
 d=Path(td)
 names=['project.godot','Meadow.tscn','grass.gdshader','earth.gdshader','atlas.gd','explorer.gd','terrain.gd','trails.gd','yard.gd','meadow.gd','scout.res','trails.res']
 if p00:names=['project.godot','Dew.tscn','dew.gd','grove.gd','explorer.gd','scout.res','grass.gdshader','rain_path.gdshader']
 if p01:names+=['Mail.tscn','mail.gd','root_hollow.gd','hollow.gdshader']
 if p02:names+=['Leaf.tscn','leaf.gd','pond.gd','pond.gdshader','blade.gdshader']
 if p03:names+=['Courier.tscn','courier.gd','courtyard.gd','breeze.gdshader','paving.gdshader']
 if story:names+=['Journey.tscn','glass.gd','glass_lock.gd','veranda.gd','tide.gd','tide_chart.gd','tide_bay.gd','tide_water.gdshader','tide_signals.gd','field_ui.gd','ink.gd','pulse.gd','cambium.gd','sap_fleet.gd','sluice.gd','resin.gdshader','homecoming.gd','reunion.gd','lotus_run.gd','lotus_harbor.gd','silk_water.gdshader','journey.gd','thread.gd','ravine.gd','garden_land.gd','garden_soil.gdshader','leaf_surface.gdshader','basin.gd','estate.gd','homestead.gd','orchard.gd','expedition.gd','terrarium.gd','festival.gd','starlight.gd','riverguard.gd','floodplain.gd','reed_water.gdshader','nocturne.gd','glow.gdshader','night_sky.gdshader','atlas_panel.gd','havens.gd','lagoon.gdshader','lantern.gd','hamlet.gd','lotus.gdshader','canopy.gd','rescue.gd','veins.gdshader']
 if story:names+=['contact.gdshader','satchel.gd','bark.gdshader']
 if story:names+=['chapter01.gd','chapter01_state.gd','chapter01_paper.gd']
 if chapter01:names+=['Chapter01.tscn']
 if opening:
  names+=['arrival.gd','root_walk.gd','root_light.gdshader','study.gd','study.gdshader','first_light.gd','grove_light.gd','grove_art.gd','grove_paint.gdshader','scout_cute.gdshader','ScoutCute.glb']
 for name in names:
  shutil.copy(src/name,d)
 if not chapter01:
  config=d/'project.godot'
  config.write_text(config.read_text().replace('Chapter01.tscn','Meadow.tscn'))
 if opening:
  journey=d/'Journey.tscn'
  journey.write_text(journey.read_text().replace('res://journey.gd','res://arrival.gd'))
 if opening or chapter01:
  for f in d.iterdir():
   if f.suffix in ['.tscn','.gd']:
    for dep in re.findall(r'''res://([^"'\n]+\.(?:gd|tscn|gdshader|glb|res))["']''',f.read_text()):
     if not (d/dep).is_file():raise SystemExit(f'{f.name}: missing {dep}')
 shutil.copy(root/'convert.gd',d)
 subprocess.run(['godot','--headless','--path',td,'--script','convert.gd'],check=True)
 (d/'convert.gd').unlink()
 for key in ['scout','trails']:
  if not (d/(key+'.res')).exists():continue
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
 if p00:
  p.write_text(p.read_text().replace('Meadow.tscn','Dew.tscn').replace('Little Realms - Đại đồng cỏ','Little Realms - P00'))
 if story:p.write_text(p.read_text().replace("Dew.tscn","Journey.tscn").replace("Little Realms - P00","Little Realms - Journey"))
 elif p01:p.write_text(p.read_text().replace("Dew.tscn","Mail.tscn").replace("Little Realms - P00","Little Realms - P01"))
 elif p02:p.write_text(p.read_text().replace("Dew.tscn","Leaf.tscn").replace("Little Realms - P00","Little Realms - P02"))
 elif p03:p.write_text(p.read_text().replace("Dew.tscn","Courier.tscn").replace("Little Realms - P00","Little Realms - P03"))
 files=[(p.name.encode(),p.read_bytes()) for p in sorted(d.iterdir()) if p.is_file() and not p.name.startswith('.')]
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
 out=root.parent/'releases/p00-r1/dew.bin' if p00 else root/'lens006.bin'
 if p01:out=root.parent/"releases/p01-r1/mail.bin"
 if p02:out=root.parent/"releases/p02-r1/leaf.bin"
 if p03:out=root.parent/"releases/p03-r1/courier.bin"
 if story:out=root.parent/"story/journey.bin"
 if foundation:out=root.parent/"releases/f01-r1/journey.bin"
 if polish:out=root.parent/"releases/polish-v1-r5/journey.bin"
 if opening:
  out=root.parent/"releases/s01-r2/journey.bin"
  out.parent.mkdir(parents=True,exist_ok=True)
 if chapter01:
  out=root.parent/"releases/chapter01-r1/chapter01.bin"
  out.parent.mkdir(parents=True,exist_ok=True)
 out.write_bytes(gzip.compress(header+body,mtime=0))
