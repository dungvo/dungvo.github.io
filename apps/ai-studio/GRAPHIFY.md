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
