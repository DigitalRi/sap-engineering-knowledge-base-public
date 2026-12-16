---
id: SAP-DM-FIORI-ELEMENTS-VS-FREESTYLE-SAPUI5-001
title: Fiori elements vs freestyle SAPUI5
domain: DM
type: matrix
difficulty: advanced
priority: P1
prerequisites:
- SAP-CAP-UI5-FIORI-001
- SAP-RAP-ODATA-001
- SAP-SEC-AUTH-001
deployment_models:
- BTP_ABAP_ENVIRONMENT
- BTP_CLOUD_FOUNDRY
- BTP_KYMA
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
- fiori-elements-ui5
sources:
- SRC-CAP-011
- SRC-CAP-017
- SRC-RAP-006
- SRC-RAP-007
- SRC-SEC-010
- SRC-SEC-011
---

# Fiori elements vs freestyle SAPUI5

## Scenario and assumptions

> **Assumption:** Warehouse users need list/detail management plus a handheld scanning flow. Treat this as an illustrative choice, not a compatibility claim. Record product/edition, FPS/SPS or tenant version, ABAP language version where relevant, Clean Core target, data residency and named business owner before use.

**Pass/fail gate:** Test target UI5 version, devices, accessibility and binding compatibility; backend authorization is non-negotiable. A blocked option is ineligible regardless of its score.

## Weighted trade-offs

> **Recommendation:** Illustrative scores use 1 (weak), 2 (acceptable), 3 (strong). Columns score functional fit (35%), transaction/security/performance at target volume (30%), delivery and operating effort (20%), and lifecycle/upgrade/ownership (15%). Re-score with evidence; gaps are not neutral scores.

| Option | Strength | Trade-off | Scores (ordered) | Weighted / 3 |
| --- | --- | --- | --- | --- |
| Fiori elements | standard enterprise patterns largely driven by metadata | nonstandard scanning may strain the template | 3 / 2 / 3 / 3 | 2.70 |
| Flexible extension | standard page plus constrained custom component | supported extension points and UI lifecycle to maintain | 3 / 3 / 2 / 2 | 2.65 |
| Freestyle UI5 | explicit control of interaction and layout | more accessibility, tests and upgrade work | 2 / 3 / 1 / 2 | 2.10 |

## Decision and reversal condition

> **Recommendation:** Use Fiori elements for desk operations and prototype the scanner before choosing a flexible extension or separate freestyle UI.

## Target-system checks

> **Unverified:** No benchmark, release-state check, entitlement or deployment is implied. Time a scan-to-confirm workflow, test keyboard/touch, error handling, and two user roles; never rely on UI visibility for security.

- Compare one-time implementation, licenses/entitlements, infrastructure, monitoring and multi-year support. Confirm the tenant/contract and owner, not a public list price.
- Capture the target release and evidence in an ADR; verify the chosen auth model, rollback path and who responds after a failed deploy.
- Source links describe mechanisms and product scope. The scenario, scores and recommendation are engineering judgment.

## Practise or review these modules

- [SAPUI5 and SAP Fiori elements essentials for CAP and RAP developers](../09-CAP-Fullstack/05-sapui5-and-fiori-elements.md) (SAP-CAP-UI5-FIORI-001)
- [Services, OData V4 and SAP Fiori elements for RAP](../06-RAP/08-odata-v4-and-fiori-elements.md) (SAP-RAP-ODATA-001)
- [ABAP authorization concept - authorization objects, roles, AUTHORITY-CHECK, and the ABAP Cloud IAM model](../16-Security/01-authorization-concept.md) (SAP-SEC-AUTH-001)

## Sources

- [CAP documentation (capire): Serving SAP Fiori UIs](https://cap.cloud.sap/docs/guides/uis/fiori) (SRC-CAP-011)
- [npm registry metadata for SAP Cloud SDK for JavaScript (@sap-cloud-sdk/http-client) and OpenUI5 (@openui5/sap.m)](https://registry.npmjs.org/@sap-cloud-sdk/http-client) (SRC-CAP-017)
- [Service Binding (RAP development guide)](https://help.sap.com/docs/abap-cloud/abap-rap/service-binding) (SRC-RAP-006)
- [Side Effects (RAP development guide)](https://help.sap.com/docs/abap-cloud/abap-rap/side-effects) (SRC-RAP-007)
- [ABAP Keyword Documentation - Insufficient Authorization Checks](https://help.sap.com/docs/abap-cloud/abap-keywords-standard-abap) (SRC-SEC-010)
- [ABAP Keyword Documentation - Further Security Risks](https://help.sap.com/docs/abap-cloud/abap-keywords-standard-abap) (SRC-SEC-011)
