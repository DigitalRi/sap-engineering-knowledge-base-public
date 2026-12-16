---
id: SAP-INTV-BTP-CAP-AND-PLATFORM-OPERATIONS-001
title: BTP CAP and platform operations
domain: INTV
type: question-bank
difficulty: mixed
priority: P1
prerequisites:
- SAP-BTP-RUNTIMES-001
- SAP-BTP-CONNECTIVITY-001
- SAP-BTP-COMMERCIAL-001
- SAP-CAP-REMOTE-S4-001
- SAP-CAP-HANA-SERVICE-001
deployment_models:
- BTP_ABAP_ENVIRONMENT
- BTP_CLOUD_FOUNDRY
- BTP_KYMA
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
- SRC-BTP-008
- SRC-BTP-009
- SRC-BTP-016
- SRC-BTP-017
- SRC-BTP-003
- SRC-BTP-004
- SRC-CAP-008
- SRC-CAP-007
- SRC-CAP-009
- SRC-CAP-010
---

# BTP CAP and platform operations

## How to use this set

Answer against a named product/edition, deployment and target release when the scenario depends on them. Treat the model answers as reasoning guides, not proof of runtime or entitlement. For a follow-up, ask the candidate to name the smallest fixture, trace, target-system check or ADR that would prove the critical part of their answer. For Architect-level questions, also ask what would reverse the decision.

## Foundation

### Q05.1.1 · Runtime selection

**Question:** What are distinct BTP application runtime choices?

**Model answer:** Examples include ABAP environment, Cloud Foundry and Kyma; availability depends on region and entitlements.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q05.1.2 · Runtime selection

**Question:** Why is a BTP subaccount not an ERP tenant?

**Model answer:** They have separate identity, network and lifecycle boundaries and separate resource ownership.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q05.2.1 · Destinations and connectivity

**Question:** What is a destination used for?

**Model answer:** Configuration for reaching a remote service, including endpoint and approved authentication strategy.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q05.2.2 · Destinations and connectivity

**Question:** Does network reachability prove user identity?

**Model answer:** No. Identity propagation/assertion and endpoint network path are separate controls.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q05.3.1 · CAP data ownership

**Question:** Does CAP CDS use the same semantics as ABAP CDS?

**Model answer:** No. They are separate modeling languages/runtime contexts; map only supported service contracts.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q05.3.2 · CAP data ownership

**Question:** When store remote ERP facts separately?

**Model answer:** Only with explicit reason such as latency/freshness trade-off, retention and reconciliation; ERP stays source of record.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q05.4.1 · Cloud data and deployment

**Question:** How is HANA Cloud persistence separated from ERP persistence?

**Model answer:** It is a separate managed data service with its own credentials, operations and transaction boundary.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q05.4.2 · Cloud data and deployment

**Question:** What is the value of migrations checked into a repo?

**Model answer:** They make schema changes reviewable and repeatable across environments.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.

### Q05.5.1 · Tenant and service operations

**Question:** How does authentication differ from authorization?

**Model answer:** Authentication establishes identity; authorization decides which tenant, records and actions that identity can access.

**Strong answer shows:** Defines the concept precisely and distinguishes it from a neighboring concept.

**Common miss:** Uses an acronym or product name in place of an explanation.

### Q05.5.2 · Tenant and service operations

**Question:** Does having an OAuth token entitle every API route?

**Model answer:** No. Enforce audience, appropriate scopes and resource/tenant policy.

**Strong answer shows:** Identifies the boundary or default and names what it does not guarantee.

**Common miss:** Treats a preferred default as a guarantee across every release or deployment.


## Intermediate

### Q05.1.3 · Runtime selection

**Question:** Which runtime suits a small supported Node service?

**Model answer:** Cloud Foundry is a reasonable starting candidate; verify runtime services, cost and team operations before choosing.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q05.2.3 · Destinations and connectivity

**Question:** How do you test a destination safely?

**Model answer:** Use a scoped non-production route, expected identity and least-privilege request; verify denied requests too.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q05.3.3 · CAP data ownership

**Question:** How model supplier commitments linked to orders?

**Model answer:** Store extension-owned status and references, call released read APIs for ERP details as needed.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q05.4.3 · Cloud data and deployment

**Question:** How do you test a migration with existing data?

**Model answer:** Restore synthetic representative data, run forward migration, verify backward-compatible reads/writes and test restore.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.

### Q05.5.3 · Tenant and service operations

**Question:** How do you test tenant isolation?

**Model answer:** Use synthetic records with overlapping keys in two tenants and assert rejected cross-tenant operations.

**Strong answer shows:** Gives an implementable first step and names evidence that would prove it worked.

**Common miss:** Proposes a change without a concrete fixture, acceptance signal or owner.


