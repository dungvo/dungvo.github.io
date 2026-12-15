# Graphify in AI Studio

This integration indexes the public AI Studio subdirectory only, using Graphify 0.9.130 in code-only mode (no LLM API key). It does not refactor or execute application code. The graph is a static approximation; HTML inline scripts, dynamic calls and unsupported languages may be missed. Verify source and tests.

## Cloud
The AI Studio Graphify GitHub Actions workflow builds a real snapshot on relevant pushes. The feature branch produces a downloadable artifact; main publishes the validated output to the dedicated public graphify-data branch. The Explorer reads that branch directly, without a backend, and can import a local graph.json without uploading it. Publication depends on Actions permissions. No credentials or private code should be placed in this public project. Review graph output before broadening the scope.

## Local
From apps/ai-studio:
```sh
python -m pip install graphifyy==0.9.130
GRAPHIFY_BACKEND=none graphify extract . --code-only
graphify god-nodes --top 20
graphify cycles
```
Open graphify.html and choose graphify-out/graph.json. The original graph.html and GRAPH_REPORT.md are also useful. Do not commit local caches or outputs to main.

## Agent workflow
1. Check snapshot commit and scope; refresh if stale.
2. Query the graph before editing, then verify candidate symbols and dependencies in source.
3. Look for existing modules and test coverage; plan small changes.
4. Run tests and review diffs. Never infer correctness from graph topology.
5. Rebuild after relevant changes; record architecture decisions separately.

## Architecture Intelligence Center
Open `architecture-intelligence.html` from AI Lab. It includes six working views:
- Explorer: source-backed symbol search, communities and direct relationships.
- Impact: bounded incoming/outgoing/bidirectional graph traversal, up to five hops.
- Debt: relative high-connectivity and cross-file coupling signals, not confirmed defects.
- Refactoring: rank files for manual review, with a source/test checklist.
- Evolution: compare current and previous published snapshots, or import a baseline JSON.
- Agent Context: generate a commit-tagged Markdown context for the selected symbol.

The cloud pipeline stages tracked first-party JS/Python/etc. and extracts inline JS from HTML without executing it. A manifest maps virtual JS files back to HTML. This improves coverage but may miss dynamic calls and cross-script resolution. The source mirror excludes vendor/assets/build folders, and only graph artifacts are published. On each new source commit, the publication branch retains the preceding snapshot in previous.json and historical commits. The first snapshot has no baseline.

### Reproduce the enhanced graph locally
From apps/ai-studio, in a Git checkout:
```sh
python tools/prepare_graphify.py --test
node tools/test-architecture-graph.cjs
TEMP_DIR="$(mktemp -d)"
python tools/prepare_graphify.py --source . --target "$TEMP_DIR/graphify-stage" --manifest "$TEMP_DIR/source-manifest.json"
(cd "$TEMP_DIR/graphify-stage" && GRAPHIFY_BACKEND=none graphify extract . --code-only && GRAPHIFY_BACKEND=none graphify cluster-only .)
```
Import "$TEMP_DIR/graphify-stage/graphify-out/graph.json" into the Center. Remote snapshots include the source manifest automatically. A raw local graph import does not include commit metadata or a historical baseline unless provided separately.
