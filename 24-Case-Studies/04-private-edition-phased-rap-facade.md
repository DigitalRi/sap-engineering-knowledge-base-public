---
id: SAP-CASE-PRIVATE-EDITION-PHASED-RAP-FACADE-001
title: Private Edition phased RAP facade
domain: CASE
type: case-study
difficulty: advanced
priority: P1
prerequisites:
- SAP-RAP-UNMANAGED-001
- SAP-RAP-BEHAVIOR-001
- SAP-CC-WRAPPER-001
deployment_models:
- BTP_ABAP_ENVIRONMENT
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
- SRC-RAP-022
- SRC-RAP-015
- SRC-EDITION-004
---

# Private Edition phased RAP facade

## Context

> **Illustrative case, not a customer account:** An existing Private Edition service saves purchase requests. A team wants a RAP/Fiori experience without duplicating its business rule engine. No coordinates, hostnames or business data represent a live project.

## Invariant and alternatives

**Non-negotiable:** The legacy persistence routine may commit independently. Transaction ownership and authorization must be proved before any facade design is approved.

**Options:** Managed RAP over new persistence; compatible adapter with unmanaged save or behavior; retain the legacy service while redesigning the write boundary.

## Decision

> **Recommendation:** Mock a failed item and inspect the save engine contract. Only choose a facade if it can transparently defer persistence and rollback under the chosen RAP flow.

## Acceptance and failure drill

Two synthetic item updates where the second fails; verify neither is persisted if atomicity is required. Run a concurrent edit and unauthorized direct action separately.

Define success in terms of persisted business state and audit evidence, not merely an HTTP status or green index check.

## When to change the decision

If the legacy service commits internally with no supported alternative, retain one authoritative write route temporarily; avoid a false atomicity guarantee.

## Evidence required before implementation

Target implementation type, release, auth/locking, commit ownership, legacy commit evidence, fallback UI and cleanup timeline. Record actual edition, release/FPS/SPS, language version if relevant and who owns verification. The design judgment and acceptance fixtures are not execution claims.

> **Unverified:** No SAP target-system, real operational workload or deployed configuration was tested.

## Practise or review these modules

- [Unmanaged RAP, unmanaged save and wrapping legacy BAPIs](../06-RAP/06-unmanaged-and-legacy-wrapping.md) (SAP-RAP-UNMANAGED-001)
- [Behavior implementation - determinations, validations, actions, feature and authorization control](../06-RAP/03-behavior-implementation.md) (SAP-RAP-BEHAVIOR-001)
- [Wrapper pattern for non-released SAP APIs](../03-Clean-Core/04-wrapper-pattern.md) (SAP-CC-WRAPPER-001)

## Sources

- [ABAP Platform 2022: Developer Extensibility](https://help.sap.com/docs/ABAP_PLATFORM/738e09d24ccb4fc59a4243a83572426c/301c2885d7eb4a18ae2015604601ac82.html) (SRC-EDITION-003)
- [ABAP Keyword Documentation: Release Contract](https://help.sap.com/docs/ABAP_Cloud/abap-cloud-docs_abap-keyword-documentation_abap-for-cloud-development/release-contract?locale=en-US&state=PRODUCTION&version=latest) (SRC-EDITION-008)
- [Implement a Wrapper for the Create Purchase Requisition (BAPI_PR_CREATE) function module](https://developers.sap.com/tutorials/abap-s4hanacloud-purchasereq-create-wrapper) (SRC-RAP-022)
- [ABAP cheat sheet - ABAP for RAP: Entity Manipulation Language (ABAP EML)](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/08_EML_ABAP_for_RAP.md) (SRC-RAP-015)
- [Developer Extensibility in SAP S/4HANA Cloud Public Edition](https://help.sap.com/docs/SAP_S4HANA_CLOUD/6aa39f1ac05441e5a23f484f31e477e7/657285a09f7148d894c27bb8e17827cf.html) (SRC-EDITION-004)
