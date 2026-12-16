---
id: SAP-CASE-ECC-PURCHASE-RULE-REMEDIATION-001
title: ECC purchase rule remediation
domain: CASE
type: case-study
difficulty: advanced
priority: P1
prerequisites:
- SAP-MIG-CUSTOM-CODE-001
- SAP-CC-BROWNFIELD-001
- SAP-ENH-FINDING-001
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
- case-study
- cross-edition
sources:
- SRC-EDITION-003
- SRC-EDITION-008
- SRC-MIG-002
- SRC-EDITION-004
- SRC-ENH-001
---

# ECC purchase rule remediation

## Context

> **Illustrative case, not a customer account:** An ECC purchasing exit stops certain changes made online but batch uploads reach a different code path. The customer plans S/4HANA on-premise. No coordinates, hostnames or business data represent a live project.

## Invariant and alternatives

**Non-negotiable:** The financial control must apply to every allowed writer and reject before commit. Existing exit behavior is evidence, not proof of target support.

**Options:** Standard customizing if all callers honor it; supported transaction-bound extension; time-limited classic containment where supported and governed. A notification after save cannot enforce the control.

## Decision

> **Recommendation:** Trace each ingress with synthetic orders. Characterize behavior first, then confirm a supported save-time extension in the target. Stop if no allowed point meets the invariant.

## Acceptance and failure drill

Submit the same invalid condition through interactive, batch and remote channels. Expected: no persisted order change, rollback does not release misleading business acknowledgment, valid order still saves.

Define success in terms of persisted business state and audit evidence, not merely an HTTP status or green index check.

## When to change the decision

Legacy batch jobs cannot be migrated together: introduce a controlled freeze or manual gate for those jobs, then retire it once parity is demonstrated.

## Evidence required before implementation

Release and visibility evidence, caller matrix for positive/negative tests, legacy usage, rollback and exception expiry. Record actual edition, release/FPS/SPS, language version if relevant and who owns verification. The design judgment and acceptance fixtures are not execution claims.

> **Unverified:** No SAP target-system, real operational workload or deployed configuration was tested.

## Practise or review these modules

- [Custom Code Migration to SAP S/4HANA - Scoping, ATC Readiness Checks, Custom Code Migration App and Adaptation](../17-Migration/02-custom-code-migration-process.md) (SAP-MIG-CUSTOM-CODE-001)
- [Clean core brownfield remediation](../03-Clean-Core/05-clean-core-brownfield-remediation.md) (SAP-CC-BROWNFIELD-001)
- [Finding Released BAdIs and Extension Points, and Investigating an Enhancement That Does Not Trigger](../13-Enhancements-Debugging/02-finding-extension-points-and-troubleshooting.md) (SAP-ENH-FINDING-001)

## Sources

- [ABAP Platform 2022: Developer Extensibility](https://help.sap.com/docs/ABAP_PLATFORM/738e09d24ccb4fc59a4243a83572426c/301c2885d7eb4a18ae2015604601ac82.html) (SRC-EDITION-003)
- [ABAP Keyword Documentation: Release Contract](https://help.sap.com/docs/ABAP_Cloud/abap-cloud-docs_abap-keyword-documentation_abap-for-cloud-development/release-contract?locale=en-US&state=PRODUCTION&version=latest) (SRC-EDITION-008)
- [Custom Code Migration Guide for SAP S/4HANA 2025 (CustomCodeMigration_EndToEnd.pdf)](https://help.sap.com/doc/9dcbc5e47ba54a5cbb509afaa49dd5a1/2025.000/en-US/CustomCodeMigration_EndToEnd.pdf) (SRC-MIG-002)
- [Developer Extensibility in SAP S/4HANA Cloud Public Edition](https://help.sap.com/docs/SAP_S4HANA_CLOUD/6aa39f1ac05441e5a23f484f31e477e7/657285a09f7148d894c27bb8e17827cf.html) (SRC-EDITION-004)
- [Troubleshooting Tools for RAP-based Apps (SAP Community topic page)](https://pages.community.sap.com/topics/abap-testing-analysis/troubleshooting) (SRC-ENH-001)
