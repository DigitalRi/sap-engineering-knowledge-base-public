---
id: SAP-DM-RELEASED-API-VS-WRAPPER-VS-REDESIGN-001
title: Released API vs wrapper vs redesign
domain: DM
type: matrix
difficulty: advanced
priority: P1
prerequisites:
- SAP-CLOUD-RELEASED-APIS-001
- SAP-CC-WRAPPER-001
- SAP-CC-LEVELS-001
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
- api-wrapper-redesign
sources:
- SRC-CLOUD-001
- SRC-CLOUD-002
- SRC-PHASE-001
- SRC-CC-002
---

# Released API vs wrapper vs redesign

## Scenario and assumptions

> **Assumption:** A custom automation calls a legacy operation whose released successor lacks one rarely used parameter. Treat this as an illustrative choice, not a compatibility claim. Record product/edition, FPS/SPS or tenant version, ABAP language version where relevant, Clean Core target, data residency and named business owner before use.

**Pass/fail gate:** Confirm object release contract, input coverage and transaction ownership; Public Edition cannot host a classic wrapper as an assumption. A blocked option is ineligible regardless of its score.

## Weighted trade-offs

> **Recommendation:** Illustrative scores use 1 (weak), 2 (acceptable), 3 (strong). Columns score functional fit (35%), transaction/security/performance at target volume (30%), delivery and operating effort (20%), and lifecycle/upgrade/ownership (15%). Re-score with evidence; gaps are not neutral scores.

| Option | Strength | Trade-off | Scores (ordered) | Weighted / 3 |
| --- | --- | --- | --- | --- |
| Released API | stable published contract for supported use | may require removing an obsolete requirement | 3 / 3 / 3 / 3 | 3.00 |
| Governed wrapper | bounded bridge where allowed and approved | inner dependency retains its Clean Core classification | 2 / 3 / 2 / 1 | 2.15 |
| Redesign | change the business sequence or use supported alternative | process migration and retraining effort | 3 / 2 / 1 / 3 | 2.30 |

## Decision and reversal condition

> **Recommendation:** Validate whether the missing parameter drives a real invariant. Prefer a released contract; approve temporary containment only with named retirement and measured usage.

## Target-system checks

> **Unverified:** No benchmark, release-state check, entitlement or deployment is implied. Compare supported signatures and error scenarios; log no sensitive payloads; re-check ATC, rollback and replacement date.

- Compare one-time implementation, licenses/entitlements, infrastructure, monitoring and multi-year support. Confirm the tenant/contract and owner, not a public list price.
- Capture the target release and evidence in an ADR; verify the chosen auth model, rollback path and who responds after a failed deploy.
- Source links describe mechanisms and product scope. The scenario, scores and recommendation are engineering judgment.

## Practise or review these modules

- [Released APIs, release contracts and API discovery](../04-ABAP-Cloud/02-released-apis-and-release-contracts.md) (SAP-CLOUD-RELEASED-APIS-001)
- [Wrapper pattern for non-released SAP APIs](../03-Clean-Core/04-wrapper-pattern.md) (SAP-CC-WRAPPER-001)
- [Clean Core Levels A to D](../03-Clean-Core/01-clean-core-levels.md) (SAP-CC-LEVELS-001)

## Sources

- [ABAP Keyword Documentation - glossary entry 'release contract' (ABAP Cloud)](https://help.sap.com/docs/abap-cloud/abap-keyword/release-contract) (SRC-CLOUD-001)
- [ABAP Cloud FAQ (SAP Community topic page)](https://pages.community.sap.com/topics/abap/abap-cloud-faq) (SRC-CLOUD-002)
- [Explaining Developer Extensibility](https://learning.sap.com/courses/practicing-clean-core-extensibility-for-sap-s-4hana-cloud/explaining-developer-extensibility_f2683861-d69e-4a59-9e3e-01e3cc20fb0f) (SRC-PHASE-001)
- [ABAP test cockpit (ATC) recommendations for governance of clean core ABAP development](https://community.sap.com/t5/technology-blog-posts-by-sap/abap-test-cockpit-atc-recommendations-for-governance-of-clean-core-abap/ba-p/14186130) (SRC-CC-002)