## Advanced

### Q05.1.4 · Runtime selection

**Question:** When would Kyma be justified?

**Model answer:** A concrete Kubernetes workload or control requirement and a team equipped to operate it, not preference alone.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q05.2.4 · Destinations and connectivity

**Question:** Remote requests run as the wrong principal. How isolate?

**Model answer:** Compare inbound claims, outbound auth method, token audience/mapping and backend audit without logging credentials.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q05.3.4 · CAP data ownership

**Question:** Order is deleted or replaced in ERP. What happens to the side record?

**Model answer:** Apply explicit orphan/history policy and suppress unsafe writes; retain lawful evidence only where required.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q05.4.4 · Cloud data and deployment

**Question:** Two versions deploy during a breaking migration. What approach?

**Model answer:** Expand then contract across releases; backfill, verify coexistence and defer destructive cleanup.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.

### Q05.5.4 · Tenant and service operations

**Question:** A side app logs every failed remote payload. What should change?

**Model answer:** Use correlation and error category, remove credentials and sensitive fields, and enforce retention/audit policy.

**Strong answer shows:** Diagnoses from observable evidence, protects existing behavior, and states how to reproduce the failure.

**Common miss:** Changes a moving part before isolating the failure.


## Expert

### Q05.1.5 · Runtime selection

**Question:** How compare two BTP deployment regions?

**Model answer:** Screen regions for non-negotiables first: residency, availability of the exact service plan, and contractual constraints. Then measure latency from users and ERP, test identity and private connectivity, and price capacity, data transfer and recovery separately. A nearby region may still lose if it cannot host a critical dependency or meet the recovery objective. Record the evidence and the assumptions you would revisit if a service changes.

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q05.2.5 · Destinations and connectivity

**Question:** How do you plan credentials rotation?

**Model answer:** Inventory each destination or binding, its credential type, owner, and consumers. Use a non-production rehearsal covering new authentication, expected business permissions and alerting. Where the provider permits overlap, switch a small portion of traffic first and retain the old credential only for the approved rollback interval. Where overlap is unavailable, agree on a maintenance window. Revoke the old material after validation and verify that it no longer authenticates.

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q05.3.5 · CAP data ownership

**Question:** How do you approve replication?

**Model answer:** Start with the field list and the decision the replicated dataset supports. Test whether remote reads could meet latency and availability goals before adding a second copy. If replication is justified, record the authoritative source, allowed geography, freshness bounds, corrections and delete propagation. Prove that late updates and deletes reconcile by key, not merely by row count. Withhold approval if no team owns drift and failed backfills.

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q05.4.5 · Cloud data and deployment

**Question:** How design restore verification?

**Model answer:** Define the recovery time objective (RTO) and recovery point objective (RPO) with business owners; confirm the target service plan supports the intended restore method. Rehearse in an isolated environment with outbound jobs disabled. Time the entire recovery, including restoring app configuration and reopening traffic. Reconcile key totals and pending messages against the source; a successful database restore alone does not prove application recovery or acceptable loss.

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.

### Q05.5.5 · Tenant and service operations

**Question:** How design for a regional platform outage?

**Model answer:** Map dependencies individually: identity, routing, persistence, connectivity to ERP and messaging. Define recovery order and choose which workloads can serve clearly dated read-only data and which must stop accepting writes. If failover is viable, designate a single writer and test reconciliation on return. Measure end-to-end recovery against targets, including rebuilding service configuration; do not infer cross-region recovery merely from a service's availability within one region.

**Strong answer shows:** Weighs realistic alternatives and gives a target-specific verification or reversal criterion.

**Common miss:** Leaves the highest-risk assumption unverified.


## Architect

### Q05.1.6 · Runtime selection

**Question:** How prevent unchecked platform sprawl?

**Model answer:** Create a small set of supported workload patterns with explicit selection criteria: for example, released ABAP extensions, managed application runtimes, and workloads requiring Kubernetes controls. Provide reusable policy, observability, ownership and cost tagging in the approved templates. Allow evidence-backed exceptions with expiry and an exit plan. Revisit a standard if it demonstrably blocks a material compliance or operating requirement, rather than approving a new runtime for each team.

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q05.2.6 · Destinations and connectivity

**Question:** What is an acceptable failure mode for an offline source?

**Model answer:** Give each operation a business-specific fallback. A reference list can sometimes display a dated snapshot with a freshness warning; confirming a stock commitment may need to stop rather than report success. If you accept an asynchronous request, distinguish received from completed, bound retries and tell the operator how to reconcile. Specify acceptable age and outage duration, and test that the UI cannot silently make stale data look live.

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q05.3.6 · CAP data ownership

**Question:** How do you preserve invariants across remote writes?

