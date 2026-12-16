---
id: SAP-PROJECT-FIORI-ELEMENTS-OPERATIONS-WORKLIST-001
title: Fiori elements operations worklist
domain: PROJECT
type: project
difficulty: intermediate
priority: P1
prerequisites:
- SAP-RAP-ODATA-001
- SAP-CAP-UI5-FIORI-001
- SAP-SEC-AUTH-001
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
verification_status: illustrative
last_verified: '2026-12-15'
review_frequency: quarterly
volatility: moderate
tags:
- hands-on
- intermediate
sources:
- SRC-RAP-006
- SRC-RAP-007
- SRC-CAP-011
- SRC-CAP-017
- SRC-SEC-010
- SRC-SEC-011
estimated_hours: 9
---

# Fiori elements operations worklist

## Goal and scope

Turn a request service into an accessible worklist with status filtering and actionable errors. Work with synthetic data only. Document the system, exact release and deployment model, ABAP language version where applicable, and which actions are not in scope.

## Prerequisites and access

Use a test service or local metadata/mock first. Real draft and backend role behavior require the target SAP stack. Pricing, trial availability and exact entitlements are **unverified**.

## Architecture, data model and objects

Service metadata→list report→object page; request summary, status, owner and messages. UI actions call authorized backend behavior.

Before writing code, capture business keys, transaction boundary, role matrix and rollback plan. Prefer standard functionality and released APIs; record and classify any unsupported dependency before proceeding.

## Implementation steps and fixtures

1. Define three worklist journeys and two reader roles.
2. Set essential labels, filter defaults and value-help behavior using supported annotations.
3. Render on narrow and wide layouts, exercise keyboard navigation and check empty, loading and failure states.
4. Test the backend action directly as the unauthorized role, not only with the button hidden.

## Acceptance criteria

- First-page list works with server-side paging.
- keyboard focus survives errors.
- filters preserve the expected query.
- unauthorized action is rejected server-side.

## Troubleshooting and portfolio evidence

Record a short triage demo and wire-level status/error evidence; distinguish mock and live tests. If the first run fails, capture the failing fixture, release and observed result before changing the model. For performance, report the fixture, measurement method and result instead of claiming a universal response time.

## Code and verification

Use the existing [illustrative metadata extension](../30-Code-Examples/rap/zc_pra_request.asddlxs) as a starting point. **Illustrative; not executed or activated in an SAP system.** Separate local/mock evidence from checks requiring a compatible SAP tenant/system.

## Practise or review these modules

- [Services, OData V4 and SAP Fiori elements for RAP](../06-RAP/08-odata-v4-and-fiori-elements.md) (SAP-RAP-ODATA-001)
- [SAPUI5 and SAP Fiori elements essentials for CAP and RAP developers](../09-CAP-Fullstack/05-sapui5-and-fiori-elements.md) (SAP-CAP-UI5-FIORI-001)
- [ABAP authorization concept - authorization objects, roles, AUTHORITY-CHECK, and the ABAP Cloud IAM model](../16-Security/01-authorization-concept.md) (SAP-SEC-AUTH-001)

## Sources

- [Service Binding (RAP development guide)](https://help.sap.com/docs/abap-cloud/abap-rap/service-binding) (SRC-RAP-006)
- [Side Effects (RAP development guide)](https://help.sap.com/docs/abap-cloud/abap-rap/side-effects) (SRC-RAP-007)
- [CAP documentation (capire): Serving SAP Fiori UIs](https://cap.cloud.sap/docs/guides/uis/fiori) (SRC-CAP-011)
- [npm registry metadata for SAP Cloud SDK for JavaScript (@sap-cloud-sdk/http-client) and OpenUI5 (@openui5/sap.m)](https://registry.npmjs.org/@sap-cloud-sdk/http-client) (SRC-CAP-017)
- [ABAP Keyword Documentation - Insufficient Authorization Checks](https://help.sap.com/docs/abap-cloud/abap-keywords-standard-abap) (SRC-SEC-010)
- [ABAP Keyword Documentation - Further Security Risks](https://help.sap.com/docs/abap-cloud/abap-keywords-standard-abap) (SRC-SEC-011)
