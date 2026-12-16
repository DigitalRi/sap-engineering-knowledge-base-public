---
id: SAP-INTV-MIGRATION-DEBUGGING-AND-ARCHITECTURE-001
title: Migration debugging and architecture
domain: INTV
type: question-bank
difficulty: mixed
priority: P1
prerequisites:
- SAP-MIG-CUSTOM-CODE-001
- SAP-CC-BROWNFIELD-001
- SAP-ENH-RCA-001
- SAP-ENH-TRACES-001
- SAP-EA-ADR-001
- SAP-EA-NFR-001
deployment_models:
- BTP_ABAP_ENVIRONMENT
- BTP_CLOUD_FOUNDRY
- BTP_KYMA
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
- SRC-MIG-002
- SRC-PHASE-001
- SRC-CC-002
- SRC-ENH-008
- SRC-ENH-001
- SRC-EA-001
- SRC-EA-008
---

# Migration debugging and architecture

## How to use this set

Answer against a named product/edition, deployment and target release when the scenario depends on them. Treat the model answers as reasoning guides, not proof of runtime or entitlement. For a follow-up, ask the candidate to name the smallest fixture, trace, target-system check or ADR that would prove the critical part of their answer. For Architect-level questions, also ask what would reverse the decision.

## Foundation

### Q09.1.1 · Custom code inventory

**Question:** Why inventory before migrating?

**Model answer:** You need usage, dependencies and business criticality to bound scope and avoid moving unused debt.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q09.1.2 · Custom code inventory

**Question:** Why can low recorded usage be misleading?

**Model answer:** Seasonal, contingency or year-end processes may lie outside the measurement window.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q09.2.1 · Debugging and incident evidence

**Question:** What is a useful first question for a production incident?

**Model answer:** What exact observed outcome diverged from expected behavior and under which conditions?

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q09.2.2 · Debugging and incident evidence

**Question:** Why prefer a synthetic reproduction?

**Model answer:** It reduces privacy exposure and isolates assumptions without mutating production state.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q09.3.1 · ADRs and trade-offs

**Question:** What does an ADR capture?

**Model answer:** Context, alternatives, decision, rationale, consequences and revisiting triggers.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q09.3.2 · ADRs and trade-offs

**Question:** Is an architecture pattern mandatory by itself?

**Model answer:** No. It is a candidate; match the problem, constraints and supporting evidence.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q09.4.1 · NFR and failure design

**Question:** What is an SLO?

**Model answer:** A measurable service target over a defined population/window, not an informal promise.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q09.4.2 · NFR and failure design

**Question:** How is recovery time different from tolerated data loss?

**Model answer:** One sets restore time; the other defines how much state can be lost or reconstructed.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q09.5.1 · Technical leadership

**Question:** How can a reviewer challenge without blocking useful work?

**Model answer:** Name the failing invariant, reproducible evidence and minimal viable correction.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q09.5.2 · Technical leadership

**Question:** Why distinguish assumption from verification?

**Model answer:** It makes uncertainty visible and prevents recommendation from being mistaken for target-system proof.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.


## Intermediate

### Q09.1.3 · Custom code inventory

**Question:** How prioritize objects for remediation?

**Model answer:** Use actual usage/control impact, dependency breadth, incompatible findings and verification effort.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q09.2.3 · Debugging and incident evidence

**Question:** How investigate a missing enhancement call?

**Model answer:** Identify the execution channel, actual code path and release, then trace boundaries in an approved sandbox.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q09.3.3 · ADRs and trade-offs

**Question:** How write an ADR about side-by-side placement?

**Model answer:** Name system of record, transaction boundaries, alternatives, integration contracts, security, operations and cost.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q09.4.3 · NFR and failure design

**Question:** How define NFRs for a request dashboard?

**Model answer:** Quantify latency/traffic, freshness, auth, availability and publish evidence with owners.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q09.5.3 · Technical leadership

**Question:** How onboard a team to a new SAP pattern?

**Model answer:** Use one synthetic example, explicit contract and acceptance evidence; pair on first implementation and publish pitfalls.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.


## Advanced

### Q09.1.4 · Custom code inventory

