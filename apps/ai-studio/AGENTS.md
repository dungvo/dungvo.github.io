# AI Studio agent instructions

Scope: apps/ai-studio only. Preserve existing demos and offline functionality.

Before nontrivial changes:
- Read GRAPHIFY.md. Check whether graphify-data metadata.json corresponds to the current source commit; do not treat a stale snapshot as current.
- Use the graph as a navigation aid: identify relevant nodes, source files and incoming/outgoing relationships before adding new functionality. If the snapshot is unavailable, inspect the actual source instead.
- Verify edge direction, inferred links and runtime behavior in source; do not assume the graph is complete.
- Look for reusable modules and existing tests before writing new code. Plan small, cohesive changes.
- Do not publish private source, credentials or real customer data.

After changes:
- Run relevant application tests and regression checks; run node tools/test-architecture-graph.cjs when editing the graph engine and python tools/prepare_graphify.py --test when editing extraction.
- Check the Graphify workflow status. Compare snapshots for structural changes and document intentional architecture decisions.
- Treat connectivity metrics as review signals, not automatically as bugs or technical debt. Do not refactor solely to lower graph metrics.
- Keep generated graph artifacts out of the source branch; the dedicated graphify-data branch is the publication target.

## UI/UX skill
For interface design, visual improvements and interactive visualization, read `skills/ui-ux-visualization/SKILL.md` before implementation. Follow its source ledger and quality checklist. For 3D, use the pinned upstream checkout explicitly; do not add runtime dependencies or redistribute assets without review.
