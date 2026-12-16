---
id: SAP-TMPL-DATA-RECONCILIATION-001
title: "Data reconciliation report template"
domain: TMPL
type: template
difficulty: intermediate
priority: n/a
prerequisites: [SAP-PROJECT-CDC-EXTRACTION-RECONCILIATION-001]
deployment_models: [NOT_APPLICABLE]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: expert_judgment
last_verified: '2026-12-16'
review_frequency: annual
volatility: stable
tags: [template, reconciliation]
sources: [SRC-DATA-006]
---

# Data reconciliation report template

Use this form after a migration, replication or integration checkpoint.
Compare the same business grain and time window, not only total counts.

## Blank form

| Field | Entry |
| --- | --- |
| Run and scope | Run reference, source and target versions, owners and consumers |
| Comparison point | Cutoff/timezone, source and target watermarks, lag and exclusions |
| Business grain | Keys, transforms, filters, units/currencies and rounding |
| Controls | Missing/extra/duplicate keys, totals by comparable group, deletions/reversals |
| Disposition | Each difference, owner, correction or rerun and tolerance |
| Evidence | Redacted repeatable comparison and acceptance authority |

| Check | Expected | Observed | Difference and explanation | Status |
| --- | --- | --- | --- | --- |
| Check ID/grain | Source/baseline | Target | Difference/cause | Pass / fail / pending |

## Filled example: Inventory snapshot at a matched cutoff

Fictional worksheet, not system output. Compare a 12:00 UTC batch at the
same processed-through watermark. Grain: item/location; unit EA. Zero
tolerance for missing or duplicate keys.

| Check | Expected | Observed (example) | Difference | Status |
| --- | --- | --- | --- | --- |
| Distinct keys | 100 | 99 | One missing key | Fail |
| Duplicate keys | 0 | 0 | None | Pass |
| Quantity, location A | 245 EA | 241 EA | Missing key provisionally accounts for 4 EA | Fail |
| Quantity, location B | 155 EA | 155 EA | None | Pass |

Hold acceptance. Data owner checks the missing key's mapping and event
disposition, reruns at the same cutoff, and validates the next batch.
Do not accept aggregate parity if a duplicate and missing key could
cancel out.

See the [CDC reconciliation project](../23-Hands-On-Projects/07-cdc-extraction-reconciliation.md)
and [SAP Learning: working with replication flows](https://learning.sap.com/courses/exploring-sap-datasphere-1/working-with-replication-flows_f38ca7cf-56b7-43a0-a8ae-62da2e0613b2) (SRC-DATA-006).
