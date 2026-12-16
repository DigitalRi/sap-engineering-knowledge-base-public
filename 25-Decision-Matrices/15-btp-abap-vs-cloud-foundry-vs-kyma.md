---
id: SAP-DM-BTP-ABAP-VS-CLOUD-FOUNDRY-VS-KYMA-001
title: BTP ABAP vs Cloud Foundry vs Kyma
domain: DM
type: matrix
difficulty: advanced
priority: P1
prerequisites:
- SAP-BTP-RUNTIMES-001
- SAP-BTP-COMMERCIAL-001
- SAP-CLOUD-BTP-ABAP-001
deployment_models:
- BTP_ABAP_ENVIRONMENT
- BTP_CLOUD_FOUNDRY
- BTP_KYMA
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: '2026-12-15'
review_frequency: quarterly
volatility: moderate
tags:
- decision-matrix
- btp-runtimes
sources:
- SRC-PHASE-003
- SRC-BTP-008
- SRC-BTP-009
- SRC-BTP-003
- SRC-BTP-004
- SRC-CLOUD-002
- SRC-CLOUD-003
---

# BTP ABAP vs Cloud Foundry vs Kyma

## Scenario and assumptions

> **Assumption:** An integration team can staff ABAP and Node.js; a second team requests a custom container operator. Treat this as an illustrative choice, not a compatibility claim. Record product/edition, FPS/SPS or tenant version, ABAP language version where relevant, Clean Core target, data residency and named business owner before use.

**Pass/fail gate:** Region, entitlement, service/runtime compatibility and platform operations are gates. A blocked option is ineligible regardless of its score.

## Weighted trade-offs

> **Recommendation:** Illustrative scores use 1 (weak), 2 (acceptable), 3 (strong). Columns score functional fit (35%), transaction/security/performance at target volume (30%), delivery and operating effort (20%), and lifecycle/upgrade/ownership (15%). Re-score with evidence; gaps are not neutral scores.

| Option | Strength | Trade-off | Scores (ordered) | Weighted / 3 |
| --- | --- | --- | --- | --- |
| BTP ABAP environment | suitable for ABAP Cloud/RAP skills | capacity and feature checks, non-ABAP tooling differs | 2 / 3 / 2 / 3 | 2.45 |
| Cloud Foundry | managed application runtime for supported buildpack workloads | less infrastructure control than Kubernetes | 3 / 3 / 3 / 2 | 2.85 |
| Kyma | Kubernetes-style workloads and control | platform, upgrade and on-call responsibility | 2 / 2 / 1 / 2 | 1.80 |

## Decision and reversal condition

> **Recommendation:** Choose Cloud Foundry for the small Node app unless a real Kubernetes requirement exists; choose BTP ABAP where ABAP/RAP continuity is the strongest constraint.

## Target-system checks

> **Unverified:** No benchmark, release-state check, entitlement or deployment is implied. Deploy one synthetic service, rotate identity and measure baseline vs burst cost; verify available services and support in the exact region.

- Compare one-time implementation, licenses/entitlements, infrastructure, monitoring and multi-year support. Confirm the tenant/contract and owner, not a public list price.
- Capture the target release and evidence in an ADR; verify the chosen auth model, rollback path and who responds after a failed deploy.
- Source links describe mechanisms and product scope. The scenario, scores and recommendation are engineering judgment.

## Practise or review these modules

- [BTP runtimes compared: ABAP environment, Cloud Foundry and Kyma](../08-BTP/02-btp-runtimes-compared.md) (SAP-BTP-RUNTIMES-001)
- [BTP commercial models and cost estimation: CPEA, BTPEA, Pay-As-You-Go, subscription, free tier](../08-BTP/06-btp-commercial-models-and-cost.md) (SAP-BTP-COMMERCIAL-001)
- [SAP BTP ABAP environment (Steampunk)](../04-ABAP-Cloud/04-btp-abap-environment.md) (SAP-CLOUD-BTP-ABAP-001)

## Sources

- [Cloud Foundry, Kyma, or Both?](https://help.sap.com/docs/btp/btp-admin-guide/ec8a269c4312416dbb83deb9e5b6bc5b.html) (SRC-PHASE-003)
- [Environments (SAP BTP documentation)](https://github.com/SAP-docs/btp-cloud-platform/blob/main/docs/10-concepts/environments-15547f7.md) (SRC-BTP-008)
- [Cloud Foundry Environment (SAP BTP documentation)](https://github.com/SAP-docs/btp-cloud-platform/blob/main/docs/10-concepts/cloud-foundry-environment-9c7092c.md) (SRC-BTP-009)
- [Commercial Models (SAP BTP documentation)](https://github.com/SAP-docs/btp-cloud-platform/blob/main/docs/10-concepts/commercial-models-263d400.md) (SRC-BTP-003)
- [What Is the Consumption-Based Commercial Model? (SAP BTP documentation)](https://github.com/SAP-docs/btp-cloud-platform/blob/main/docs/10-concepts/what-is-the-consumption-based-commercial-model-7047eb4.md) (SRC-BTP-004)
- [ABAP Cloud FAQ (SAP Community topic page)](https://pages.community.sap.com/topics/abap/abap-cloud-faq) (SRC-CLOUD-002)
- [ABAP cheat sheet: ABAP for Cloud Development (SAP-samples/abap-cheat-sheets)](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/19_ABAP_for_Cloud_Development.md) (SRC-CLOUD-003)
