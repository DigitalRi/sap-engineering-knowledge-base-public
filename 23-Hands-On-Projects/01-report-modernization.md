---
id: SAP-PROJECT-REPORT-MODERNIZATION-001
title: Report modernization
domain: PROJECT
type: project
difficulty: foundation
priority: P1
prerequisites:
- SAP-ABAP-SYNTAX-001
- SAP-ABAP-SQL-001
- SAP-ABAP-UNIT-001
- SAP-SWE-REFACTOR-001
deployment_models:
- BTP_ABAP_ENVIRONMENT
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
- foundation
sources:
- SRC-ABAP-001
- SRC-ABAP-009
- SRC-ABAP-002
- SRC-ABAP-003
- SRC-ABAP-004
- SRC-ABAP-006
estimated_hours: 6
---

# Report modernization

## Goal and scope

Replace a slow, hard-to-test synthetic open-order report without changing finance totals. Work with synthetic data only. Document the system, exact release and deployment model, ABAP language version where applicable, and which actions are not in scope.

## Prerequisites and access

ABAP sandbox; Standard ABAP baseline, then evaluate Cloud-compatible APIs separately. Pricing, trial availability and exact entitlements are **unverified**.

## Architecture, data model and objects

Reader→query adapter→aggregator→report; order item with amount, currency, due day and status; query interface, aggregate class, driver and Unit tests.

Before writing code, capture business keys, transaction boundary, role matrix and rollback plan. Prefer standard functionality and released APIs; record and classify any unsupported dependency before proceeding.

## Implementation steps and fixtures

1. Seed five items with two currencies, one cancelled item, one due today and one duplicate input row.
2. Freeze the expected grouped output and define whether duplicate item keys overwrite or fail.
3. Extract data selection from presentation, use one bounded set operation per run, and compare traces with the old loop.
4. Add pure ABAP Unit tests and execution evidence under a restricted role.

## Acceptance criteria

- Two decimals and currency partitions match the oracle.
- cancelled rows are excluded.
- empty input returns zero data rows, not an exception.
- new execution count does not grow per item.

## Troubleshooting and portfolio evidence

Build a synthetic old-versus-new trace; show semantics you preserved, not just syntactic changes. If the first run fails, capture the failing fixture, release and observed result before changing the model. For performance, report the fixture, measurement method and result instead of claiming a universal response time.

## Code and verification

No sample code supplied for this lab. **Illustrative; not executed or activated in an SAP system.** Separate local/mock evidence from checks requiring a compatible SAP tenant/system.

## Practise or review these modules

- [Modern ABAP syntax - expressions, inline declarations and internal table operations](../02-Modern-ABAP/01-modern-abap-syntax.md) (SAP-ABAP-SYNTAX-001)
- [Modern ABAP SQL - expressions, joins, CTEs, window functions and performance](../02-Modern-ABAP/02-abap-sql.md) (SAP-ABAP-SQL-001)
- [ABAP Unit and test doubles - OO doubles, test seams, SQL, CDS and RAP BO test doubles](../02-Modern-ABAP/04-abap-unit-and-test-doubles.md) (SAP-ABAP-UNIT-001)
- [Refactoring legacy ABAP safely - characterization tests, seams and incremental strangling](../14-Software-Engineering/04-refactoring-legacy-abap.md) (SAP-SWE-REFACTOR-001)

## Sources

- [ABAP cheat sheet: Constructor Expressions (SAP-samples/abap-cheat-sheets)](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/05_Constructor_Expressions.md) (SRC-ABAP-001)
- [ABAP cheat sheet: ABAP Performance Notes (SAP-samples/abap-cheat-sheets)](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/32_Performance_Notes.md) (SRC-ABAP-009)
- [ABAP cheat sheet: ABAP SQL (SAP-samples/abap-cheat-sheets)](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/03_ABAP_SQL.md) (SRC-ABAP-002)
- [ABAP cheat sheet: ABAP Unit Tests (SAP-samples/abap-cheat-sheets)](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/14_ABAP_Unit_Tests.md) (SRC-ABAP-003)
- [ABAP cheat sheet: ABAP Examples Using Object-Oriented Design Patterns (SAP-samples/abap-cheat-sheets)](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/34_OO_Design_Patterns.md) (SRC-ABAP-004)
- [Clean ABAP style guide (SAP/styleguides)](https://github.com/SAP/styleguides/blob/main/clean-abap/CleanABAP.md) (SRC-ABAP-006)
