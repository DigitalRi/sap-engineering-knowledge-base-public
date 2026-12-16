---
id: SAP-INTV-INTEGRATION-AND-EVENTS-001
title: Integration and events
domain: INTV
type: question-bank
difficulty: mixed
priority: P1
prerequisites:
- SAP-INT-OVERVIEW-001
- SAP-INT-EVENTS-001
- SAP-INT-PATTERNS-001
- SAP-INT-IDOC-RFC-001
- SAP-INT-SECURITY-001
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
- SRC-INT-001
- SRC-INT-002
- SRC-PHASE-001
- SRC-CC-002
- SRC-INT-003
- SRC-INT-006
---

# Integration and events

## How to use this set

Answer against a named product/edition, deployment and target release when the scenario depends on them. Treat the model answers as reasoning guides, not proof of runtime or entitlement. For a follow-up, ask the candidate to name the smallest fixture, trace, target-system check or ADR that would prove the critical part of their answer. For Architect-level questions, also ask what would reverse the decision.

## Foundation

### Q06.1.1 · API versus message

**Question:** What is the difference between a command and an event?

**Model answer:** A command requests action; an event reports something that happened.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q06.1.2 · API versus message

**Question:** When is an IDoc still reasonable?

**Model answer:** When a supported established partner process expects it and the team can operate mapping and reprocessing.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q06.2.1 · Delivery and replay

**Question:** What can at-least-once delivery imply?

**Model answer:** Duplicates; each business effect must be safe to retry.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q06.2.2 · Delivery and replay

**Question:** Why use a correlation ID?

**Model answer:** To connect publisher, broker and consumer observations without copying sensitive payloads across logs.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q06.3.1 · Integration Suite and direct connections

**Question:** What can Integration Suite centralize?

**Model answer:** Supported routing, transformation, connectivity and operations for integration flows.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q06.3.2 · Integration Suite and direct connections

**Question:** When might direct integration be enough?

**Model answer:** One stable peer and a supported API when identity, monitoring and recovery can be operated without middleware.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q06.4.1 · Integration identity

**Question:** What is principal propagation meant to preserve?

**Model answer:** An end-user identity across an approved chain, subject to configuration and mappings.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q06.4.2 · Integration identity

**Question:** When use a technical identity?

**Model answer:** For deliberate system-to-system operations with narrowly scoped roles and auditable system ownership.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q06.5.1 · Operational resilience

**Question:** What is a dead-letter or quarantine queue for?

**Model answer:** To hold failed items for diagnosis or repair without blocking all good traffic.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q06.5.2 · Operational resilience

**Question:** Why separate retryable and permanent errors?

**Model answer:** To preserve resources, prevent endless retry loops and define an actionable path for invalid data.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.


## Intermediate

### Q06.1.3 · API versus message

**Question:** How do you define an order create contract?

**Model answer:** Specify operation identity, expected response states, schema, error categories and authorization.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q06.2.3 · Delivery and replay

**Question:** How implement duplicate handling?

**Model answer:** Persist message identity or operation key atomically with the effect and record the outcome.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q06.3.3 · Integration Suite and direct connections

**Question:** How compare two integration routes?

**Model answer:** Use equal source/target contracts, auth, payload size, inversion/failure tests, support requirements and costs.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q06.4.3 · Integration identity

**Question:** How do you test user-token permissions?

**Model answer:** Exercise correct and wrong user/tenant/scope combinations and inspect safe backend audit signals.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q06.5.3 · Operational resilience

**Question:** What belongs in a queue alert?

**Model answer:** Backlog and oldest age, retry/dead-letter counts, correlation route and an owner with a clear action.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.


## Advanced

### Q06.1.4 · API versus message

**Question:** The caller timed out after the order was created. What is the next action?

**Model answer:** Query by idempotency key or reconcile the existing order before attempting another create.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q06.2.4 · Delivery and replay

**Question:** A message arrives out of order. How do you avoid overwriting newer state?

**Model answer:** Use a contract-supported sequence/version or fetch current state, quarantine ambiguous gaps and reconcile.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q06.3.4 · Integration Suite and direct connections

