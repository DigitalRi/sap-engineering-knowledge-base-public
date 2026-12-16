---
id: SAP-DM-CLEAN-CORE-EXCEPTION-VS-ALTERNATIVE-001
title: Clean Core exception vs alternative
domain: DM
type: matrix
difficulty: advanced
priority: P1
prerequisites:
- SAP-CC-LEVELS-001
- SAP-CC-ATC-001
- SAP-CC-WRAPPER-001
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
- exception-alternative
sources:
- SRC-PHASE-001
- SRC-CC-002
---

# Clean Core exception vs alternative

## Scenario and assumptions

> **Assumption:** A year-end legal rule cannot be met by the currently verified released interface. Treat this as an illustrative choice, not a compatibility claim. Record product/edition, FPS/SPS or tenant version, ABAP language version where relevant, Clean Core target, data residency and named business owner before use.

**Pass/fail gate:** Security and legal controls are gates; only approve exceptions permitted by deployment and governance. A blocked option is ineligible regardless of its score.

## Weighted trade-offs

> **Recommendation:** Illustrative scores use 1 (weak), 2 (acceptable), 3 (strong). Columns score functional fit (35%), transaction/security/performance at target volume (30%), delivery and operating effort (20%), and lifecycle/upgrade/ownership (15%). Re-score with evidence; gaps are not neutral scores.

| Option | Strength | Trade-off | Scores (ordered) | Weighted / 3 |
| --- | --- | --- | --- | --- |
| Process or supported alternative | lower upgrade risk if control remains satisfied | potential usability cost | 3 / 3 / 2 / 3 | 2.80 |
| Defer bounded feature | avoids creating unsupported dependency | temporary manual workload and decision owner required | 2 / 3 / 3 / 3 | 2.65 |
| Governed time-boxed exception | preserves critical business requirement where permitted | upgrade and risk debt with expiry | 3 / 2 / 2 / 1 | 2.20 |

## Decision and reversal condition

> **Recommendation:** Escalate the verified gap; choose a documented manual alternative if it meets control and volume. Otherwise require signed ownership and a retirement milestone.

## Target-system checks

> **Unverified:** No benchmark, release-state check, entitlement or deployment is implied. Capture affected objects, test evidence, upgrade gate and exit trigger; verify classification rather than asserting a wrapper makes it Level A.

- Compare one-time implementation, licenses/entitlements, infrastructure, monitoring and multi-year support. Confirm the tenant/contract and owner, not a public list price.
- Capture the target release and evidence in an ADR; verify the chosen auth model, rollback path and who responds after a failed deploy.
- Source links describe mechanisms and product scope. The scenario, scores and recommendation are engineering judgment.

## Practise or review these modules

- [Clean Core Levels A to D](../03-Clean-Core/01-clean-core-levels.md) (SAP-CC-LEVELS-001)
- [ATC clean core governance](../03-Clean-Core/02-atc-clean-core-governance.md) (SAP-CC-ATC-001)
- [Wrapper pattern for non-released SAP APIs](../03-Clean-Core/04-wrapper-pattern.md) (SAP-CC-WRAPPER-001)

## Sources

- [Explaining Developer Extensibility](https://learning.sap.com/courses/practicing-clean-core-extensibility-for-sap-s-4hana-cloud/explaining-developer-extensibility_f2683861-d69e-4a59-9e3e-01e3cc20fb0f) (SRC-PHASE-001)
- [ABAP test cockpit (ATC) recommendations for governance of clean core ABAP development](https://community.sap.com/t5/technology-blog-posts-by-sap/abap-test-cockpit-atc-recommendations-for-governance-of-clean-core-abap/ba-p/14186130) (SRC-CC-002)
