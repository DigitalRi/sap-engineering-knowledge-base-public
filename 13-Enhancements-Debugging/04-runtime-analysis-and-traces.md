---
id: SAP-ENH-TRACES-001
title: Runtime Analysis and Traces for Functional Debugging - SAT, ST05, ST12, Dynamic Logpoints and ABAP Cross Trace
domain: ENH
type: reference
difficulty: intermediate
priority: P1
prerequisites: []
related_topics:
  - SAP-ENH-DEBUGGER-001
  - SAP-ENH-FINDING-001
  - SAP-ENH-DUMPS-LOGS-001
  - SAP-ENH-RCA-001
  - SAP-HANA-SQL-ANALYSIS-001
  - SAP-HANA-CDS-PERF-001
deployment_models:
  - ECC
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "Varies by tool; dynamic logpoints on-premise only; ABAP Cross Trace in ADT (verify minimum release)"
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: annual
volatility: moderate
estimated_hours: 3
tags: [debugging, traces, sat, abap-profiler, st05, st12, dynamic-logpoints, cross-trace, authorization-trace, gateway-error-log, runtime-analysis]
aliases: [runtime analysis, ABAP trace, SQL trace, logpoint, cross trace, which tool to use]
sources: [SRC-ENH-001, SRC-ENH-008, SRC-ENH-014, SRC-ENH-006, SRC-HANA-001, SRC-HANA-006]
---

# Runtime Analysis and Traces for Functional Debugging

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 3 hours |
| Market relevance | High - every support and migration project needs fast answers to "what does this process actually do?" |
| Future relevance | Medium-high; cloud editions replace SAP GUI tools with ADT equivalents |
| Clean Core relevance | Indirect; tracing shows which hooks and objects a process uses |
| Products and releases | Any AS ABAP; tool availability differs by edition (table below) |
| Deployment models | All |

> **SAP official:** Performance analysis with these tools (ST05, SAT and the ADT profiler, ST12, SQLM, SWLT, PlanViz, ABAP Cross Trace) is covered in depth in [SQL performance analysis for ABAP on SAP HANA](../07-HANA-Performance/02-sql-performance-analysis.md) (SAP-HANA-SQL-ANALYSIS-001). This reference covers the same tools from the **functional debugging** angle: "what runs, in which order, with which values?" and does not repeat the performance procedures.

## 1. Executive summary

The debugger answers "what happens at this line?". Traces answer "what happens in the whole request?", and logpoints answer "what values occur over many executions?". Pick by question, not by habit:

| Question | Tool | Edition availability |
| --- | --- | --- |
| Which programs, methods, BAdIs and function modules run, in which order? | SAT or ADT ABAP Profiler (ABAP Trace) with call hierarchy | SAT on-premise; ADT profiler everywhere ADT is available |
| Which BAdI implementations, RAP handlers, SADL queries does a Fiori request run? | ABAP Cross Trace (SRC-ENH-001) | ADT, including cloud |
| Which SQL statements run, on which tables, with which values? | SQL trace: ST05 on-premise, ADT SQL trace or Technical Monitoring Cockpit in cloud (SRC-HANA-006) | All |
| What values does a variable have over 500 executions, without stopping anybody? | Dynamic logpoint (SRC-ENH-008) | On-premise only (SRC-ENH-001) |
| ABAP and SQL in one trace, scheduled for another user or a job | ST12 (service tool) | On-premise, only if the service tool add-on is installed (**Unverified** per release) |
| Which authorization checks fail? | `SU53` (last failed check) and the authorization trace (`STAUTHTRACE`, general knowledge) | On-premise |
| Why did the OData request fail? | SAP Gateway error log in ADT (SRC-ENH-001) | ADT |
| How long did the request take on the server? | URL parameter `sap-statistics=true` (SRC-ENH-001) | Fiori/OData |

## 2. Learning objectives

1. Choose the right trace for a functional question.
2. Use dynamic logpoints to collect values without stopping processing.
3. Read a profiler call hierarchy to find enhancement calls.
4. Combine SQL trace and cross trace to explain unexpected data.

## 3. Dynamic logpoints

Dynamic logpoints are set in ADT like breakpoints but do not stop the program and need no source change (SRC-ENH-008):

- Set on any executable line, optionally with a condition.
- Log variable values, the call stack, or switch on an SQL trace or table buffer trace for the following statement.
- Can be activated and deactivated; results are aggregated in ADT.
- Available on-premise only; in the cloud, use static logpoints via the `LOG-POINT` statement or application logs (SRC-ENH-001).

> **Recommended practice:** Use a logpoint with a counter on the first line of an enhancement to prove whether it is reached before spending time on breakpoints (SRC-ENH-006). In production, logpoints are the least intrusive way to collect evidence; agree the duration and the user scope with operations.

> **Unverified:** Maximum lifetime of a dynamic logpoint and whether it can be scoped to other users; check the ADT documentation (SRC-ENH-014) in your release.

## 4. ABAP Trace (SAT and ADT ABAP Profiler) for functional analysis

- Run the trace without aggregation to get a **call hierarchy**; search it for `GET BADI`, `CALL BADI`, `EXIT_` function modules and your `Z` classes.
- In ADT, *ABAP Trace Requests* lets you schedule a trace for the next request of a user, an HTTP service or a background job, which matches how Fiori and jobs run (SRC-ENH-001 lists the *ABAP Profiling* perspective with traces, trace requests and analysis tools).
- A trace with full hierarchy grows quickly; restrict to the program or the time window.

