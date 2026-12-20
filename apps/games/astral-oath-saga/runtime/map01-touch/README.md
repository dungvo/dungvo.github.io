## Map 1 · Touch input

[Play](https://dungvo.github.io/apps/games/astral-oath-saga/map-1/?v=7cbc9dab) · [Source CI](https://github.com/dungvo/dungvo.github.io/actions/runs/50651014057) · [Checks](tests.txt)

The previous input handler assumed that the first contact always had index 0. The Godot 4.4.1 [Web input handler](https://github.com/godotengine/godot/blob/4.4.1-stable/platform/web/display_server_web.cpp) forwards the browser identifier. Replaying 1, 42 and 901 left the opening unchanged on the previous code. On this revision, the first contact owns the gesture until its matching release or cancellation. Mouse clicks, dragging and keyboard controls stay available.

Reproduce with the real scene in tests/test_coastal_touch.gd. In the Chrome smoke test we dispatch DOM touches with selected identifiers to the canvas. The test also exercises ordinary Playwright touchscreen taps after a page reload. This emulates a phone and does not prove behavior on a physical iPhone.

### Runtime evidence

Previous public opening from [run 50648890837](https://github.com/dungvo/dungvo.github.io/actions/runs/50648890837), captured before input. The failed input sequence is recorded separately in tests.txt.

![Previous introduction](before-opening.png)

Current Web export at the same framing, followed by the nonzero-ID sequence.

![Tap cue](touch-opening.png)
![Selection](touch-selected.png)
![Medicine dialogue](touch-visit.png)

Release source `7cbc9dab498296d5e21859c128a94e20ed633bfa` · Preview files commit `4e3553a5c020bc0146f139a5debe252ecbd1a40f`. No merge. Full Map 1 acceptance pending.
