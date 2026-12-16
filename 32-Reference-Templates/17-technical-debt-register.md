---
id: SAP-TMPL-TECHNICAL-DEBT-REGISTER-001
title: "Technical debt register template"
domain: TMPL
type: template
difficulty: intermediate
priority: n/a
prerequisites: [SAP-CC-BROWNFIELD-001]
deployment_models: [NOT_APPLICABLE]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: expert_judgment
last_verified: '2026-12-16'
review_frequency: annual
volatility: stable
tags: [template, technical-debt]
sources: [SRC-CC-002]
---

# Technical debt register template

Keep the register for deliberate compromises or known structural problems.
Start with evidence, name who bears the cost, and set a review point.
A debt entry is not permission to keep an unsupported dependency.

## Blank form

| Field | Entry |
| --- | --- |
| Scope and owner | Product/component, register steward, review cadence |
| Decision history | Why debt was introduced or retained, alternatives, acceptance authority |
| Prioritization | Impact, likelihood, operational cost, triggering release or date |
| Compensating controls | Monitoring, narrow exposure, manual verification or temporary fallback |
| Closure | Remediation owner, outcome/evidence, milestone, exception expiry if applicable |

| ID and status | Debt and evidence | Impact / urgency | Action and owner | Review trigger | Closure test |
| --- | --- | --- | --- | --- | --- |
| ID, open / accepted / closed | Location and observed consequence | Explain rationale | Address, monitor, retire; owner | Date/event | Specific proof |

## Filled example: Duplicate inventory rules

Illustrative observations for a fictional system; not verified against SAP.
The modernization lead reviews monthly with the process and support owners.

| ID and status | Debt and evidence | Impact / urgency | Action and owner | Review trigger | Closure test |
| --- | --- | --- | --- | --- | --- |
| DEBT-01, open | Two request paths disagree on zero quantity in the sample review fixture | High impact: one path can accept an invalid request | Domain developer defines one validation function and preserves separate access checks | Before next rollout, or earlier if a new consumer is added | Common edge-case fixtures pass on both paths in the target sandbox |
| DEBT-02, accepted temporarily | A fictional export still has a manual reconciliation step | Medium: operator time with documented fallback | Data owner schedules automation; keep signed sample control totals | At next dependency review or first missed check | Automated repeatable checks plus an operator rehearsal |

Do not close because code was moved. Close only when recorded evidence
shows the consequence is removed or a revised acceptance has a real owner.

See [Clean Core brownfield remediation](../03-Clean-Core/05-clean-core-brownfield-remediation.md)
and [SAP ATC governance recommendations](https://community.sap.com/t5/technology-blog-posts-by-sap/abap-test-cockpit-atc-recommendations-for-governance-of-clean-core-abap/ba-p/14186130) (SRC-CC-002).
