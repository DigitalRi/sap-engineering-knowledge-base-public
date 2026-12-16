---
id: SAP-DM-BUILD-VS-BUY-001
title: Build vs buy
domain: DM
type: matrix
difficulty: advanced
priority: P1
prerequisites:
- SAP-EA-ADR-001
- SAP-EA-NFR-001
- SAP-BTP-COMMERCIAL-001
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
- build-buy
sources:
- SRC-EA-001
- SRC-EA-008
- SRC-PHASE-001
- SRC-CC-002
- SRC-BTP-003
- SRC-BTP-004
---

# Build vs buy

## Scenario and assumptions

> **Assumption:** A procurement team needs exception triage and is comparing an add-on to a custom service. Treat this as an illustrative choice, not a compatibility claim. Record product/edition, FPS/SPS or tenant version, ABAP language version where relevant, Clean Core target, data residency and named business owner before use.

**Pass/fail gate:** Compare mandatory compliance, residency, supported integration and exit rights on equal terms. A blocked option is ineligible regardless of its score.

## Weighted trade-offs

> **Recommendation:** Illustrative scores use 1 (weak), 2 (acceptable), 3 (strong). Columns score functional fit (35%), transaction/security/performance at target volume (30%), delivery and operating effort (20%), and lifecycle/upgrade/ownership (15%). Re-score with evidence; gaps are not neutral scores.

| Option | Strength | Trade-off | Scores (ordered) | Weighted / 3 |
| --- | --- | --- | --- | --- |
| Buy supported product | speeds fit for common processes | subscription, roadmap lock-in and data export risks | 3 / 3 / 3 / 2 | 2.85 |
| Build on released contracts | fits a differentiated workflow | staffing, test, security and operational cost | 3 / 2 / 1 / 3 | 2.30 |
| Standard plus small extension | controls scope and changes | seams still require support and ownership | 3 / 3 / 2 / 3 | 2.80 |

## Decision and reversal condition

> **Recommendation:** Compare fit and three-year cost with the same synthetic traces. Prefer standard extension when both vendor and build options overfit.

## Target-system checks

> **Unverified:** No benchmark, release-state check, entitlement or deployment is implied. Require usable data export, fallback plan, clear SLAs and written recurring-cost assumptions; never infer pricing from docs.

- Compare one-time implementation, licenses/entitlements, infrastructure, monitoring and multi-year support. Confirm the tenant/contract and owner, not a public list price.
- Capture the target release and evidence in an ADR; verify the chosen auth model, rollback path and who responds after a failed deploy.
- Source links describe mechanisms and product scope. The scenario, scores and recommendation are engineering judgment.

## Practise or review these modules

- [Architecture decision records (ADRs) for SAP programmes, with an SAP-flavoured template and worked examples](../19-Enterprise-Architecture/03-architecture-decision-records.md) (SAP-EA-ADR-001)
- [Non-functional requirements for SAP extensions: performance, scalability, availability, reliability, security, upgrade stability, operability and cost](../19-Enterprise-Architecture/04-non-functional-requirements.md) (SAP-EA-NFR-001)
- [BTP commercial models and cost estimation: CPEA, BTPEA, Pay-As-You-Go, subscription, free tier](../08-BTP/06-btp-commercial-models-and-cost.md) (SAP-BTP-COMMERCIAL-001)

## Sources

- [Investigating the SAP Enterprise Architecture Methodology (SAP Learning, SAP Enterprise Architecture Framework foundation)](https://learning.sap.com/courses/sap-enterprise-architecture-framework-foundation-introduction/investigating-the-sap-enterprise-architecture-methodology) (SRC-EA-001)
- [Architectural Decision Records (adr.github.io)](https://adr.github.io/) (SRC-EA-008)
- [Explaining Developer Extensibility](https://learning.sap.com/courses/practicing-clean-core-extensibility-for-sap-s-4hana-cloud/explaining-developer-extensibility_f2683861-d69e-4a59-9e3e-01e3cc20fb0f) (SRC-PHASE-001)
- [ABAP test cockpit (ATC) recommendations for governance of clean core ABAP development](https://community.sap.com/t5/technology-blog-posts-by-sap/abap-test-cockpit-atc-recommendations-for-governance-of-clean-core-abap/ba-p/14186130) (SRC-CC-002)
- [Commercial Models (SAP BTP documentation)](https://github.com/SAP-docs/btp-cloud-platform/blob/main/docs/10-concepts/commercial-models-263d400.md) (SRC-BTP-003)
- [What Is the Consumption-Based Commercial Model? (SAP BTP documentation)](https://github.com/SAP-docs/btp-cloud-platform/blob/main/docs/10-concepts/what-is-the-consumption-based-commercial-model-7047eb4.md) (SRC-BTP-004)
