---
id: SAP-INTV-CLEAN-CORE-AND-ABAP-CLOUD-001
title: Clean Core and ABAP Cloud
domain: INTV
type: question-bank
difficulty: mixed
priority: P1
prerequisites:
- SAP-CC-LEVELS-001
- SAP-CLOUD-RELEASED-APIS-001
- SAP-CC-WRAPPER-001
- SAP-CC-ATC-001
deployment_models:
- BTP_ABAP_ENVIRONMENT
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
- SRC-PHASE-001
- SRC-CC-002
- SRC-CLOUD-001
- SRC-CLOUD-002
---

# Clean Core and ABAP Cloud

## How to use this set

Answer against a named product/edition, deployment and target release when the scenario depends on them. Treat the model answers as reasoning guides, not proof of runtime or entitlement. For a follow-up, ask the candidate to name the smallest fixture, trace, target-system check or ADR that would prove the critical part of their answer. For Architect-level questions, also ask what would reverse the decision.

## Foundation

### Q01.1.1 · Released contracts

**Question:** What makes a view usable by ABAP Cloud code?

**Model answer:** Check its release state for the relevant use contract in the target, not its naming prefix.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q01.1.2 · Released contracts

**Question:** When is remote exposure relevant?

**Model answer:** A remote client consumes a published remote contract; local use and remote exposure are separate decisions.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q01.2.1 · Deployment constraints

**Question:** How do Public and Private editions affect extensibility?

**Model answer:** They expose different extension options and supported contracts; check the exact edition and release before naming a technique.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q01.2.2 · Deployment constraints

**Question:** Is BTP ABAP the same system as the ERP?

**Model answer:** No. Remote calls to ERP are outside its transaction; platform and connectivity must be operated separately.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q01.3.1 · Wrappers

**Question:** Does a wrapper make an unreleased dependency released?

**Model answer:** No. Consumer and internal implementation are assessed separately.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q01.3.2 · Wrappers

**Question:** What risk does a wrapper introduce?

**Model answer:** It can hide an unsupported dependency and create a misleading stability promise unless documented and monitored.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q01.4.1 · Clean Core levels

**Question:** Does Clean Core mean no custom code?

**Model answer:** No; supported extensions can satisfy requirements without modifying unsanctioned internals.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q01.4.2 · Clean Core levels

**Question:** Can classic API usage be classified the same as ABAP Cloud?

**Model answer:** Not automatically; check the level and governance criteria for the product and actual dependency.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q01.5.1 · ATC and governance

**Question:** What does an ATC check provide?

**Model answer:** Static evidence against a check variant; not execution, enterprise authorization proof or business acceptance.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q01.5.2 · ATC and governance

**Question:** When is a finding exemption appropriate?

**Model answer:** Only for a known, justified, scoped case with owner, review date and corrective plan; not as a substitute for investigation.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.


## Intermediate

### Q01.1.3 · Released contracts

**Question:** How do you verify a required field?

**Model answer:** Inspect the exact target API version and its exposed fields, then test with a representative authorized consumer.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q01.2.3 · Deployment constraints

**Question:** How do you port an on-premise report to Public Edition?

**Model answer:** Re-evaluate standard fit, query released entities or APIs, use permitted language and test with target authorization.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q01.3.3 · Wrappers

**Question:** What do you test around an adapter?

**Model answer:** Inputs, mapping, expected and unexpected errors, authorization, transaction handling and rollback.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q01.4.3 · Clean Core levels

**Question:** How do you compare two options with the same feature fit?

**Model answer:** Choose the better supported contract and smaller coupling, unless measured transaction or operating constraints justify the other.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q01.5.3 · ATC and governance

**Question:** How do you catch regressions in a noisy legacy baseline?

**Model answer:** Capture known findings and gate new or changed high-severity findings; review scope and debt separately.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.


## Advanced

### Q01.1.4 · Released contracts

**Question:** An upgrade removes an internal field. How do you respond?

**Model answer:** Find the released successor, compare semantics and update the consumer with a contract test; record any gap rather than replacing one internal field with another.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q01.2.4 · Deployment constraints

**Question:** The client wants an on-stack save validation and a cross-system dashboard. Split it?

**Model answer:** Place validation at a supported in-transaction extension point and decouple the read dashboard where allowed.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q01.3.4 · Wrappers

**Question:** A wrapped API commits internally. Can it participate in a RAP save?

**Model answer:** Don't assume it can. Check the transaction contract and reject or redesign the bridge if it bypasses framework ownership.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q01.4.4 · Clean Core levels

**Question:** A custom enhancement blocks an upgrade. What comes first?

**Model answer:** Identify the business control and active callers, then assess standard/released replacements and characterize behavior before removal.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q01.5.4 · ATC and governance

**Question:** A CI scan is green but a service reads forbidden business rows. Is that possible?

**Model answer:** Yes. Add negative-role runtime tests on the actual consumption path; static checks do not prove effective access.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.


## Expert

### Q01.1.5 · Released contracts

**Question:** What would you audit before standardizing a shared API?

**Model answer:** Release contract, consumers, field usage, identity, SLOs, change process and sunset ownership. Separate API eligibility from suitability. Verify intended visibility for local use or the documented remote surface for remote use, then test representative consumers for authorization, currency and missing data. Publish an explicit field-level contract and escalation path. If a mandatory field is not supported, keep the API private until the consumer contract can be met (SRC-CLOUD-001).

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q01.2.5 · Deployment constraints

**Question:** How do you classify a mixed ABAP package?

**Model answer:** Trace dependencies and evidence per component and use contract; distinguish consumer cleanliness from dependencies of classic code. Classify individual dependency edges rather than stamping the package. An ABAP Cloud consumer can use an appropriately released custom facade without making the facade’s classic dependency released. Record each edge, target release and finding; reconcile the classification against the target ATC variant and report the classic dependency separately (SRC-CC-002, SRC-CLOUD-001).

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q01.3.5 · Wrappers

