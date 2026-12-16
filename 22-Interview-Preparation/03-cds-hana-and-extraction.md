---
id: SAP-INTV-CDS-HANA-AND-EXTRACTION-001
title: CDS HANA and extraction
domain: INTV
type: question-bank
difficulty: mixed
priority: P1
prerequisites:
- SAP-CDS-VIEW-ENTITIES-001
- SAP-CDS-ASSOCIATIONS-001
- SAP-CDS-DCL-001
- SAP-CDS-CDC-001
- SAP-HANA-AMDP-001
- SAP-HANA-SQL-ANALYSIS-001
deployment_models:
- BTP_ABAP_ENVIRONMENT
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
- SRC-CDS-001
- SRC-CDS-002
- SRC-CDS-003
- SRC-CDS-008
- SRC-CDS-020
- SRC-HANA-006
- SRC-HANA-002
---

# CDS HANA and extraction

## How to use this set

Answer against a named product/edition, deployment and target release when the scenario depends on them. Treat the model answers as reasoning guides, not proof of runtime or entitlement. For a follow-up, ask the candidate to name the smallest fixture, trace, target-system check or ADR that would prove the critical part of their answer. For Architect-level questions, also ask what would reverse the decision.

## Foundation

### Q03.1.1 · Grain and associations

**Question:** What is the grain of an item view?

**Model answer:** The business key of one output row, typically document plus item for this example.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q03.1.2 · Grain and associations

**Question:** Does a to-one declaration remove duplicate data?

**Model answer:** No. It expresses a relationship assumption; the source and predicates must actually satisfy it.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q03.2.1 · Authorization and reuse

**Question:** What is DCL for in ABAP CDS?

**Model answer:** It defines access conditions for supported CDS consumption, tied to the model and authorization design.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q03.2.2 · Authorization and reuse

**Question:** Does hiding a field in Fiori secure backend data?

**Model answer:** No. Protect the service and underlying data access, not only rendering.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q03.3.1 · ABAP SQL and pushdown

**Question:** Why push filtering near the DB?

**Model answer:** It can reduce processed/exported records when selective and supported; confirm with measured plans.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q03.3.2 · ABAP SQL and pushdown

**Question:** When is an AMDP not the starting choice?

**Model answer:** When ABAP SQL/CDS can express the requirement cleanly and meet the measured SLO.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q03.4.1 · Data extraction modes

**Question:** What distinguishes a snapshot from delta?

**Model answer:** A snapshot represents full state for a scope; delta transfers qualifying changes since a position.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q03.4.2 · Data extraction modes

**Question:** Can a timestamp delta infer every delete?

**Model answer:** Not automatically. Design an explicit delete representation or reconcile against full state.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q03.5.1 · HANA performance evidence

**Question:** What is the difference between throughput and latency?

**Model answer:** Throughput is work completed per interval; latency is time per operation and distribution matters.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q03.5.2 · HANA performance evidence

**Question:** Why compare behavior before timings?

**Model answer:** A fast query that changes filters, units or result grain is not an equivalent implementation.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.


## Intermediate

### Q03.1.3 · Grain and associations

**Question:** How would you prevent translation joins from duplicating rows?

**Model answer:** Restrict to intended language or model a unique fallback rule; test missing and multiple matches.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q03.2.3 · Authorization and reuse

**Question:** How do you test a role-filtered view?

**Model answer:** Use a permitted and restricted user against the actual consuming entity; assert row presence and absence.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q03.3.3 · ABAP SQL and pushdown

**Question:** Choose a technique for aggregation shared by two apps?

**Model answer:** Prefer reusable CDS when supported; one ABAP SQL query may suffice for a single caller.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q03.4.3 · Data extraction modes

**Question:** How would you validate generic delta?

**Model answer:** Test overlap, late updates, duplicate handling, timestamp completeness and deletion policy.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q03.5.3 · HANA performance evidence

**Question:** What inputs should a query benchmark use?

**Model answer:** Typical and large sets, realistic skew and representative filters, with repeated runs and consistent conditions.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.


## Advanced

### Q03.1.4 · Grain and associations

**Question:** Totals double only when consumers request a path expression. Why?

