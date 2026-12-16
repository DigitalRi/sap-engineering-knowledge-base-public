---
id: SAP-DM-FULL-VS-GENERIC-DELTA-VS-CDC-EXTRACTION-001
title: Full vs generic delta vs CDC extraction
domain: DM
type: matrix
difficulty: advanced
priority: P1
prerequisites:
- SAP-CDS-CDC-001
- SAP-DATA-REPLICATION-001
- SAP-CDS-ASSOCIATIONS-001
deployment_models:
- BTP_ABAP_ENVIRONMENT
- ECC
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
- full-delta-cdc
sources:
- SRC-CDS-008
- SRC-DATA-006
- SRC-CDS-001
- SRC-CDS-003
---

# Full vs generic delta vs CDC extraction

## Scenario and assumptions

> **Assumption:** A planning feed needs article variants, status removals and language-dependent labels. Treat this as an illustrative choice, not a compatibility claim. Record product/edition, FPS/SPS or tenant version, ABAP language version where relevant, Clean Core target, data residency and named business owner before use.

**Pass/fail gate:** Specify keys, delete semantics, deterministic mappings and subscriber support before choosing a delta mode. A blocked option is ineligible regardless of its score.

## Weighted trade-offs

> **Recommendation:** Illustrative scores use 1 (weak), 2 (acceptable), 3 (strong). Columns score functional fit (35%), transaction/security/performance at target volume (30%), delivery and operating effort (20%), and lifecycle/upgrade/ownership (15%). Re-score with evidence; gaps are not neutral scores.

| Option | Strength | Trade-off | Scores (ordered) | Weighted / 3 |
| --- | --- | --- | --- | --- |
| Full snapshot | simple recovery and complete comparisons for small datasets | recurring transfer and staging cost | 2 / 3 / 3 / 2 | 2.50 |
| Generic delta | useful where a trustworthy changed timestamp covers all required changes | use overlap, dedupe and explicit deletion strategy | 3 / 2 / 2 / 2 | 2.35 |
| CDC | captures qualifying underlying changes for supported mappings | join shape, operational overhead and release restrictions | 3 / 3 / 1 / 2 | 2.45 |

## Decision and reversal condition

> **Recommendation:** Use a full snapshot for a small season master; choose CDC for larger variant facts only after an insertion/update/delete proof and supported join mapping.

## Target-system checks

> **Unverified:** No benchmark, release-state check, entitlement or deployment is implied. Test child-only and language changes, physical and logical deletes, reinitialization and consumer reconciliation. Do not assume a view entity supports the desired annotations.

- Compare one-time implementation, licenses/entitlements, infrastructure, monitoring and multi-year support. Confirm the tenant/contract and owner, not a public list price.
- Capture the target release and evidence in an ADR; verify the chosen auth model, rollback path and who responds after a failed deploy.
- Source links describe mechanisms and product scope. The scenario, scores and recommendation are engineering judgment.

## Practise or review these modules

- [CDS-based extraction, ODP and change data capture (CDC)](../05-CDS/06-cds-extraction-and-cdc.md) (SAP-CDS-CDC-001)
- [Extraction and replication from SAP: ODP, CDS extraction and CDC, SLT, Datasphere replication flows, data products and APIs - decision matrix](../11-Data-Analytics/05-extraction-and-replication-decision-matrix.md) (SAP-DATA-REPLICATION-001)
- [CDS associations, compositions and path expressions](../05-CDS/02-associations-and-path-expressions.md) (SAP-CDS-ASSOCIATIONS-001)

## Sources

- [Analytics Annotations (ABAP Platform, CDS annotation reference)](https://help.sap.com/docs/ABAP_PLATFORM_NEW/cc0c305d2fab47bd808adcad3ca7ee9d/c2dd92fb83784c4a87e16e66abeeacbd.html) (SRC-CDS-008)
- [Working with Replication Flows (SAP Learning, Exploring SAP Datasphere)](https://learning.sap.com/courses/exploring-sap-datasphere-1/working-with-replication-flows_f38ca7cf-56b7-43a0-a8ae-62da2e0613b2) (SRC-DATA-006)
- [ABAP Keyword Documentation (latest) - ABAP CDS chapters](https://help.sap.com/doc/abapdocu_latest_index_htm/latest/en-us/index.htm) (SRC-CDS-001)
- [ABAP Keyword Documentation - CDS View Entity, cardinality](https://help.sap.com/doc/abapdocu_latest_index_htm/latest/en-us/ABENCDS_CARDINALITY_V2.html) (SRC-CDS-003)
