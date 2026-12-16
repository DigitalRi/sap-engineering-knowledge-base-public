---
id: SAP-CASE-BW-DELTA-AND-PI-PO-CUTOVER-001
title: "Moving a PI/PO interface without breaking BW delta continuity"
domain: CASE
type: case-study
difficulty: advanced
priority: P1
prerequisites: ["SAP-CDS-CDC-001","SAP-INT-SUITE-001","SAP-TRBL-INTEGRATION-RECOVERY-001"]
deployment_models: ["BTP_CLOUD_FOUNDRY","ECC","S4HANA_ON_PREMISE","S4HANA_PRIVATE_CLOUD"]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: '2026-12-16'
review_frequency: quarterly
volatility: moderate
tags: ["case-study","bw","odp","pi-po","integration-suite","cutover"]
sources: ["SRC-CASE-005","SRC-CASE-006","SRC-CASE-007","SRC-TRBL-006"]
---

# Moving a PI/PO interface without breaking BW delta continuity

## Context

> **Illustrative case, not a customer account:** An ERP feeds BW via an existing supported operational data provisioning subscription and sends an outbound interface through PI/PO. Both streams report the same orders but have different subscribers, state and owners. A proposed move to Integration Suite leaves the ERP/BW route in place.

## Invariant and alternatives

No committed order crosses either boundary silently or has an unintended duplicate effect. An Integration Suite deployment cannot advance the BW subscriber checkpoint.

- **Cut both routes over and reinitialize everything:** Easier coordination on paper, but makes gaps hard to isolate and may force a larger recovery.
- **Migrate the message interface separately, leaving the BW subscription intact when supported:** Better isolation; retains a temporary old/new operating handoff.
- **Redesign unsupported routes:** Necessary if the supported provider or adapter contract changes; requires an explicit reconciliation plan.

## Decision

> **Recommendation:** Use SAP Migration Assessment to characterize the PI/PO scenario; separately check the Migration Tooling supported patterns and test the target interface contract. Preserve BW provider and subscription state only if the unchanged route is supported. Shadow-copy synthetic messages without allowing two writers to the target business system. Carry separate watermarks for the last confirmed business posting and the last successful BW consumption.

Freeze a boundary key set and a time window, not just clocks. For applicable ODP landscapes, reconcile the subscriber's delta requests against BW loads; capture consumer and provider identifiers separately from middleware message IDs.

## Acceptance and failure drill

1. Load a synthetic baseline with five orders in BW. After the boundary, change one, add one and delete one where the provider/consumer contract preserves deletions.
2. Separately inject a duplicate outbound operation and a lost acknowledgment; reconcile exactly one intended target business effect per key.
3. Pause only the BW consumer for two cycles. Confirm the middleware can deliver while BW lags, then verify the supported backlog recovery and resulting key set.
4. Simulate a missed retention window. Stop and agree on approved bounded reload/reinitialization and reconciliation rather than resetting the queue or guessing from middleware logs.

## When to change the decision

If the provider/subscriber change is unavoidable or the migration pattern omits a contract feature, do not rely on tool classification alone. Schedule a separately owned redesign and business-reconciled cutover.

## Evidence required before implementation

Verify ERP release, provider mode and key/delete semantics, supported BW release and retention, PI/PO pattern/adapter/security features, receiver idempotency, and separate first/last processing checkpoints. No queue, adapter or BW system was tested.

## Practise or review these modules

- [CDS-based extraction, ODP and change data capture (CDC)](../05-CDS/06-cds-extraction-and-cdc.md) (SAP-CDS-CDC-001)
- [SAP Integration Suite capabilities and current naming: Cloud Integration, API Management, Event Mesh, advanced event mesh, Integration Advisor, Edge Integration Cell](../10-Integration/02-sap-integration-suite.md) (SAP-INT-SUITE-001)
- [Integration delivery, retries and recovery troubleshooting](../28-Troubleshooting/06-integration-delivery-and-recovery.md) (SAP-TRBL-INTEGRATION-RECOVERY-001)

## Sources

- [What Is Migration Tooling?](https://help.sap.com/docs/SAP_INTEGRATION_SUITE/9519789d5664487f8b9cd89eba514477/what-is-migration-tooling) (SRC-CASE-005)
- [Migration Assessment: Concepts](https://help.sap.com/docs/integration-suite/sap-integration-suite/concepts) (SRC-CASE-006)
- [Operational Data Provisioning](https://help.sap.com/docs/SAP_S4HANA_CLOUD/a630d57fc5004c6383e7a81efee7a8bb/1e9a569a49a24beb91997530ef115aa8.html) (SRC-CASE-007)
- [Monitoring Delta Queues](https://help.sap.com/docs/ABAP_PLATFORM_NEW/f1afe2b5ff9d4b5d82d2c58051ffefc5/7b5bce89037f4897a69b02ecda028517.html?locale=en-US) (SRC-TRBL-006)
