---
id: SAP-TMPL-UNIT-TEST-PLAN-001
title: "Unit test plan template"
domain: TMPL
type: template
difficulty: intermediate
priority: n/a
prerequisites: [SAP-ABAP-UNIT-001]
deployment_models: [NOT_APPLICABLE]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: expert_judgment
last_verified: '2026-12-16'
review_frequency: annual
volatility: stable
tags: [template, unit-testing]
sources: [SRC-ABAP-003]
---

# Unit test plan template

Use this form for deterministic behavior of one unit. Doubles can isolate
logic; they do not prove persistence, authorization or another component's behavior.

## Blank form

| Field | Entry |
| --- | --- |
| Unit and success criteria | Behavior under test, requirement and owner |
| Target/tooling | Edition, release, ABAP language version, runner and test-double support |
| Isolation | Dependencies abstracted, fixture/reset, clock/random/network controls |
| Out of scope | Real database, external APIs, roles and other integration checks |
| Safety | Synthetic data, no writes outside fixture, no order dependence |
| Exit rule | Mandatory cases, forbidden side effects and evidence location |

| Case | Given | When | Then | Status/evidence |
| --- | --- | --- | --- | --- |
| ID | Fixture/preconditions | One action | Output, error or absent side effect | Planned / not run / passed / failed |

## Filled example: Reservation quantity rule

Illustrative and unexecuted. Use a pure method with no database, clock or
network. The fictional rule approves positive quantities up to and
including available stock.

| Case | Given | When | Then | Status |
| --- | --- | --- | --- | --- |
| UT-01 | Ten available | Request exactly ten | Approved | Not run |
| UT-02 | Ten available | Request eleven | Rejected as exceeding limit | Not run |
| UT-03 | Ten available | Request zero | Rejected as invalid input | Not run |
| UT-04 | Zero available | Request one | Rejected as exceeding limit | Not run |

Exit requires all four outcomes in ABAP Unit at the reviewed target revision.
A separate integration check tests concurrent inventory updates. Record
the runner, test results and any skipped cases rather than a coverage number alone.

See [ABAP Unit and test doubles](../02-Modern-ABAP/04-abap-unit-and-test-doubles.md)
and [SAP-samples ABAP Unit Tests](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/14_ABAP_Unit_Tests.md) (SRC-ABAP-003).
