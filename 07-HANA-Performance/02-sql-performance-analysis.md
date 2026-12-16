---
id: SAP-HANA-SQL-ANALYSIS-001
title: SQL performance analysis for ABAP on SAP HANA
domain: HANA
type: module
difficulty: advanced
priority: P0
prerequisites:
  - SAP-HANA-PUSHDOWN-001
related_topics:
  - SAP-CDS-CDC-001
  - SAP-HANA-PUSHDOWN-001
  - SAP-HANA-CDS-PERF-001
  - SAP-HANA-AMDP-001
  - SAP-ENH-DEBUGGER-001
  - SAP-ENH-TRACES-001
  - SAP-MIG-CUSTOM-CODE-001
  - SAP-EA-NFR-001
  - SAP-PATTERN-DATA-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "Tool availability differs by deployment model; ADT SQL trace and Technical Monitoring Cockpit for ABAP Cloud"
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: semiannual
volatility: moderate
estimated_hours: 10
tags: [hana, performance, st05, sat, sqlm, swlt, st12, planviz, explain-plan, sql-trace, abap-profiler, technical-monitoring-cockpit, abap-cloud]
aliases: [SQL trace, ST05, ABAP runtime analysis, SAT, SQL Monitor, SQLM, SWLT, PlanViz, plan visualizer, SQL Analyzer, TMC]
sources: [SRC-HANA-001, SRC-HANA-002, SRC-HANA-003, SRC-HANA-004, SRC-HANA-005, SRC-HANA-006, SRC-HANA-007, SRC-HANA-008]
---

# SQL performance analysis for ABAP on SAP HANA

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 10 hours (at 10 h/week: 1 week) |
| Market relevance | High - performance tuning is a core senior consultant skill |
| Future relevance | High - tools move to ADT and cloud monitoring apps; the method stays |
| Clean Core relevance | Not applicable - analysis tools do not change Clean Core levels |
| Products and releases | S/4HANA on-premise and private cloud (full SAP GUI toolset); S/4HANA Cloud public and BTP ABAP environment (ADT and Fiori tools) |
| Deployment models | On-premise, private cloud, public cloud, BTP ABAP environment |

## 1. Executive summary

Performance analysis follows one method regardless of tools: measure the whole request, find where time
goes (ABAP, network, database), drill into the top consumers, understand why (plan, data volume, access
pattern), fix, and measure again.

The tools differ by deployment model:

| Tool | Purpose | On-premise / private cloud | Public cloud / BTP ABAP environment |
| --- | --- | --- | --- |
| ST05 SQL trace | Trace SQL statements, summaries, explain plan, PlanViz link | Yes | No SAP GUI; use ADT SQL trace |
| ADT SQL trace + Technical Monitoring Cockpit | SQL trace from ADT, displayed in TMC with execution plans | Depends on release | Yes (SRC-HANA-001, SRC-HANA-002) |
| SAT / ADT ABAP Profiler | ABAP runtime analysis | SAT and ADT profiler | ADT ABAP Profiler |
| ST12 | Combined ABAP and SQL trace (service tool) | Yes, if installed | No |
| SQLM SQL Monitor | Aggregated SQL statistics in production | Yes | Availability to verify |
| SWLT | Worklist combining SQLM data with static findings | Yes | No |
| PlanViz / SQL Analyzer | Execution plan visualization | HANA Studio, SQL Analyzer in VS Code or BAS | Through TMC SQL analysis (SAP HANA SQL Analyzer) |
| EXPLAIN PLAN | Estimated plan | From ST05 and HANA tools | Through plan display in TMC |
| ABAP Cross Trace | Traces RAP requests through the stack | ADT | ADT |

> **SAP official:** The ABAP Cloud data model documentation lists the ABAP Profiler, the SQL trace
> (displayed in the Technical Monitoring Cockpit), the ABAP Cross Trace for RAP, and the ABAP SQL Monitor as
> performance tools, and points to the SAP HANA performance guides for database-level tracing
> (SRC-HANA-006).

## 2. Learning objectives

