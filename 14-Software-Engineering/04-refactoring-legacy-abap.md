---
id: SAP-SWE-REFACTOR-001
title: Refactoring legacy ABAP safely - characterization tests, seams and incremental strangling
domain: SWE
type: module
difficulty: advanced
priority: P1
prerequisites:
  - SAP-SWE-TEST-001
  - SAP-ABAP-OO-001
related_topics:
  - SAP-SWE-TEST-001
  - SAP-SWE-DESIGN-001
  - SAP-SWE-REVIEW-001
  - SAP-SWE-DOCS-001
  - SAP-DEVOPS-BRANCHING-001
  - SAP-CC-BROWNFIELD-001
  - SAP-CC-WRAPPER-001
  - SAP-ABAP-CLEAN-001
deployment_models:
  - ECC
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
minimum_release: "Test seams: Standard ABAP 7.50+ (verify); other techniques: any release with ABAP Objects"
clean_core_status: context_dependent
verification_status: expert_judgment
last_verified: 2026-12-15
review_frequency: annual
volatility: stable
estimated_hours: 8
tags: [refactoring, legacy-code, characterization-tests, test-seams, strangler-fig, extract-method, abap-cleaner, technical-debt, brownfield]
aliases: [legacy ABAP modernisation, working with legacy code, strangler pattern]
sources: [SRC-ABAP-003, SRC-ABAP-006, SRC-ABAP-007, SRC-SWE-004]
---

# Refactoring legacy ABAP safely - characterization tests, seams and incremental strangling

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 8 hours |
| Market relevance | High - most SAP work is brownfield; S/4HANA conversions and Clean Core programmes depend on safe refactoring. |
| Future relevance | High - AI tools accelerate refactoring but increase the need for safety nets. |
| Clean Core relevance | Context dependent - refactoring is the vehicle for moving Level C/D code towards Level A/B (see SAP-CC-BROWNFIELD-001). |
| Products and releases | ECC, S/4HANA on-premise and private cloud |
| Deployment models | ECC, on-premise, private cloud |

## 1. Executive summary

Refactoring means changing structure without changing behaviour. In legacy ABAP - long reports, function groups with global data, includes shared across programs, `SELECT` inside loops, logic in user exits - the risk is not the new code but **unknown behaviour** of the old code. The safe sequence is:

1. **Pin behaviour** with characterization tests (golden master) - see [SAP-SWE-TEST-001](02-test-strategy-and-test-pyramid.md).
2. **Create seams** so dependencies (database, other function modules, time, user) can be replaced in tests.
3. **Refactor in small steps,** each step transportable and reversible.
4. **Strangle** the legacy entry point: new callers use a new class API; the old function module becomes a thin wrapper, then disappears.

Tools help: ABAP Cleaner automates many mechanical clean-ups (SRC-ABAP-007), ADT offers refactoring support (rename, extract method), and abapGit exports make diffs reviewable (SRC-SWE-004).

## 2. Learning objectives

1. Decide whether to refactor, rewrite or leave code alone.
2. Write characterization tests for function modules and reports.
3. Introduce seams: interfaces, injected dependencies, and test seams as a temporary option.
4. Apply extract method, extract class, replace global data with parameters.
5. Apply the strangler pattern to legacy entry points.
6. Plan refactoring alongside feature work without a big-bang.

## 3. Prerequisites

[SAP-SWE-TEST-001](02-test-strategy-and-test-pyramid.md), [SAP-ABAP-OO-001](../02-Modern-ABAP/03-object-oriented-abap.md).

## 4. Conceptual explanation

### 4.1 Refactor, rewrite or leave

| Situation | Choice |
| --- | --- |
| Stable code, rarely changed, few incidents | Leave it (document its risk) |
| Frequently changed, incident-prone | Refactor incrementally |
| Behaviour must change fundamentally or target is a new model (RAP, ABAP Cloud) | Rewrite behind a strangler with golden master comparison |
| Used by obsolete process | Retire it |

### 4.2 Seams in ABAP

| Seam | How | When |
| --- | --- | --- |
| Interface injection | Extract dependency into an interface, pass via constructor or setter | Preferred; works in classes |
| Wrapper around function module | Class that calls the function module, behind an interface | Legacy calls inside new code |
| Test seams (`TEST-SEAM` / `TEST-INJECTION`) | Mark code blocks replaceable in tests | Legacy code you cannot restructure yet; Standard ABAP only (see SAP-ABAP-UNIT-001) |
| ABAP SQL / CDS test doubles | Redirect database access in tests | Code with SQL you do not want to touch yet |

### 4.3 The strangler pattern

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
    CALLERS[Existing callers] --> FM[Legacy function module]
    FM -->|step 2: delegates| NEW[New class API]
    NEWCALLERS[New callers] --> NEW
    NEW --> CORE[Refactored core logic]