**Model answer:** The path can bring a join into the query; verify real cardinality and the projected field's business grain.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q03.2.4 · Authorization and reuse

**Question:** A projection returns rows that the interface layer did not. What next?

**Model answer:** Check whether access control applies at the consumption target; inspect explicit authorization behavior per access path.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q03.3.4 · ABAP SQL and pushdown

**Question:** How would you evaluate a table function with custom ranking?

**Model answer:** Test deterministic tie handling, supported language/release, allowed source objects, auth/client behavior and plans.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q03.4.4 · Data extraction modes

**Question:** A joined text changes but no update arrives. What do you inspect?

**Model answer:** Check extraction supports that source and mapping, subscriber configuration and whether the expected text change is part of the contract.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q03.5.4 · HANA performance evidence

**Question:** The trace shows one slow statement versus hundreds of fast ones. How prioritize?

**Model answer:** Compare total contribution at realistic concurrency, characterize waits and test a targeted change for each dominant cost.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.


## Expert

### Q03.1.5 · Grain and associations

**Question:** What would you test before releasing a shared model?

**Model answer:** Grain, currencies/units, cardinality, null behavior, authorization, representative plans and backward-compatible projections. Include zero, one and multiple association matches, missing currency and data for two role partitions. Reconcile counts and measures at the published grain, then run the consumer queries at representative volume. A cardinality declaration describes a relationship; it is not a substitute for enforcing the intended data shape (SRC-CDS-003).

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q03.2.5 · Authorization and reuse

**Question:** How should you treat privileged reads in a review?

**Model answer:** Require a justified use case, narrow exposure, separate permission tests and audit; do not rely on UI filtering. Determine who can invoke the path, at what grain and for what purpose. A background reconciliation may justify narrowly scoped privileged reads where supported, but exposing the same unrestricted dataset through a general service would not. Test authorized and denied callers at the actual boundary (SRC-CDS-001).

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q03.3.5 · ABAP SQL and pushdown

**Question:** Where can a database-specific implementation be a valid trade?

**Model answer:** Where a reproducible bottleneck and invariant justify it, with portability and maintenance cost recorded and an owner assigned. Use SQL traces and execution plans to identify where the work occurs. If an AMDP design is the only measured option that meets the deadline, isolate the HANA-specific boundary and test output semantics, authorization and ownership. Revert to the simpler implementation if the measured lead disappears (SRC-CDS-020, SRC-HANA-002).

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q03.4.5 · Data extraction modes

**Question:** How do you reinitialize without silent data loss?

**Model answer:** Establish a cutoff/state, preserve evidence, quarantine or replay overlap, reconcile source and target keys/measures. Decide who owns the subscriber checkpoint and establish a boundary at which source and target can be reconciled. Keep deltas during the snapshot gap or deliberately pause the producer, as appropriate for the route. Test a delete and an update that straddles cutover; do not mark complete on row count alone (SRC-CDS-008).

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q03.5.5 · HANA performance evidence

**Question:** How do you handle workload regressions after transport?

**Model answer:** Capture baselines, roll back or constrain impact, compare plans and runtime conditions, and reintroduce only after measured validation. Compare original and new behavior under equivalent filter selectivity, volumes and concurrency before blaming a plan. Protect the workload first, for example by reverting through the agreed deployment path. Compare returned keys and aggregates before retrying; a faster plan cannot excuse a changed result (SRC-HANA-006, SRC-HANA-002).

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.


## Architect

### Q03.1.6 · Grain and associations

**Question:** How would you enforce cross-team semantic consistency?

**Model answer:** Assign a model owner, define canonical keys/measures, publish contracts and require parity checks for consumers. Publish one owner-approved definition for an order line, cancellation and currency normalization, with illustrative fixtures and a version path. Let consumers project presentation fields without redefining core measures. Refuse certification if equivalent queries disagree on any of the shared benchmark cases (SRC-CDS-001, SRC-CDS-003).

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q03.2.6 · Authorization and reuse

**Question:** How do you prove authorization parity after replacing a classic report?

