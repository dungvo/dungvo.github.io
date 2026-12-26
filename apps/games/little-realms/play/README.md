# Little Realms Web
Serve this directory at /apps/games/little-realms/play/ with the existing Godot 4.4.1 single-thread index.js and index.wasm in /apps/games/astral-oath-saga/releases/lab-03/. Only the engine is shared. Keep the runtime available if reorganizing the other game. Native source remains Godot 4.8 Mobile.

Run python3 play/build.py from little-realms with Godot 4.8 installed. Test the web payload with gzip -dc play/lens006.bin > /tmp/lens.pck and godot --headless --main-pack /tmp/lens.pck -- --test. Use a new payload filename on upgrade. The browser needs WebGL2, HTTPS and DecompressionStream. Keep ../ available as fallback.
