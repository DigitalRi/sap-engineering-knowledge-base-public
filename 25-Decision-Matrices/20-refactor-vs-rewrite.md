---
id: SAP-DM-REFACTOR-VS-REWRITE-001
title: Refactor vs rewrite
domain: DM
type: matrix
difficulty: advanced
priority: P1
prerequisites:
- SAP-SWE-REFACTOR-001
- SAP-MIG-CUSTOM-CODE-001
- SAP-SWE-TEST-001
deployment_models:
- BTP_ABAP_ENVIRONMENT
- BTP_CLOUD_FOUNDRY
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
- refactor-rewrite
sources:
- SRC-ABAP-003
- SRC-ABAP-006
- SRC-MIG-002
- SRC-CDS-014
---

# Refactor vs rewrite

## Scenario and assumptions

> **Assumption:** A large legacy report blocks migration, and undocumented local rules still affect period close. Treat this as an illustrative choice, not a compatibility claim. Record product/edition, FPS/SPS or tenant version, ABAP language version where relevant, Clean Core target, data residency and named business owner before use.

**Pass/fail gate:** Establish behavior oracle, nonfunctional baseline and incremental rollback before replacement. A blocked option is ineligible regardless of its score.

## Weighted trade-offs

> **Recommendation:** Illustrative scores use 1 (weak), 2 (acceptable), 3 (strong). Columns score functional fit (35%), transaction/security/performance at target volume (30%), delivery and operating effort (20%), and lifecycle/upgrade/ownership (15%). Re-score with evidence; gaps are not neutral scores.

| Option | Strength | Trade-off | Scores (ordered) | Weighted / 3 |
| --- | --- | --- | --- | --- |
| Incremental refactor | lower cutover risk when behavior is unknown | may retain structural limits temporarily | 3 / 3 / 2 / 2 | 2.65 |
| Strangler migration | replaces bounded slices while reconciling old and new | dual-running and routing complexity | 3 / 3 / 1 / 3 | 2.60 |
| Rewrite | appropriate only when the legacy boundary cannot meet verified needs and behavior is known | largest cutover risk | 2 / 1 / 1 / 3 | 1.65 |

## Decision and reversal condition

> **Recommendation:** Characterize the high-risk approval branches first, refactor value-preserving seams, then replace stable slices with reconciled results.

## Target-system checks

> **Unverified:** No benchmark, release-state check, entitlement or deployment is implied. Use synthetic golden outputs, a volume spike and rollback rehearsal. Track active usage and archive rules before removal.

- Compare one-time implementation, licenses/entitlements, infrastructure, monitoring and multi-year support. Confirm the tenant/contract and owner, not a public list price.
- Capture the target release and evidence in an ADR; verify the chosen auth model, rollback path and who responds after a failed deploy.
- Source links describe mechanisms and product scope. The scenario, scores and recommendation are engineering judgment.

## Practise or review these modules

- [Refactoring legacy ABAP safely - characterization tests, seams and incremental strangling](../14-Software-Engineering/04-refactoring-legacy-abap.md) (SAP-SWE-REFACTOR-001)
- [Custom Code Migration to SAP S/4HANA - Scoping, ATC Readiness Checks, Custom Code Migration App and Adaptation](../17-Migration/02-custom-code-migration-process.md) (SAP-MIG-CUSTOM-CODE-001)
- [Test strategy and the test pyramid for SAP development](../14-Software-Engineering/02-test-strategy-and-test-pyramid.md) (SAP-SWE-TEST-001)

## Sources

- [ABAP cheat sheet: ABAP Unit Tests (SAP-samples/abap-cheat-sheets)](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/14_ABAP_Unit_Tests.md) (SRC-ABAP-003)
- [Clean ABAP style guide (SAP/styleguides)](https://github.com/SAP/styleguides/blob/main/clean-abap/CleanABAP.md) (SRC-ABAP-006)
- [Custom Code Migration Guide for SAP S/4HANA 2025 (CustomCodeMigration_EndToEnd.pdf)](https://help.sap.com/doc/9dcbc5e47ba54a5cbb509afaa49dd5a1/2025.000/en-US/CustomCodeMigration_EndToEnd.pdf) (SRC-MIG-002)
- [ABAP cheat sheet: ABAP Unit tests (14_ABAP_Unit_Tests.md)](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/14_ABAP_Unit_Tests.md) (SRC-CDS-014)