## 5. ABAP Cross Trace

Cross trace records a request through the ABAP stack components: ABAP runtime, Gateway, SADL query engine and RAP behavior runtime (SRC-ENH-001). You activate a trace configuration for your user with the components and trace level, run the request, then read the trace records in ADT. The component for BAdI calls is the quickest way to find the implementations a Fiori app runs (see [Finding extension points](02-finding-extension-points-and-troubleshooting.md), SAP-ENH-FINDING-001).

## 6. SQL trace for functional analysis

For performance, the SQL trace shows durations. For functional debugging it shows **values**: which keys were selected, whether the `WHERE` clause contains the expected organisational unit, whether a buffered table was read from the buffer, and which view a CDS-based query actually hits. Procedures are in SAP-HANA-SQL-ANALYSIS-001.

## 7. Comparison diagram

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
    Q{"What do you need?"} --> V["Values at one point,<br/>interactive"] --> DBG["Debugger<br/>(SAP-ENH-DEBUGGER-001)"]
    Q --> M["Values over many runs,<br/>no stop"] --> LP["Dynamic logpoint<br/>(on-premise)"]
    Q --> F["Call order of the<br/>whole request"] --> PR["ABAP Profiler / SAT"]
    Q --> L["Layers of a Fiori/RAP<br/>request, BAdI calls"] --> CT["ABAP Cross Trace"]
    Q --> S["SQL statements<br/>and keys"] --> ST["SQL trace (ST05 / ADT)"]
    Q --> A["Missing authorization"] --> AU["SU53 / authorization trace"]
```

## 8. Best practices

- Trace in a quiet system or restrict to your user; mixed traces from several users are hard to read.
- Name and save traces that prove a finding; attach them to the defect.
- Switch traces off after use; ST05 in particular affects every request of the traced user.
- Do not run several trace and debug tools on the same request at once (SRC-ENH-006).

## 9. Common mistakes

| Mistake | Better |
| --- | --- |
| Using the debugger to find the call order of 2,000 method calls | Profiler call hierarchy |
| Tracing yourself while the problem occurs for a batch user | Trace request for that user or job |
| Leaving a logpoint active in production indefinitely | Set an end date and deactivate |
| Reading SQL trace durations from a first run with cold buffers | Repeat before judging; see SAP-HANA-SQL-ANALYSIS-001 |

## 10. Exercises with reference solutions

**Exercise 1.** A custom field in a Fiori app is empty for some documents. Which two tools first?

*Solution:* ABAP Cross Trace to see which query and BAdI or RAP handler fill the field, then an SQL trace to see the selected keys and the view used. Debug only once you know where to stop.

**Exercise 2.** You need the values of a variable in an enhancement for a week in production without stopping users.

*Solution:* A dynamic logpoint with a condition and logged variables (on-premise), switched off after the week; in cloud, a temporary application log in the code.

## 11. Interview questions and answers

1. **When would you use a logpoint instead of a breakpoint?** When you need values from many executions or must not stop processing, especially in production.
2. **What does ABAP Cross Trace show that SAT does not?** The flow across Gateway, SADL and RAP layers with their component-specific records, including BAdI calls.
3. **What is ST12?** A service tool combining ABAP and SQL trace, available on-premise when installed; not in cloud editions.
4. **How do you find a missing authorization?** `SU53` directly after the failure, or the authorization trace for a period.
5. **What is `sap-statistics=true` for?** It returns server-side statistics for a Fiori/OData request to tell backend from frontend time.

## 12. Mastery checklist

- [ ] I can pick a tool from the table in section 1 for a given question.
- [ ] I can set, evaluate and remove a dynamic logpoint.
- [ ] I can read a profiler call hierarchy for enhancement calls.

## 13. Related topics

- [ABAP debugger in ADT](03-abap-debugger-in-adt.md) (SAP-ENH-DEBUGGER-001)
- [Short dumps and application logs](05-short-dumps-and-application-logs.md) (SAP-ENH-DUMPS-LOGS-001)
- [SQL performance analysis](../07-HANA-Performance/02-sql-performance-analysis.md) (SAP-HANA-SQL-ANALYSIS-001)
- [CDS performance](../07-HANA-Performance/04-cds-performance.md) (SAP-HANA-CDS-PERF-001)

## 14. Official documentation and references

- SRC-ENH-001: SAP Community topic page on troubleshooting tools for RAP apps.
- SRC-ENH-008: SAP Help, dynamic logpoints. SRC-ENH-014: ADT user guide on ABAP Cross Trace (not retrieved directly).
- SRC-HANA-001, SRC-HANA-006: SAP overviews of performance analysis tools.

## 15. Verification

- Last verification date: 2026-12-15
- Confidence: High for logpoints, cross trace scope and the profiler perspective; Medium for ST12 and authorization trace details.
- Verified against: SRC-ENH-001, SRC-ENH-006, SRC-ENH-008, SRC-HANA-006.
- Not verified: ST12 availability per release; transaction `STAUTHTRACE`; logpoint lifetime and user scoping; minimum release for ABAP Cross Trace.
