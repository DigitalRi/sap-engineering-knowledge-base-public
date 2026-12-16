---
id: SAP-CASE-BTP-REGION-RECOVERY-DRILL-001
title: "Recovering a BTP service from a regional disruption"
domain: CASE
type: case-study
difficulty: expert
priority: P1
prerequisites: ["SAP-EA-NFR-001","SAP-BTP-RUNTIMES-001","SAP-CAP-HANA-SERVICE-001"]
deployment_models: ["BTP_CLOUD_FOUNDRY"]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: '2026-12-16'
review_frequency: quarterly
volatility: moderate
tags: ["case-study","btp","disaster-recovery","region","rto","rpo","hana-cloud"]
sources: ["SRC-CASE-017","SRC-CASE-018","SRC-CASE-019"]
---

# Recovering a BTP service from a regional disruption

## Context

> **Illustrative case, not a customer account:** A synthetic CAP order-status application runs in Cloud Foundry with a HANA Cloud database and an approved on-premise backend route. The business wants a recovery plan for both an application instance loss and a full regional disruption.

## Invariant and alternatives

Recovery is complete only when an authorized user can complete a real test business transaction with reconciled data. More instances in one region improve resilience to local failures but do not automatically provide a second region or a tested data recovery position.

| Route | Trade-off |
| --- | --- |
| Multi-instance in one region | Addresses some runtime failures cheaply; region outage still needs recovery planning. |
| Active/passive second region where supported | Faster possible service restoration; requires validated service pairing, replication, routing and handoff. |
| Recreate and recover from an approved backup | May be acceptable for slower business requirements; restore and replay can exceed the target. |

## Decision

> **Recommendation:** Ask the business to accept an explicit downtime and data-loss budget, then validate actual Cloud Foundry regions, plans, HANA Cloud data protection, identity and on-premise dependencies. For the synthetic active/passive option, define who can declare failover, stop or fence primary writes, promote the verified secondary state, route users and reconcile before resuming two-way actions. Do not promise a universal RTO/RPO from a vendor feature page.

Inventory deployed app/config versions, platform versus application ownership, authorized destinations, identity and certificates. A successful route or database promotion is one checkpoint, not the recovery verdict.

## Acceptance and failure drill

1. Set a fictitious exercise budget of 90 minutes RTO and no more than 10 minutes RPO. Record both from observed exercise timestamps; these are scenario goals, not SAP commitments.
2. Terminate one application instance and separately simulate a regional dependency outage in an approved test environment. Verify the operator selects the right route instead of failing over on one process restart.
3. Restore/promote only the authorized test target. Verify least-privilege sign-in, one synthetic read, one persisted write and receipt via the approved on-premise route. Reconcile missing/replayed operations from the last durable checkpoint before permitting normal traffic.
4. Rehearse failback with one authorized writer, measure time and data gap, and record unmigrated or region-specific dependencies as blockers.

## When to change the decision

If the product/service plan, identity route, regional residency or operator role cannot meet the stated budget, use a different supported architecture or adjust the business requirement. Do not assume the same steps work for Kyma or ABAP Environment.

## Evidence required before implementation

Obtain current regional pairs and service scope, HANA configuration and recoverability, replication/backup evidence, dependency access, runbook roles, named cutover authority, exercise timings and failback results. No regional failover, actual restore or traffic switch was executed.

## Practise or review these modules

- [Non-functional requirements for SAP extensions: performance, scalability, availability, reliability, security, upgrade stability, operability and cost](../19-Enterprise-Architecture/04-non-functional-requirements.md) (SAP-EA-NFR-001)
- [BTP runtimes compared: ABAP environment, Cloud Foundry and Kyma](../08-BTP/02-btp-runtimes-compared.md) (SAP-BTP-RUNTIMES-001)
- [Building a CAP service with SAP HANA Cloud: HDI, hybrid testing and deployment](../09-CAP-Fullstack/03-cap-service-with-hana-cloud.md) (SAP-CAP-HANA-SERVICE-001)

## Sources

- [SAP BTP Multi-Region: Basic Concepts](https://help.sap.com/docs/btp/sap-btp-multi-region-guide/btp-multi-region-basic-concepts) (SRC-CASE-017)
- [An Example of a Multi-Region CAP Application](https://help.sap.com/docs/btp/sap-btp-multi-region-guide/example-of-multi-region-cap-application) (SRC-CASE-018)
- [SAP HANA Cloud Backup and Recovery](https://help.sap.com/docs/hana-cloud/sap-hana-cloud-administration-guide/backup-and-recovery?q=backup) (SRC-CASE-019)
