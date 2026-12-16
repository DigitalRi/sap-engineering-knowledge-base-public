---
id: SAP-INTV-MODERN-ABAP-AND-TESTING-001
title: Modern ABAP and testing
domain: INTV
type: question-bank
difficulty: mixed
priority: P1
prerequisites:
- SAP-ABAP-SQL-001
- SAP-ABAP-SYNTAX-001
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
verification_status: partially_verified
last_verified: '2026-12-15'
review_frequency: quarterly
volatility: moderate
tags:
- interview
- question-bank
sources:
- SRC-ABAP-002
- SRC-ABAP-009
- SRC-ABAP-001
- SRC-ABAP-003
- SRC-ABAP-004
- SRC-ABAP-006
---

# Modern ABAP and testing

## How to use this set

Answer against a named product/edition, deployment and target release when the scenario depends on them. Treat the model answers as reasoning guides, not proof of runtime or entitlement. For a follow-up, ask the candidate to name the smallest fixture, trace, target-system check or ADR that would prove the critical part of their answer. For Architect-level questions, also ask what would reverse the decision.

## Foundation

### Q02.1.1 · Set based processing

**Question:** What is a common cost of SQL in a loop?

**Model answer:** Repeated round trips and repeated work; check statement counts and input cardinality.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q02.1.2 · Set based processing

**Question:** Why project only required columns?

**Model answer:** To cut transferred data and clarify consumption; confirm the optimizer/plan and don't lose needed semantics.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q02.2.1 · Internal tables and keys

**Question:** When is a hashed lookup useful?

**Model answer:** Unique exact-key lookups dominate and insertion/order constraints fit the collection.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q02.2.2 · Internal tables and keys

**Question:** What must you decide before deduplicating?

**Model answer:** Business key, kept record strategy and whether duplicates are defects or valid history.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q02.3.1 · Contracts and errors

**Question:** Why separate computation from a report screen?

**Model answer:** It enables deterministic tests and reuse without UI or DB setup.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q02.3.2 · Contracts and errors

**Question:** When does a failed validation differ from an infrastructure error?

**Model answer:** Validation is a business rejection; transient infrastructure failure may be retryable only with safe idempotency.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q02.4.1 · ABAP Unit and doubles

**Question:** What does a unit test isolate?

**Model answer:** One small behavior/invariant, keeping DB, time and remote dependencies controlled.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q02.4.2 · ABAP Unit and doubles

**Question:** Why use fixed dates in fixtures?

**Model answer:** Tests stay deterministic at midnight, year transitions and locale boundaries.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q02.5.1 · Refactoring and data edge cases

**Question:** What is a characterization test?

**Model answer:** It records observed legacy behavior before changes, including odd behavior that may be required.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q02.5.2 · Refactoring and data edge cases

**Question:** Is floating-point equality suitable for financial examples?

**Model answer:** Don't rely on binary floating point or arbitrary equality; model amount, currency and explicit rounding semantics.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.


## Intermediate

### Q02.1.3 · Set based processing

**Question:** How do you refactor a report with per-item lookups?

**Model answer:** Collect unique keys or express set logic, define duplicate/missing behavior and compare fixed outputs and traces.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q02.2.3 · Internal tables and keys

**Question:** Choose table types for output and keyed lookup?

**Model answer:** Keep ordered output separate from keyed in-memory lookups; reflect access pattern and quantity.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q02.3.3 · Contracts and errors

**Question:** How should an operation communicate item failures?

**Model answer:** Use a typed result or exception boundary with item keys and a stable category; avoid logging sensitive content.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q02.4.3 · ABAP Unit and doubles

**Question:** How would you test availability stock rules?

**Model answer:** Inject a reader/clock, seed zero, exact, insufficient and missing values, assert numeric outcome and errors.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q02.5.3 · Refactoring and data edge cases

**Question:** How do you handle currencies in totals?

**Model answer:** Aggregate by currency or apply an approved rate, date and rounding policy before combination.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.


