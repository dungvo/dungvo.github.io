"""python breaker_plates.py PROPS OUTPUT_DIR"""
import sys
from pathlib import Path
from encounter import Shot, FPS
out=Path(sys.argv[2]);out.mkdir(parents=True,exist_ok=True)
shot=Shot('tide',Path(sys.argv[1]),None)
for frame in range(150):
    shot.draw(frame/FPS,clean_plate=True).save(out/f'plate-{frame:03}.png')
