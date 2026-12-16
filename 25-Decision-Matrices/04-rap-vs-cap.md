---
id: SAP-DM-RAP-VS-CAP-001
title: RAP vs CAP
domain: DM
type: matrix
difficulty: advanced
priority: P1
prerequisites:
- SAP-CAP-RAP-DECISION-001
- SAP-CAP-REMOTE-S4-001
- SAP-RAP-OVERVIEW-001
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
- rap-cap
sources:
- SRC-CAP-001
- SRC-CAP-002
- SRC-CAP-008
- SRC-CAP-007
- SRC-RAP-001
- SRC-RAP-009
---

# RAP vs CAP

## Scenario and assumptions

> **Assumption:** A supplier exception workflow spans two ERPs and owns its own comments, but must not duplicate the purchasing ledger. Treat this as an illustrative choice, not a compatibility claim. Record product/edition, FPS/SPS or tenant version, ABAP language version where relevant, Clean Core target, data residency and named business owner before use.

**Pass/fail gate:** Identify the system of record and whether writes must share the ERP transaction. A blocked option is ineligible regardless of its score.

## Weighted trade-offs

> **Recommendation:** Illustrative scores use 1 (weak), 2 (acceptable), 3 (strong). Columns score functional fit (35%), transaction/security/performance at target volume (30%), delivery and operating effort (20%), and lifecycle/upgrade/ownership (15%). Re-score with evidence; gaps are not neutral scores.

| Option | Strength | Trade-off | Scores (ordered) | Weighted / 3 |
| --- | --- | --- | --- | --- |
| RAP on the ERP | close to the ABAP transaction and domain contracts | less suitable for local data owned across two systems | 2 / 3 / 2 / 2 | 2.30 |
| CAP side by side | independent service and persistence for exceptions | remote authorization, partial success and platform bills | 3 / 2 / 2 / 2 | 2.35 |
| RAP on BTP ABAP | ABAP team's preferred separate runtime | still remote to ERP and needs independent service operations | 3 / 2 / 1 / 2 | 2.15 |

## Decision and reversal condition

> **Recommendation:** Prefer CAP for the separate exception domain if the team can operate it. Reverse to on-stack RAP if the transaction must be atomic in one ERP.

## Target-system checks

> **Unverified:** No benchmark, release-state check, entitlement or deployment is implied. Measure timeout/retry and reconcile remote document keys. Budget the runtime, identity, DB and integration services and assign incident ownership.

- Compare one-time implementation, licenses/entitlements, infrastructure, monitoring and multi-year support. Confirm the tenant/contract and owner, not a public list price.
- Capture the target release and evidence in an ADR; verify the chosen auth model, rollback path and who responds after a failed deploy.
- Source links describe mechanisms and product scope. The scenario, scores and recommendation are engineering judgment.

## Practise or review these modules

- [CAP vs RAP: decision matrix for ABAP developers, and when to learn JavaScript, TypeScript, Java and Python](../09-CAP-Fullstack/07-cap-vs-rap-decision.md) (SAP-CAP-RAP-DECISION-001)
- [Consuming S/4HANA APIs and events from CAP: remote services, SAP Cloud SDK, mocking and hybrid testing](../09-CAP-Fullstack/04-cap-consuming-s4hana-apis.md) (SAP-CAP-REMOTE-S4-001)
- [RAP overview and architecture](../06-RAP/01-rap-overview-and-architecture.md) (SAP-RAP-OVERVIEW-001)

## Sources

- [CAP documentation (capire): Getting Started and Introduction to CAP](https://cap.cloud.sap/docs/get-started/) (SRC-CAP-001)
- [CAP documentation (capire): Core Concepts of CAP](https://cap.cloud.sap/docs/get-started/concepts) (SRC-CAP-002)
- [CAP documentation source: Consuming Services (guides/services/consuming-services.md)](https://github.com/cap-js/docs/blob/main/guides/services/consuming-services.md) (SRC-CAP-008)
- [CAP documentation (capire): CAP-Level Service Integration (the 'Calesi' pattern)](https://cap.cloud.sap/docs/guides/integration/calesi) (SRC-CAP-007)
- [ABAP RESTful Application Programming Model (development guide overview)](https://help.sap.com/docs/abap-cloud/abap-rap/abap-restful-application-programming-model) (SRC-RAP-001)
- [ABAP Keyword Documentation - ABAP RAP Business Objects](https://help.sap.com/docs/abap-cloud/abap-keywords-standard-abap/abap-rap-business-objects) (SRC-RAP-009)
