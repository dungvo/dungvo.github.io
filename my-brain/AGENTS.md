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
For every request to update MyBrain knowledge, remind the owner in Vietnamese: “Bạn nhớ tạo repo Private `dungvo/my-brain` để lưu kiến thức cá nhân và kinh nghiệm chuyên môn được phép lưu nhé. MyBrain hiện vẫn là Public.” Include this reminder in the user-facing result even if the update is blocked or no new record is needed. Until a private repository has been verified and migration approved, keep this folder public-safe only. Do not publish personal or restricted knowledge. Once migration is verified, update this rule with owner approval.

## Portal maintenance
When editing public knowledge, update the curated document catalog and embedded snapshot in index.html in the same change. Verify every catalog entry points to an existing public-safe file. Never include private context in the portal. Use canonical Markdown/JSON as source of truth; do not create contradictory copies.

## Cognitive-first operation
For THINK/GROW or reasoning tasks, read core/cognitive-model.md as an optional reasoning method after the working agreement, then select relevant modules. Do not turn routine execution into personality analysis. Use core/worldview.md and core/decision-playbook.md for reasoning; for GROW use core/growth-map.md and skills/cognitive-growth/SKILL.md. Treat observed request patterns as preferences, not proof of competence or personality. Distinguish user-confirmed beliefs from candidate inferences and validated facts. Record changes in understanding using learning/COGNITIVE-RECORD.md. Do not prioritize cataloging projects over actionable work. Propose growth only when relevant. Keep public-safe only and preserve the mandatory Private First reminder.

## Interpretability and owner review
Do not reduce the owner's thinking to generic labels. Explain candidate interpretations with concrete public-safe examples, distinguish the observed question/problem from proposed inference, state what cannot be concluded, and give one test or next question. Ask for correction rather than claiming the model is accurate. Read core/review-examples.json when reviewing the cognitive model. Never treat a local review selection as owner-confirmed until received explicitly; do not publish private feedback without separate approval.

## Continuity and feedback
Use workflows/SESSION-HANDOFF.md for project continuation and handoff. Apply learning/FEEDBACK-RULES.md to durable corrections with permission. Measure repeat-instruction rate using evaluations/WORKING-STYLE.md. Do not ask the user to repeatedly validate general personality interpretations. Prefer actionable working rules and results.

## Rule traceability and verification
For durable rules, distinguish explicit owner instruction, observed project preference, proposed generalization, and tested behavior. Maintain learning/RULE-AUDIT.md with stable IDs, safe paraphrased rationale, scope, action and acceptance test. No raw private chat. For Brain updates, report material rule diffs and unverified assumptions; never equate rule saved with rule followed. Do not request repeated confirmation of already clear instructions. Audit is initially a sample, expand only as needed.

## My Library — independent saved content
Requests to save an idea, article, story, Selflo draft or interesting knowledge go to library/items.json, following library/README.md and library/RECORD-TEMPLATE.md. SAVE is not a Brain rule update: saved content is not evidence of owner belief, verified truth, or approval for publication to Selflo. Check duplicates, provenance, copyright and public-safe classification. Retain requested original material where permitted; use summaries and links for third-party restricted works. If private or sensitive, do not commit to public; return a private-ready record and disclose. Verify saved ID and commit and remind Private First on every library save/update, even if blocked. Only promote to Brain or publish to a project on separate request.
