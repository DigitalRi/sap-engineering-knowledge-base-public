---
id: SAP-DM-STANDARD-FUNCTIONALITY-VS-CUSTOM-BUILD-001
title: Standard functionality vs custom build
domain: DM
type: matrix
difficulty: advanced
priority: P1
prerequisites:
- SAP-CC-DECISIONS-001
- SAP-ARCH-EXTENSIONS-001
- SAP-EA-ADR-001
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
- standard-custom
sources:
- SRC-PHASE-001
- SRC-CC-002
- SRC-EA-001
- SRC-EA-008
---

# Standard functionality vs custom build

## Scenario and assumptions

> **Assumption:** A buyer asks for a custom approval screen when a standard workflow might cover most rules. Treat this as an illustrative choice, not a compatibility claim. Record product/edition, FPS/SPS or tenant version, ABAP language version where relevant, Clean Core target, data residency and named business owner before use.

**Pass/fail gate:** Demonstrate exception paths and the standard fit in the exact product; document any control gaps. A blocked option is ineligible regardless of its score.

## Weighted trade-offs

> **Recommendation:** Illustrative scores use 1 (weak), 2 (acceptable), 3 (strong). Columns score functional fit (35%), transaction/security/performance at target volume (30%), delivery and operating effort (20%), and lifecycle/upgrade/ownership (15%). Re-score with evidence; gaps are not neutral scores.

| Option | Strength | Trade-off | Scores (ordered) | Weighted / 3 |
| --- | --- | --- | --- | --- |
| Standard configuration | least custom maintenance and upgrade risk | business may need to change familiar steps | 3 / 3 / 3 / 3 | 3.00 |
| Extension on available contracts | fills narrow verified gaps | new behavior and tests to own | 3 / 3 / 2 / 2 | 2.65 |
| Independent custom app | fits a true separate process | higher operations and reimplementation cost | 2 / 2 / 1 / 2 | 1.80 |

## Decision and reversal condition

> **Recommendation:** Run a fit-to-standard demo with three real rule shapes rewritten as synthetic cases; build only the proven gap.

## Target-system checks

> **Unverified:** No benchmark, release-state check, entitlement or deployment is implied. Run authorization, audit export, escalation, and reversibility tests. Estimate setup, support and every upgrade, not only implementation.

- Compare one-time implementation, licenses/entitlements, infrastructure, monitoring and multi-year support. Confirm the tenant/contract and owner, not a public list price.
- Capture the target release and evidence in an ADR; verify the chosen auth model, rollback path and who responds after a failed deploy.
- Source links describe mechanisms and product scope. The scenario, scores and recommendation are engineering judgment.

## Practise or review these modules

- [Clean core decision trees for common extension scenarios](../03-Clean-Core/03-clean-core-decision-trees.md) (SAP-CC-DECISIONS-001)
- [S/4HANA extension architecture: key-user, on-stack developer, side-by-side and classic extensibility, mapped to Clean Core Levels A-D](../01-SAP-Architecture/03-extension-architecture.md) (SAP-ARCH-EXTENSIONS-001)
- [Architecture decision records (ADRs) for SAP programmes, with an SAP-flavoured template and worked examples](../19-Enterprise-Architecture/03-architecture-decision-records.md) (SAP-EA-ADR-001)

## Sources

- [Explaining Developer Extensibility](https://learning.sap.com/courses/practicing-clean-core-extensibility-for-sap-s-4hana-cloud/explaining-developer-extensibility_f2683861-d69e-4a59-9e3e-01e3cc20fb0f) (SRC-PHASE-001)
- [ABAP test cockpit (ATC) recommendations for governance of clean core ABAP development](https://community.sap.com/t5/technology-blog-posts-by-sap/abap-test-cockpit-atc-recommendations-for-governance-of-clean-core-abap/ba-p/14186130) (SRC-CC-002)
- [Investigating the SAP Enterprise Architecture Methodology (SAP Learning, SAP Enterprise Architecture Framework foundation)](https://learning.sap.com/courses/sap-enterprise-architecture-framework-foundation-introduction/investigating-the-sap-enterprise-architecture-methodology) (SRC-EA-001)
- [Architectural Decision Records (adr.github.io)](https://adr.github.io/) (SRC-EA-008)
