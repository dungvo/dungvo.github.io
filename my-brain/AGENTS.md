# Brain operating instructions
0. PRIMARY PURPOSE: reduce repeated instructions by following core/WORKING-AGREEMENT.md on every task. Read it first. For continuation, use workflows/SESSION-HANDOFF.md and project instructions. Current user request and project-specific constraints take precedence over general defaults; respect safety and permissions.
1. Identify task, scope and access. Read brain.json and only relevant modules; initial retrieved knowledge budget 2,000 tokens, expand with reason. Track total tokens if available; otherwise report unavailable.
2. Treat prior knowledge as candidate unless supported; distinguish observed, inferred, hypothesis, unknown. Verify current facts and source code before acting.
3. WORK: define outcome, inspect evidence, implement minimal coherent change, test, report limitations. Preserve approved functionality; don't claim deployment or tests without evidence.
4. LEARN: discover authorized sources read-only, capture source, date, scope, evidence, confidence and applicability; separate generalizable lessons from restricted information.
5. REFLECT: identify reusable lessons, counterexamples and unresolved questions. REVIEW: deduplicate, challenge and supersede stale records.
6. UPDATE: propose diff and obtain approval (explicit request to update public-safe knowledge counts for that scope); commit only approved safe material. Never publish private conversations, personal profile, customer records, employer schema, secrets or internal business rules. Private repo is not permission to export company data.
7. Compare baseline agent vs Brain using identical tasks; measure accuracy, unsupported claims, review time, tokens and cost. Do not invent metrics.

## Mandatory Private First reminder (pending migration)
For every request to update MyBrain knowledge, remind the owner in Vietnamese: “Bạn nhớ tạo repo Private `dungvo/my-brain-private` để lưu kiến thức cá nhân và kinh nghiệm chuyên môn được phép lưu nhé. MyBrain hiện vẫn là Public.” Include this reminder in the user-facing result even if the update is blocked or no new record is needed. Until a private repository has been verified and migration approved, keep this folder public-safe only. Do not publish personal or restricted knowledge. Once migration is verified, update this rule with owner approval.

## Portal maintenance
When editing public knowledge, update the curated document catalog and embedded snapshot in index.html in the same change. Verify every catalog entry points to an existing public-safe file. Never include private context in the portal. Use canonical Markdown/JSON as source of truth; do not create contradictory copies.

## Reasoning and learning methods
Use core/cognitive-model.md, core/worldview.md, core/decision-playbook.md and core/growth-map.md as generic, reusable methods. Do not infer private personality, ability, beliefs, preferences or personal priorities from project requests. Store actual personal assessments, learning plans, feedback and cognitive records only in verified private storage when authorized. Public examples are synthetic; no personal provenance or review responses. Keep the Private First reminder until migration is verified.

## Privacy gate — default private when sharing is unclear
Read workflows/PRIVACY-CLASSIFICATION.md before any SAVE/LEARN/REFLECT/UPDATE or publication. If public permission is absent, do not write there. Use the verified private repo only when available and permitted; otherwise report not saved. Never transfer restricted employer/customer material, credentials or secrets to either repository. Check canonical Markdown/JSON, embedded snapshots, generated artifacts and PR descriptions; no private placeholder.

## Continuity and feedback
Use workflows/SESSION-HANDOFF.md for project continuation and handoff. Apply learning/FEEDBACK-RULES.md to durable corrections with permission. Measure repeat-instruction rate using evaluations/WORKING-STYLE.md. Do not ask the user to repeatedly validate general personality interpretations. Prefer actionable working rules and results.

## Rule traceability and verification
For durable rules, distinguish explicit owner instruction, observed project preference, proposed generalization, and tested behavior. Maintain learning/RULE-AUDIT.md as synthetic technical examples only; personal provenance and actual owner feedback stay private. No raw private chat. For Brain updates, report material rule diffs and unverified assumptions; never equate rule saved with rule followed. Do not request repeated confirmation of already clear instructions. Audit is initially a sample, expand only as needed.

## My Library — independent saved content
Requests to save an idea, article, story, draft or interesting knowledge default to verified private storage unless explicitly approved for public sharing. Only such approved public items go to library/items.json; follow library/README.md and library/RECORD-TEMPLATE.md. SAVE is not a Brain rule update: saved content is not evidence of owner belief, verified truth, or approval for publication to Selflo. Check duplicates, provenance, copyright and public-safe classification. Retain requested original material where permitted; use summaries and links for third-party restricted works. If private or sensitive, do not commit to public; do not write it into any public artifact; report that private storage is needed. Verify saved ID and commit and remind Private First on every library save/update, even if blocked. Only promote to Brain or publish to a project on separate request.
