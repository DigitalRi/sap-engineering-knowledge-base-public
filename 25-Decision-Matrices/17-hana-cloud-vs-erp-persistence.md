---
id: SAP-DM-HANA-CLOUD-VS-ERP-PERSISTENCE-001
title: HANA Cloud vs ERP persistence
domain: DM
type: matrix
difficulty: advanced
priority: P1
prerequisites:
- SAP-CAP-HANA-SERVICE-001
- SAP-BTP-COMMERCIAL-001
- SAP-HANA-PUSHDOWN-001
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
- hana-cloud-persistence
sources:
- SRC-CAP-009
- SRC-CAP-010
- SRC-BTP-003
- SRC-BTP-004
- SRC-HANA-006
---

# HANA Cloud vs ERP persistence

## Scenario and assumptions

> **Assumption:** A side app needs to retain exception notes but must join a high-volume ERP read model. Treat this as an illustrative choice, not a compatibility claim. Record product/edition, FPS/SPS or tenant version, ABAP language version where relevant, Clean Core target, data residency and named business owner before use.

**Pass/fail gate:** Name the system of record and legal retention; never assume direct ERP table access from BTP. A blocked option is ineligible regardless of its score.

## Weighted trade-offs

> **Recommendation:** Illustrative scores use 1 (weak), 2 (acceptable), 3 (strong). Columns score functional fit (35%), transaction/security/performance at target volume (30%), delivery and operating effort (20%), and lifecycle/upgrade/ownership (15%). Re-score with evidence; gaps are not neutral scores.

| Option | Strength | Trade-off | Scores (ordered) | Weighted / 3 |
| --- | --- | --- | --- | --- |
| ERP persistence | preserves SAP transaction ownership where extension is allowed | introduces coupling and capacity/upgrade impact | 2 / 3 / 2 / 2 | 2.30 |
| HANA Cloud extension-owned data | independent extension lifecycle and scale | costs, migrations, backups and cross-system joins need design | 3 / 2 / 2 / 3 | 2.50 |
| Released read API without replication | minimizes sensitive data duplication | latency, throttling and source availability | 2 / 2 / 3 / 3 | 2.35 |

## Decision and reversal condition

> **Recommendation:** Keep notes with their extension and ERP facts in ERP. Replicate only if the data SLA justifies duplication and reconciliation is funded.

## Target-system checks

> **Unverified:** No benchmark, release-state check, entitlement or deployment is implied. Prove peak API throttling, stale read labeling, erase/restore behavior and DB entitlement/size assumptions.

- Compare one-time implementation, licenses/entitlements, infrastructure, monitoring and multi-year support. Confirm the tenant/contract and owner, not a public list price.
- Capture the target release and evidence in an ADR; verify the chosen auth model, rollback path and who responds after a failed deploy.
- Source links describe mechanisms and product scope. The scenario, scores and recommendation are engineering judgment.

## Practise or review these modules

- [Building a CAP service with SAP HANA Cloud: HDI, hybrid testing and deployment](../09-CAP-Fullstack/03-cap-service-with-hana-cloud.md) (SAP-CAP-HANA-SERVICE-001)
- [BTP commercial models and cost estimation: CPEA, BTPEA, Pay-As-You-Go, subscription, free tier](../08-BTP/06-btp-commercial-models-and-cost.md) (SAP-BTP-COMMERCIAL-001)
- [Code pushdown on SAP HANA](../07-HANA-Performance/01-code-pushdown.md) (SAP-HANA-PUSHDOWN-001)

## Sources

- [CAP documentation (capire): Using SAP HANA Cloud for Production](https://cap.cloud.sap/docs/guides/databases/hana) (SRC-CAP-009)
- [CAP documentation (capire): Deploy to Cloud Foundry](https://cap.cloud.sap/docs/guides/deploy/to-cf) (SRC-CAP-010)
- [Commercial Models (SAP BTP documentation)](https://github.com/SAP-docs/btp-cloud-platform/blob/main/docs/10-concepts/commercial-models-263d400.md) (SRC-BTP-003)
- [What Is the Consumption-Based Commercial Model? (SAP BTP documentation)](https://github.com/SAP-docs/btp-cloud-platform/blob/main/docs/10-concepts/what-is-the-consumption-based-commercial-model-7047eb4.md) (SRC-BTP-004)
- [Tools for performance analysis (ABAP Data Models guide, ABAP Cloud documentation)](https://help.sap.com/docs/abap-cloud/abap-data-models/tools-for-performance-analysis) (SRC-HANA-006)