1. Apply a measurement-driven analysis method.
2. Use ST05 and the ADT SQL trace to find expensive and repeated statements.
3. Read an execution plan in PlanViz or the SQL Analyzer and spot the expensive operators.
4. Use SAT or the ABAP Profiler to separate ABAP and database time.
5. Use SQLM and SWLT for production-wide prioritization on-premise.
6. Know which tools exist in ABAP Cloud environments.

## 3. Prerequisites

- [Code pushdown](01-code-pushdown.md).
- Basic SQL and join algorithms.

## 4. Conceptual explanation

### 4.1 The time split

SAP's performance team describes three components of server time: ABAP processing, database network time
and SAP HANA execution time (SRC-HANA-001). For a Fiori request, add browser and network time; the
`sap-statistics=true` URL parameter and the SAPUI5 diagnostics show server-side timings per request.

### 4.2 What each tool answers

| Question | Tool |
| --- | --- |
| Which statements run, how often, how long? | SQL trace (ST05, ADT) |
| Is time in ABAP or in the database? | SAT / ABAP Profiler; statistics records |
| Why is one statement slow? | Explain plan, PlanViz / SQL Analyzer |
| Which statements cost most in production over weeks? | SQLM |
| Which of those also have code findings? | SWLT |
| How does a RAP request flow through the layers? | ABAP Cross Trace |
| How is the whole system loaded? | Workload monitors (ST03 on-premise; TMC System Workload in cloud) |

### 4.3 Reading an SQL trace

Look at:

- **Statement summary:** total duration, number of executions, records per execution.
- **Identical statements:** the same statement with the same values executed repeatedly, a sign of
  missing buffering or reads in loops.
- **Records versus result used:** reading 100,000 rows to display 50.
- **Prepare versus execute:** many prepares indicate dynamic SQL that defeats statement caching.
- **Table buffer accesses:** reads that should come from the table buffer but do not.

### 4.4 Reading an execution plan

In PlanViz or the SQL Analyzer, look for:

- Operators with the highest inclusive time.
- Large row counts early in the plan (filters not pushed down).
- Joins whose output is much larger than their inputs (wrong cardinality or missing join condition).
- Calculations or conversions on large intermediate results.
- Column store scans of full tables where an index or a selective filter was expected.

The 2019 SAP blog describes calling PlanViz directly from ST05 trace records (SRC-HANA-004). For CDS views,
the plan reflects the whole stack after view merging, so you see joins that are not visible in your top
view (SRC-HANA-007, SRC-HANA-008).

### 4.5 SQL Monitor and SWLT (on-premise)

SQLM collects aggregated runtime data for all ABAP SQL statements in a system over a period, with low
overhead, including the calling program and request entry point. SWLT combines SQLM data with static code
check findings, so you fix statements that are both expensive and flagged (SRC-HANA-003). SAP's ADT guide
also has a section on working with the SQL Monitor, and the ABAP data model guide lists SQL Monitor markers
(SRC-HANA-002, SRC-HANA-006).

> **Unverified:** Availability of SQLM and SWLT in SAP S/4HANA Cloud Private Edition and in the public cloud
> or BTP ABAP environment was not confirmed. Check the TMC apps and ADT features in your system.

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  P[Problem report: slow app or job] --> M[Measure end to end]
  M --> S{Where is time?}
  S -- Browser/network --> F[Fiori diagnostics, network trace]
  S -- ABAP --> A[ABAP Profiler / SAT: hit list, internal tables]
  S -- Database --> Q[SQL trace: top statements]
  Q --> R{Repeated or expensive?}
  R -- repeated --> L[Fix access pattern: set-based, buffering]
  R -- expensive single --> E[Explain plan / PlanViz]
  E --> C[Fix model: filters, joins, cardinality, indexes]
  A --> I[Fix ABAP: keys, algorithms]
  L --> V[Re-measure]
  C --> V
  I --> V
  V --> D{Target met?}
  D -- no --> S
  D -- yes --> Doc[Document evidence]
