---
id: SAP-TMPL-PERFORMANCE-ANALYSIS-001
title: Performance analysis template
domain: TMPL
type: template
difficulty: intermediate
priority: n/a
deployment_models: [NOT_APPLICABLE]
clean_core_status: context_dependent
verification_status: expert_judgment
last_verified: '2026-12-16'
review_frequency: annual
volatility: stable
tags: [template, performance-analysis, traces, benchmarks]
sources: [SRC-HANA-002, SRC-HANA-006]
---

# Performance analysis template

Use like-for-like workloads and keep trace evidence separate from speculation.
Collect only approved, scoped and sanitized diagnostics.

## Copy and fill in

| Section | Fill in |
| --- | --- |
| Question and target | [User symptom, business outcome/SLO, product/release, build, time window and owner] |
| Reproduction and comparability | [Fixture and selectivity, client/concurrency, warm/cold state, sample size, trace overhead, default permissions] |
| Baseline | [Latency distribution, error rate, ABAP/DB/network breakdown, expensive statements or tool output with sanitized references] |
| Hypotheses and test | [Candidate cause, expected signature, controlled change, counter-evidence, alternatives] |
| Results and guardrails | [Before/after under same conditions, result equivalence, authorization/scale regression checks, limitations, decision and rollback trigger] |

## Worked example: report slowed by repeated SQL reads

> **Illustrative:** Fictional measurements show what to record; no benchmark
> was run on SAP.

| Section | Example entry |
| --- | --- |
| Question and target | Warehouse summary p95 above 2 s. S/4HANA sandbox proposed; build and FPS must be recorded for a real rerun. |
| Reproduction | One user, 200 synthetic detail rows at fixed selectivity, three warmups then 30 timed requests. Collect SQL trace separately from timings and stop after one reproduction. |
| Baseline | Example p95 3.4 s; scoped trace shows 201 SQL executions/request, 200 identical query shapes with different entry keys. |
| Hypothesis and test | A select inside detail processing causes repeat visits. Replace with a set-wise read after checking grain and key semantics; hold fixture, role and result projection constant. |
| Result and guardrails | Fictional candidate p95 1.3 s and four SQL executions. Check identical keys/totals, no cross-warehouse rows and production-shaped load before release. Revert if row/authorization checks fail or p95 regresses; report owner decides. |

See [ABAP SQL performance](../07-HANA-Performance/02-sql-performance-analysis.md)
and [runtime trace selection](../13-Enhancements-Debugging/04-runtime-analysis-and-traces.md).