**Question:** An active object has no released successor. What next?

**Model answer:** Validate the requirement and target, search supported alternatives and document constrained exception only when authorized.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q09.2.4 · Debugging and incident evidence

**Question:** A debug change works interactively but not in batch. What compare?

**Model answer:** User/roles, transaction and update timing, input/selection, system/client and background execution context.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q09.3.4 · ADRs and trade-offs

**Question:** The preferred option fails an edition gate. Can scoring override it?

**Model answer:** No. Remove it from viable options unless governance changes a requirement or the deployment changes.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q09.4.4 · NFR and failure design

**Question:** An availability target conflicts with real-time source reads. What alternatives?

**Model answer:** Accept stale-with-label within a bound, improve source capacity or redesign with replication and reconciliation.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q09.5.4 · Technical leadership

**Question:** A project asks for a broad Clean Core exception to meet a deadline. How respond?

**Model answer:** Identify mandatory feature and scoped alternatives; time-box only permitted justified exceptions with approval and exit plan.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.


## Expert

### Q09.1.5 · Custom code inventory

**Question:** What evidence supports retiring an object?

**Model answer:** Review usage across the annual business cycle rather than relying on a short quiet window. Cross-check static callers with runtime and scheduling evidence; an external call or year-end batch can be invisible to a narrow sample. Ask the process owner to sign off on retention and dependencies, disable reversibly where feasible, and agree on a measurable restoration trigger before deleting anything.

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q09.2.5 · Debugging and incident evidence

**Question:** How turn an incident into a lasting fix?

**Model answer:** Recreate the failing condition in a safe test system using synthetic inputs, and show that the failing test distinguishes the suspected cause from lookalikes. For a duplicate posting, fix the transition that admitted the second write rather than hiding it in reports. Roll out the smallest correction and monitor both duplicate rate and valid processing to catch an over-restrictive fix.

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q09.3.5 · ADRs and trade-offs

**Question:** How do you decide when to revisit an ADR?

**Model answer:** Record an observable trigger and a decision owner when writing the ADR. For example, revisit a synchronous check if it repeatedly consumes most of the checkout latency budget, not merely because a queueing service becomes fashionable. Compare cost and implications at the agreed workload, and record whether the original quality, ordering and failure assumptions still hold.

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q09.4.5 · NFR and failure design

**Question:** How use failure budgets in release decisions?

**Model answer:** Measure availability or correct processing against the agreed service objective, including failed or misleading responses rather than just uptime. When the budget burns faster than planned, prioritize reliability fixes and postpone unrelated risky releases. Make emergency fixes an explicit exception with a rollback path, and distinguish business-critical intervals from harmless maintenance so the trade-off remains visible.

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q09.5.5 · Technical leadership

**Question:** How measure a modernization outcome?

**Model answer:** Establish a baseline over similar workload and business periods and measure production outcomes like correction rate, reconciliation effort and incident time. Check that user-visible behavior and authorization still hold. Track the retirement of unsupported dependencies separately: a stable process that becomes cheaper to change is a win even if latency did not move. Increased code volume by itself proves nothing.

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.


## Architect

### Q09.1.6 · Custom code inventory

**Question:** How do you forecast migration milestones?

**Model answer:** Start with business blackout dates, system dependencies and a defensible usage sample; sequence independent waves before tightly coupled ones. Each wave needs a named owner, release/API evidence, a realistic rehearsal and reconciliation gates at agreed business checkpoints. Budget for uncertainty rather than assuming every object is a simple rewrite. Decide what is still reversible after the data cutover.

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q09.2.6 · Debugging and incident evidence

**Question:** How run an incident review without blame?

**Model answer:** Separate time-stamped observations from inferences; if the sequence is uncertain, say which correlation evidence is missing. Explain why the local decision looked reasonable at the time and find which detection or recovery control could have reduced the blast radius. Assign a prevention or detection action with an owner, due date and a test that shows the change actually helps.

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q09.3.6 · ADRs and trade-offs

**Question:** What is a useful way to pitch a decision to leadership?

