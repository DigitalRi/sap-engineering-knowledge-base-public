---
id: SAP-TMPL-SOLUTION-DESIGN-001
title: Solution design template
domain: TMPL
type: template
difficulty: intermediate
priority: n/a
deployment_models: [NOT_APPLICABLE]
clean_core_status: context_dependent
verification_status: expert_judgment
last_verified: '2026-12-16'
review_frequency: annual
volatility: stable
tags: [template, solution-design, system-boundaries, operating-model]
sources: [SRC-EA-004, SRC-PATTERN-017]
---

# Solution design template

Use this for an end-to-end design spanning components. Put contested decisions
in linked ADRs; keep interfaces, ownership and recovery in this document.

## Copy and fill in

| View | Fill in |
| --- | --- |
| Context | [Problem, users, business measures, scope, products/editions/releases, constraints and owners] |
| Alternatives | [Standard fit plus viable options; comparison by coupling, latency, authorization, operating cost and change risk] |
| Boundaries | [Component/runtime and owner, trust boundary, source of truth, data classification, retention] |
| Flows | [Normal request/event sequence, authentication/authorization, state and commit ownership, timeout/retry/duplicate behavior] |
| NFR and operations | [Expected load, SLO, RPO/RTO where needed, telemetry, on-call owner, alert and replay process] |
| Release plan | [Verification and test gates, cutover, backout, reconciliation, unresolved decisions with owners] |

## Worked example: shipment-status notifications

> **Illustrative:** Fictional design and targets; event availability and
> configuration are unverified.

| View | Example entry |
| --- | --- |
| Context | Notify an internal warehouse portal when a shipment changes. S/4HANA is authoritative; shipping events cannot block shipment saves. |
| Alternatives | Check standard notifications first. Prefer an asynchronous side-by-side consumer if a supported event meets freshness needs. Polling trades simplicity for load and delay; synchronous notifications couple delivery to save. |
| Boundaries | ERP owns shipment status; BTP consumer owns delivery checkpoints, not shipment data. Integration team operates the consumer; payload contains synthetic shipment reference and status only. |
| Flows | Committed event → consumer validates and deduplicates → portal notification. Retry transient failures within a cap; quarantine invalid payloads for reviewed replay. |
| NFR and operations | Proposed p95 under 60 s at 100 events/min; integration on-call alerted by oldest backlog age. Reconcile delivered notification IDs against the fixture stream after recovery. |
| Release plan | Verify event API, edition, entitlements and order/duplicate behavior. Canary with synthetic receivers and stop outbound delivery on alert; preserve checkpoints before backout. |

See [on-stack vs side-by-side](../25-Decision-Matrices/10-on-stack-vs-side-by-side.md),
[API vs event vs IDoc](../25-Decision-Matrices/09-api-vs-event-vs-idoc.md)
and [non-functional requirements](../19-Enterprise-Architecture/04-non-functional-requirements.md).
