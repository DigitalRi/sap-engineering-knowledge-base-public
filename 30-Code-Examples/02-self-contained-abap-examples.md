---
id: SAP-CODE-ABAP-KATAS-001
title: Self-contained ABAP examples for a sandbox
domain: CODE
type: guide
difficulty: foundation
priority: P1
prerequisites: [SAP-ABAP-SYNTAX-001, SAP-ABAP-UNIT-001]
deployment_models: [BTP_ABAP_ENVIRONMENT]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: requires_verification
last_verified: '2026-12-16'
review_frequency: quarterly
volatility: moderate
estimated_hours: 2
tags: [abap, abap-cloud, abap-unit, class-run, internal-tables, examples]
aliases: [ABAP katas, sandbox examples]
sources: [SRC-CODE-003-CLASSRUN-001, SRC-CODE-003-TABLES-002, SRC-CODE-003-ITERATION-003, SRC-ABAP-001, SRC-ABAP-003]
---

# Self-contained ABAP examples for a sandbox

> **Unverified in SAP:** These are complete small exercises intended for a
> compatible sandbox, not deployed objects or a claim that they compile.
> They have **not been syntax-checked, activated, or run in SAP**. The outputs
> and test results below are expectations, not observed results.

Use these independent lessons to practise reducing a table, distinguishing
a missing key from a zero quantity, and projecting only the fields a caller
needs. Every fixture is local and synthetic. The lessons neither read nor
write database tables, make remote requests, nor depend on the SAP demo data
model. They do not test CDS, RAP, authorization, or business processes.

## Target and dependency record

| Attribute | Value |
| --- | --- |
| SAP product and deployment model | SAP BTP ABAP environment development sandbox |
| Target release | Requires verification: record the exact target release and ADT version; no minimum is claimed |
| ABAP language version | ABAP for Cloud Development |
| Required objects | One example custom global class per lesson, with its own local test class; no dependency between lessons |
| Required SAP APIs | `IF_OO_ADT_CLASSRUN` and its console output interface for class-run; `CL_ABAP_UNIT_ASSERT` for local tests. Confirm names, signatures and intended availability in the target. |
| Clean Core | No business API, persistence, or modification of SAP standard; confirm target language and all ADT/ATC checks before making a classification |
| Known limitations | Synthetic integers and small tables; no currency or unit conversion, transaction safety, or workload benchmark |
| Verification | Requires target-system verification |

## Files and expected results

| Lesson | Global class | Local test classes | Expected ADT console | Expected ABAP Unit |
| --- | --- | --- | --- | --- |
| Add positive quantities only | [ZCL_KB_QUANTITY_SUM](abap/zcl_kb_quantity_sum.abap) | [Tests](abap/zcl_kb_quantity_sum.testclasses.abap) | `Positive total: 5` | Two passed: positive-only total and empty input |
| Look up a stock key | [ZCL_KB_STOCK_LOOKUP](abap/zcl_kb_stock_lookup.abap) | [Tests](abap/zcl_kb_stock_lookup.testclasses.abap) | `BOLT exists; quantity: 0`, then `PIN does not exist` | Three passed: positive quantity, existing zero, unknown key |
| Project a stock summary | [ZCL_KB_STOCK_PROJECTION](abap/zcl_kb_stock_projection.abap) | [Tests](abap/zcl_kb_stock_projection.testclasses.abap) | `BOLT: 4`, then `NUT: 6` | Two passed: equality boundary and field mapping, then no matches |

## Set up and verify in ADT

1. Use the [target verification checklist](01-target-verification.md). Verify
   the package language version, the ADT class-run contract, and the unit-test
   assertion class in your SAP sandbox. Do not grant broader privileges just
   to make a demo run.
2. Pick one lesson. In an approved sandbox package create an ABAP class
   named exactly as shown. Copy the global class definition and implementation
   into the class editor, then put the matching file's test source in the
   class's **Test Classes** editor. Do not create the local test class as its
   own repository object. If a class name is occupied, create a new example
   name and change its references in both files rather than overwriting it.
3. Check syntax for the complete class and activate it. Use the first ADT
   diagnostic if the check fails; confirm the target dialect and API release
   information before adapting the code. Run the applicable ATC checks.
4. Run the class as an ABAP application in Eclipse ADT (the class-run console)
   and compare the output with the table. Independently choose **Run As →
   ABAP Unit Test** for that class and compare its assertion count and test
   results. Console formatting may vary.
5. Record the revision, product release, package language, ADT version,
   exact checks run and actual redacted results. Keep the unverified label
   until actual SAP evidence exists. Do not transport these practice objects
   to production.

## What each exercise teaches

- **Reduction:** The example uses `REDUCE` with a zero accumulator and a
  positive-only filter. The integers mean units of the same kind. In actual
  stock planning, ignoring negatives might hide legitimate reversals, and
  bounded integer arithmetic can overflow. Make quantity and unit rules
  explicit rather than reusing the toy policy.
- **Keyed lookup:** The hash key models unique item IDs in the input and
  `READ TABLE` distinguishes present-zero from missing via an explicit flag.
  Treat the quantity as meaningful only when the flag is true. Case and
  normalization are deliberately not modelled. Add duplicate handling before
  accepting external input. A hash table is not always preferable if the
  use case needs ordered or range access.
- **Projection:** The lower bound is inclusive, and the output maps only the
  identifier and quantity. The example does not sort, deduplicate or enforce
  authorization; using a narrower output type by itself is not a security
  boundary. For a large persisted data set, revisit the query boundary
  rather than shipping every row to ABAP for in-memory filtering.

### Extend the tests

1. Add an all-nonpositive quantity input and confirm the result stays zero.
2. Test a missing stock key in an empty input as well as in a populated table.
3. Add a row just below and just above the projection threshold. Check both
   field names and the exact row set, not just the row count.

**Interview check:** When would you replace the hashed table with a sorted one?
Name the lookup pattern and ordering requirements that would change the choice.
How would a test prove that zero stock was not mistaken for an unknown item?

**Mastery check:** You can explain each boundary condition, reproduce the
expected output, and report actual results without calling repository validation
an SAP execution test.

## Sources

- [SAP Help: ADT class execution for SAP BTP ABAP environment](https://help.sap.com/docs/sap-btp-abap-environment/abap-environment/adt-class-execution) (SRC-CODE-003-CLASSRUN-001; search excerpt).
- [SAP samples: internal tables](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/01_Internal_Tables.md) (SRC-CODE-003-TABLES-002).
- [SAP ABAP Keyword Documentation: table iterations with FOR](https://help.sap.com/docs/abap-cloud/abap-keyword/for-table-iterations) (SRC-CODE-003-ITERATION-003; search excerpt).
- [SAP samples: constructor expressions](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/05_Constructor_Expressions.md) (SRC-ABAP-001).
- [SAP samples: ABAP Unit tests and assertion methods](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/14_ABAP_Unit_Tests.md) (SRC-ABAP-003).
