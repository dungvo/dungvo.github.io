---
name: dungvo-game-development
description: Build a playable vertical slice in an original game, integrating gameplay, story, systems and tests with the project's production board and definition of done.
---

# Game development

Read local AGENTS.md, game design/canon, source scenes, current handoff, board and DoD first. Project-specific production skills and GS rules are authoritative. Determine the player-facing action and before/after behavior; select a slice reachable from the main game rather than a standalone lab.

1. Specify scene, inputs, state transitions, feedback, success/failure, checkpoint/save implications, and one meaningful decision.
2. Reuse existing movement, combat/turn controller, data resources or quest state; no needless manager or duplicate abstraction.
3. Implement a reversible, original slice; include player feedback, error/edge paths and checks for input locks, collision, state resets and transitions.
4. Run the project's specified engine/version; play the slice both normally and at an edge; test adjacent behavior. Record exact commands, build/branch and steps. For tactical combat check turn legality, damage/reaction, animation lock; for platform traversal check checkpoint, collision and return route.
5. Capture real runtime before/after using dungvo-visual-regression. Meet the full local DoD, update official board/handoff rather than duplicating them.

No copied existing game assets, maps, characters, UI or music. Refer to principles only; respect canon and ownership. If runtime unavailable, candidate source may be saved but never reported as a verified playable result. Keep merge/release separate.
