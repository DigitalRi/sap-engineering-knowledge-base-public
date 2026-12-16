---
id: SAP-DM-ODATA-V2-VS-ODATA-V4-001
title: OData V2 vs OData V4
domain: DM
type: matrix
difficulty: advanced
priority: P1
prerequisites:
- SAP-RAP-ODATA-001
- SAP-RAP-DRAFT-001
- SAP-CAP-UI5-FIORI-001
deployment_models:
- BTP_ABAP_ENVIRONMENT
- BTP_CLOUD_FOUNDRY
- BTP_KYMA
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
- odata-v2-v4
sources:
- SRC-RAP-006
- SRC-RAP-007
- SRC-RAP-004
- SRC-RAP-005
- SRC-CAP-011
- SRC-CAP-017
---

# OData V2 vs OData V4

## Scenario and assumptions

> **Assumption:** A new app has draft interactions, but a deployed partner client understands only the older contract. Treat this as an illustrative choice, not a compatibility claim. Record product/edition, FPS/SPS or tenant version, ABAP language version where relevant, Clean Core target, data residency and named business owner before use.

**Pass/fail gate:** Capture supported UI/runtime/binding matrix, partner client compatibility and metadata/content semantics. A blocked option is ineligible regardless of its score.

## Weighted trade-offs

> **Recommendation:** Illustrative scores use 1 (weak), 2 (acceptable), 3 (strong). Columns score functional fit (35%), transaction/security/performance at target volume (30%), delivery and operating effort (20%), and lifecycle/upgrade/ownership (15%). Re-score with evidence; gaps are not neutral scores.

| Option | Strength | Trade-off | Scores (ordered) | Weighted / 3 |
| --- | --- | --- | --- | --- |
| V2 binding | preserves the known client contract where available | feature ceiling and a future migration | 2 / 3 / 3 / 2 | 2.50 |
| V4 binding | preferred for a new consumer when required draft/UI capabilities are available | protocol change is not transparent to existing clients | 3 / 2 / 2 / 3 | 2.50 |
| Time-boxed dual contracts | isolates existing client from migration | doubles contract, ownership and monitoring effort | 3 / 3 / 1 / 2 | 2.45 |

## Decision and reversal condition

> **Recommendation:** Pilot V4 for the new UI. Keep V2 for the partner only under a measurable sunset agreement.

## Target-system checks

> **Unverified:** No benchmark, release-state check, entitlement or deployment is implied. Test paging, key format, updates with concurrency metadata, errors, value helps, draft, and partner client regression.

- Compare one-time implementation, licenses/entitlements, infrastructure, monitoring and multi-year support. Confirm the tenant/contract and owner, not a public list price.
- Capture the target release and evidence in an ADR; verify the chosen auth model, rollback path and who responds after a failed deploy.
- Source links describe mechanisms and product scope. The scenario, scores and recommendation are engineering judgment.

## Practise or review these modules

- [Services, OData V4 and SAP Fiori elements for RAP](../06-RAP/08-odata-v4-and-fiori-elements.md) (SAP-RAP-ODATA-001)
- [Draft handling in RAP](../06-RAP/04-draft-handling.md) (SAP-RAP-DRAFT-001)
- [SAPUI5 and SAP Fiori elements essentials for CAP and RAP developers](../09-CAP-Fullstack/05-sapui5-and-fiori-elements.md) (SAP-CAP-UI5-FIORI-001)

## Sources

- [Service Binding (RAP development guide)](https://help.sap.com/docs/abap-cloud/abap-rap/service-binding) (SRC-RAP-006)
- [Side Effects (RAP development guide)](https://help.sap.com/docs/abap-cloud/abap-rap/side-effects) (SRC-RAP-007)
- [Draft (RAP development guide)](https://help.sap.com/docs/abap-cloud/abap-rap/draft) (SRC-RAP-004)
- [Collaborative Draft (RAP development guide)](https://help.sap.com/docs/abap-cloud/abap-rap/collaborative-draft) (SRC-RAP-005)
- [CAP documentation (capire): Serving SAP Fiori UIs](https://cap.cloud.sap/docs/guides/uis/fiori) (SRC-CAP-011)
- [npm registry metadata for SAP Cloud SDK for JavaScript (@sap-cloud-sdk/http-client) and OpenUI5 (@openui5/sap.m)](https://registry.npmjs.org/@sap-cloud-sdk/http-client) (SRC-CAP-017)
