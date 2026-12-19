---
name: dungvo-visual-regression
description: Validate a visual or animation change using actual baseline and candidate runtime captures, consistent scenarios and human-readable comparison.
---

# Visual regression

1. Record exact baseline SHA, candidate SHA, engine/browser version, device/viewport, resolution, scene, camera, inputs, seed/time if relevant. Use the same scenario and comparable conditions; document unavoidable differences.
2. Capture original runtime baseline before edit or from a verified baseline checkout. Capture candidate by running the updated application. Use video or consistent frame sequence for animation.
3. Inspect both artifacts; distinguish intended area changes from unintended clipping, overlap, unreadable UI, state mismatch or regressions. Check adjacent states, different viewport/theme where relevant, and performance only when measured.
4. Preserve artifacts in the approved evidence location or CI artifact with reproducible commands. Use approved tools for pixel comparisons; reproducible layout metrics support but do not replace visual review.
5. Report actual observations, baseline/candidate provenance, paths, what passed and what remains unverified. Mockups, image generation, screenshots of unrelated scenes, fabricated logs, or prior runs cannot substitute for fresh runtime evidence.

Do not capture or publish private notes, account data, credentials, or sensitive screenshots. Use sanitized fixtures. If no runtime available, mark visual verification BLOCKED; do not invent images.
