# Cognitive record — ghi lại sự thay đổi trong tư duy
Mục đích: lưu thay đổi về cách hiểu/ra quyết định, không lưu lịch sử chat hoặc danh mục app.

## Record fields
ID; type (belief / question / decision / lesson / skill / growth); claim or question; previous understanding; new understanding; evidence and provenance; counterevidence; scope; status (proposed / owner-confirmed / evidence-verified / superseded); validation method; next action; revisit trigger; links to relevant canonical knowledge; sensitivity; updated_at.
Owner-confirmed means the owner endorses a preference or belief, not that a factual claim is true. Evidence-verified requires actual source/test and scope.
Never invent owner endorsement, exact quotations, personal details, experiment results or confidence percentages.

## Example synthetic
Question: Does faster AI-generated code reduce total delivery cost?
Previous: code generation is the main bottleneck.
New hypothesis: review and knowledge debt may dominate after generation becomes cheap.
Evidence needed: comparable tasks with/without AI, generation + review + repair time, defects, maintainability check.
Counterexample: small well-tested tasks with familiar code may benefit without extra debt.
Status: proposed. Next action: run a controlled comparison on a permitted nonconfidential task.