## Advanced

### Q02.1.4 · Set based processing

**Question:** Performance improves but totals change after a join. Now what?

**Model answer:** Compare row grain, missing rows and deduplication before accepting performance; correctness gates the change.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q02.2.4 · Internal tables and keys

**Question:** A lookup returns a different purchase item after sorting. What is suspect?

**Model answer:** An incomplete key or reliance on incidental order; use the complete business key and test tie behavior.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q02.3.4 · Contracts and errors

**Question:** A job times out after committing. What should retry do?

**Model answer:** Look up outcome by stable operation ID or reconcile existing state before writing again.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q02.4.4 · ABAP Unit and doubles

**Question:** Unit tests pass but the CDS role filters differently in QA. How would you catch it?

**Model answer:** Run integration tests against the actual view with representative role assignments and negative cases.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q02.5.4 · Refactoring and data edge cases

**Question:** A rounding difference accumulates at header level. How do you diagnose it?

**Model answer:** Compare line-round versus total-round rules, rate timing and units against independently calculated cases.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.


## Expert

### Q02.1.5 · Set based processing

**Question:** How do you validate a tuning result?

**Model answer:** Measure representative data distributions, SQL calls, elapsed percentiles and memory with identical output and settings. Compare the same inputs and execution conditions, with both cold and warm runs where relevant. Record result reconciliation by business key, not just elapsed time. A change that improves a median but increases blocking, peak memory or tail latency under production-like concurrency needs more work (SRC-ABAP-002, SRC-ABAP-009).

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q02.2.5 · Internal tables and keys

**Question:** How do you assess an alternative on a high-volume job?

**Model answer:** Benchmark lookup mix, memory and build/sort cost; verify business key uniqueness and peak batch sizes. A hashed key can suit exact lookups on a genuinely unique business key; sorted access may suit ordered scans and groups. Measure load plus queries, including failed lookups and payload size. Check duplicates deliberately before replacing a standard table; an apparent speedup that rejects valid rows is a regression (SRC-ABAP-009).

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q02.3.5 · Contracts and errors

**Question:** What is risky about broadly catching and ignoring exceptions?

**Model answer:** It hides partial failure and incorrect success status; map only exceptions you can handle and observe others safely. Catch recoverable business errors at the place that owns the recovery and preserve the underlying diagnostic context. A timeout in a downstream write may leave outcome unknown; do not turn it into success or automatically repeat it. Correlate the attempt with a safe identifier and route the ambiguity to reconciliation (SRC-ABAP-006).

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q02.4.5 · ABAP Unit and doubles

**Question:** What evidence would justify a production regression fix?

**Model answer:** A failing reproducible synthetic fixture, a narrow change, passing regression plus coherent baseline and rollout evidence. Before rollout, reproduce the failure on the old implementation, prove the corrected behavior on the same fixture and test adjacent valid and invalid cases. For rounding, assert expected units and boundary values, not merely non-empty output. Use a representative integration test if the defect crossed a service or database boundary (SRC-ABAP-003).

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q02.5.5 · Refactoring and data edge cases

**Question:** How do you de-risk removing dead custom code?

**Model answer:** Confirm meaningful usage and exceptional schedules, get process-owner review, preserve rollback/archive and monitor after disabling. Check scheduled jobs, dynamic callers and integration consumers as well as static references. Cover year-end and one-off duties with process-owner evidence where usage history is short. Prefer a reversible disable before deletion; define who monitors for missed outputs and the conditions for restoring the entry point (SRC-ABAP-006).

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.


## Architect

### Q02.1.6 · Set based processing

**Question:** When keep logic in ABAP after measuring?

**Model answer:** When transfer and runtime are acceptable and pushdown would lose required portability, clarity or support. Filter early using supported SQL, but keep low-volume procedural rules in a testable ABAP component when pushing them down adds complexity without meaningful benefit. If a workload later crosses its latency or transfer budget, remeasure and compare a narrowly scoped database alternative with parity tests (SRC-ABAP-002, SRC-ABAP-009).

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q02.2.6 · Internal tables and keys

