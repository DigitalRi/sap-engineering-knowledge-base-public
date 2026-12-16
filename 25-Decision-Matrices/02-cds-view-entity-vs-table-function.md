---
id: SAP-DM-CDS-VIEW-ENTITY-VS-TABLE-FUNCTION-001
title: CDS view entity vs table function
domain: DM
type: matrix
difficulty: advanced
priority: P1
prerequisites:
- SAP-CDS-VIEW-ENTITIES-001
- SAP-CDS-TABLE-FUNCTIONS-001
- SAP-HANA-CDS-PERF-001
deployment_models:
- BTP_ABAP_ENVIRONMENT
- S4HANA_ON_PREMISE
- S4HANA_PRIVATE_CLOUD
- S4HANA_PUBLIC_CLOUD
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: '2026-12-15'
review_frequency: quarterly
volatility: moderate
tags:
- decision-matrix
- view-entity-table-function
sources:
- SRC-CDS-001
- SRC-CDS-002
- SRC-CDS-020
- SRC-HANA-006
- SRC-CDS-003
---

# CDS view entity vs table function

## Scenario and assumptions

> **Assumption:** A retail analyst needs one valid price row per article and site with deterministic tie-breaking. Treat this as an illustrative choice, not a compatibility claim. Record product/edition, FPS/SPS or tenant version, ABAP language version where relevant, Clean Core target, data residency and named business owner before use.

**Pass/fail gate:** Stable tie rules; independently prove authorization and filter pushdown at the consuming layer. A blocked option is ineligible regardless of its score.

## Weighted trade-offs

> **Recommendation:** Illustrative scores use 1 (weak), 2 (acceptable), 3 (strong). Columns score functional fit (35%), transaction/security/performance at target volume (30%), delivery and operating effort (20%), and lifecycle/upgrade/ownership (15%). Re-score with evidence; gaps are not neutral scores.

| Option | Strength | Trade-off | Scores (ordered) | Weighted / 3 |
| --- | --- | --- | --- | --- |
| View entity | transparent joins and semantics when a valid declarative model suffices | ranking logic may require a redesign on the target release | 3 / 2 / 3 / 3 | 2.70 |
| CDS table function | candidate when verified platform-specific operations simplify ranking | SQLScript coupling and more complex plan review | 2 / 3 / 1 / 1 | 1.95 |

## Decision and reversal condition

> **Recommendation:** Agree whether the business wants to exclude ties or pick a winner first. Prefer a view entity if it expresses the contract; use a table function only after a targeted prototype.

## Target-system checks

> **Unverified:** No benchmark, release-state check, entitlement or deployment is implied. Fixture expired, overlapping, equal-priority and missing prices. Test client handling, empty input and filters; do not infer extraction eligibility.

- Compare one-time implementation, licenses/entitlements, infrastructure, monitoring and multi-year support. Confirm the tenant/contract and owner, not a public list price.
- Capture the target release and evidence in an ADR; verify the chosen auth model, rollback path and who responds after a failed deploy.
- Source links describe mechanisms and product scope. The scenario, scores and recommendation are engineering judgment.

## Practise or review these modules

- [CDS view entities and the modern CDS entity family](../05-CDS/01-cds-view-entities.md) (SAP-CDS-VIEW-ENTITIES-001)
- [CDS table functions](../05-CDS/08-cds-table-functions.md) (SAP-CDS-TABLE-FUNCTIONS-001)
- [CDS performance - stacking, joins, parameters, calculations and buffering](../07-HANA-Performance/04-cds-performance.md) (SAP-HANA-CDS-PERF-001)

## Sources

- [ABAP Keyword Documentation (latest) - ABAP CDS chapters](https://help.sap.com/doc/abapdocu_latest_index_htm/latest/en-us/index.htm) (SRC-CDS-001)
- [ABAP Keyword Documentation - News for ABAP Release 8.1x (release mapping and CDS news for 8.16)](https://help.sap.com/doc/abapdocu_latest_index_htm/latest/en-us/ABENNEWS-81.html) (SRC-CDS-002)
- [ABAP cheat sheet: AMDP (12_AMDP.md)](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/12_AMDP.md) (SRC-CDS-020)
- [Tools for performance analysis (ABAP Data Models guide, ABAP Cloud documentation)](https://help.sap.com/docs/abap-cloud/abap-data-models/tools-for-performance-analysis) (SRC-HANA-006)
- [ABAP Keyword Documentation - CDS View Entity, cardinality](https://help.sap.com/doc/abapdocu_latest_index_htm/latest/en-us/ABENCDS_CARDINALITY_V2.html) (SRC-CDS-003)
