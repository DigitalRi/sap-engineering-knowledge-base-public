---
id: SAP-TMPL-CODE-REVIEW-001
title: "Code review template"
domain: TMPL
type: template
difficulty: intermediate
priority: n/a
prerequisites: [SAP-SWE-REVIEW-001]
deployment_models: [NOT_APPLICABLE]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: expert_judgment
last_verified: '2026-12-16'
review_frequency: annual
volatility: stable
tags: [template, code-review]
sources: [SRC-ABAP-006, SRC-CC-002, SRC-EDITION-001]
---

# Code review template

Record a review against one revision, not an evolving branch. Copy the form;
identify checks that do not apply. Give each blocker a testable resolution.

## Blank form

| Field | Entry |
| --- | --- |
| Review identity | Change, exact revision, author and independent reviewer |
| Behavior | Requirement, invariant retained and non-goals |
| Target | Product, edition, release/FPS, ABAP language version; mark unknowns |
| Dependencies | Objects, API release contract and target visibility; exception owner and expiry if applicable |
| Correctness | Empty/invalid paths, concurrency, error handling, commit ownership and recovery |
| Access and privacy | Allowed and denied actions, minimal disclosure, safe logs |
| Performance | Representative volume, baseline, measurement and tolerance |
| Evidence | Static checks/variant, unit and integration cases; actual status and reference for each |
| Decision | Approve, request changes, or hold; open conditions and re-review owner |

| Priority | Location | Observable problem | Required action | Evidence to close |
| --- | --- | --- | --- | --- |
| Blocker / recommendation | Object and line | Expected vs observed | Specific change | Test, trace or target result |

## Filled example: Request total calculation

Illustrative; no SAP activation, ATC or test execution is claimed. Candidate
R2 changes line-item totals, not persistence, roles or remote integrations.
ABAP for Cloud Development is intended; sandbox release is unconfirmed.

| Priority | Location | Observable problem | Required action | Evidence to close |
| --- | --- | --- | --- | --- |
| Blocker | Totals method | Two synthetic currencies become one number | Reject mixed currencies, per the fictional requirement | Same-currency success, mixed-currency rejection, activation and unit evidence in target |
| Recommendation | Fixture names | Input and expected case are obscured | Give fixture names semantic meaning | Revised names and readable assertions |

Decision: request changes. Independent reviewer rechecks both cases on
the revised candidate; target execution and ATC outputs are pending.

See [code review and static analysis](../14-Software-Engineering/03-code-review-and-static-analysis.md),
[Clean ABAP](https://github.com/SAP/styleguides/blob/main/clean-abap/CleanABAP.md) (SRC-ABAP-006),
[SAP ATC governance recommendations](https://community.sap.com/t5/technology-blog-posts-by-sap/abap-test-cockpit-atc-recommendations-for-governance-of-clean-core-abap/ba-p/14186130) (SRC-CC-002),
and [SAP Help: finding released APIs](https://help.sap.com/docs/abap-cloud/abap-development-tools-user-guide/finding-released-apis-and-deprecated-objects) (SRC-EDITION-001).