**Question:** How do you phase out approved wrappers?

**Model answer:** Measure callers, migrate one consumer at a time to the verified successor, reconcile behavior and remove once usage is zero. First capture baseline behavior and identify batch as well as interactive callers. Parallel-compare outputs for nulls, signed amounts and errors; compare writes in a sandbox rather than dual-writing live. Keep routing reversible until representative business cycles pass and all consumers have stopped invoking the old contract; then delete under the approved retirement change (SRC-CLOUD-001).

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q01.4.5 · Clean Core levels

**Question:** How do you score an exception request?

**Model answer:** Treat product legality and security as gates; compare alternatives, operational cost, time-limit and retirement evidence. Compare scope reduction, a released alternate and time-limited retention of the classic dependency. Quantify the affected process and upgrade rehearsal burden, and name a reviewer for residual risk. Define an exit event, for example target-release support for the required fields. A shorter delivery estimate does not override an unsupported target or failed controls (SRC-PHASE-001, SRC-CC-002).

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q01.5.5 · ATC and governance

**Question:** How do you review ATC for an upgrade?

**Model answer:** Pin target release/check variant, reconcile exemptions and prioritize active business-critical incompatible usages. Compare the same code scope across agreed check variants and separate changed checks from newly incompatible code. Rank live posting paths ahead of unused utilities, but require usage coverage over relevant business cycles before retiring code. Give exemptions a named owner and expiry and send unresolved issues into the rehearsal plan (SRC-CC-002).

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.


## Architect

### Q01.1.6 · Released contracts

**Question:** When do you reject an apparently good API?

**Model answer:** When a mandatory business invariant or supported deployment/contract fails; a higher subjective score cannot override a gate. A compliant read model is not a substitute for an atomic save-time validation. Record the hard gate that failed, test it in the intended edition, and consider narrowing the scope or finding a supported in-transaction extension. Reopen the decision only with a supported contract or an explicitly changed business invariant (SRC-PHASE-001, SRC-CLOUD-001).

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q01.2.6 · Deployment constraints

**Question:** What goes in a deployment decision record?

**Model answer:** Edition/release, target modules, invariants, viable alternatives, auth, ownership, cost, upgrade risk and a reversal trigger. For a save validation plus an analytics dashboard, distinguish the atomic rule from the report’s freshness target. Compare a supported on-stack validation plus remote read, and an equivalent on-stack report if available. Document the identity boundary, operational handoff, representative failure test, and the measured signal that would reverse the choice (SRC-PHASE-001).

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q01.3.6 · Wrappers

**Question:** Who owns an exception?

**Model answer:** A named business and technical owner with risk approval, scope, verification evidence, expiry and a retirement action. The business owner accepts process impact; the technical owner monitors callers, compatibility and expiry; the authorized governance owner accepts residual risk. Set a narrowly scoped dependency and a specific replacement trigger. If the owner changes or the expiry passes without evidence, escalate for a new decision instead of silently renewing (SRC-CC-002).

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q01.4.6 · Clean Core levels

**Question:** Which metrics show progress without encouraging gaming?

**Model answer:** Weight critical unsupported dependencies, expired exceptions, runtime exposure and successful regression; raw ATC finding count is insufficient. Track the share of in-use critical dependencies with verified released alternatives, the age of exceptions and regression evidence at the target release. Keep the denominator visible and changes to classification auditable. Removing obsolete low-risk findings improves hygiene but should not hide an unrehearsed high-risk posting path (SRC-CC-002).

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q01.5.6 · ATC and governance

**Question:** What would you show to an architecture board?

**Model answer:** Findings by risk and usage, release evidence per dependency, unresolved owner decisions, upgrade rehearsal and rollback criteria. Show one decision per unresolved high-risk dependency: the affected invariant, alternatives and cost of delay, recommendation, accountable approver and the date it blocks a migration wave. Attach pinned ATC results and representative negative tests. A rehearsed backout trigger matters more than a high aggregate pass percentage (SRC-CC-002).

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.


## Practise or review these modules

- [Clean Core Levels A to D](../03-Clean-Core/01-clean-core-levels.md) (SAP-CC-LEVELS-001)
- [Released APIs, release contracts and API discovery](../04-ABAP-Cloud/02-released-apis-and-release-contracts.md) (SAP-CLOUD-RELEASED-APIS-001)
- [Wrapper pattern for non-released SAP APIs](../03-Clean-Core/04-wrapper-pattern.md) (SAP-CC-WRAPPER-001)
- [ATC clean core governance](../03-Clean-Core/02-atc-clean-core-governance.md) (SAP-CC-ATC-001)

## Sources

- [Explaining Developer Extensibility](https://learning.sap.com/courses/practicing-clean-core-extensibility-for-sap-s-4hana-cloud/explaining-developer-extensibility_f2683861-d69e-4a59-9e3e-01e3cc20fb0f) (SRC-PHASE-001)
- [ABAP test cockpit (ATC) recommendations for governance of clean core ABAP development](https://community.sap.com/t5/technology-blog-posts-by-sap/abap-test-cockpit-atc-recommendations-for-governance-of-clean-core-abap/ba-p/14186130) (SRC-CC-002)
- [ABAP Keyword Documentation - glossary entry 'release contract' (ABAP Cloud)](https://help.sap.com/docs/abap-cloud/abap-keyword/release-contract) (SRC-CLOUD-001)
- [ABAP Cloud FAQ (SAP Community topic page)](https://pages.community.sap.com/topics/abap/abap-cloud-faq) (SRC-CLOUD-002)
