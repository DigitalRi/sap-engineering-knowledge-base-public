---
id: SAP-TMPL-FUNCTIONAL-SPECIFICATION-REVIEW-001
title: Functional specification review template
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
tags: [template, functional-review, acceptance-criteria, fit-to-standard]
sources: [SRC-EA-001]
---

# Functional specification review template

Review expected outcomes and controls before turning the request into code.
A finding needs evidence, a decision owner and a clear closure condition.

## Copy and fill in

- **Review record:** [document revision, process owner, technical reviewer,
  product/edition, decision date, approve/revise/reject].
- **Process and fit:** [actor, trigger, inputs and source of truth, outcome,
  standard/configuration demonstrated, uncovered gap, excluded paths].
- **Coverage:** [normal, empty, boundary, failure/reversal, duplicate,
  unauthorized cases; NFR and data/privacy requirements].
- **Findings:** [requirement ID; impact; evidence; clarification; owner;
  decision deadline; testable closure criterion].
- **Exit gate:** [blockers closed, assumptions signed, acceptance cases
  agreed, unresolved risks accepted by named role].

## Worked example: late delivery approval

> **Illustrative:** Fictional process review; standard fit not yet verified.

- **Review record:** FR-03 v0.2, S/4HANA Cloud Private Edition proposed;
  process owner and ABAP lead reviewed. Revise before build.
- **Process and fit:** Dispatcher proposes a late delivery-date override;
  supervisor approves before the delivery is released. Existing approval
  coverage must be demonstrated for this edition before choosing an extension.
  Carrier claims are excluded.
- **Coverage:** Test a normal request, missing original date, exactly at the
  local cutoff, cancellation after approval, duplicate submission and a
  dispatcher attempting self-approval.
- **Finding FR-03-01, blocker:** Spec says "day-end" without timezone. Process
  owner must define site timezone and exact boundary by design review; close
  when 17:00 and 17:01 fixture outcomes differ as intended.
- **Finding FR-03-02, high:** "Manager" has no scope. Security owner must confirm
  site restriction and deny self-approval; close with one allowed and two denied
  acceptance cases.
- **Exit gate:** Confirm standard fit, sign the timezone and access rules,
  and add a recovery case for an approved request later cancelled.

See [standard functionality vs custom build](../25-Decision-Matrices/18-standard-functionality-vs-custom-build.md)
and [non-functional requirements](../19-Enterprise-Architecture/04-non-functional-requirements.md).