**Question:** Monitoring marks a message successful but receiver rejected data. How trace?

**Model answer:** Separate transport acknowledgment from application acceptance and use correlation to query authoritative target state.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q06.4.4 · Integration identity

**Question:** OAuth works in test but production returns forbidden. What do you check?

**Model answer:** Audience/scope, token issuer, communication configuration, role mappings and tenant, not just network access.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q06.5.4 · Operational resilience

**Question:** A partner is down but accepts queued events after an hour. How do you reconnect?

**Model answer:** Resume with bounded rate, prioritize age/criticality, confirm duplicates are safe and reconcile lag and counts.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.


## Expert

### Q06.1.5 · API versus message

**Question:** How would you evolve a schema consumed by five teams?

**Model answer:** Inventory active consumers and check what they actually validate, including strict parsers and assumptions about enumerations. Treat optional fields as compatible only after contract tests pass. For changed semantics, publish a new contract, run both versions through an agreed window and track adoption by consumer. Require notified owners, retirement criteria and a tested fallback before removing the previous version; five teams are five independent release schedules.

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q06.2.5 · Delivery and replay

**Question:** How prove replay safety?

**Model answer:** Test the difficult failure boundary: the receiver applies a change but the acknowledgement is lost. Resend with the original business operation identifier, then also test duplicates, out-of-order changes and partial batches. Check the final business state plus outbound effects, such as notifications or downstream postings. A middleware success flag is not proof of receiver-side idempotency; test the receiver contract and document what happens after its deduplication window.

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q06.3.5 · Integration Suite and direct connections

**Question:** How reduce dependency on one integration runbook owner?

**Model answer:** Assign a primary and backup for integration operations and name the business owner who can decide whether to replay or correct data. Keep versioned release, rollback and reconciliation steps next to the flow definition. Exercise handover: give the backup a synthetic failure and see whether they can identify the affected records, escalate, and confirm recovery without undocumented credentials. Automate read-only checks before automating corrective actions.

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q06.4.5 · Integration identity

**Question:** How do you stage certificate rollover?

**Model answer:** Inventory where each certificate is presented and where its replacement chain must be trusted. Distinguish server TLS from client authentication. Where both endpoints support overlap, add trust first, switch the presenting certificate second, verify calls and retire the old trust last. Monitor handshake and business authorization separately. If overlap is unavailable or the old certificate is compromised, use an agreed cutover rather than promising reversible rollback.

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q06.5.5 · Operational resilience

**Question:** How choose a recovery target for an integration?

**Model answer:** Ask how long the downstream decision can tolerate stale data, what loss is acceptable, and how long catch-up may take after service is restored. Translate these into measurable lag, recovery time and recoverable backlog, with separate targets for critical and low-priority flows. Test an outage at representative volume and include endpoint capacity, broker retention and reconciliation time. A technically available flow that has not caught up may still be unavailable to the business.

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.


## Architect

### Q06.1.6 · API versus message

**Question:** What justifies introducing a broker instead of adding direct calls?

**Model answer:** Use a broker when independent availability, sustained buffering or multiple consumers outweigh operational complexity, not merely to replace a working request/response call. Start by identifying which response the caller needs immediately. For the asynchronous part, agree on ordering scope, maximum lag, retention and recovery. Test a slow consumer and a broker outage. Prefer direct calls when the business needs an immediate result and one-to-one coupling is acceptable.

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q06.2.6 · Delivery and replay

**Question:** Who can approve production queue redrive?

**Model answer:** Separate approval from execution for a material production replay. The business owner confirms that the selected operations should run again; an authorized operator executes a scoped batch with a recorded reason, operation keys and a stop threshold. Inspect downstream effects and reconcile with the authoritative system before widening scope. Hold replay if the original outcome is unknown and the receiver cannot prevent duplicates or safely compensate for them.

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q06.3.6 · Integration Suite and direct connections

**Question:** How do you choose central versus domain-owned integration?

