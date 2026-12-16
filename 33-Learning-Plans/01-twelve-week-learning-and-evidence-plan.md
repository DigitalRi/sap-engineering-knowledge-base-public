---
id: SAP-PLAN-TWELVE-WEEK-LEARNING-AND-EVIDENCE-PLAN-001
title: Twelve week learning and evidence plan
domain: PLAN
type: plan
difficulty: mixed
priority: P1
prerequisites:
- SAP-CC-LEVELS-001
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
- learning-plan
- tracker
sources:
- SRC-CC-001
- SRC-CC-002
- SRC-ABAP-003
- SRC-CDS-014
---

# Twelve week learning and evidence plan

## Working assumption

Experienced ABAP developer transitioning to Clean Core and architecture. The first twelve weeks are filled in the Excel workbook. Weeks 13–52 are intentionally open for consolidation and homework the learner chooses. Use the [longer roadmaps](README.md) to plan further work; the remaining Excel weeks stay learner-selectable.

| Weekly budget | Track |
| --- | --- |
| 5 hours | Two hours reading, two on the fixture or design, one to record evidence. Continue the same lab into the next week if needed. |
| 10 hours | Three hours reading, five building/testing, two summarizing results and answering questions. Larger labs can span weeks. |
| 15 hours | Four hours reading, eight building/testing, three on review, failure scenarios and an ADR. |

## First twelve weeks

| Week | Focus | Evidence to collect |
| --- | --- | --- |
| 1 | Modern ABAP and tests | [Report modernization](../23-Hands-On-Projects/01-report-modernization.md) |
| 2 | Clean Core and deployment gates | [On-stack vs side-by-side ADR exercise](../25-Decision-Matrices/10-on-stack-vs-side-by-side.md) |
| 3 | CDS modeling and access control | [Season master data model](../23-Hands-On-Projects/02-season-master-data-model.md) |
| 4 | CDS query performance | [CDS performance diagnosis](../23-Hands-On-Projects/03-cds-performance-diagnosis.md) |
| 5 | Managed RAP behavior and draft | [Managed RAP purchase request](../23-Hands-On-Projects/04-managed-rap-purchase-request.md) |
| 6 | Fiori elements and backend roles | [Fiori elements operations worklist](../23-Hands-On-Projects/05-fiori-elements-operations-worklist.md) |
| 7 | Unmanaged RAP and legacy save | [Unmanaged RAP legacy bridge](../23-Hands-On-Projects/06-unmanaged-rap-legacy-bridge.md) |
| 8 | Extraction and reconciliation | [CDC extraction reconciliation](../23-Hands-On-Projects/07-cdc-extraction-reconciliation.md) |
| 9 | BTP CAP extension and identity | [CAP side by side supplier commitments](../23-Hands-On-Projects/08-cap-side-by-side-supplier-commitments.md) |
| 10 | Events and operational recovery | [Event driven order change pipeline](../23-Hands-On-Projects/09-event-driven-order-change-pipeline.md) |
| 11 | Retail variant and IBP feed | [Retail variant and IBP feed](../23-Hands-On-Projects/10-retail-variant-and-ibp-feed.md) |
| 12 | Architecture and migration capstone | [Architecture capstone for a split extension](../23-Hands-On-Projects/12-architecture-capstone-for-a-split-extension.md) |

## Generate and verify the tracker

Run `python3 scripts/build_indexes.py` and then `python3 scripts/build_tracker.py --hours 10` from the root. Change the hours to 5 or 15; use `--start YYYY-MM-DD` to choose a start date. The file is generated at `dist/SAP-Learning-Tracker.xlsx` and is not tracked in Git. Keep your filled-in copy outside generated output.

Use the Weekly plan tab for focus and evidence, Topics for module/project competence, and Skills to record your current and target levels and role impact. Unscored cells are deliberately blank; zero is an assessed level. See the [gap rubric](../00-Assessment/01-skill-rubric-and-gap-assessment.md). Validate SAP runtime claims separately; a local workbook only tracks what evidence you entered.


## Practise or review these modules

- [Clean Core Levels A to D](../03-Clean-Core/01-clean-core-levels.md) (SAP-CC-LEVELS-001)
- [Test strategy and the test pyramid for SAP development](../14-Software-Engineering/02-test-strategy-and-test-pyramid.md) (SAP-SWE-TEST-001)

## Sources

- [ABAP Extensibility Guide - Clean Core for SAP S/4HANA Cloud (August 2025 update)](https://community.sap.com/t5/technology-blog-posts-by-sap/abap-extensibility-guide-clean-core-for-sap-s-4hana-cloud-august-2025/ba-p/14175399) (SRC-CC-001)
- [ABAP test cockpit (ATC) recommendations for governance of clean core ABAP development](https://community.sap.com/t5/technology-blog-posts-by-sap/abap-test-cockpit-atc-recommendations-for-governance-of-clean-core-abap/ba-p/14186130) (SRC-CC-002)
- [ABAP cheat sheet: ABAP Unit Tests (SAP-samples/abap-cheat-sheets)](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/14_ABAP_Unit_Tests.md) (SRC-ABAP-003)
- [ABAP cheat sheet: ABAP Unit tests (14_ABAP_Unit_Tests.md)](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/14_ABAP_Unit_Tests.md) (SRC-CDS-014)