```

## 6. Business use cases

- A purchasing Fiori list takes 15 seconds for buyers with wide authorizations.
- A replenishment batch exceeds its night window after a store roll-out.
- A CDC extraction delta lags behind during peak goods receipt processing.

## 7. Technical use cases

- Post-conversion custom code optimization with SQLM and SWLT on-premise.
- Analysing CDS views generated SQL and plans.
- Comparing plans before and after a model change.

## 8. Step-by-step implementation

**On-premise: ST05 with PlanViz**

1. Reproduce the case with realistic data and the real user's authorizations.
2. Start ST05 for the user (SQL trace; add table buffer trace if relevant).
3. Run the transaction or app once; stop the trace.
4. Display the trace, open the statement summary, sort by total duration.
5. Check executions and records; mark identical statements.
6. For the top statement, display the execution plan or open PlanViz from the trace record.
7. In PlanViz, find the dominant operator and the row counts at each step.
8. Fix, then repeat with the same data.

**ABAP Cloud: ADT SQL trace and TMC**

1. In ADT, right-click the ABAP project and start the SQL trace (as documented in the ADT guide).
2. Run the application.
3. Stop the trace and open it in the Technical Monitoring Cockpit (SQL Trace Analysis).
4. Open the execution plan with the SAP HANA SQL Analyzer integration.
5. Use the ABAP Profiler for ABAP time, the ABAP Cross Trace for RAP requests.

## 9. Code examples

### 9.1 A statement that the trace will flag

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | Any |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Table `MAKT` |
| Required released APIs | None |
| Clean Core | Level C |
| Known limitations | Anti-pattern shown deliberately |
| Verification | Illustrative or pseudocode |

```abap
LOOP AT lt_items INTO DATA(ls_item).
  SELECT SINGLE maktx FROM makt
    WHERE matnr = @ls_item-matnr
      AND spras = @sy-langu
    INTO @DATA(lv_text).
  ls_item-text = lv_text.
  MODIFY lt_items FROM ls_item.
ENDLOOP.
```

In the trace this appears as one statement with as many executions as items, many of them value-identical
when articles repeat. Fix: read texts once for all distinct articles (join in the main SELECT or a text
association in a CDS view).

### 9.2 Measuring a block with timestamps (quick check)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA, BTP ABAP environment |
| Target release | Any recent |
| ABAP language version | ABAP for Cloud Development or Standard ABAP |
| Deployment model | All ABAP deployment models |
| Required objects | Example custom object `zi_purorditemwrapex` |
| Required released APIs | `CL_ABAP_RUNTIME` (check release state in your system) |
| Clean Core | Level A if `CL_ABAP_RUNTIME` is released for cloud development |
| Known limitations | Wall-clock only; no split into ABAP and database time |
| Verification | Illustrative or pseudocode |

```abap
DATA(lo_timer) = cl_abap_runtime=>create_hr_timer( ).
DATA(lv_start) = lo_timer->get_runtime( ).
SELECT FROM zi_purorditemwrapex
  FIELDS purchaseorder, purchaseorderitem
  WHERE plant = @lv_store
  INTO TABLE @DATA(lt_items).
DATA(lv_micro) = lo_timer->get_runtime( ) - lv_start.
```

Use this only for quick comparisons in a sandbox; for real analysis use the profiler and traces.

### 9.3 Explain plan from SQL (HANA side, for database specialists)

| Attribute | Value |
| --- | --- |
| SAP product | SAP HANA |
| Target release | SAP HANA 2.0 |
| ABAP language version | Not applicable (SQL console) |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD (database access required) |
| Required objects | SQL view of a CDS view entity |
| Required released APIs | None |
| Clean Core | Not applicable |
| Known limitations | Requires database user access, normally restricted to administrators; schema and view names are placeholders |
| Verification | Illustrative or pseudocode |

```sql
EXPLAIN PLAN SET STATEMENT_NAME = 'po_items' FOR
  SELECT "PURCHASEORDER", "PURCHASEORDERITEM"
    FROM "SAPABAP1"."ZI_PURORDITEMEX"
   WHERE "PLANT" = '1000';
SELECT OPERATOR_NAME, OPERATOR_DETAILS, TABLE_NAME, OUTPUT_SIZE
  FROM EXPLAIN_PLAN_TABLE
 WHERE STATEMENT_NAME = 'po_items';
