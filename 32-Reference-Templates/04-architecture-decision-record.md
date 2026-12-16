---
id: SAP-TMPL-ARCHITECTURE-DECISION-RECORD-001
title: Architecture decision record template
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
tags: [template, adr, architecture, trade-offs]
sources: [SRC-EA-008, SRC-SWE-002]
---

# Architecture decision record template

Record one decision and why it was made. Preserve the older record if a later
decision supersedes it.

## Copy and fill in

- **Header:** [ADR ID/title, status, decision date, owner, consulted reviewers,
  related requirement, supersedes/superseded-by].
- **Context:** [decision to make, product/edition/release, constraints,
  must-pass conditions, unresolved assumptions].
- **Options:** [include standard/configuration where relevant; for each,
  outcomes, evidence, disadvantages and operational ownership].
- **Decision:** [selected option, rationale, rejected alternatives, conditions
  of approval and decision authority].
- **Consequences:** [benefits, accepted risks, controls, verification actions,
  owners and due dates].
- **Revisit trigger:** [specific observation or date that reopens decision].

## Worked example: on-stack or side-by-side approval

> **Illustrative:** Fictional provisional decision; target capability not run.

- **Header:** ADR-018, Proposed; extension architect owns, security and
  operations review; relates to exception approval; supersedes none.
- **Context:** In S/4HANA Cloud Private Edition, approval must be scoped by
  warehouse. Exact FPS and supported extension capabilities are open.
- **Options:** Standard workflow has least maintenance if it supports
  the decision and role. On-stack RAP keeps the approval custom state close
  to the process. CAP on BTP adds a separate runtime and failure boundary.
- **Decision:** Prototype on-stack RAP only if standard workflow cannot
  satisfy the control without custom code. Choose no BTP integration for a
  single-system pilot because it adds no required capability.
- **Consequences:** ERP development team owns availability and transports.
  Security must prove warehouse isolation; architecture must verify target
  capability and update/read dependencies before production approval.
- **Revisit trigger:** Reopen if a cross-system approval or separate runtime
  ownership is required, or if target checks disqualify on-stack design.

See [SAP ADRs](../19-Enterprise-Architecture/03-architecture-decision-records.md)
and [RAP vs CAP](../25-Decision-Matrices/04-rap-vs-cap.md).
