# Why Customer Insight Matters in Insurance
**Business workshop & presentation playbook | 2026-12-12 | 25–30 minutes**

All profiles, products, agents, prices, scores and results below are fictional teaching examples, not company data or validated models. MA is assumed to mean maturity for illustration; confirm the business glossary. APE means annual premium equivalent, calculated using the agreed definition. Do not use personal or company-confidential records in the public repository.

## 1. Objective and narrative
Let Business experience a decision before introducing technology. By the end, the audience should understand why relevant customer evidence, product suitability and agent fit matter; why feedback is necessary; and why Phase 1 focuses on Customer Insight rather than claiming a complete Insurance Intelligence platform.

Opening: “Imagine you are an insurance adviser. You have time to contact only one of these two customers today. Which one do you choose, and why?” No information initially. Ask for A or B, confidence (1–5), and the reason. There is no objectively correct answer yet. This is a capacity-constrained prioritization exercise, not a directive to sell or exclude anyone.

## 2. Independent rounds (6 minutes)
Show only one row at a time; hide previous attributes and reset the choice. Capture A/B, reason and confidence. Ask why different people choose differently. Do not declare a winner.

| Signal | Customer A | Customer B | Facilitator prompt |
| --- | --- | --- | --- |
| Age | 32 | 45 | Does age alone establish a need? |
| Estimated purchase propensity | 75% | 40% | How was the score validated? |
| Maturity timing (MA) | 18 months away | 30 days away | What if the objective is maturity service? |
| Active policy count | 3 | 1 | Does more coverage mean sufficient coverage? |
| Policy ownership (alternative scenario) | Existing customer | Prospect without a known policy | Acquisition or retention? This is a separate pair, not a cumulative fact. |
| Historical APE from new sales | 24m VND | 8m VND | Does historical premium show affordability today? |
| Self-reported monthly income | 35m VND | 18m VND | What about obligations and disposable income? |
| Party type (alternative scenario) | Organization | Individual | Group vs individual product eligibility? Separate pair; individual age/income do not apply to an organization. |
| Household (self-reported) | Single, no dependents reported | Married, two dependents | Have needs actually been confirmed? |
| Occupation | Salaried office worker | Self-employed | Is cash flow stable? Do not stereotype. |
| Contact preference | Prefers messages | Prefers appointments | Can we contact them with consent? |
| Interaction | No reply after two messages | Requested a review | Is interest a request for purchase or service? |

Never use a subjective “easy to persuade” label. Replace it with observed engagement and stated preference. Never infer willingness, vulnerability or suitability from demographics. Unknown is not negative.

## 3. Cumulative rounds (5 minutes)
Use the same fictional individual A/B pair above; exclude the alternative scenarios.

- Round 1: A/B age only.
- Round 2: age + household. Ask what changed; needs remain hypotheses.
- Round 3: income + existing policies + maturity timing. Ask which objective matters.
- Round 4: add verified needs, affordability, interaction, consent and coverage. A has a sufficient protection plan for the need reviewed and has declined marketing; B has requested a policy review, has a verified protection gap, can afford at most 800k VND/month and consents to a service appointment. Illustrative propensity is not an actual prediction.
- Ask A/B again and ask if the new evidence changed the choice. In the final round, B is a defensible priority for a service review, not an automatic sale. In reality “neither / collect more information” must be permitted.

Learning: more relevant, reliable, timely evidence can improve decisions, but adding irrelevant, correlated, biased or stale features can make them worse. More confidence is not proof of more accuracy. Track votes and reason changes as workshop evidence of the experience, not business impact.

## 4. Change the product and objective (4 minutes)
Hold the profiles constant. Introduce fictional products:
- P1: protection plan, 600k/month, subject to benefit terms, eligibility, suitability and underwriting.
- P2: savings-oriented plan, 2m/month, subject to term, liquidity, affordability and suitability.
- S1: maturity consultation, no purchase required.

P1: B may merit a needs review; confirm gap, terms and underwriting. P2: do not recommend to B given stated budget; A has declined marketing. Neither is a valid outcome. S1: B is closer to maturity; service contact requires appropriate permission. Do not claim the fictional pricing represents real products.
Ask: “Same customers, different products and goals. Why did our decision change?”
Product Insight describes eligibility, benefits, exclusions, cost, lifecycle, target needs and validated outcomes. A product catalog is not itself insight. A policy is an issued contract instance, not the product definition.

