# AI Studio — Local edition (offline)

1. Download Full Studio ZIP from the AI Studio home page.
2. Extract the entire ai-studio folder. Keep vendor/ and customer-insight/ intact.
3. macOS: open Terminal in ai-studio, run `bash START-LOCAL.command`. Windows: double-click START-LOCAL.bat.
   Launchers require installed Python 3, used only as a static web server. Alternatively use VS Code Live Server.
4. Open http://127.0.0.1:8000/ (launcher opens browser). Keep terminal open while presenting.
5. Disconnect Internet if desired; the three known WebGL demos use included Three.js r170 files (MIT license).

Opening index.html via file:// works for basic pages, but browsers may block ES module imports and fetches, including 3D. Do not disable browser security; use local HTTP.
No npm install, external CDN, or API is needed to run included 3D demos via HTTP. Internet is needed for external reference links and downloading a new ZIP.
Single-HTML Customer Insight export is not equivalent to Full Studio and cannot include all 3D dependencies.
Maintain download-manifest.json whenever adding/removing Studio files: run `python3 refresh-download-manifest.py` before committing.