```

## 10. Explanation of the code

- **9.1** is the most common finding in traces: one cheap statement executed thousands of times.
- **9.2** is a quick wall-clock measurement; it cannot replace the profiler.
- **9.3** shows the database-level estimated plan. The view name in the database is the CDS entity name in
  upper case; the schema name differs per system. Most ABAP developers will use ST05 or TMC instead.

## 11. Diagrams

```mermaid
sequenceDiagram
  participant Dev as Developer
  participant ADT as ADT
  participant App as Application
  participant TMC as Technical Monitoring Cockpit
  participant SA as SQL Analyzer
  Dev->>ADT: Activate SQL trace
  Dev->>App: Run scenario
  Dev->>ADT: Deactivate trace
  ADT->>TMC: Open trace
  TMC->>Dev: Statements, durations, executions
  Dev->>SA: Open execution plan of top statement
  SA->>Dev: Operators, row counts, timings
```

## 12. Best practices

> **Recommended practice:** Always reproduce with production-like data volume and the real user's
> authorizations. DCL predicates and data skew change plans.

- Trace one scenario at a time, with nothing else running for the user.
- Run twice and analyse the second run, unless first-call effects (plan compilation, buffer loads) are the
  problem.
- Keep before-and-after traces as evidence.
- Use SQLM on-premise to prioritize by total production cost, not by complaints alone.
- Review plans of new CDS views with large expected volumes before go-live.

## 13. Common mistakes

| Mistake | Effect |
| --- | --- |
| Tracing with a developer user with full authorization | Missing DCL predicates; misleading plan |
| Tracing on a small test system | Problems invisible |
| Optimizing the slowest single execution, not the largest total | Little overall gain |
| Ignoring ABAP time | Database blamed for internal table problems |
| Comparing runs with different data | Wrong conclusions |

## 14. Anti-patterns

- **Index first:** creating secondary indexes on column store tables without plan evidence.
- **Hints everywhere:** database hints as a default fix; they freeze decisions that the optimizer would
  otherwise adapt.
- **Tuning without a target:** no agreed response-time goal, endless tuning.

## 15. Performance considerations

- Traces themselves add overhead; do not measure absolute times with heavy tracing active.
- SQLM is designed for production with low overhead, but activation should follow SAP's guidance and your
  operations team's approval.
- PlanViz executions run the statement; for long-running statements use estimated plans first.

## 16. Security considerations

- Traces contain data values (bind variables). Treat them as confidential and delete them after analysis.
- Tracing another user requires authorization and, in many companies, a documented request.
- Do not share trace files outside the project without anonymization.

## 17. Testing strategies

- Build performance test cases with fixed data sets and expected maximum runtimes.
- Automate regression checks for critical statements where possible (for example batch runtimes per
  release).
- Include high-authorization and low-authorization users.

## 18. Debugging and troubleshooting

| Observation | Likely cause | Next step |
| --- | --- | --- |
| Many executions of one statement | Read in loop | Set-based read, buffering |
| Few executions, long duration | Plan or volume problem | PlanViz |
| Large `records` but small result in UI | Missing filter pushdown | Check WHERE and view filters |
| High ABAP time after SELECT | Internal table processing | ABAP Profiler hit list |
| Time differs strongly between users | DCL predicates | Compare traces per user |
| First run slow, later fast | Plan compilation, buffers | Check prepare time |

## 19. Alternatives and trade-offs

| Tool | Strength | Limit |
| --- | --- | --- |
| ST05 | Precise per statement, on-premise | Single user scope |
| ADT SQL trace + TMC | Works in ABAP Cloud | Fewer options than ST05 (expert judgment) |
| SQLM | Production-wide, aggregated | On-premise; needs activation period |
| PlanViz | Detailed actual plan | Needs database tooling |
| ST12 | Combined trace | Service tool, on-premise |

## 20. Real-world enterprise scenarios

**SAP-reported CDS case.** SAP's performance team found a calculated field used in a CDS join condition.
It prevented filter pushdown, so SAP HANA scanned about 64 million rows instead of about 15 thousand.
Removing it from the join and computing the value in ABAP reduced HANA execution from about 1 second to
57 milliseconds, and a batch run from 194 seconds to 2.6 seconds (SRC-HANA-001, reported by SAP author).
The SQL trace showed the statement; the plan showed the full scan.

**Purchasing list for central buyers.** Traces of a regional buyer and a central buyer showed the same
statement but very different plans: the central buyer's DCL produced a long IN list. Full authorization
for the field removed the predicate and the plan became simple. See [access control](../05-CDS/04-access-control.md).

## 21. Hands-on exercises

1. Trace 9.1 with ST05 or the ADT SQL trace and find the identical statements.
2. Open the plan of a CDS view stack with PlanViz or SQL Analyzer and list the joins you see.
3. On-premise: look at SQLM data for your system (if active) and find the top three custom statements.

## 22. Exercises with reference solutions

**Exercise 1.** A trace shows 12,000 executions of a `SELECT SINGLE` on `MAKT`, each 0.1 ms. Is it a
problem? *Solution:* yes: 1.2 seconds of database time plus 12,000 round trips. Read texts once.

**Exercise 2.** A statement reads 2 million rows and the UI shows 100. Where do you look? *Solution:* WHERE
conditions and filter pushdown in the plan; view calculations that block filters; DCL.

**Exercise 3.** Which tools do you use in the BTP ABAP environment? *Solution:* ADT SQL trace with the
Technical Monitoring Cockpit and SQL Analyzer, ABAP Profiler, ABAP Cross Trace.

## 23. Interview questions and answers

1. **What is your method for a slow report?** Measure end to end, split ABAP/DB, trace top statements,
   analyse plans, fix, re-measure with the same data.
2. **What does ST05 show?** SQL statements with durations, executions, records, identical statements, and
   access to explain plan and PlanViz.
3. **What is SAT for?** ABAP runtime analysis: where ABAP time is spent.
4. **What is SQLM?** SQL Monitor: aggregated production statistics of ABAP SQL with calling code.
5. **What is SWLT?** A worklist combining SQLM runtime data with static code findings.
6. **What replaces ST05 in ABAP Cloud?** The ADT SQL trace displayed in the Technical Monitoring Cockpit.
7. **What do you look for in PlanViz?** Dominant operators, large intermediate results, missing filter
   pushdown, join explosions.
8. **Why trace with the real user?** DCL predicates and authorizations change SQL and plans.
9. **What does `sap-statistics=true` give?** Server-side timing information for Fiori requests.
10. **Why not create indexes first?** On column store, indexes are rarely the fix; plans should prove it.
11. **What is the ABAP Cross Trace for?** Tracing RAP requests through the layers, including CDS.

## 24. Mastery checklist

- [ ] I can run and read an SQL trace in ST05 and ADT.
- [ ] I can find the dominant operator in a plan.
- [ ] I can separate ABAP and database time.
- [ ] I know which tools exist in each deployment model.
- [ ] I keep evidence before and after a fix.

## 25. Related topics

- [Code pushdown](01-code-pushdown.md)
- [AMDP](03-amdp.md)
- [CDS performance](04-cds-performance.md)
- [Extraction and CDC](../05-CDS/06-cds-extraction-and-cdc.md)

## 26. Official documentation and references

- SAP performance analysis overview for S/4HANA Cloud and ABAP Cloud (SRC-HANA-001).
- ADT: Analyzing SQL statements (SRC-HANA-002).
- ABAP SQL Monitor implementation guide (SRC-HANA-003).
- ST05 and PlanViz enhancements (SRC-HANA-004).
- SQL Analyzer for SAP HANA (SRC-HANA-005).
- Tools for performance analysis, ABAP data models guide (SRC-HANA-006).
- PlanViz quick and easy; analysing CDS query performance (SRC-HANA-007, SRC-HANA-008).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for the method, cloud tool list and SAP-reported examples; Medium for on-premise tool
  details (well established, but several sources were read only as excerpts).
- Verified against: SRC-HANA-001, SRC-HANA-006; excerpts of SRC-HANA-002 to SRC-HANA-005, SRC-HANA-007,
  SRC-HANA-008.
- Not verified: SQLM and SWLT availability in private and public cloud; whether `CL_ABAP_RUNTIME` is
  released for cloud development; exact menu paths in ADT; schema names. Figures are SAP-reported, not
  measured here. No code was executed, syntax-checked or activated.