**Model answer:** Lead with the outcome and non-negotiable constraint, such as preserving a single owner of stock. Show the options that satisfy it, how each fails, its cost, and what could be undone without rewriting data. Recommend one choice, name who accepts residual risk, and ask for a specific decision and date rather than another round of general feedback.

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q09.4.6 · NFR and failure design

**Question:** What should a resilience test demonstrate?

**Model answer:** Exercise a dependency loss using synthetic transactions and verify what the user sees, which writes complete, and which are pending or rejected. Then restore the dependency and prove recovery reconciles expected business records without duplicates. Capture observed recovery time and data loss versus agreed bounds; a service responding again is not evidence that its end-to-end business state recovered.

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q09.5.6 · Technical leadership

**Question:** How manage an architectural dispute across teams?

**Model answer:** Agree on the decision owner, business constraints and what evidence would change each team's view. Time-box a spike on the highest-uncertainty assumption, using a fixture both teams accept. If the options still tie, prefer a reversible decision and capture dissent and a revisit trigger in the ADR. That preserves accountability without requiring everyone to agree.

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.


## Practise or review these modules

- [Custom Code Migration to SAP S/4HANA - Scoping, ATC Readiness Checks, Custom Code Migration App and Adaptation](../17-Migration/02-custom-code-migration-process.md) (SAP-MIG-CUSTOM-CODE-001)
- [Clean core brownfield remediation](../03-Clean-Core/05-clean-core-brownfield-remediation.md) (SAP-CC-BROWNFIELD-001)
- [Root Cause Analysis - Configuration versus Code, Standard SAP Issues, Where-Used Analysis and SAP Incident Preparation](../13-Enhancements-Debugging/06-root-cause-analysis-and-incident-preparation.md) (SAP-ENH-RCA-001)
- [Runtime Analysis and Traces for Functional Debugging - SAT, ST05, ST12, Dynamic Logpoints and ABAP Cross Trace](../13-Enhancements-Debugging/04-runtime-analysis-and-traces.md) (SAP-ENH-TRACES-001)
- [Architecture decision records (ADRs) for SAP programmes, with an SAP-flavoured template and worked examples](../19-Enterprise-Architecture/03-architecture-decision-records.md) (SAP-EA-ADR-001)
- [Non-functional requirements for SAP extensions: performance, scalability, availability, reliability, security, upgrade stability, operability and cost](../19-Enterprise-Architecture/04-non-functional-requirements.md) (SAP-EA-NFR-001)

## Sources

- [Custom Code Migration Guide for SAP S/4HANA 2025 (CustomCodeMigration_EndToEnd.pdf)](https://help.sap.com/doc/9dcbc5e47ba54a5cbb509afaa49dd5a1/2025.000/en-US/CustomCodeMigration_EndToEnd.pdf) (SRC-MIG-002)
- [Explaining Developer Extensibility](https://learning.sap.com/courses/practicing-clean-core-extensibility-for-sap-s-4hana-cloud/explaining-developer-extensibility_f2683861-d69e-4a59-9e3e-01e3cc20fb0f) (SRC-PHASE-001)
- [ABAP test cockpit (ATC) recommendations for governance of clean core ABAP development](https://community.sap.com/t5/technology-blog-posts-by-sap/abap-test-cockpit-atc-recommendations-for-governance-of-clean-core-abap/ba-p/14186130) (SRC-CC-002)
- [Dynamic Logpoints (SAP Help, ABAP Development Tools, AS ABAP 7.5)](https://help.sap.com/doc/saphelp_nw75/7.5.5/en-US/4d/a3ee2c6c964af2a7d326866df45588/content.htm) (SRC-ENH-008)
- [Troubleshooting Tools for RAP-based Apps (SAP Community topic page)](https://pages.community.sap.com/topics/abap-testing-analysis/troubleshooting) (SRC-ENH-001)
- [Investigating the SAP Enterprise Architecture Methodology (SAP Learning, SAP Enterprise Architecture Framework foundation)](https://learning.sap.com/courses/sap-enterprise-architecture-framework-foundation-introduction/investigating-the-sap-enterprise-architecture-methodology) (SRC-EA-001)
- [Architectural Decision Records (adr.github.io)](https://adr.github.io/) (SRC-EA-008)