## 5. Change the agent (3 minutes)
Ask Agent X and Agent Y in the audience to choose independently on the same customer/product evidence. Different choices reveal decision heterogeneity, not proof of relative effectiveness.
Fictional X specializes in protection and has experience serving customers through appointments; Y specializes in maturity consultations and digital follow-up. Compare B's service request with X or Y depending on the objective. Check licensing/authorization, existing servicing rights, consent, workload, channel/language preference, competence, conflict of interest and quality.
Do not optimize by sales mix alone; exposure, customer allocation, product access, agent tenure and other confounders can drive the observed pattern. Validate matching against comparable or randomized allocation where operationally acceptable, including persistency and complaints.
Decision: right customer + right product/service + right agent + right time/channel; suitability and service quality first. The customer is a person, not just a conversion target.

## 6. Insurance Insight vision (2 minutes)
```mermaid
flowchart TB
 C["Customer Insight<br/>Needs, lifecycle, behavior, relationships"] <--> I(("Insurance Insight<br/>Integrated understanding"))
 A["Agent Insight<br/>Expertise, relationship, service quality"] <--> I
 P["Product Insight<br/>Benefits, fit, eligibility, lifecycle"] <--> I
 C <-->|Trust, interactions, servicing| A
 A <-->|Expertise, availability, advice| P
 P <-->|Coverage, affordability, suitability| C
```
A policy links a product version to parties (PO/LA/BEN), effective dates, rights and servicing-agent history. A relationship graph must preserve role and time; do not infer family from shared policy. Insurance Insight is a proposed vision, not an existing integrated capability. Phase 1: customer identity, 360, relationship, segmentation, risk and needs hypotheses. Use agent/product context as data; dedicated Agent and Product Insight are later workstreams. Insurance Intelligence adds governed action, learning and outcome measurement to the insight vision.

## 7. Closed-loop Intelligence (3 minutes)
```mermaid
flowchart LR
 D(("Data")) -->|"Data Engineering + DS + Business SME: quality, analysis, validate"| I(("Insight"))
 I -->|"Business owner + DS + Compliance: approve suitability, strategy and assignment"| A(("Action"))
 A -->|"Agent / Operations + CRM: execute and log exposure, response"| R(("Result / Feedback"))
 R -->|"BI + DE + DS: measure, ingest, learn and monitor"| D
```
- Data → Insight: identity, observed facts, trends, hypotheses, confidence, lineage and validation. Example: repeated late payments; possible affordability issue, not confirmed cause.
- Insight → Action: business owns strategy and success metric; DS estimates opportunities; compliance approves permitted rules; agent reviews and offers suitable service.
- Action → Result: log assignment, actual contact, channel/time, treatment, response, no response, refusal, complaint, payment, cancellation. Agent executes; CRM/operations own recording.
- Result → Data: join events using party/policy/action IDs, timestamps and experiment assignment; BI measures outcomes, DE ingests, DS updates hypotheses and monitors drift. Do not automatically retrain on biased or incomplete feedback.
- Governance across all edges: data minimization, permissions, consent, auditability, explainability and human oversight. Roles are proposed, not confirmed organizational assignments.

Maturity check: data availability → descriptive analytics → validated insights → actionable workflow → measured incremental outcomes → governed learning. A dashboard or model score alone is not closed-loop intelligence. The current web prototype illustrates parts of this loop; production integrations and outcomes are unverified.

