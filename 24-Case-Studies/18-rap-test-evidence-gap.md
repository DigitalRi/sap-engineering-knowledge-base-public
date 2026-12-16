---
id: SAP-CASE-RAP-TEST-EVIDENCE-GAP-001
title: "Closing the gap between green ABAP Unit and a failing RAP save"
domain: CASE
type: case-study
difficulty: advanced
priority: P1
prerequisites: ["SAP-ABAP-UNIT-001","SAP-RAP-TESTING-001","SAP-TRBL-RAP-SAVE-001"]
deployment_models: ["BTP_ABAP_ENVIRONMENT","S4HANA_ON_PREMISE","S4HANA_PRIVATE_CLOUD","S4HANA_PUBLIC_CLOUD"]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: '2026-12-16'
review_frequency: quarterly
volatility: moderate
tags: ["case-study","abap-unit","rap","eml","odata","testing"]
sources: ["SRC-CASE-014","SRC-CASE-015","SRC-RAP-008","SRC-TRBL-008"]
---

# Closing the gap between green ABAP Unit and a failing RAP save

## Context

> **Illustrative case, not a customer account:** A synthetic managed RAP request validates a permitted amount locally. The class-level test is green, yet a permitted Fiori user cannot activate one valid draft and a review finds no real denial test for a read-only role.

## Invariant and alternatives

Keep business rule coverage fast, but prove the actual consumer contract independently. Class tests cannot establish behavior projection, authorization, draft activation or persistence.

- **Expand mocks to cover every API collaborator:** Fast, deterministic coverage for the caller but does not exercise deployed behavior or authorization.
- **Only browser testing:** Exercises real routing but makes handler and data failures harder to localize; unstable when applied to every small branch.
- **Layered evidence:** Combine isolated unit checks, BO integration tests and a small deployed service suite with separate roles.

## Decision

> **Recommendation:** Unit-test boundary values and exceptions with controlled doubles for declared dependencies. On an authorized compatible SAP system, exercise the actual BO through EML and check the transaction result, then use the intended OData binding with a permitted and a read-only user. Verify request/draft state, returned error location where relevant, and persisted outcome from a separate session. Keep mocks separate from SAP activation and runtime evidence.

Do not run consumer permission tests through a mode that bypasses the controls being measured. Version the fixture alongside the business rule, and document the current release, binding and test actors.

## Acceptance and failure drill

| Layer | Positive and negative evidence |
| --- | --- |
| Unit | Boundary values at the allowed amount and just outside; deterministic representation and documented error. |
| RAP integration | Valid change saved, active result later read; invalid instance rejected and no corresponding persisted effect. |
| Deployed service | Correct draft activation for the permitted role, denied modification and no persistent change for the read-only role. |
| Test mutation | Introduce a test-only missing projection or misapplied validation, confirm the appropriate integration layer fails, then revert and record fresh results. |

## When to change the decision

If the system does not support a specific double or test tool, use an approved alternative, record the evidence gap and retain the deployed non-production tests. Do not downgrade the definition of release readiness.

## Evidence required before implementation

Verify framework availability, RAP variant, draft and protocol support, non-production service and two test identities, test data isolation and cleanup agreements. No tests were run in a SAP system for this case.

## Practise or review these modules

- [ABAP Unit and test doubles - OO doubles, test seams, SQL, CDS and RAP BO test doubles](../02-Modern-ABAP/04-abap-unit-and-test-doubles.md) (SAP-ABAP-UNIT-001)
- [Testing RAP business objects with ABAP Unit and test doubles](../06-RAP/10-rap-testing.md) (SAP-RAP-TESTING-001)
- [RAP behavior, save and concurrency troubleshooting](../28-Troubleshooting/03-rap-behavior-and-save.md) (SAP-TRBL-RAP-SAVE-001)

## Sources

- [Managing Dependencies on RAP Business Objects with ABAP Unit](https://help.sap.com/docs/abap-cloud/abap-development-tools-user-guide/managing-dependencies-on-rap-business-objects-with-abap-unit) (SRC-CASE-014)
- [RAP Test Concepts](https://help.sap.com/docs/abap-cloud/abap-rap/test-concepts) (SRC-CASE-015)
- [Test (RAP development guide), including Used Frameworks and Tools and managed scenario test examples](https://help.sap.com/docs/abap-cloud/abap-rap/test) (SRC-RAP-008)
- [RAP Validations](https://help.sap.com/docs/abap-cloud/abap-rap/validations) (SRC-TRBL-008)
