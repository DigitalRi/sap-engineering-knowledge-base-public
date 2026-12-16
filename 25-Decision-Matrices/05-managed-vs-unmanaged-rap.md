---
id: SAP-DM-MANAGED-VS-UNMANAGED-RAP-001
title: Managed vs unmanaged RAP
domain: DM
type: matrix
difficulty: advanced
priority: P1
prerequisites:
- SAP-RAP-MANAGED-001
- SAP-RAP-UNMANAGED-001
- SAP-RAP-TESTING-001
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
- managed-unmanaged
sources:
- SRC-RAP-009
- SRC-RAP-010
- SRC-RAP-022
- SRC-RAP-023
- SRC-RAP-008
- SRC-RAP-015
---

# Managed vs unmanaged RAP

## Scenario and assumptions

> **Assumption:** A new approval BO has custom persistence; a second proposal reuses an existing save engine. Treat this as an illustrative choice, not a compatibility claim. Record product/edition, FPS/SPS or tenant version, ABAP language version where relevant, Clean Core target, data residency and named business owner before use.

**Pass/fail gate:** No nested commit in the RAP-controlled transaction; demonstrate authorization, locks and failed-save behavior. A blocked option is ineligible regardless of its score.

## Weighted trade-offs

> **Recommendation:** Illustrative scores use 1 (weak), 2 (acceptable), 3 (strong). Columns score functional fit (35%), transaction/security/performance at target volume (30%), delivery and operating effort (20%), and lifecycle/upgrade/ownership (15%). Re-score with evidence; gaps are not neutral scores.

| Option | Strength | Trade-off | Scores (ordered) | Weighted / 3 |
| --- | --- | --- | --- | --- |
| Managed | framework owns standard transactional handling for suitable new persistence | bespoke save logic may not fit | 3 / 3 / 3 / 3 | 3.00 |
| Managed with unmanaged save | keeps managed interaction where supported | team owns persistence logic and save-sequence adaptation | 2 / 3 / 2 / 2 | 2.30 |
| Unmanaged | accommodates an existing behavior implementation with a compatible transaction contract | more buffering, locking and error handling to maintain | 2 / 2 / 1 / 2 | 1.80 |

## Decision and reversal condition

> **Recommendation:** Use managed for the new persistence scenario; only choose unmanaged when a reviewed legacy invariant makes it necessary.

## Target-system checks

> **Unverified:** No benchmark, release-state check, entitlement or deployment is implied. Read before save, force a failure in one child, and verify nothing partial commits. Check the supported implementation type in the target release.

- Compare one-time implementation, licenses/entitlements, infrastructure, monitoring and multi-year support. Confirm the tenant/contract and owner, not a public list price.
- Capture the target release and evidence in an ADR; verify the chosen auth model, rollback path and who responds after a failed deploy.
- Source links describe mechanisms and product scope. The scenario, scores and recommendation are engineering judgment.

## Practise or review these modules

- [Building a managed RAP business object end to end](../06-RAP/02-managed-business-objects.md) (SAP-RAP-MANAGED-001)
- [Unmanaged RAP, unmanaged save and wrapping legacy BAPIs](../06-RAP/06-unmanaged-and-legacy-wrapping.md) (SAP-RAP-UNMANAGED-001)
- [Testing RAP business objects with ABAP Unit and test doubles](../06-RAP/10-rap-testing.md) (SAP-RAP-TESTING-001)

## Sources

- [ABAP Keyword Documentation - ABAP RAP Business Objects](https://help.sap.com/docs/abap-cloud/abap-keywords-standard-abap/abap-rap-business-objects) (SRC-RAP-009)
- [ABAP Keyword Documentation - ABAP for RAP Business Objects](https://help.sap.com/docs/abap-cloud/abap-keywords-standard-abap/abap-for-rap-business-objects) (SRC-RAP-010)
- [Implement a Wrapper for the Create Purchase Requisition (BAPI_PR_CREATE) function module](https://developers.sap.com/tutorials/abap-s4hanacloud-purchasereq-create-wrapper) (SRC-RAP-022)
- [Integrate the Wrapper into the Shopping Cart RAP BO](https://developers.sap.com/tutorials/abap-s4hanacloud-purchasereq-integrate-wrapper) (SRC-RAP-023)
- [Test (RAP development guide), including Used Frameworks and Tools and managed scenario test examples](https://help.sap.com/docs/abap-cloud/abap-rap/test) (SRC-RAP-008)
- [ABAP cheat sheet - ABAP for RAP: Entity Manipulation Language (ABAP EML)](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/08_EML_ABAP_for_RAP.md) (SRC-RAP-015)