## 8. Live demo (4 minutes)
Open [Customer Insight](https://dungvo.github.io/apps/ai-studio/customer-insight/) (deployment not verified in this update).
1. Overview: what is the population and how many unique parties?
2. Customer 360: what is observed, inferred, unknown about A/B-type profiles?
3. Relationship Explorer: party–policy–product–agent links and roles.
4. Segmentation: who has different service needs; cohort denominator.
5. ML Intelligence: risk/propensity, drivers and model limitations, not proof of needs.
6. Action Intelligence / Business Cases: explain the proposed action, owner, consent and measurement.
7. Intelligence Loop: show the vision for capturing outcomes.
Do not assume specific fictional workshop A/B exists in current demo. All prototype metrics are synthetic. Avoid a lengthy feature tour; connect each screen to the opening question.

## 9. Business value, pilot and decision (3 minutes)
Choose a service-first use case, e.g. maturity review or lapse prevention, with business owner, defined cohort, eligible and consenting customers, baseline, comparable control group (randomized where feasible), action and observation window. Use intention-to-treat comparison. Agree sample size and duration with DS; no performance claim until measured.
- Primary: incremental retention/persistency or completed useful service reviews (define outcome and denominator).
- Secondary: conversion among suitable customers, incremental APE, cost per incremental outcome, agent time.
- Guardrails: opt-outs, complaints, cancellations, inappropriate recommendations, unequal treatment, early lapse.
- Example purely illustrative: treatment 16% vs control 12% conversion, +4 percentage points, +33.3% relative lift; equal 1,000 eligible customers per arm gives 40 additional conversions in treatment vs estimated baseline; assess uncertainty, costs and guardrails before scale. Not a forecast or proof.
- Example uplift: A 75% without action, 80% with action (+5 pp); B 20% without, 80% with (+60 pp). These are hypothetical conditional probabilities; uplift must be estimated from suitable intervention data. Respect suitability and consent before prioritization.
- Ask for a business owner, agreed pilot and KPI, access to approved data, and cross-functional commitment to record actions/outcomes.

Closing: “Customer Insight is not about having more customer data. It is about understanding customers well enough to make better, more responsible decisions and proving those decisions improve outcomes. Today we focus on Customer Insight; our longer-term vision connects customer, agent and product.”

## 10. Objections and answers
- “Our agents already understand customers.” Their relationship knowledge is valuable; complement it with reliable evidence, ask agents to validate hypotheses, and measure whether decisions improve.
- “We already have analytics.” Analytics describes patterns; insight interprets them with evidence and limits; intelligence operationalizes and evaluates action. The boundaries can overlap.
- “More attributes automatically make decisions better.” No; quality, relevance, freshness, consent, model validation and incremental value matter.
- “A high propensity means the customer needs the product.” No; propensity predicts behavior under historical conditions, not suitability, need or incremental treatment effect.
- “Why not build all three insights now?” Start with a scoped customer use case and shared entities; validate value, then extend to agent and product intelligence without claiming they already exist.
- “Can the demo prove ROI?” No; it demonstrates the workflow and hypotheses. Only a real pilot with reliable outcomes can demonstrate incremental value.

Related: [Vision & Knowledge](VISION.md), [Insurance Brain](INSURANCE-BRAIN.md), [README](README.md). This playbook complements, rather than replaces, existing architecture and demo guidance.

## Workshop extension: incentive context, evidence and foundations (2026-12-12)
After Agent X/Y, hold agents and customer groups constant and change the reward policy. A = three customers × 20m APE, easier contact, lower assumed persistency; B = one customer × 60m APE, harder contact, higher assumed persistency. Four fictional schemes: per customer 6m vs 2m; 10% total APE 6m vs 6m; 8m bonus for one policy ≥50m APE 0 vs 8m; 10% retained APE with hypothetical 50%/100% retention 3m vs 6m. Ask which choice changes if agent needs one more customer, 50m APE, or has a week left. If a product requires 50m annual premium, do not push it to customers with 20m budgets. Reward is conditional, not expected value; suitability and consent first. Business Context surrounds the Customer/Agent/Product triangle. Capture policy versions and agent progress at decision time; test bias and drift. Do not infer intent from observed sales.
Label the loop “Closed-loop Customer Intelligence Framework — adapted from PDSA, OODA, CRISP-DM and closed-loop analytics practices.” Not a verified formal standard. Explicit decision on Insight → Action. Show people/business, data, model, workflow, outcome and learning as complementary bottlenecks; no universal percentage ranking. In insurance, latent need, agent mediation, roles, complex product and slow outcomes make evidence and feedback especially critical. Start with service/retention pilot. See [illustrated chapters 12–14](vision.html#context-insight) and [source references](VISION.md#13-cơ-sở-của-closed-loop-customer-intelligence-framework).


## Presenter edition — 20 slides and deep understanding (2026-12-12)
The Vietnamese web reading edition is integrated into [Vision & Knowledge chapter 17](vision.html#presentation-master). Each of the 20 slides separates English on-screen keywords from Vietnamese speaker notes and demo cues. [Chapter 18](vision.html#presentation-qa) contains 71 reveal-on-demand questions and answers, linked bidirectionally to each slide. Use as a rehearsal guide; not a production or ROI claim. Existing English workshop material above is retained.
