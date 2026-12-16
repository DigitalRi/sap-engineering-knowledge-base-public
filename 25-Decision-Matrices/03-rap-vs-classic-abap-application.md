---
id: SAP-DM-RAP-VS-CLASSIC-ABAP-APPLICATION-001
title: RAP vs classic ABAP application
domain: DM
type: matrix
difficulty: advanced
priority: P1
prerequisites:
- SAP-RAP-OVERVIEW-001
- SAP-CLOUD-MODEL-001
- SAP-CC-BROWNFIELD-001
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
- rap-classic
sources:
- SRC-PHASE-001
- SRC-RAP-001
- SRC-RAP-009
- SRC-CLOUD-001
- SRC-CLOUD-002
- SRC-CC-002
---

# RAP vs classic ABAP application

## Scenario and assumptions

> **Assumption:** A private-edition team must add a browser purchase-request workflow while an existing desktop tool remains supported. Treat this as an illustrative choice, not a compatibility claim. Record product/edition, FPS/SPS or tenant version, ABAP language version where relevant, Clean Core target, data residency and named business owner before use.

**Pass/fail gate:** Public-edition and ABAP Cloud constraints gate classic techniques; confirm supported BO/API and who owns the SAP LUW. A blocked option is ineligible regardless of its score.

## Weighted trade-offs

> **Recommendation:** Illustrative scores use 1 (weak), 2 (acceptable), 3 (strong). Columns score functional fit (35%), transaction/security/performance at target volume (30%), delivery and operating effort (20%), and lifecycle/upgrade/ownership (15%). Re-score with evidence; gaps are not neutral scores.

| Option | Strength | Trade-off | Scores (ordered) | Weighted / 3 |
| --- | --- | --- | --- | --- |
| Managed RAP app | suited to a new transactional BO with a Fiori/UI binding | behavior, auth and release-specific feature checks | 3 / 3 / 2 / 3 | 2.80 |
| Keep and incrementally refactor classic tool | low disruption to the existing operator workflow | not a default for a new browser workflow and may retain technical debt | 1 / 2 / 3 / 1 | 1.70 |
| RAP facade around approved legacy logic | keeps one domain implementation when transaction rules fit | buffer, lock and rollback adaptation burden | 2 / 3 / 2 / 2 | 2.30 |

## Decision and reversal condition

> **Recommendation:** For new scope build RAP if the standard process is insufficient; preserve the classic tool until parity is tested rather than porting the UI verbatim.

## Target-system checks

> **Unverified:** No benchmark, release-state check, entitlement or deployment is implied. Prototype one write, stale edit and rollback under two users; confirm supported binding, language version and actual API contracts.

- Compare one-time implementation, licenses/entitlements, infrastructure, monitoring and multi-year support. Confirm the tenant/contract and owner, not a public list price.
- Capture the target release and evidence in an ADR; verify the chosen auth model, rollback path and who responds after a failed deploy.
- Source links describe mechanisms and product scope. The scenario, scores and recommendation are engineering judgment.

## Practise or review these modules

- [RAP overview and architecture](../06-RAP/01-rap-overview-and-architecture.md) (SAP-RAP-OVERVIEW-001)
- [The ABAP Cloud development model](../04-ABAP-Cloud/01-abap-cloud-development-model.md) (SAP-CLOUD-MODEL-001)
- [Clean core brownfield remediation](../03-Clean-Core/05-clean-core-brownfield-remediation.md) (SAP-CC-BROWNFIELD-001)

## Sources

- [Explaining Developer Extensibility](https://learning.sap.com/courses/practicing-clean-core-extensibility-for-sap-s-4hana-cloud/explaining-developer-extensibility_f2683861-d69e-4a59-9e3e-01e3cc20fb0f) (SRC-PHASE-001)
- [ABAP RESTful Application Programming Model (development guide overview)](https://help.sap.com/docs/abap-cloud/abap-rap/abap-restful-application-programming-model) (SRC-RAP-001)
- [ABAP Keyword Documentation - ABAP RAP Business Objects](https://help.sap.com/docs/abap-cloud/abap-keywords-standard-abap/abap-rap-business-objects) (SRC-RAP-009)
- [ABAP Keyword Documentation - glossary entry 'release contract' (ABAP Cloud)](https://help.sap.com/docs/abap-cloud/abap-keyword/release-contract) (SRC-CLOUD-001)
- [ABAP Cloud FAQ (SAP Community topic page)](https://pages.community.sap.com/topics/abap/abap-cloud-faq) (SRC-CLOUD-002)
- [ABAP test cockpit (ATC) recommendations for governance of clean core ABAP development](https://community.sap.com/t5/technology-blog-posts-by-sap/abap-test-cockpit-atc-recommendations-for-governance-of-clean-core-abap/ba-p/14186130) (SRC-CC-002)
