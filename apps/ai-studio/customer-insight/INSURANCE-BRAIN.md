# Insurance Customer Intelligence Brain
Status: proposed reusable knowledge pack, not trained model or production decision service. Public-safe synthetic examples only.

## Routing
Load this file for insurance customer questions; retrieve only relevant page/use-case rules. Keep company definitions separate and private. Do not load all documents by default. Start with a 2,000-token retrieved-knowledge budget; expand only with explicit reason. Track total input/output tokens, tool calls, latency and human corrections. Compare with baseline AI using identical tasks and source data.

## Core rules
- Party, policy, role, agent and interaction are different grains. PO/LA/BEN roles can overlap; deduplicate parties and use effective dates. Never infer family from shared policy.
- Active customer definition is company-specific; distinguish active PO/LA from beneficiaries and active policies. Reconcile opening + new/reactivated - lost = closing, with consistent cohorts.
- Purchase is not confirmed need; nonpurchase is not rejection without exposure. Sales mix is descriptive, not causal influence. Compare within segment/product/time/region and show sample sizes; confounding remains.
- Coverage is observable only with benefit data; adequacy requires verified needs/FNA. Missing data is unknown, not zero. Propensity is not suitability; MA meaning must be confirmed.
- Before an action: evidence, eligibility, consent, suitability, responsible owner and human review. Do not expose real customer data publicly. Do not optimize sales at expense of customer outcomes.
- Measure incremental outcomes with randomized or defensible comparison; record uncertainty, complaints, cancellations and persistency.

## Page contracts
### Executive overview (overview)
Question: Are we growing the customer base, not just policies?
Evidence/UI: Unique parties; active PO/LA; new vs lost customers; policy counts; definition and as-of date
Decision: Prioritize retention or acquisition; reconcile movement with source totals

### Customer 360 (customer)
Question: Who is this customer and what do we actually know?
Evidence/UI: Identity, roles, coverage, journey, payments, agent touchpoints; observed/inferred/unknown labels
Decision: Validate needs and provide appropriate service

### Relationship Explorer (network)
Question: Who influences the relationship?
Evidence/UI: PO/LA/BEN, agent, product and policy links; role, validity, verified vs inferred
Decision: Find responsible servicing agent; verify relationships before contact

### Segmentation (segment)
Question: Which groups require different support?
Evidence/UI: Lifecycle, payment behavior, persistency, product mix; cohort size and denominators
Decision: Select eligible cohorts; avoid treating segment as individual need

### Feature Store (features)
Question: What evidence supports decisions?
Evidence/UI: Feature definition, grain, timestamp, source, missingness, agent and exposure features
Decision: Approve usable signals and prevent leakage

### ML Intelligence (ml)
Question: What may happen next?
Evidence/UI: Lapse, churn, cross-sell and maturity scores; calibration, coverage, reason, model version
Decision: Prioritize review, not automatic sales; confirm MA definition

### Action Intelligence (action)
Question: What should we do, and did it help?
Evidence/UI: Evidence, action, responsible agent, consent, suitability, control group and outcomes
Decision: Approve service-first actions; measure incremental outcomes

### Data & ML Lineage (lineage)
Question: Can we trust the result?
Evidence/UI: Source-to-feature-to-score-to-action lineage; freshness and version
Decision: Trace errors and approve changes

### Data Workspace (workspace)
Question: What can we deliver with available data?
Evidence/UI: Source inventory, coverage, missing fields, data readiness and ownership
Decision: Agree data gaps and pilot scope

## Evidence object
Required: claim, status (observed/inferred/unknown), source, as_of, grain, population, denominator, limitations, owner. For recommendations add consent, eligibility, suitability, evidence references and approval status.

## Acceptance tests
1. One party with two active policies counts once as active customer under agreed definition.
2. BEN-only party is not silently classified as active PO/LA.
3. Agent A sells 80% health versus B 20%: report association only; request exposure and comparable cohorts.
4. Missing FNA: protection adequacy unknown; do not invent gap percentage.
5. High cross-sell score with missing consent: no outreach recommendation approved.
6. No control group: do not claim incremental revenue or causal impact.
7. Compare baseline AI vs brain on all cases; measure correctness, unsupported claims, tokens and review time before adoption.

## Source registry
Internal conceptual source: VISION.md (project hypotheses, not verified company rules). External candidates for licensed review: ACORD reference architecture and Life & Annuity standards; do not copy proprietary content without permission. Company glossary, schema, KPI owners and decision policies remain unverified.
