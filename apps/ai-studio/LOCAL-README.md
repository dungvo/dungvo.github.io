# AI Studio — Local edition

## Quick start
1. Unzip AI Studio into a folder.
2. Open index.html in Chrome, Edge or Safari for the basic HTML/CSS demos.
3. For all interactive modules, especially WebGL, run a local HTTP server in the extracted ai-studio folder:
   - macOS / Linux: python3 -m http.server 8000 --bind 127.0.0.1
   - Windows: py -m http.server 8000 --bind 127.0.0.1
   - Alternative if Node.js and a local server are installed: npx http-server -a 127.0.0.1 -p 8000
4. Visit http://127.0.0.1:8000/ in the browser.

Python is only an optional static file server, not an application dependency.
The full ZIP includes all tracked files under apps/ai-studio from a single Git commit.
The downloader also vendors Three.js 0.170.0 and the referenced addon dependency graph for the three known 3D modules, rewrites their CDN paths locally, and includes the license. External resource links still require Internet; newly introduced external libraries are not automatically mirrored.
The original GitHub source remains unchanged by ZIP-local URL rewriting.
ZIP creation needs Internet and may be subject to GitHub public API limits. No credentials are requested.
Use only synthetic or approved public data.

## Labs
- Design Lab: UI Atlas, Motion Lab, Neon Observatory, Human Universe
- AI Lab: Galaxy & Skills, Skill Academy, Skill Workbench
- Data Lab: Lineage, Feature Store
- Business Lab: Customer Insight, 360, Insurance Universe, Intelligence Pro, Intelligence Loop, presentation gallery
- Knowledge Lab: curated links, Markdown and reusable capture template