**Model answer:** Compare authorized and unauthorized outputs across role/data partitions and check direct consumers, extraction and write operations separately. Create a role-by-partition matrix with both expected allowed and denied records. Compare the report, service/entity and any separately authorized extraction routes, recognizing that parity with an old unintended disclosure is not a success criterion. Ask the authorization owner to sign off on intentional differences (SRC-CDS-001).

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q03.3.6 · ABAP SQL and pushdown

**Question:** How do you govern pushdown decisions across teams?

**Model answer:** Standardize measurement and require a demonstrated gap before introducing HANA-specific dependencies. Provide a decision template: baseline traces, volume shape, expected benefit and supported alternatives. Require representative correctness evidence plus an operational owner if choosing HANA-specific code. Exception reviews should revisit performance after a material release change, not assume gains persist (SRC-HANA-006, SRC-CDS-020).

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q03.4.6 · Data extraction modes

**Question:** How do you select a delta approach for IBP?

**Model answer:** Specify input grain, supported route, delete/update SLA, throughput, source load and ownership; measure one end-to-end pilot. Start with the target IBP object and supported extraction/subscription combination rather than assuming extractable CDS implies consumer support. Compare bounded full loads, supported timestamp deltas and supported CDC against updates, deletes and restart requirements. Require reconciliation of source keys and planning measures across one reinitialization (SRC-CDS-008).

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q03.5.6 · HANA performance evidence

**Question:** What belongs in a long-term performance service agreement?

**Model answer:** Latency and freshness targets, volume/skew assumptions, monitoring, expiry for exceptions and capacity ownership. Agree on freshness and query targets at specified volume and concurrency, a named incident owner and a scheduled capacity review. Monitor extraction delay separately from query latency so a fast stale report cannot pass. Require evidence for both a typical batch and the highest-volume agreed period (SRC-HANA-006).

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.


## Practise or review these modules

- [CDS view entities and the modern CDS entity family](../05-CDS/01-cds-view-entities.md) (SAP-CDS-VIEW-ENTITIES-001)
- [CDS associations, compositions and path expressions](../05-CDS/02-associations-and-path-expressions.md) (SAP-CDS-ASSOCIATIONS-001)
- [CDS access control (DCL roles and PFCG aspects)](../05-CDS/04-access-control.md) (SAP-CDS-DCL-001)
- [CDS-based extraction, ODP and change data capture (CDC)](../05-CDS/06-cds-extraction-and-cdc.md) (SAP-CDS-CDC-001)
- [ABAP Managed Database Procedures (AMDP)](../07-HANA-Performance/03-amdp.md) (SAP-HANA-AMDP-001)
- [SQL performance analysis for ABAP on SAP HANA](../07-HANA-Performance/02-sql-performance-analysis.md) (SAP-HANA-SQL-ANALYSIS-001)

## Sources

- [ABAP Keyword Documentation (latest) - ABAP CDS chapters](https://help.sap.com/doc/abapdocu_latest_index_htm/latest/en-us/index.htm) (SRC-CDS-001)
- [ABAP Keyword Documentation - News for ABAP Release 8.1x (release mapping and CDS news for 8.16)](https://help.sap.com/doc/abapdocu_latest_index_htm/latest/en-us/ABENNEWS-81.html) (SRC-CDS-002)
- [ABAP Keyword Documentation - CDS View Entity, cardinality](https://help.sap.com/doc/abapdocu_latest_index_htm/latest/en-us/ABENCDS_CARDINALITY_V2.html) (SRC-CDS-003)
- [Analytics Annotations (ABAP Platform, CDS annotation reference)](https://help.sap.com/docs/ABAP_PLATFORM_NEW/cc0c305d2fab47bd808adcad3ca7ee9d/c2dd92fb83784c4a87e16e66abeeacbd.html) (SRC-CDS-008)
- [ABAP cheat sheet: AMDP (12_AMDP.md)](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/12_AMDP.md) (SRC-CDS-020)
- [Tools for performance analysis (ABAP Data Models guide, ABAP Cloud documentation)](https://help.sap.com/docs/abap-cloud/abap-data-models/tools-for-performance-analysis) (SRC-HANA-006)
- [Analyzing SQL statements (ABAP Development Tools user guide)](https://help.sap.com/docs/abap-cloud/abap-development-tools-user-guide/analyzing-sql-statements) (SRC-HANA-002)
