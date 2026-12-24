---
name: dungvo-continuous-improvement
description: Run an evidence-first implementation and recovery loop for authorized product changes and recurring development sessions. Use with project-specific AGENTS.md, handoffs, quality gates and accepted specs.
---

# Continuous Improvement (DungVo)

## Start
1. Identify repo, branch, exact baseline SHA, working tree and latest handoff; preserve unrelated work.
2. Read the project's governing instructions and select a small, end-to-end outcome with measurable acceptance criteria and a regression check. Classify task and respect owner approval gates.
3. Choose upstream skills on demand: context-engineering; spec-driven-development and planning-and-task-breakdown when requirements need them; incremental-implementation; test-driven-development; debugging-and-error-recovery; code-review-and-quality; documentation-and-adrs; git-workflow-and-versioning; constraint-driven-development only to supplement approved gates.
4. Existing project constitution, accepted specs, contracts and DoD take precedence. Use their canonical artifact locations, never create competing specs/ or CONSTRAINTS.md automatically. Do not install tooling, run external commands, delegate, merge, deploy, publish, or broaden permissions merely because upstream suggests it.

## Execute → verify → improve
- Capture baseline or reproduction, write focused assertions where appropriate, implement a coherent slice, run applicable checks, review diff and evidence.
- If verification fails, identify cause from logs, make the smallest corrective change and re-run failed checks plus regression. If a route is blocked, attempt a different authorized route or a valuable independent approved slice. Do not lower acceptance criteria or retry blindly.
- Respect the user's requested scope: implementation requests should produce implementation when feasible, but analysis/review-only requests remain read-only. Never invent a change just to claim a session passed.
- In a scheduled session, track what is new against baseline. No prior commit, placeholder, mockup, plan or stale test can be reported as a new playable/user-visible result.
- Finish on a dedicated branch with a reviewable diff/PR when authorized, not main. Separate static validation, runtime, CI, user acceptance, merge and deploy. If a check was blocked, record exactly which and why.

## Handoff / report
Goal and scope; base/result SHA and branch/PR; changed paths; acceptance criteria and observed evidence; exact tests and results; security/privacy/regression; failed attempts, remaining risks/owner gates; one next step. Never claim PASS for unrun checks. If no authorized implementation is possible, report BLOCKED rather than fabricating progress.

## Learning
Extract only generalizable, approved public-safe lessons; keep project/private details in their authorized repository. Measure outcomes over repeated comparable tasks; do not invent productivity gains.