```

Step 1: new class API built and tested; step 2: legacy function module delegates to it; step 3: callers migrate; step 4: function module is retired.

### 4.4 Safe mechanical steps

- Rename for clarity (ADT rename refactoring).
- Extract method from long `FORM`s or methods.
- Replace global variables with parameters.
- Replace `SELECT` in loops with set-based reads.
- Run ABAP Cleaner to modernise syntax where semantics are preserved.

> **Technical restriction:** Some modernisations change semantics subtly (for example inline declarations changing scope, `READ TABLE` vs table expressions raising exceptions). Characterization tests must exist before such changes.

## 5. Internal working and architecture

Legacy function groups keep global data across calls in the same internal session; refactoring into classes with instance state changes lifetime. When replacing a function module call by a class, decide explicitly whether state must persist between calls (rarely desired).

## 6. Business use cases

- Allocation logic in a 5,000-line report that every season needs changes.
- Purchasing user exits with duplicated validation logic.
- Preparing custom code for ABAP Cloud in a brownfield S/4HANA (see [SAP-CC-BROWNFIELD-001](../03-Clean-Core/05-clean-core-brownfield-remediation.md)).

## 7. Technical use cases

- Extracting logic from a user exit into a testable class.
- Replacing direct table reads of SAP tables with CDS views or released APIs via wrappers (see [SAP-CC-WRAPPER-001](../03-Clean-Core/04-wrapper-pattern.md)).

## 8. Step-by-step implementation

1. Choose a target with high change frequency and incident history.
2. Record a golden master (inputs and outputs) from representative, anonymised cases.
3. Write characterization tests.
4. Introduce a seam for the first dependency (usually database access).
5. Extract the core decision logic into a class with an interface.
6. Make the legacy entry point delegate (strangler).
7. Transport after each step; keep steps small.
8. Migrate callers; retire the old code; record the decision (see [SAP-SWE-DOCS-001](05-technical-documentation-and-adrs.md)).

## 9. Code examples

### 9.1 Legacy function module becomes a thin delegate

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA on-premise or private cloud |
| Target release | 7.50+ syntax |
| ABAP language version | Standard ABAP (function module), new class may be ABAP Cloud |
| Deployment model | On-premise, Private Cloud |
| Required objects | Function module `Z_CALC_SEASON_DISCOUNT` (synthetic); class `ZCL_SEASON_DISCOUNT` with interface `ZIF_SEASON_DISCOUNT` |
| Required released APIs | None |
| Clean Core | Function module Level C/D (classic); class Level A |
| Known limitations | Parameter types simplified; exception mapping simplified |
| Verification | Illustrative or pseudocode |

```abap
FUNCTION z_calc_season_discount.
*"  IMPORTING iv_season TYPE char4  iv_amount TYPE p
*"  EXPORTING ev_discount TYPE p
  " Strangler step: keep the old signature for existing callers,
  " delegate to the new, unit-tested class
  ev_discount = zcl_season_discount=>create( )->calculate(
                  season = iv_season
                  amount = iv_amount ).
ENDFUNCTION.
```

```abap
CLASS zcl_season_discount DEFINITION PUBLIC FINAL CREATE PRIVATE.
  PUBLIC SECTION.
    INTERFACES zif_season_discount.
    ALIASES calculate FOR zif_season_discount~calculate.
    CLASS-METHODS create RETURNING VALUE(result) TYPE REF TO zcl_season_discount.
    METHODS constructor IMPORTING rates TYPE REF TO zif_season_rate_reader.
  PRIVATE SECTION.
    CONSTANTS max_discount TYPE p LENGTH 15 DECIMALS 2 VALUE '150.00'.
    DATA rates TYPE REF TO zif_season_rate_reader.
ENDCLASS.

CLASS zcl_season_discount IMPLEMENTATION.
  METHOD create.
    result = NEW #( rates = NEW zcl_season_rate_reader_db( ) ).
  ENDMETHOD.
  METHOD constructor.
    me->rates = rates.
  ENDMETHOD.
  METHOD zif_season_discount~calculate.
    DATA(rate) = rates->rate_for( season ).          " 0 for unknown season
    result = nmin( val1 = amount * rate / 100 val2 = max_discount ).
  ENDMETHOD.
ENDCLASS.
```

## 10. Explanation of the code

Existing callers continue to call the function module; its body now delegates to a class whose dependency (rate reader) is injectable. The golden-master test from SAP-SWE-TEST-001 (example 9.3) runs unchanged against the function module and proves equal behaviour; new unit tests cover the class directly with a double reader. The magic number from the legacy code became a named constant, documented by the golden master case that observed the cap.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    A[Pick target] --> B[Golden master + characterization tests]
    B --> C[Introduce seam]
    C --> D[Extract class + unit tests]
    D --> E[Legacy entry delegates]
    E --> F[Migrate callers]
    F --> G[Retire legacy]
```

