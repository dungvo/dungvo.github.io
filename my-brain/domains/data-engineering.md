# Data engineering and architecture
Status: reusable design guidance; validate against actual platform and documentation.
- Define grain, keys, effective dates and lineage before dimension/fact modeling; test cardinality and point-in-time joins.
- Evaluate dimensional modeling, Data Vault and medallion as distinct approaches/layers, not universal prescriptions.
- CDC under read-only constraints: consider timestamp checkpoint with overlap, idempotent upserts and reconciliation. Timestamp may miss manual edits. Journal/log access, where permitted, can identify inserts, updates and deletes; confirm retention, sequencing, transaction boundaries and permissions.
- Physical record locators can change after reorganization; do not treat them as durable business keys. Re-fetch rows by stable key where possible; account for races and deletes. Full-row compare can detect divergence but has source load and snapshot-consistency costs.
- Use full snapshots for small tables if justified; for large tables benchmark incremental plus reconciliation. Record lag, completeness, duplicate rate and source impact. No guarantee of CDC correctness without evidence.
- Access governance: least privilege, masking where required, auditability and clear owners. Never put credentials in repository.