**Model answer:** Centralize capabilities that benefit from consistency: identity rules, approved connectivity, monitoring, retention and common tooling. Give the domain team ownership of business mappings, contract tests and corrections so policy ownership does not become a queue for normal changes. For a sensitive or region-bound interface, explicitly name the exception owner and support coverage. Revisit the split when lead time, incident handoffs or overlapping ownership become measurable problems.

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q06.4.6 · Integration identity

**Question:** How do you protect data flowing through middleware?

**Model answer:** Trace sensitive attributes from source through transformation, persistence, retries and observability; the payload itself is only one exposure point. Remove fields the receiver does not need and restrict access to message stores and diagnostics. Select encryption and retention for each hop and check that traces do not retain credentials or personal data. Test with synthetic records, verify that ordinary operators see only permitted metadata, and rehearse deletion.

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q06.5.6 · Operational resilience

**Question:** What does a resilient cutover require?

**Model answer:** Run contract-compatible versions through a staged cutover with clear ownership at both endpoints. Pin the last old checkpoint and first new one, route known test records, compare business totals and monitor processing lag. Define explicit go, hold and backout thresholds before traffic moves. Treat rollback of routing and reversal of already-applied business writes as separate decisions; keep enough evidence to find gaps and duplicates after either path.

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.


## Practise or review these modules

- [SAP integration technology landscape and decision guide: RFC, BAPI, IDoc, SOAP, REST, OData V2/V4, events, files and APIs with their Clean Core level](../10-Integration/01-integration-landscape-and-decision-guide.md) (SAP-INT-OVERVIEW-001)
- [Event-driven architecture with SAP S/4HANA business events, SAP Event Mesh and Advanced Event Mesh](../10-Integration/04-event-driven-architecture.md) (SAP-INT-EVENTS-001)
- [Integration patterns, retries, idempotency, ordering, consistency, error handling and monitoring with realistic SAP architecture examples](../10-Integration/07-integration-patterns-error-handling-monitoring.md) (SAP-INT-PATTERNS-001)
- [IDoc, ALE, RFC (sRFC, tRFC, qRFC, bgRFC), BAPIs and bgPF in a clean core world](../10-Integration/05-idoc-rfc-in-a-clean-core-world.md) (SAP-INT-IDOC-RFC-001)
- [Integration security and identity: OAuth 2.0, OpenID Connect, JWT, mutual TLS, principal propagation, technical vs business users](../10-Integration/06-integration-security-and-identity.md) (SAP-INT-SECURITY-001)

## Sources

- [Exploring SAP Integration Suite Capabilities (SAP Learning, Exploring SAP Business AI Platform Architecture)](https://learning.sap.com/courses/exploring-sap-business-ai-platform-architecture/exploring-sap-integration-suite-capabilities_a9b6721a-dcdf-4d52-baca-36579a919c76) (SRC-INT-001)
- [Understanding the Event Mesh Capability in SAP Integration Suite (SAP Learning, integration developer course)](https://learning.sap.com/courses/integration-developer/understanding-the-event-mesh-capability-in-sap-integration-suite_a436e2ab-c040-412f-b05a-9f2f7b9d5cf2) (SRC-INT-002)
- [Explaining Developer Extensibility](https://learning.sap.com/courses/practicing-clean-core-extensibility-for-sap-s-4hana-cloud/explaining-developer-extensibility_f2683861-d69e-4a59-9e3e-01e3cc20fb0f) (SRC-PHASE-001)
- [ABAP test cockpit (ATC) recommendations for governance of clean core ABAP development](https://community.sap.com/t5/technology-blog-posts-by-sap/abap-test-cockpit-atc-recommendations-for-governance-of-clean-core-abap/ba-p/14186130) (SRC-CC-002)
- [Call an External API and Parse the Response / Business Partner outbound call (SAP Developers tutorial abap-environment-business-partner-outbound-call)](https://developers.sap.com/tutorials/abap-environment-business-partner-outbound-call.html) (SRC-INT-003)
- [Create an HTTP service (SAP Developers tutorial abap-environment-create-http-service)](https://developers.sap.com/tutorials/abap-environment-create-http-service.html) (SRC-INT-006)