## 12. Best practices

1. Never refactor without a safety net.
2. Separate refactoring transports from feature transports where possible.
3. Small steps, each releasable.
4. Keep old signatures stable until callers migrate.
5. Record found bugs; do not fix them silently during refactoring.

## 13. Common mistakes

- "While I'm here" rewrites that mix behaviour change and restructuring.
- Removing global state that callers implicitly rely on.
- Trusting ABAP Cleaner output without tests for semantic changes.

## 14. Anti-patterns

| Anti-pattern | Better |
| --- | --- |
| Big-bang rewrite with parallel run "later" | Strangler with golden master per step |
| Copy-paste of legacy code into a class | Extract and restructure with tests |

## 15. Performance considerations

Refactoring is the right moment to fix `SELECT` in loops and redundant reads - but as a separate, measured step with tests and an SQL trace comparison.

## 16. Security considerations

Legacy code often lacks authorization checks or uses dynamic constructs unsafely; add checks as explicit, reviewed behaviour changes (see [SAP-SEC-CODING-001](../16-Security/02-secure-abap-coding.md)).

## 17. Testing strategies

Golden master for the old entry point; unit tests for new classes; integration test for wiring. Keep the golden master until the legacy entry is retired.

## 18. Debugging and troubleshooting

When golden master tests fail after a step, revert the step rather than patch forward; compare intermediate values with the debugger in both versions.

## 19. Alternatives and trade-offs

| Option | Trade-off |
| --- | --- |
| Test seams | Fast to add; couple tests to implementation; Standard ABAP only |
| Interface extraction | Cleaner; more initial change |
| Rewrite in RAP / ABAP Cloud | Strategic; highest effort; needs strangler and golden master |

## 20. Real-world enterprise scenarios

A season-discount function used by 14 programs was strangled over three release trains: golden master with 200 cases, class extraction, delegation, caller migration. Two latent bugs found by the golden master were fixed afterwards as separate, approved changes.

## 21. Hands-on exercises

1. Choose a function module you know; record ten golden master cases.
2. Extract its core logic into a class behind an interface.
3. Make the function module delegate and run the golden master.

## 22. Exercises with reference solutions

**Exercise.** During refactoring you find that unknown seasons return a discount of 0 instead of an error. Fix it now?

*Solution:* No. Record it, keep behaviour identical during refactoring, then change it as a separate, approved behaviour change with updated tests and communication to callers.

## 23. Interview questions and answers

1. **What is a characterization test?** A test that captures current behaviour to protect refactoring.
2. **What is the strangler pattern?** Gradually routing callers from legacy code to a new implementation until the legacy can be removed.
3. **What is a seam?** A place where behaviour can be replaced without editing the code under test, for example an injected interface.
4. **Why separate refactoring from feature changes?** To keep behaviour changes visible, reviewable and reversible.
5. **When leave legacy code alone?** When it is stable, rarely changed and low-risk.

## 24. Mastery checklist

- [ ] I can write a golden master test.
- [ ] I can introduce seams in legacy code.
- [ ] I can plan a strangler migration.

## 25. Related topics

- [SAP-SWE-TEST-001](02-test-strategy-and-test-pyramid.md)
- [SAP-SWE-DESIGN-001](01-design-principles-and-modularisation.md)
- [SAP-SWE-REVIEW-001](03-code-review-and-static-analysis.md)
- [SAP-SWE-DOCS-001](05-technical-documentation-and-adrs.md)
- [SAP-DEVOPS-BRANCHING-001](../15-DevOps/03-branching-and-release-management.md)
- [SAP-CC-BROWNFIELD-001](../03-Clean-Core/05-clean-core-brownfield-remediation.md)
- [SAP-CC-WRAPPER-001](../03-Clean-Core/04-wrapper-pattern.md)

## 26. Official documentation and references

- SRC-ABAP-003 - ABAP cheat sheet: ABAP Unit Tests (test seams, doubles)
- SRC-ABAP-006 - Clean ABAP style guide
- SRC-ABAP-007 - ABAP Cleaner
- SRC-SWE-004 - abapGit (exports for diff and review)

## 27. Verification

| Item | Value |
| --- | --- |
| Last verification date | 2026-12-15 |
| Confidence | Medium - techniques are established practice; tool facts cited |
| Verified against | SRC-ABAP-003, SRC-ABAP-007, SRC-SWE-004 |
| Not verified | Introduction release of test seams; behaviour of specific ABAP Cleaner rules. No code was executed. |
