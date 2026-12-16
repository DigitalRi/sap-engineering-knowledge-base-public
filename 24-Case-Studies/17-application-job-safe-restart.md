---
id: SAP-CASE-APPLICATION-JOB-SAFE-RESTART-001
title: "Restarting an application job after a partial batch"
domain: CASE
type: case-study
difficulty: advanced
priority: P1
prerequisites: ["SAP-TRBL-ABAP-RUNTIME-001","SAP-ENH-DUMPS-LOGS-001","SAP-INT-PATTERNS-001"]
deployment_models: ["BTP_ABAP_ENVIRONMENT","S4HANA_ON_PREMISE","S4HANA_PRIVATE_CLOUD"]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: '2026-12-16'
review_frequency: quarterly
volatility: moderate
tags: ["case-study","application-jobs","restart","batch","logs"]
sources: ["SRC-CASE-012","SRC-CASE-013","SRC-CASE-022","SRC-TRBL-004"]
---

# Restarting an application job after a partial batch

## Context

> **Illustrative case, not a customer account:** A synthetic ABAP Environment application job enriches batches of proposed purchase documents. An operator sees a terminated run and wants to restart as a second scheduled execution approaches. Some business records are already persisted.

## Invariant and alternatives

Resume processing without duplicates, skipped records or a second active writer for the same partition. An application log is useful evidence; only the durable processing and business state determine where to resume.

- **Replay all source rows:** Acceptable only with proven idempotency and bounded work; otherwise replays may overwrite later decisions.
- **Resume from a durable checkpoint with a stable operation key:** Adds bookkeeping but bounds recovery and supports reconciliation.
- **Pause and manually resolve ambiguous records:** Appropriate when the previous effect cannot be confirmed.

## Decision

> **Recommendation:** Use a supported application-job template with explicit partition parameters and agreed time-zone semantics, a durable run/record status, and structured application logs. On restart reconcile persisted business results before retrying. Keep stable operation identity across runs and prevent simultaneous work for the same partition, using an approved concurrency mechanism for the target. Keep retry attempts bounded and surface permanent validation failures for review.

Classical background tooling and application job catalogs/templates are separate approaches. Confirm the job entry, parameters and monitoring app for the actual release rather than assuming a legacy job variant can be carried over unchanged.

## Acceptance and failure drill

- Use a ten-key synthetic partition. Terminate the run after seven durable effects and before the eighth. Compare the run log with the persisted results, then resume and obtain ten reconciled outcomes.
- Simulate an ambiguous acknowledgment after one write. Reconcile by its stable operation key; confirm the result is not posted twice.
- Start two scheduled runs for the same partition in a test environment. Demonstrate that the second does not write while the first owns the partition. Verify a distinct partition follows its own policy.
- Replay a period crossing a clock or calendar boundary and verify selection from the intended business date, not arbitrary wall-clock interpretation.

## When to change the decision

If the dependency cannot report a prior effect by business key or enforce a safe replay, stop automated retry at that boundary and require explicit review of ambiguous records.

## Evidence required before implementation

Check target edition/release, deployment and scheduling authority, approved lock/checkpoint mechanism, execution roles, retry limits, application log retention and reconciliation ownership. No job was scheduled or run in SAP.

## Practise or review these modules

- [ABAP runtime, authorization and job troubleshooting](../28-Troubleshooting/01-abap-runtime-and-jobs.md) (SAP-TRBL-ABAP-RUNTIME-001)
- [Analysing Short Dumps and Logs - ST22, Feed Reader, System and Update Logs, Application Log (BAL and CL_BALI)](../13-Enhancements-Debugging/05-short-dumps-and-application-logs.md) (SAP-ENH-DUMPS-LOGS-001)
- [Integration patterns, retries, idempotency, ordering, consistency, error handling and monitoring with realistic SAP architecture examples](../10-Integration/07-integration-patterns-error-handling-monitoring.md) (SAP-INT-PATTERNS-001)

## Sources

- [Working with Application Job Templates](https://help.sap.com/docs/abap-cloud/abap-development-tools-user-guide/working-with-application-job-templates) (SRC-CASE-012)
- [Creating an Application Job](https://help.sap.com/docs/sap-btp-abap-environment/abap-environment/creating-application-job) (SRC-CASE-013)
- [Application Logs in SAP BTP ABAP environment](https://help.sap.com/docs/sap-btp-abap-environment/abap-environment/application-logs) (SRC-CASE-022)
- [Monitoring ABAP Error Messages](https://help.sap.com/docs/ABAP_PLATFORM_NEW/3364beced9d145a5ad185c89a1e04658/48bb9ef6ea730783e10000000a42189d.html) (SRC-TRBL-004)