**Model answer:** Identify the source system that owns the invariant, such as preventing a quantity from being committed twice. Enforce that invariant inside its transaction if possible. Across independent services, track a durable request state, reuse an operation key where the remote contract supports it and reconcile unknown outcomes instead of blindly retrying. Define compensation only for actions the business can reverse; reject a distributed design when it cannot establish a required strict guarantee.

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q05.4.6 · Cloud data and deployment

**Question:** What must be reflected in an architecture cost model?

**Model answer:** Model base, peak and recovery scenarios separately. Include app instances, persistence and growth, backups, message or transfer volumes, non-production, and redundancy. Add on-call, upgrade and incident-recovery effort so the comparison reflects the operating model, not just service charges. Separate measured quantities from regional commercial rates. State the sensitivity that would change your recommendation, such as burst traffic requiring sustained rather than short-lived capacity.

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.

### Q05.5.6 · Tenant and service operations

**Question:** How compare platform choices without knowing pricing?

**Model answer:** Build a comparable bill of quantities from a short workload measurement or a bounded estimate: instance-hours, storage, requests, traffic and support time. Apply low/base/high rates as assumptions, not published prices. Include existing commitments, entitlement limits, non-production and exit costs without double-counting. Show the break-even point and explicitly defer the pricing-dependent decision if current contract terms or regional service-plan availability could reverse it.

**Strong answer shows:** Accounts for ownership, trade-offs and next action rather than just naming products.

**Common miss:** Ignores cost of ownership, recovery, or who is empowered to accept the risk.


## Practise or review these modules

- [BTP runtimes compared: ABAP environment, Cloud Foundry and Kyma](../08-BTP/02-btp-runtimes-compared.md) (SAP-BTP-RUNTIMES-001)
- [BTP connectivity: destinations, Cloud Connector and principal propagation](../08-BTP/03-btp-connectivity-destinations-cloud-connector.md) (SAP-BTP-CONNECTIVITY-001)
- [BTP commercial models and cost estimation: CPEA, BTPEA, Pay-As-You-Go, subscription, free tier](../08-BTP/06-btp-commercial-models-and-cost.md) (SAP-BTP-COMMERCIAL-001)
- [Consuming S/4HANA APIs and events from CAP: remote services, SAP Cloud SDK, mocking and hybrid testing](../09-CAP-Fullstack/04-cap-consuming-s4hana-apis.md) (SAP-CAP-REMOTE-S4-001)
- [Building a CAP service with SAP HANA Cloud: HDI, hybrid testing and deployment](../09-CAP-Fullstack/03-cap-service-with-hana-cloud.md) (SAP-CAP-HANA-SERVICE-001)

## Sources

- [Environments (SAP BTP documentation)](https://github.com/SAP-docs/btp-cloud-platform/blob/main/docs/10-concepts/environments-15547f7.md) (SRC-BTP-008)
- [Cloud Foundry Environment (SAP BTP documentation)](https://github.com/SAP-docs/btp-cloud-platform/blob/main/docs/10-concepts/cloud-foundry-environment-9c7092c.md) (SRC-BTP-009)
- [What is SAP BTP Connectivity? (SAP BTP Connectivity documentation)](https://github.com/SAP-docs/btp-connectivity/blob/main/docs/1-connectivity-documentation/what-is-sap-btp-connectivity-e54cc8f.md) (SRC-BTP-016)
- [Connectivity Entities (SAP BTP Connectivity documentation)](https://github.com/SAP-docs/btp-connectivity/blob/main/docs/1-connectivity-documentation/connectivity-entities-e723277.md) (SRC-BTP-017)
- [Commercial Models (SAP BTP documentation)](https://github.com/SAP-docs/btp-cloud-platform/blob/main/docs/10-concepts/commercial-models-263d400.md) (SRC-BTP-003)
- [What Is the Consumption-Based Commercial Model? (SAP BTP documentation)](https://github.com/SAP-docs/btp-cloud-platform/blob/main/docs/10-concepts/what-is-the-consumption-based-commercial-model-7047eb4.md) (SRC-BTP-004)
- [CAP documentation source: Consuming Services (guides/services/consuming-services.md)](https://github.com/cap-js/docs/blob/main/guides/services/consuming-services.md) (SRC-CAP-008)
- [CAP documentation (capire): CAP-Level Service Integration (the 'Calesi' pattern)](https://cap.cloud.sap/docs/guides/integration/calesi) (SRC-CAP-007)
- [CAP documentation (capire): Using SAP HANA Cloud for Production](https://cap.cloud.sap/docs/guides/databases/hana) (SRC-CAP-009)
- [CAP documentation (capire): Deploy to Cloud Foundry](https://cap.cloud.sap/docs/guides/deploy/to-cf) (SRC-CAP-010)
