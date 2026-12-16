---
id: SAP-DM-KEY-USER-VS-DEVELOPER-EXTENSIBILITY-001
title: Key user vs developer extensibility
domain: DM
type: matrix
difficulty: advanced
priority: P1
prerequisites:
- SAP-CC-DECISIONS-001
- SAP-CLOUD-MODEL-001
- SAP-ARCH-EXTENSIONS-001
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
- key-user-developer
sources:
- SRC-PHASE-001
- SRC-CC-002
- SRC-CLOUD-001
- SRC-CLOUD-002
---

# Key user vs developer extensibility

## Scenario and assumptions

> **Assumption:** A store wants a buyer-note field on a supported app and a new multi-object validation rule. Treat this as an illustrative choice, not a compatibility claim. Record product/edition, FPS/SPS or tenant version, ABAP language version where relevant, Clean Core target, data residency and named business owner before use.

**Pass/fail gate:** Exact business context, supported extensibility and transport path; no unsupported table writes. A blocked option is ineligible regardless of its score.

## Weighted trade-offs

> **Recommendation:** Illustrative scores use 1 (weak), 2 (acceptable), 3 (strong). Columns score functional fit (35%), transaction/security/performance at target volume (30%), delivery and operating effort (20%), and lifecycle/upgrade/ownership (15%). Re-score with evidence; gaps are not neutral scores.

| Option | Strength | Trade-off | Scores (ordered) | Weighted / 3 |
| --- | --- | --- | --- | --- |
| Key user | useful for supported lightweight fields, logic and UI adaptations | constrained lifecycle and semantics | 3 / 2 / 3 / 3 | 2.70 |
| Developer | versioned, testable logic on released surfaces | higher engineering effort and release dependency | 3 / 3 / 2 / 2 | 2.65 |
| Standard configuration | lowest maintenance if standard field/check exists | cannot invent a missing business behavior | 2 / 3 / 3 / 3 | 2.65 |

## Decision and reversal condition

> **Recommendation:** Start with standard, use key-user field if supported, and only escalate validation to developer extension after testing standard and key-user limits.

## Target-system checks

> **Unverified:** No benchmark, release-state check, entitlement or deployment is implied. Confirm field visibility and API propagation in every channel, role-specific behavior, transport sequence and data retention.

- Compare one-time implementation, licenses/entitlements, infrastructure, monitoring and multi-year support. Confirm the tenant/contract and owner, not a public list price.
- Capture the target release and evidence in an ADR; verify the chosen auth model, rollback path and who responds after a failed deploy.
- Source links describe mechanisms and product scope. The scenario, scores and recommendation are engineering judgment.

## Practise or review these modules

- [Clean core decision trees for common extension scenarios](../03-Clean-Core/03-clean-core-decision-trees.md) (SAP-CC-DECISIONS-001)
- [The ABAP Cloud development model](../04-ABAP-Cloud/01-abap-cloud-development-model.md) (SAP-CLOUD-MODEL-001)
- [S/4HANA extension architecture: key-user, on-stack developer, side-by-side and classic extensibility, mapped to Clean Core Levels A-D](../01-SAP-Architecture/03-extension-architecture.md) (SAP-ARCH-EXTENSIONS-001)

## Sources

- [Explaining Developer Extensibility](https://learning.sap.com/courses/practicing-clean-core-extensibility-for-sap-s-4hana-cloud/explaining-developer-extensibility_f2683861-d69e-4a59-9e3e-01e3cc20fb0f) (SRC-PHASE-001)
- [ABAP test cockpit (ATC) recommendations for governance of clean core ABAP development](https://community.sap.com/t5/technology-blog-posts-by-sap/abap-test-cockpit-atc-recommendations-for-governance-of-clean-core-abap/ba-p/14186130) (SRC-CC-002)
- [ABAP Keyword Documentation - glossary entry 'release contract' (ABAP Cloud)](https://help.sap.com/docs/abap-cloud/abap-keyword/release-contract) (SRC-CLOUD-001)
- [ABAP Cloud FAQ (SAP Community topic page)](https://pages.community.sap.com/topics/abap/abap-cloud-faq) (SRC-CLOUD-002)
