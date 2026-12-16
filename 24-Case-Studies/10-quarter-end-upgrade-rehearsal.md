---
id: SAP-CASE-QUARTER-END-UPGRADE-REHEARSAL-001
title: Quarter-end upgrade rehearsal
domain: CASE
type: case-study
difficulty: advanced
priority: P1
prerequisites:
- SAP-MIG-PLAN-001
- SAP-DEVOPS-TRANSPORT-001
- SAP-CC-ATC-001
- SAP-EA-NFR-001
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
- case-study
- cross-edition
sources:
- SRC-EDITION-003
- SRC-EDITION-012
- SRC-EDITION-013
- SRC-MIG-002
- SRC-DEVOPS-008
- SRC-EDITION-004
---

# Quarter-end upgrade rehearsal

## Context

> **Illustrative case, not a customer account:** A Private Edition upgrade rehearsal must support period close, retention constraints and a separate BTP app that shares service contracts. No coordinates, hostnames or business data represent a live project.

## Invariant and alternatives

**Non-negotiable:** Landing on a newer stack is not acceptance; downgrade, restore and replay of business data have different constraints.

**Options:** Big-bang upgrade; scheduled dress rehearsal with frozen interface versions, controlled cutover and measured fallback; delay while retiring blocked dependencies.

## Decision

> **Recommendation:** Run dress rehearsal with pinned target artifacts and business controls. Separate code/config rollback from database recovery; record who can authorize each transition.

## Acceptance and failure drill

Simulate an incompatible metadata change, replay two preserved business events, run the month-end totals fixture, and time recovery against the agreed downtime.

Define success in terms of persisted business state and audit evidence, not merely an HTTP status or green index check.

## When to change the decision

A critical dependency remains unsupported or recovery exceeds the agreed window. Escalate to delay/change scope rather than assuming a nightly backup is good enough.

## Evidence required before implementation

Target compatibility, approved operating responsibilities, access/maintenance windows, runbook, RTO/RPO evidence and sign-off. Record actual edition, release/FPS/SPS, language version if relevant and who owns verification. The design judgment and acceptance fixtures are not execution claims.

> **Unverified:** No SAP target-system, real operational workload or deployed configuration was tested.

## Practise or review these modules

- [Custom Code Migration Project Plan and Estimation Model (Expert Judgment)](../17-Migration/05-migration-project-plan-and-estimation.md) (SAP-MIG-PLAN-001)
- [Transport management - CTS, CTS+, SAP Cloud Transport Management and SAP Cloud ALM](../15-DevOps/01-transport-management.md) (SAP-DEVOPS-TRANSPORT-001)
- [ATC clean core governance](../03-Clean-Core/02-atc-clean-core-governance.md) (SAP-CC-ATC-001)
- [Non-functional requirements for SAP extensions: performance, scalability, availability, reliability, security, upgrade stability, operability and cost](../19-Enterprise-Architecture/04-non-functional-requirements.md) (SAP-EA-NFR-001)

## Sources

- [ABAP Platform 2022: Developer Extensibility](https://help.sap.com/docs/ABAP_PLATFORM/738e09d24ccb4fc59a4243a83572426c/301c2885d7eb4a18ae2015604601ac82.html) (SRC-EDITION-003)
- [Conversion to SAP S/4HANA with SUM](https://help.sap.com/docs/SLTOOLSET/e239e55723bc4d8ca923bba137df205b/7ef3c766f02f45c7b218fed5b2b38157.html) (SRC-EDITION-012)
- [SAP maintenance strategy](https://support.sap.com/en/offerings-programs/strategy.html) (SRC-EDITION-013)
- [Custom Code Migration Guide for SAP S/4HANA 2025 (CustomCodeMigration_EndToEnd.pdf)](https://help.sap.com/doc/9dcbc5e47ba54a5cbb509afaa49dd5a1/2025.000/en-US/CustomCodeMigration_EndToEnd.pdf) (SRC-MIG-002)
- [What Is SAP Cloud Transport Management? (SAP Help Portal)](https://help.sap.com/docs/cloud-transport-management/sap-cloud-transport-management/what-is-sap-cloud-transport-management) (SRC-DEVOPS-008)
- [Developer Extensibility in SAP S/4HANA Cloud Public Edition](https://help.sap.com/docs/SAP_S4HANA_CLOUD/6aa39f1ac05441e5a23f484f31e477e7/657285a09f7148d894c27bb8e17827cf.html) (SRC-EDITION-004)
