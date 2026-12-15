# Visual & Core Library

Independent, pinned snapshot from the two game projects. No upstream game code is changed. catalog.js records each copied blob, source path and commit. Assets and runtime captures are distinct. Visual approval is pending.

- core/astral-atelier: standalone Godot 4.4.1 source snapshot, open project.godot, import, run. Existing tests: test_skill.gd, test_bout.gd, test_legacy.gd. Not re-run in this session.
- core/eclipse: selected source and original assets, resource paths preserved relative to project root. Extraction kit, not a standalone Godot project. Verify dependencies and integrate adapters.
- reference/astral-battle: selected source for study; dependencies may be outside this folder.
- captures: real game media, not mockups.
- atlas-core.js: new portable web atlas playback helpers, separate from original Godot renderer.

## Promotion gate
Review actual motion, readability, composition, timing, performance and licensing/provenance. Separate game-specific data from reusable logic, add parameters, build standalone demo, test, then promote to approved template. Do not refactor either game from this library. Preserve versions and source SHA. Full AI Studio ZIP contains this library.
