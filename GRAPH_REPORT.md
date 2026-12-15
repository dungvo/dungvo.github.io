# Graph Report - graphify-stage  (2026-12-15)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 371 nodes · 576 edges · 35 communities (23 shown, 12 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 23 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- index.html.script-2.js
- insurance-universe.html.script-2.js
- prepare_graphify.py
- s
- architecture-graph.js
- presentation-preview.html.script-1.js
- insurance-pro.html.script-1.js
- neon.html.script-1.js
- el360
- architecture-intelligence.html.script-1.js
- galaxy.html.script-1.js
- graphify.html.script-1.js
- visual-library/index.html.script-1.js
- go
- customer-360.html.script-1.js
- apply
- gallery.html.script-1.js
- sbRender
- studio-download.js
- arrange
- motion-lab.html.script-1.js
- download.js
- drawNetwork
- loop.html.script-1.js
- presentation-gallery.html.script-1.js
- bars
- cam

## God Nodes (most connected - your core abstractions)
1. `s()` - 18 edges
2. `el360()` - 15 edges
3. `render()` - 13 edges
4. `art()` - 12 edges
5. `go()` - 11 edges
6. `InlineScripts` - 9 edges
7. `select()` - 9 edges
8. `draw()` - 9 edges
9. `drRender()` - 8 edges
10. `el()` - 8 edges

## Surprising Connections (you probably didn't know these)
- `dag()` --indirect_call--> `focus()`  [INFERRED]
  __inline__/customer-insight/index.html.script-2.js → __inline__/insurance-universe.html.script-2.js

## Import Cycles
- None detected.

## Communities (35 total, 12 thin omitted)

### Community 0 - "index.html.script-2.js"
Cohesion: 0.04
Nodes (41): clients, contracts, coords, ctx, drCases, drSources, E, events360 (+33 more)

### Community 1 - "insurance-universe.html.script-2.js"
Cohesion: 0.09
Nodes (18): agents, choose(), curveFor(), drawFlat(), line(), e(), el(), focus() (+10 more)

### Community 2 - "prepare_graphify.py"
Cohesion: 0.11
Nodes (5): InlineScripts, prepare(), Tests, git(), main()

### Community 3 - "s"
Cohesion: 0.13
Nodes (20): bar(), el(), exRender(), fiDataset(), fiRender(), el(), metric(), graph() (+12 more)

### Community 4 - "architecture-graph.js"
Cohesion: 0.12
Nodes (9): context(), diff(), identity(), traverse(), assert, g, h, raw (+1 more)

### Community 5 - "presentation-preview.html.script-1.js"
Cohesion: 0.24
Nodes (17): art(), attrs, avatar(), circle(), D, E(), go(), label() (+9 more)

### Community 6 - "insurance-pro.html.script-1.js"
Cohesion: 0.22
Nodes (15): bar(), D, enabled, featureRows(), features(), graph(), paid(), render() (+7 more)

### Community 7 - "neon.html.script-1.js"
Cohesion: 0.15
Nodes (14): build(), c, colors, ctx, edges, frame(), layer, lc (+6 more)

### Community 8 - "el360"
Cohesion: 0.23
Nodes (16): bpCompute(), bpRender(), bars(), mix(), msg(), ciEvidence(), item(), panel() (+8 more)

### Community 9 - "architecture-intelligence.html.script-1.js"
Cohesion: 0.34
Nodes (13): button(), diagram(), el(), labels, nodeButton(), nodeList(), note(), remote() (+5 more)

### Community 10 - "galaxy.html.script-1.js"
Cohesion: 0.14
Nodes (11): c, colors, ctx, draw(), initial, instructions, load(), positions (+3 more)

### Community 11 - "graphify.html.script-1.js"
Cohesion: 0.29
Nodes (14): addButton(), adj, byId, edges, endpoint(), label(), load(), nodes (+6 more)

### Community 12 - "visual-library/index.html.script-1.js"
Cohesion: 0.22
Nodes (14): atlas, bg, byPath, ctx, cv, details(), draw(), el() (+6 more)

### Community 13 - "go"
Cohesion: 0.28
Nodes (9): dag(), drAssess(), drInit(), drPaint(), drRender(), featureRows(), go(), group() (+1 more)

### Community 14 - "customer-360.html.script-1.js"
Cohesion: 0.32
Nodes (7): data, enabled, graph(), el(), txt(), render(), types

### Community 15 - "apply"
Cohesion: 0.32
Nodes (8): apply(), predCustomer(), predEl(), predFill(), predRender(), validate(), validate360(), zoom()

### Community 16 - "gallery.html.script-1.js"
Cohesion: 0.25
Nodes (4): favorites, items, notes, seen

### Community 17 - "sbRender"
Cohesion: 0.33
Nodes (6): sbData(), sbPredictionMeta(), sbRender(), el(), list(), sbWithPredictions()

### Community 18 - "studio-download.js"
Cohesion: 0.52
Nodes (6): crc(), download(), worker(), get(), makeZip(), safe()

### Community 19 - "arrange"
Cohesion: 0.33
Nodes (6): arrange(), compact360(), compactSample(), storyPayment(), storyPortfolio(), storyPortfolioData()

### Community 20 - "motion-lab.html.script-1.js"
Cohesion: 0.33
Nodes (3): c, ctx, pts

### Community 21 - "download.js"
Cohesion: 0.70
Nodes (4): crc(), download(), embedPortable(), makeZip()

### Community 22 - "drawNetwork"
Cohesion: 0.40
Nodes (5): drawNetwork(), netFocus(), netSearch(), netTransform(), zoomNet()

## Knowledge Gaps
- **12 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `dag()` connect `go` to `index.html.script-2.js`, `insurance-universe.html.script-2.js`, `s`?**
  _High betweenness centrality (0.059) - this node is a cross-community bridge._
- **Should `index.html.script-2.js` be split into smaller, more focused modules?**
  _Cohesion score 0.0392156862745098 - nodes in this community are weakly interconnected._
- **Why does `focus()` connect `insurance-universe.html.script-2.js` to `go`?**
  _High betweenness centrality (0.058) - this node is a cross-community bridge._
- **Should `insurance-universe.html.script-2.js` be split into smaller, more focused modules?**
  _Cohesion score 0.09274193548387097 - nodes in this community are weakly interconnected._
- **Why does `s()` connect `s` to `index.html.script-2.js`, `el360`, `go`, `apply`, `drawNetwork`?**
  _High betweenness centrality (0.014) - this node is a cross-community bridge._
- **Should `prepare_graphify.py` be split into smaller, more focused modules?**
  _Cohesion score 0.10582010582010581 - nodes in this community are weakly interconnected._
- **Should `s` be split into smaller, more focused modules?**
  _Cohesion score 0.13333333333333333 - nodes in this community are weakly interconnected._