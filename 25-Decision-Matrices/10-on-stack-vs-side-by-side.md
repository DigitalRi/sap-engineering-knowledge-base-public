---
id: SAP-DM-ON-STACK-VS-SIDE-BY-SIDE-001
title: On-stack vs side-by-side
domain: DM
type: matrix
difficulty: advanced
priority: P1
prerequisites:
- SAP-ARCH-EXTENSIONS-001
- SAP-BTP-EXTENSION-DECISION-001
- SAP-CLOUD-RELEASED-APIS-001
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
- on-stack-side-by-side
sources:
- SRC-PHASE-001
- SRC-CC-002
- SRC-CLOUD-001
- SRC-CLOUD-002
---

# On-stack vs side-by-side

## Scenario and assumptions

> **Assumption:** A buyer needs to block an invalid order at save and separately provide cross-system supplier analytics. Treat this as an illustrative choice, not a compatibility claim. Record product/edition, FPS/SPS or tenant version, ABAP language version where relevant, Clean Core target, data residency and named business owner before use.

**Pass/fail gate:** Same-transaction validity cannot be delegated to an eventually consistent subscriber. A blocked option is ineligible regardless of its score.

## Weighted trade-offs

> **Recommendation:** Illustrative scores use 1 (weak), 2 (acceptable), 3 (strong). Columns score functional fit (35%), transaction/security/performance at target volume (30%), delivery and operating effort (20%), and lifecycle/upgrade/ownership (15%). Re-score with evidence; gaps are not neutral scores.

| Option | Strength | Trade-off | Scores (ordered) | Weighted / 3 |
| --- | --- | --- | --- | --- |
| On-stack developer extension | keeps checks adjacent to ERP transaction at a supported extension point | ERP lifecycle coupling | 3 / 3 / 2 / 3 | 2.80 |
| Side-by-side extension | independently scales external users and federated read workloads | contracts, remote identity and eventual consistency | 1 / 2 / 2 / 3 | 1.80 |
| Split design | validation near ERP, analytics separate | two deployables and explicit source ownership | 3 / 3 / 1 / 2 | 2.45 |

## Decision and reversal condition

> **Recommendation:** Split by invariant. Keep the order-blocking decision on-stack only if the correct released extension point exists; design read analytics separately.

## Target-system checks

> **Unverified:** No benchmark, release-state check, entitlement or deployment is implied. Verify calling flow and rollback in the target system, project remote refresh lag, and compare entitlements and duty ownership.

- Compare one-time implementation, licenses/entitlements, infrastructure, monitoring and multi-year support. Confirm the tenant/contract and owner, not a public list price.
- Capture the target release and evidence in an ADR; verify the chosen auth model, rollback path and who responds after a failed deploy.
- Source links describe mechanisms and product scope. The scenario, scores and recommendation are engineering judgment.

## Practise or review these modules

- [S/4HANA extension architecture: key-user, on-stack developer, side-by-side and classic extensibility, mapped to Clean Core Levels A-D](../01-SAP-Architecture/03-extension-architecture.md) (SAP-ARCH-EXTENSIONS-001)
- [Decision guide: on-stack vs side-by-side extensions on SAP BTP](../08-BTP/07-on-stack-vs-side-by-side-decision-guide.md) (SAP-BTP-EXTENSION-DECISION-001)
- [Released APIs, release contracts and API discovery](../04-ABAP-Cloud/02-released-apis-and-release-contracts.md) (SAP-CLOUD-RELEASED-APIS-001)

## Sources

- [Explaining Developer Extensibility](https://learning.sap.com/courses/practicing-clean-core-extensibility-for-sap-s-4hana-cloud/explaining-developer-extensibility_f2683861-d69e-4a59-9e3e-01e3cc20fb0f) (SRC-PHASE-001)
- [ABAP test cockpit (ATC) recommendations for governance of clean core ABAP development](https://community.sap.com/t5/technology-blog-posts-by-sap/abap-test-cockpit-atc-recommendations-for-governance-of-clean-core-abap/ba-p/14186130) (SRC-CC-002)
- [ABAP Keyword Documentation - glossary entry 'release contract' (ABAP Cloud)](https://help.sap.com/docs/abap-cloud/abap-keyword/release-contract) (SRC-CLOUD-001)
- [ABAP Cloud FAQ (SAP Community topic page)](https://pages.community.sap.com/topics/abap/abap-cloud-faq) (SRC-CLOUD-002)