**Question:** What belongs in a performance guardrail?

**Model answer:** Representative limits, expected concurrency, measurable regression thresholds and an owner for exceptions. Define a dataset shape with skew and duplicate keys, a peak batch size, a concurrency scenario and an elapsed, memory and database-load budget. Compare baseline and candidate under the same conditions. Re-run on material platform changes and make the runtime owner approve any temporary exception (SRC-ABAP-009).

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q02.3.6 · Contracts and errors

**Question:** How do you design errors across multiple services?

**Model answer:** Define error categories, stable correlation, retry ownership, safe log fields and truthful user-visible states. Separate validation, authorization, transient dependency failure and unknown write outcome. The service that owns a write should own its retry policy and reconciliation. For example, show pending if a remote commit is unconfirmed, rather than prompting a duplicate submission. Test the same categories across entry points (SRC-ABAP-006).

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q02.4.6 · ABAP Unit and doubles

**Question:** How do you balance tests for delivery speed?

**Model answer:** Use unit checks for rules, integration for contracts and permissions, and a small number of real user flows for risk. Keep deterministic rules and failure branches in fast unit suites, test actual authorization and service contracts in integration, and protect a few critical user journeys end to end. Avoid teaching mocks to repeat the implementation. Track escaped defects and flakiness to decide which layer to strengthen (SRC-ABAP-003).

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q02.5.6 · Refactoring and data edge cases

**Question:** When do you move from refactoring to replacement?

**Model answer:** When measured constraints can't be met incrementally, invariants are known and reversible migration/parallel comparison is funded. Replace only where a measured limit or support boundary survives incremental fixes. Capture behavior first, including rare transactions; build contract-compatible slices and route cohorts with reversible cutovers. Retain the existing implementation if the new design cannot reconcile results or preserve a mandatory rule at the required cost (SRC-ABAP-004, SRC-ABAP-006).

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.


## Practise or review these modules

- [Modern ABAP SQL - expressions, joins, CTEs, window functions and performance](../02-Modern-ABAP/02-abap-sql.md) (SAP-ABAP-SQL-001)
- [Modern ABAP syntax - expressions, inline declarations and internal table operations](../02-Modern-ABAP/01-modern-abap-syntax.md) (SAP-ABAP-SYNTAX-001)
- [ABAP Unit and test doubles - OO doubles, test seams, SQL, CDS and RAP BO test doubles](../02-Modern-ABAP/04-abap-unit-and-test-doubles.md) (SAP-ABAP-UNIT-001)
- [Refactoring legacy ABAP safely - characterization tests, seams and incremental strangling](../14-Software-Engineering/04-refactoring-legacy-abap.md) (SAP-SWE-REFACTOR-001)

## Sources

- [ABAP cheat sheet: ABAP SQL (SAP-samples/abap-cheat-sheets)](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/03_ABAP_SQL.md) (SRC-ABAP-002)
- [ABAP cheat sheet: ABAP Performance Notes (SAP-samples/abap-cheat-sheets)](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/32_Performance_Notes.md) (SRC-ABAP-009)
- [ABAP cheat sheet: Constructor Expressions (SAP-samples/abap-cheat-sheets)](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/05_Constructor_Expressions.md) (SRC-ABAP-001)
- [ABAP cheat sheet: ABAP Unit Tests (SAP-samples/abap-cheat-sheets)](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/14_ABAP_Unit_Tests.md) (SRC-ABAP-003)
- [ABAP cheat sheet: ABAP Examples Using Object-Oriented Design Patterns (SAP-samples/abap-cheat-sheets)](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/34_OO_Design_Patterns.md) (SRC-ABAP-004)
- [Clean ABAP style guide (SAP/styleguides)](https://github.com/SAP/styleguides/blob/main/clean-abap/CleanABAP.md) (SRC-ABAP-006)
