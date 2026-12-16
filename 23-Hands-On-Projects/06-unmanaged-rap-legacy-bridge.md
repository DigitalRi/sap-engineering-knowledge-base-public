---
id: SAP-PROJECT-UNMANAGED-RAP-LEGACY-BRIDGE-001
title: Unmanaged RAP legacy bridge
domain: PROJECT
type: project
difficulty: advanced
priority: P1
prerequisites:
- SAP-RAP-UNMANAGED-001
- SAP-RAP-BEHAVIOR-001
- SAP-CC-WRAPPER-001
- SAP-RAP-TESTING-001
deployment_models:
- BTP_ABAP_ENVIRONMENT
- S4HANA_ON_PREMISE
- S4HANA_PRIVATE_CLOUD
- S4HANA_PUBLIC_CLOUD
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: illustrative
last_verified: '2026-12-15'
review_frequency: quarterly
volatility: moderate
tags:
- hands-on
- advanced
sources:
- SRC-RAP-022
- SRC-RAP-023
- SRC-RAP-015
- SRC-RAP-016
- SRC-PHASE-001
- SRC-CC-002
- SRC-RAP-008
estimated_hours: 15
---

# Unmanaged RAP legacy bridge

## Goal and scope

Expose a reusable legacy save operation without breaking transaction rollback or locking. Work with synthetic data only. Document the system, exact release and deployment model, ABAP language version where applicable, and which actions are not in scope.

## Prerequisites and access

Existing classic logic only in a suitable non-production private/on-prem system or mocked adapter; verify the API transaction contract before reusing it. Pricing, trial availability and exact entitlements are **unverified**.

## Architecture, data model and objects

RAP interaction buffer→validated save adapter→legacy service; map request keys, operation IDs and messages; define lock owner and save owner.

Before writing code, capture business keys, transaction boundary, role matrix and rollback plan. Prefer standard functionality and released APIs; record and classify any unsupported dependency before proceeding.

## Implementation steps and fixtures

1. Characterize current legacy operation with a mock adapter and check for internal commit or unbounded side effects.
2. Implement a transactional adapter only for a compatible operation, keeping interaction separate from persistence.
3. Simulate item 2 failing after item 1 was staged and verify atomic outcome.
4. Test overlapping edits and map legacy errors into instance-level messages.

## Acceptance criteria

- No early commit.
- partial failure persists neither row.
- stale edits cannot overwrite.
- lock is released after abort.
- known legacy exceptions are classified and recorded.

## Troubleshooting and portfolio evidence

Show save-sequence evidence, failure recovery and an ADR rejecting a wrapper when it cannot roll back. If the first run fails, capture the failing fixture, release and observed result before changing the model. For performance, report the fixture, measurement method and result instead of claiming a universal response time.

## Code and verification

Existing [illustrative wrapper class](../30-Code-Examples/rap/zcl_pra_pr_wrapper.abap); no verified production adapter is supplied. **Illustrative; not executed or activated in an SAP system.** Separate local/mock evidence from checks requiring a compatible SAP tenant/system.

## Practise or review these modules

- [Unmanaged RAP, unmanaged save and wrapping legacy BAPIs](../06-RAP/06-unmanaged-and-legacy-wrapping.md) (SAP-RAP-UNMANAGED-001)
- [Behavior implementation - determinations, validations, actions, feature and authorization control](../06-RAP/03-behavior-implementation.md) (SAP-RAP-BEHAVIOR-001)
- [Wrapper pattern for non-released SAP APIs](../03-Clean-Core/04-wrapper-pattern.md) (SAP-CC-WRAPPER-001)
- [Testing RAP business objects with ABAP Unit and test doubles](../06-RAP/10-rap-testing.md) (SAP-RAP-TESTING-001)

## Sources

- [Implement a Wrapper for the Create Purchase Requisition (BAPI_PR_CREATE) function module](https://developers.sap.com/tutorials/abap-s4hanacloud-purchasereq-create-wrapper) (SRC-RAP-022)
- [Integrate the Wrapper into the Shopping Cart RAP BO](https://developers.sap.com/tutorials/abap-s4hanacloud-purchasereq-integrate-wrapper) (SRC-RAP-023)
- [ABAP cheat sheet - ABAP for RAP: Entity Manipulation Language (ABAP EML)](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/08_EML_ABAP_for_RAP.md) (SRC-RAP-015)
- [ABAP cheat sheet - ABAP for RAP: Behavior Definition Language (BDL)](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/36_RAP_Behavior_Definition_Language.md) (SRC-RAP-016)
- [Explaining Developer Extensibility](https://learning.sap.com/courses/practicing-clean-core-extensibility-for-sap-s-4hana-cloud/explaining-developer-extensibility_f2683861-d69e-4a59-9e3e-01e3cc20fb0f) (SRC-PHASE-001)
- [ABAP test cockpit (ATC) recommendations for governance of clean core ABAP development](https://community.sap.com/t5/technology-blog-posts-by-sap/abap-test-cockpit-atc-recommendations-for-governance-of-clean-core-abap/ba-p/14186130) (SRC-CC-002)
- [Test (RAP development guide), including Used Frameworks and Tools and managed scenario test examples](https://help.sap.com/docs/abap-cloud/abap-rap/test) (SRC-RAP-008)
