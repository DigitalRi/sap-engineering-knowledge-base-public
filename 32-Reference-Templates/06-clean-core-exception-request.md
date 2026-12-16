---
id: SAP-TMPL-CLEAN-CORE-EXCEPTION-001
title: Clean Core exception request template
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
tags: [template, clean-core, exception, retirement]
sources: [SRC-CC-002, SRC-CC-003]
---

# Clean Core exception request template

Use only where the target platform and organizational policy allow an
exception. Approval cannot enable a dependency forbidden by the platform.

## Copy and fill in

| Decision field | Fill in |
| --- | --- |
| Narrow scope | [request ID/status, object and dependency, actual/pending level, calling use case, target landscape and change scope] |
| Necessity | [impact and deadline; why standard, released alternative, redesign, downgrade or deferral cannot meet the need; evidence per option] |
| Risk and controls | [security, upgrade, data and transaction risk; bounded caller/use, ATC finding scope, monitoring, regression checks] |
| Rollback and expiry | [owner, rollback path, expiry date, triggers that end or reopen it, migration milestone and acceptance] |
| Decision | [approver roles, evidence reviewed, approve/deny/defer, compensating controls and next review date] |

## Worked example: temporary read-only legacy reporting adapter

> **Illustrative:** Fictional exception request, not approved or executed.

| Decision field | Example entry |
| --- | --- |
| Narrow scope | EX-04, Requested. One existing Standard ABAP reporting adapter in Private Edition, read only; exact target classification pending. No new consumers and no direct writes. |
| Necessity | Audit export is due before redesign. The team must demonstrate the standard export lacks one required attribute; released successor and manual sample remain under evaluation. |
| Risk and controls | Internal interface can change on upgrade; keep call isolated, enforce existing role restrictions, record exact ATC finding and compare fixture output before each upgrade. |
| Rollback and expiry | Report owner can disable adapter and switch to reviewed manual extraction; proposed expiry 60 days from acceptance or before the next upgrade, whichever comes first. Remove once validated successor yields matching totals and access behavior. |
| Decision | Deferred: no exemption until architecture confirms policy fit and security, process and upgrade owners approve the controlled fallback and expiry. |

See [Clean Core exception vs alternative](../25-Decision-Matrices/21-clean-core-exception-vs-alternative.md)
and [ATC governance](../03-Clean-Core/02-atc-clean-core-governance.md).
