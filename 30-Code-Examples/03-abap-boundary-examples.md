---
id: SAP-CODE-ABAP-BOUNDARIES-001
title: 'ABAP boundary examples: labels, currencies and optional values'
domain: CODE
type: guide
difficulty: foundation
priority: P1
prerequisites: [SAP-CODE-ABAP-KATAS-001]
deployment_models: [BTP_ABAP_ENVIRONMENT]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: requires_verification
last_verified: '2026-12-16'
review_frequency: quarterly
volatility: moderate
estimated_hours: 2
tags: [abap, abap-cloud, abap-unit, examples, class-run, boundary-cases]
aliases: [ABAP boundary katas, input boundaries, optional ABAP values]
sources: [SRC-CODE-003-CLASSRUN-001, SRC-CODE-003-TABLES-002, SRC-ABAP-003, SRC-CODE-004-STRINGS-001, SRC-CODE-004-OPTIONAL-002, SRC-CODE-004-KEYS-003]
---

# ABAP boundary examples: labels, currencies and optional values

> **Unverified in SAP:** These are complete small exercises intended for a
> compatible sandbox. They have not been syntax-checked, activated, or
> executed in an SAP system. The outputs below are expectations, not observed
> results. Do not transport the examples into a production system.

Three independent class-run lessons extend the
[first set of self-contained examples](02-self-contained-abap-examples.md).
The fixtures are synthetic and in memory. They use no database objects,
service calls, business APIs, exchange rates, or demo data installation.

## Target and dependencies

| Attribute | Value |
| --- | --- |
| Product and deployment model | SAP BTP ABAP environment development sandbox |
| Target release | Requires verification; record the exact target and ADT version before use |
| Language version | ABAP for Cloud Development |
| Required objects | Each example custom global class below plus its local test classes include. The lessons do not depend on each other. |
| Required SAP APIs | `IF_OO_ADT_CLASSRUN` and its console output interface; `CL_ABAP_UNIT_ASSERT=>ASSERT_EQUALS` for tests. Check exact signatures and availability in the target. |
| Clean Core | No standard-object changes or business API dependencies; final classification depends on target checks. |
| Limitations | ASCII label fixtures, bounded integer quantities and minor-unit amounts, no persistence or authorization model |
| Verification | Requires target-system verification |

## Source files and expected results

| Lesson | Global class | Local test classes | Expected console | Expected unit cases |
| --- | --- | --- | --- | --- |
| Normalize a display label | [ZCL_KB_LABEL_NORMALIZER](abap/zcl_kb_label_normalizer.abap) | [Tests](abap/zcl_kb_label_normalizer.testclasses.abap) | `Label: [SMALL BATCH]` | Three: case and spaces; spaces-only to empty; repeat normalization unchanged |
| Keep amount totals per currency | [ZCL_KB_CURRENCY_TOTALS](abap/zcl_kb_currency_totals.abap) | [Tests](abap/zcl_kb_currency_totals.testclasses.abap) | `EUR: 900 minor units`, then `USD: 1175 minor units` | Two: no cross-currency mixing, including a negative adjustment; no buckets for empty input |
| Distinguish missing and explicitly zero | [ZCL_KB_QUANTITY_REQUEST](abap/zcl_kb_quantity_request.abap) | [Tests](abap/zcl_kb_quantity_request.testclasses.abap) | `OMITTED: 7`, `ACCEPTED: 0`, then `REJECTED: 7` | Three: omitted; accepted endpoints 0 and 100; rejected -1 and 101 |

## What to notice

- **Display text versus business identity.** `CONDENSE` with its default
  arguments trims ordinary blanks and collapses runs of blanks; `TO_UPPER`
  uppercases the result. The toy rule is not linguistic normalization,
  Unicode equivalence, or an input sanitization policy. Different inputs
  can map to the same label, so do not derive persistent identifiers or
  uniqueness rules from this shortcut. If an empty label is invalid, let
  the caller explicitly report it after normalization.
- **Currency accompanies the amount.** The table has one row per
  `currency_code`. Increment only its non-key minor-unit component. Input
  is assumed to have valid, canonical currency codes and already-scaled
  signed minor units. The class neither performs nor implies currency
  conversion, validation, decimal-place lookup, or rounding. Do not sum the
  returned rows into one number. Reconsider numeric range, row grain, and
  source currency semantics before feeding real data through this pattern.
- **Presence is not initiality.** `IS SUPPLIED` checks whether the method
  got the optional argument. The already-valid current value is retained
  when the request is omitted or rejected, but the result statuses keep
  these outcomes distinct. A supplied zero is a real request. This
  method's boundary is a toy 0–100 range; the method neither mutates
  anything nor implements OData, RAP, or update authorization. A real caller
  must preserve presence information rather than unconditionally passing a
  defaulted argument.

## Run and record evidence

1. Read the [target verification checklist](01-target-verification.md) and
   the [ADT setup steps in the first example guide](02-self-contained-abap-examples.md#set-up-and-verify-in-adt).
   Verify the package language and the class-run and assertion APIs in a
   non-production sandbox first.
2. Pick one lesson. Create the example global class and paste its matching
   local test source into the Test Classes editor, not into a separately
   created global object. If the example name is taken, rename the example
   and its references consistently.
3. Run the ADT syntax and applicable ATC checks, then activate the class.
   Run the class as an ABAP application and run its ABAP Unit tests
   independently. Compare actual output and test counts with the table. If
   behavior differs, capture the first diagnostic and exact target rather
   than patching syntax by guesswork.
4. Record revision, release, language, commands or ADT steps, actual
   results and redacted evidence. Do not relabel as syntax-checked or
   executed without target-system evidence.

**Practice:** Add a zero-net currency bucket and make the reporting choice
explicit: keep it separate or omit it downstream. Try a tab in a display
label and document why plain-blank normalization is not a general
whitespace policy. Call the quantity method through a wrapper that forwards
zero unconditionally; use the test to explain the information it loses.

**Interview check:** Why is one grand total invalid even if all rows have
already been represented as integers? What test distinguishes a caller
omitting a value from a wrapper supplying the type's default?

**Mastery checklist:** Explain the input assumptions, predict all three
console results, cover the negative boundary cases, and distinguish source
evidence from activation and execution evidence.

## Sources

- [SAP Help: ADT class execution](https://help.sap.com/docs/sap-btp-abap-environment/abap-environment/adt-class-execution) (SRC-CODE-003-CLASSRUN-001; search excerpt).
- [SAP samples: internal tables](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/01_Internal_Tables.md) (SRC-CODE-003-TABLES-002).
- [SAP samples: ABAP Unit](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/14_ABAP_Unit_Tests.md) (SRC-ABAP-003).
- [SAP samples: string processing](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/07_String_Processing.md) (SRC-CODE-004-STRINGS-001).
- [SAP ABAP Keyword Documentation: IS SUPPLIED](https://help.sap.com/docs/abap-cloud/abap-keyword/rel-exp-is-supplied) (SRC-CODE-004-OPTIONAL-002; search excerpt).
- [SAP ABAP Keyword Documentation: table type keys](https://help.sap.com/docs/abap-cloud/abap-keywords/types-key) (SRC-CODE-004-KEYS-003; search excerpt).
