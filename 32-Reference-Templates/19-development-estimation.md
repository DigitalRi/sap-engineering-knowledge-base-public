---
id: SAP-TMPL-DEVELOPMENT-ESTIMATION-001
title: "Development estimation template"
domain: TMPL
type: template
difficulty: intermediate
priority: n/a
prerequisites: [SAP-MIG-PLAN-001]
deployment_models: [NOT_APPLICABLE]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: expert_judgment
last_verified: '2026-12-16'
review_frequency: annual
volatility: stable
tags: [template, estimation]
sources: []
---

# Development estimation template

Estimate in ranges and name what changes the range. Effort is not elapsed
time. Re-estimate when a discovery milestone closes rather than hiding
unknowns in a single number.

## Blank form

| Field | Entry |
| --- | --- |
| Decision | Sizing only / budget proposal / delivery commitment; estimator and date |
| Scope and non-goals | Outcomes, acceptance tests, targets/editions and excluded work |
| Assumptions | API access, synthetic data, decision latency, team availability and dependencies |
| Units and method | Person-hours or person-days; low / likely / high; evidence and confidence |
| Uncertainty | External wait time, contingency (avoid double-counting), owners and next estimate trigger |

| Work package | Low | Likely | High | Driver and included scope |
| --- | --- | --- | --- | --- |
| Work/owner | Effort | Effort | Effort | Assumption and dependency |
| Total | Sum low | Sum likely | Sum high | Distinguish effort from calendar time |

## Filled example: Add a validation to a request workflow

Illustrative effort in person-days, not a quotation, market benchmark or
schedule. Scope: one validation, one approved target, no backfill or
authorization redesign. Estimated after a design sketch, before sandbox
access; confidence low until the extension point is checked.

| Work package | Low | Likely | High | Driver and included scope |
| --- | --- | --- | --- | --- |
| Discover supported extension and confirm rule | 1 | 2 | 4 | Release/API evidence and one design review |
| Implement and unit-test | 2 | 3 | 5 | One rule with positive and denied input paths |
| Integrate, rehearse transport and document | 1 | 2 | 3 | Sandbox fixture, release review and handover |
| Total | 4 | 7 | 12 | Effort only; approval and sandbox wait are separate |

The high scenarios already include rework within scope. If there is no
supported extension, pause and estimate alternative architectures rather
than committing to this range. Re-estimate after the compatibility check
and test-data handoff.

See [migration planning and estimation](../17-Migration/05-migration-project-plan-and-estimation.md).
