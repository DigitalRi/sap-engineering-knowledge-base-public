---
id: SAP-PROJECT-MANAGED-RAP-PURCHASE-REQUEST-001
title: Managed RAP purchase request
domain: PROJECT
type: project
difficulty: intermediate
priority: P1
prerequisites:
- SAP-RAP-MANAGED-001
- SAP-RAP-DRAFT-001
- SAP-RAP-TESTING-001
- SAP-RAP-ODATA-001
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
- intermediate
sources:
- SRC-RAP-009
- SRC-RAP-010
- SRC-RAP-004
- SRC-RAP-005
- SRC-RAP-008
- SRC-RAP-015
- SRC-RAP-006
- SRC-RAP-007
estimated_hours: 14
---

# Managed RAP purchase request

## Goal and scope

Build a draft-enabled purchase request with line items and an approval action. Work with synthetic data only. Document the system, exact release and deployment model, ABAP language version where applicable, and which actions are not in scope.

## Prerequisites and access

Compatible ABAP Cloud sandbox with ADT and suitable service binding; verify trial access before relying on it. Pricing, trial availability and exact entitlements are **unverified**.

## Architecture, data model and objects

Root request composition with item; managed behavior, draft tables, service definition, UI binding and tests. This lab does not create a real SAP purchase order.

Before writing code, capture business keys, transaction boundary, role matrix and rollback plan. Prefer standard functionality and released APIs; record and classify any unsupported dependency before proceeding.

## Implementation steps and fixtures

1. Create synthetic request/item tables and declarative composition
2. agree currency, status transitions and owner roles.
3. Issue draft/edit/activate and add server-side positive-quantity validation.
4. Implement approval authorization and verify update conflicts in two browser sessions.
5. Record failed validation, abandoned draft, read-back and role evidence.

## Acceptance criteria

- A draft never appears as active.
- quantity 0 fails.
- duplicate approval leaves one final state.
- requester cannot approve unless assigned.
- stale edit cannot silently overwrite.

## Troubleshooting and portfolio evidence

Walk through the behavior contract and show a failed write with unchanged active persistence. If the first run fails, capture the failing fixture, release and observed result before changing the model. For performance, report the fixture, measurement method and result instead of claiming a universal response time.

## Code and verification

Existing illustrative [RAP project module](../06-RAP/09-rap-enterprise-projects.md) and [RAP sources](../30-Code-Examples/README.md); adapt and verify, do not assume activation. **Illustrative; not executed or activated in an SAP system.** Separate local/mock evidence from checks requiring a compatible SAP tenant/system.

## Practise or review these modules

- [Building a managed RAP business object end to end](../06-RAP/02-managed-business-objects.md) (SAP-RAP-MANAGED-001)
- [Draft handling in RAP](../06-RAP/04-draft-handling.md) (SAP-RAP-DRAFT-001)
- [Testing RAP business objects with ABAP Unit and test doubles](../06-RAP/10-rap-testing.md) (SAP-RAP-TESTING-001)
- [Services, OData V4 and SAP Fiori elements for RAP](../06-RAP/08-odata-v4-and-fiori-elements.md) (SAP-RAP-ODATA-001)

## Sources

- [ABAP Keyword Documentation - ABAP RAP Business Objects](https://help.sap.com/docs/abap-cloud/abap-keywords-standard-abap/abap-rap-business-objects) (SRC-RAP-009)
- [ABAP Keyword Documentation - ABAP for RAP Business Objects](https://help.sap.com/docs/abap-cloud/abap-keywords-standard-abap/abap-for-rap-business-objects) (SRC-RAP-010)
- [Draft (RAP development guide)](https://help.sap.com/docs/abap-cloud/abap-rap/draft) (SRC-RAP-004)
- [Collaborative Draft (RAP development guide)](https://help.sap.com/docs/abap-cloud/abap-rap/collaborative-draft) (SRC-RAP-005)
- [Test (RAP development guide), including Used Frameworks and Tools and managed scenario test examples](https://help.sap.com/docs/abap-cloud/abap-rap/test) (SRC-RAP-008)
- [ABAP cheat sheet - ABAP for RAP: Entity Manipulation Language (ABAP EML)](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/08_EML_ABAP_for_RAP.md) (SRC-RAP-015)
- [Service Binding (RAP development guide)](https://help.sap.com/docs/abap-cloud/abap-rap/service-binding) (SRC-RAP-006)
- [Side Effects (RAP development guide)](https://help.sap.com/docs/abap-cloud/abap-rap/side-effects) (SRC-RAP-007)
