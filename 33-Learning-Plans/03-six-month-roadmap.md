---
id: SAP-PLAN-SIX-MONTH-ROADMAP-001
title: Six-month SAP engineering roadmap
domain: PLAN
type: plan
difficulty: advanced
priority: P1
prerequisites: [SAP-PLAN-THREE-MONTH-ROADMAP-001]
deployment_models: [ECC, S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD, BTP_ABAP_ENVIRONMENT, BTP_CLOUD_FOUNDRY]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: expert_judgment
last_verified: '2026-12-16'
review_frequency: quarterly
volatility: moderate
tags: [learning-plan, roadmap, abap, delivery, integration]
sources: [SRC-RAP-001, SRC-CAP-001, SRC-INT-014]
---

# Six-month SAP engineering roadmap

**Outcome:** Take one slice from design to a defensible release candidate
with a tested failure path, and demonstrate that you can diagnose the next
incident. It extends the [three-month roadmap](02-three-month-roadmap.md).
Skip introductory work only if you can show equivalent evidence, not just
course completion.

## Monthly gates

| Month | Focus and working material | Evidence to keep | Interview drill |
| --- | --- | --- | --- |
| 1 | Choose a target; read [deployment models](../01-SAP-Architecture/01-deployment-models.md) and [Clean Core levels](../03-Clean-Core/01-clean-core-levels.md). Inventory dependencies and check suitable non-production access. | Target constraints, initial gaps, one ADR with a credible rejected option. | [Clean Core and ABAP Cloud](../22-Interview-Preparation/01-clean-core-and-abap-cloud.md): Q01.1.4. |
| 2 | Use [ABAP Unit and test doubles](../02-Modern-ABAP/04-abap-unit-and-test-doubles.md) and [CDS access control](../05-CDS/04-access-control.md). Pick [report modernization](../23-Hands-On-Projects/01-report-modernization.md) or [season master data](../23-Hands-On-Projects/02-season-master-data-model.md) for a fixture, not a second full application. | Positive, empty, and denied/error cases with expected outcomes; preserve baseline behavior where applicable. | [Modern ABAP and testing](../22-Interview-Preparation/02-modern-abap-and-testing.md): Q02.4.4. |
| 3 | Deliver your [chosen vertical slice](02-three-month-roadmap.md#set-your-target). Close or explicitly defer release-contract and target-language checks. | Versioned build or review package; each check states verified, failed, or not run. | Use the applicable Month 3 bank in the three-month roadmap; answer an Expert prompt from memory. |
| 4 | Harden one boundary. Modern: [RAP testing](../06-RAP/10-rap-testing.md) and [Fiori worklist](../23-Hands-On-Projects/05-fiori-elements-operations-worklist.md). Legacy: [runtime traces](../13-Enhancements-Debugging/04-runtime-analysis-and-traces.md) and [CDS performance diagnosis](../23-Hands-On-Projects/03-cds-performance-diagnosis.md) only if CDS applies. BTP: [destination and connector boundaries](../08-BTP/03-btp-connectivity-destinations-cloud-connector.md) and [wrong-user case](../24-Case-Studies/06-cloud-connector-wrong-user-investigation.md). | Evidence of a functional baseline and a measured comparison, or a measurement plan with a decision threshold if blocked. Include one denied or wrong-identity case. | Modern: [RAP/Fiori](../22-Interview-Preparation/04-rap-odata-and-fiori.md); legacy: [CDS/HANA/extraction](../22-Interview-Preparation/03-cds-hana-and-extraction.md); BTP: [platform ops](../22-Interview-Preparation/05-btp-cap-and-platform-operations.md). |
| 5 | Read [integration failure patterns](../10-Integration/07-integration-patterns-error-handling-monitoring.md) and the [API/event/IDoc matrix](../25-Decision-Matrices/09-api-vs-event-vs-idoc.md). Use one fixture from the [order events project](../23-Hands-On-Projects/09-event-driven-order-change-pipeline.md) or [CDC reconciliation](../23-Hands-On-Projects/07-cdc-extraction-reconciliation.md). | Demonstrate duplicate, timeout, or late-delivery handling on the fixture. Record who can retry, the replay boundary, and what proves safe completion. | [Integration and events](../22-Interview-Preparation/06-integration-and-events.md): pick one Expert prompt involving failure or recovery. |
| 6 | Rehearse release and rollback using [transport management](../15-DevOps/01-transport-management.md) or [BTP/CAP DevOps](../15-DevOps/05-devops-for-btp-and-cap.md), plus the [quarter-end upgrade rehearsal](../24-Case-Studies/10-quarter-end-upgrade-rehearsal.md). | Record change owner, preflight checks, stop criteria, rollout order, failed-change rehearsal, recovery proof and open risks. Have a second person challenge one assumption if available. | [Security, DevOps and delivery](../22-Interview-Preparation/08-security-devops-and-delivery.md): defend a release stop criterion and its alternative. |

## Weekly budget

| Available | Weekly split | Scope |
| --- | --- | --- |
| 5 hours | 1 hour reading, 3 practising, 1 reviewing | One slice and one failure mode. Extend the calendar if a gate is unresolved. |
| 10 hours | 2 hours reading, 5 practising, 3 reviewing | One release rehearsal and two failure modes, including a negative authorization or identity case. |
| 15 hours | 3 hours reading, 8 practising, 4 reviewing | Repeat the rehearsal after revising the design; keep the before/after evidence and obtain independent review. |

## If you lack SAP access

Keep separate columns for *documented*, *mocked or modelled*, *SAP
syntax/activation*, and *SAP runtime*. Use a synthetic CAP fixture, trace
reading exercise, or table-top incident drill; record what actually ran.
Mark target release, DCL/authorization, transport behavior, and remote
connectivity unverified if no compatible sandbox was used. A rehearsal on
paper is not a tested rollback. Use the
[pre-copy checklist](../30-Code-Examples/01-target-verification.md) to turn
unknowns into a first-sandbox-session agenda. Re-score actual progress
against the [skill rubric](../00-Assessment/01-skill-rubric-and-gap-assessment.md).

## Sources

- [SAP Help: RAP development guide](https://help.sap.com/docs/abap-cloud/abap-rap/abap-restful-application-programming-model) (SRC-RAP-001).
- [SAP CAP documentation: Getting Started](https://cap.cloud.sap/docs/get-started/) (SRC-CAP-001).
- [SAP Support: integration monitoring content for SAP S/4HANA and SAP Business Suite](https://support.sap.com/en/alm/sap-cloud-alm/operations/expert-portal/integration-monitoring/calm-s4-onprem.html) (SRC-INT-014); verify the monitoring option and prerequisites for your edition.
