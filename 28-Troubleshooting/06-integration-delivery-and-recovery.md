---
id: SAP-TRBL-INTEGRATION-RECOVERY-001
title: "Integration delivery, retries and recovery troubleshooting"
domain: TRBL
type: guide
difficulty: intermediate
priority: P1
prerequisites: ["SAP-INT-PATTERNS-001","SAP-INT-SUITE-001"]
related_topics: []
deployment_models: ["ECC","S4HANA_ON_PREMISE","S4HANA_PRIVATE_CLOUD","S4HANA_PUBLIC_CLOUD","BTP_CLOUD_FOUNDRY"]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-16
review_frequency: quarterly
volatility: moderate
estimated_hours: 1
tags: ["integration","message-processing-log","idempotency","idoc","event-mesh","retry"]
aliases: ["iFlow failure","IDoc status 51","duplicate message"]
sources: ["SRC-TRBL-020","SRC-TRBL-021","SRC-TRBL-022","SRC-TRBL-023","SRC-TRBL-024","SRC-INT-014","SRC-INT-002"]
---

# Integration delivery, retries and recovery troubleshooting

Treat delivery and business posting as separate events. Join sender, middleware and receiver records using a sanitized correlation ID and business key. Capture transport status, final receiver outcome and whether a replay is safe before retrying.

> **Unverified:** These are generic diagnosis playbooks, not incident records. Tool access, feature support, release boundaries and the proposed checks were not tested in an SAP system. Use the documentation for the target release.

## Cloud Integration route fails at a mapping or receiver step

- **Symptom:** A message is failed or retried in Cloud Integration; the receiver has no expected business result.
- **Likely causes:** Schema/mapping regression, environment-specific endpoint mismatch, invalid credentials/trust, transport timeout or business rejection.
- **Diagnose:** In Monitor Message Processing open the matching Message Processing Log (MPL), inspect the first failed processing step, adapter category and response. Compare the deployment version and synthetic payload shape to the contract. Distinguish a receiver response code from a network/TLS error with no response. Escalate trace collection only in an approved test environment with synthetic payloads; do not export payload attachments unredacted.
- **Fix:** Correct the mapping, endpoint or credential/trust configuration with its owner. Retry transient errors only when the receiver's write contract permits it. Stop and reconcile a timeout after submission: lack of a response does not prove lack of an effect.
- **Validate:** Run one valid fixture and one invalid fixture. Confirm the expected receiver document and correlation link for the first, and a useful, non-retriable business error for the second.

## A receiver shows duplicate documents after a retry

- **Symptom:** Multiple downstream documents have the same business key after one apparent send or after a network incident.
- **Likely causes:** Receiver committed before acknowledgment; retry received a different transport ID; deduplication applies only to an integration subprocess, not the business write.
- **Diagnose:** Line up sender attempt IDs, MPL records and receiver audit evidence by stable business key and compare which attempts committed. Check the time window and deduplication scope. Determine who owns retries before enabling another retry policy.
- **Fix:** Introduce receiver-side idempotent create or a durable deduplication boundary keyed to the business operation where supported. A Cloud Integration Idempotent Process Call can deduplicate that subprocess; it does not establish system-wide exactly-once posting. Coordinate any cleanup of existing business duplicates with the data owner.
- **Validate:** Replay the same synthetic operation after a simulated lost acknowledgment, then submit a genuinely different operation. The repeated operation must not create a second business write; the valid distinct operation must still process.

## An inbound IDoc reaches the system but does not post

- **Symptom:** The receiving classic ABAP system reports inbound status 51 for a synthetic test IDoc.
- **Likely causes:** Invalid master data, business validation failure, incorrect partner/process configuration, or an authorization issue at the destination.
- **Diagnose:** In `WE02` on the receiver inspect status messages and business key without sharing raw segments. Correlate sender and receiver IDs, distinguish outbound handoff from inbound posting, and check whether a business record already exists. Use the message-type documentation for the actual receiver release.
- **Fix:** Fix the first business or configuration error with the owning team. Reprocess only through the approved operating procedure; `BD87` is documented for applicable classic cases. Do not blanket reprocess, edit raw IDoc content to silence errors, or re-send without checking prior effects.
- **Validate:** Confirm the expected receiver status and exactly one business posting; verify control totals for any approved batch rerun. Public Cloud monitoring and receiving options differ by communication scenario.

## A queue backlog grows or one event keeps returning

- **Symptom:** Event Mesh queue depth increases and a consumer logs repeated deliveries for the same operation.
- **Likely causes:** Consumer stops acknowledging, permanent data error behaves as transient, processing capacity is insufficient, or a routing subscription sends an unexpected message class.
- **Diagnose:** Inspect the queue and subscription on the correct configured Event Mesh product/plan and confirm the consumer protocol and acknowledgment mode. Correlate the repeated event with business processing. Separate one recurring invalid event from a queue whose arrival rate simply exceeds processing rate.
- **Fix:** Correct routing or consumer validation/capacity. Acknowledge only after the intended durable boundary when required by the design; use a quarantined failure path where supported. Do not purge production queues to restore the dashboard.
- **Validate:** Test a successful delivery, a transient failure and a permanently invalid synthetic event. Measure queue depth and confirm duplicate delivery does not cause duplicate side effects.

See [integration patterns and monitoring](../10-Integration/07-integration-patterns-error-handling-monitoring.md), [IDoc/RFC](../10-Integration/05-idoc-rfc-in-a-clean-core-world.md), and [integration security](../10-Integration/06-integration-security-and-identity.md).

## Sources

- SRC-TRBL-020: [Checking Out the Message Processing Log](https://help.sap.com/docs/cloud-integration/sap-cloud-integration/checking-out-message-processing-log)
- SRC-TRBL-021: [Define Idempotent Process Call](https://help.sap.com/docs/cloud-integration/sap-cloud-integration/define-idempotent-process-call)
- SRC-TRBL-022: [Troubleshooting in PEO-ERP Integration](https://help.sap.com/docs/SAP_S4HANA_ON-PREMISE/9c4986bda35f4840ae438960ffbef64d/a3efc4219e234f38a98ce23064bdbdf9.html)
- SRC-TRBL-023: [Publish and Consume Events](https://help.sap.com/docs/integration-suite/isuite-event-mesh/publish-and-consume-events)
- SRC-TRBL-024: [HTTP Receiver Adapter](https://help.sap.com/docs/integration-suite/sap-integration-suite/http-receiver-adapter?locale=en)
- SRC-INT-014: [SAP Cloud ALM integration monitoring: available monitoring content for SAP S/4HANA and SAP Business Suite](https://support.sap.com/en/alm/sap-cloud-alm/operations/expert-portal/integration-monitoring/calm-s4-onprem.html)
- SRC-INT-002: [Understanding the Event Mesh Capability in SAP Integration Suite (SAP Learning, integration developer course)](https://learning.sap.com/courses/integration-developer/understanding-the-event-mesh-capability-in-sap-integration-suite_a436e2ab-c040-412f-b05a-9f2f7b9d5cf2)
