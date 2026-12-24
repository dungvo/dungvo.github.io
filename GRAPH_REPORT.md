# Graph Report - graphify-stage  (2026-12-24)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 380 nodes · 587 edges · 37 communities (24 shown, 13 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 24 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- index.html.script-2.js
- insurance-universe.html.script-2.js
- prepare_graphify.py
- el360
- architecture-graph.js
- presentation-preview.html.script-1.js
- insurance-pro.html.script-1.js
- neon.html.script-1.js
- architecture-intelligence.html.script-1.js
- galaxy.html.script-1.js
- graphify.html.script-1.js
- visual-library/index.html.script-1.js
- s
- go
- presentation.html.script-1.js
- customer-360.html.script-1.js
- apply
- gallery.html.script-1.js
- el
- sbRender
- studio-download.js
- motion-lab.html.script-1.js
- download.js
- drawNetwork
- loop.html.script-1.js
- presentation-gallery.html.script-1.js
- bars
- cam
- compact360

## God Nodes (most connected - your core abstractions)
1. `s()` - 18 edges
2. `el360()` - 15 edges
3. `render()` - 13 edges
4. `art()` - 12 edges
5. `go()` - 11 edges
6. `InlineScripts` - 9 edges
7. `select()` - 9 edges
8. `draw()` - 9 edges
9. `fiRender()` - 8 edges
10. `drRender()` - 8 edges

## Surprising Connections (you probably didn't know these)
- `dag()` --indirect_call--> `focus()`  [INFERRED]
  __inline__/customer-insight/index.html.script-2.js → __inline__/insurance-universe.html.script-2.js

## Import Cycles
- None detected.

## Communities (37 total, 13 thin omitted)

### Community 0 - "index.html.script-2.js"
Cohesion: 0.04
Nodes (41): clients, contracts, coords, ctx, drCases, drSources, E, events360 (+33 more)

### Community 1 - "insurance-universe.html.script-2.js"
Cohesion: 0.09
Nodes (18): agents, choose(), curveFor(), drawFlat(), line(), e(), el(), focus() (+10 more)

### Community 2 - "prepare_graphify.py"
Cohesion: 0.11
Nodes (5): InlineScripts, prepare(), Tests, git(), main()

### Community 3 - "el360"
Cohesion: 0.17
Nodes (20): arrange(), bpCompute(), bpRender(), bars(), mix(), msg(), ciEvidence(), item() (+12 more)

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

### Community 8 - "architecture-intelligence.html.script-1.js"
Cohesion: 0.34
Nodes (13): button(), diagram(), el(), labels, nodeButton(), nodeList(), note(), remote() (+5 more)

### Community 9 - "galaxy.html.script-1.js"
Cohesion: 0.14
Nodes (11): c, colors, ctx, draw(), initial, instructions, load(), positions (+3 more)

### Community 10 - "graphify.html.script-1.js"
Cohesion: 0.29
Nodes (14): addButton(), adj, byId, edges, endpoint(), label(), load(), nodes (+6 more)

### Community 11 - "visual-library/index.html.script-1.js"
Cohesion: 0.22
Nodes (14): atlas, bg, byPath, ctx, cv, details(), draw(), el() (+6 more)

### Community 12 - "s"
Cohesion: 0.19
Nodes (13): exRender(), fiDataset(), fiRender(), el(), metric(), graph(), edge(), person() (+5 more)

### Community 13 - "go"
Cohesion: 0.28
Nodes (9): dag(), drAssess(), drInit(), drPaint(), drRender(), featureRows(), go(), group() (+1 more)

### Community 14 - "presentation.html.script-1.js"
Cohesion: 0.31
Nodes (8): colors, data, deck, draw(), go(), icon(), renderSlide(), shapes

### Community 15 - "customer-360.html.script-1.js"
Cohesion: 0.32
Nodes (7): data, enabled, graph(), el(), txt(), render(), types

### Community 16 - "apply"
Cohesion: 0.32
Nodes (8): apply(), predCustomer(), predEl(), predFill(), predRender(), validate(), validate360(), zoom()

### Community 17 - "gallery.html.script-1.js"
Cohesion: 0.25
Nodes (4): favorites, items, notes, seen

### Community 18 - "el"
Cohesion: 0.43
Nodes (7): bar(), el(), measure(), reach(), render(), renderSegments(), bar()

### Community 19 - "sbRender"
Cohesion: 0.33
Nodes (6): sbData(), sbPredictionMeta(), sbRender(), el(), list(), sbWithPredictions()

### Community 20 - "studio-download.js"
Cohesion: 0.52
Nodes (6): crc(), download(), worker(), get(), makeZip(), safe()

### Community 21 - "motion-lab.html.script-1.js"
Cohesion: 0.33
Nodes (3): c, ctx, pts

### Community 22 - "download.js"
Cohesion: 0.70
Nodes (4): crc(), download(), embedPortable(), makeZip()

### Community 23 - "drawNetwork"
Cohesion: 0.40
Nodes (5): drawNetwork(), netFocus(), netSearch(), netTransform(), zoomNet()

## Knowledge Gaps
- **13 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `dag()` connect `go` to `index.html.script-2.js`, `insurance-universe.html.script-2.js`, `s`?**
  _High betweenness centrality (0.056) - this node is a cross-community bridge._
- **Should `index.html.script-2.js` be split into smaller, more focused modules?**
  _Cohesion score 0.0392156862745098 - nodes in this community are weakly interconnected._
- **Why does `focus()` connect `insurance-universe.html.script-2.js` to `go`?**
  _High betweenness centrality (0.055) - this node is a cross-community bridge._
- **Should `insurance-universe.html.script-2.js` be split into smaller, more focused modules?**
  _Cohesion score 0.09274193548387097 - nodes in this community are weakly interconnected._
- **Why does `s()` connect `s` to `index.html.script-2.js`, `el360`, `go`, `apply`, `el`, `drawNetwork`?**
  _High betweenness centrality (0.013) - this node is a cross-community bridge._
- **Should `prepare_graphify.py` be split into smaller, more focused modules?**
  _Cohesion score 0.10582010582010581 - nodes in this community are weakly interconnected._
- **Should `architecture-graph.js` be split into smaller, more focused modules?**
  _Cohesion score 0.12418300653594772 - nodes in this community are weakly interconnected._