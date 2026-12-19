---
name: dungvo-data-engineering
description: Design and verify maintainable data pipelines, CDC and analytical models using contracts, idempotency, testable data quality and operational evidence.
---

# Data engineering

Use only authorized source metadata and synthetic/sanitized test data. Before writing code establish source/target ownership, grain, schema, key, volume/freshness SLA, change capture capabilities, checkpoint, deletion semantics and security boundary.

- Decide full load vs incremental using evidence. A timestamp alone is insufficient when updates do not reliably change it; do not assume a physical row identifier is stable. Where supported, use durable log offsets or documented composite checkpoints and verify insert/update/delete, duplicate, late arrival, replay and out-of-order behavior.
- Define source-to-target mapping, data types, timezone, null/error policy, schema evolution, privacy classification and reconciliation. Keep secrets out of source; use least-privilege connections. Do not perform unauthorized writes to source.
- Implement a thin pipeline with deterministic idempotency (stable keys/dedup, transactional checkpoint after sink success), retry and restart, observability (freshness, lag, row counts, rejects), and a backfill strategy.
- Test with local fixtures: normal, null/duplicate, failure between write/checkpoint, restart, delete, schema drift, reconciliation (source/sink counts and totals where meaningful). Specify expected result and quantify measured outcomes rather than claiming exact-once from design alone.
- Record ADR, contract, runbook, commands, limitations and owner decisions. Keep organization/customer schema, credentials and operational data in authorized storage, never public Brain.

Example: source trigger/log offset unavailable -> document missing evidence; choose supported CDC or snapshot-diff approach and make delete/replay limitations visible. Do not pretend a read-only integration has change logs.
