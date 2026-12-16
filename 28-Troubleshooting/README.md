---
id: SAP-IDX-TROUBLESHOOTING-001
title: "Troubleshooting"
domain: IDX
type: index
deployment_models: [NOT_APPLICABLE]
clean_core_status: not_applicable
verification_status: expert_judgment
last_verified: 2026-12-15
review_frequency: quarterly
volatility: moderate
tags: [index, troubleshooting]
sources: []
---

# Troubleshooting

Symptom, cause and fix guides for common SAP development problems.

**Scope:** Troubleshooting handbook.

## Start with the symptom

| What you see | First boundary to check | Playbook |
| --- | --- | --- |
| Program terminates, job stops, one user is denied, or a report is slow | ABAP execution context | [ABAP runtime, authorization and jobs](01-abap-runtime-and-jobs.md) |
| Wrong row count, no rows, activation diagnostics or stale delta | Consumed CDS entity or extraction subscriber | [CDS data, access and extraction](02-cds-data-and-extraction.md) |
| Save, draft or action fails | RAP interaction, save or exposure | [RAP behavior, save and concurrency](03-rap-behavior-and-save.md) |
| Missing tile, wrong field or non-working save button | Launchpad intent, browser request or underlying service | [Fiori launchpad, metadata and OData](04-fiori-launchpad-and-odata.md) |
| Deployment, identity or destination error | Runtime, application role or route | [BTP runtime, identity and connectivity](05-btp-runtime-identity-and-connectivity.md) |
| Failed message, duplicate posting or backlog | Sender, middleware, receiver or durable acknowledgment | [Integration delivery, retries and recovery](06-integration-delivery-and-recovery.md) |

## Common incident method

1. Record expected versus observed behavior, the active deployment and exact backend edition/release, the time with timezone, and a sanitized correlation key. Start with read-only logs and one specific failing step.
2. Reproduce in a permitted non-production system with synthetic data; change one variable at a time. Capture a positive case alongside the failing case rather than interpreting a single log line as proof.
3. Use the narrowest approved diagnostic scope: one user, one request or job, short time window. Disable extra tracing afterward. Never collect passwords, tokens, raw personal data or unrelated production payloads into notes.
4. Correct the proven layer without weakening controls. Before retrying any write or resetting any queue, reconcile business state and follow the approved operating process.
5. Verify both the recovery and the design's denial/failure path. A green monitor, successful transport or empty error log does not prove the business outcome.

> **Recommended practice:** Start with the symptom table rather than reading all six playbooks. See [incident preparation](../13-Enhancements-Debugging/06-root-cause-analysis-and-incident-preparation.md) for evidence collection and [release verification](../36-Release-Compatibility/02-cross-edition-evidence-playbook.md) for edition-specific checks.

## Reading order

| # | Document | Status |
| --- | --- | --- |
| 1 | [ABAP runtime, authorization and job troubleshooting](01-abap-runtime-and-jobs.md) | Draft, untested in SAP |
| 2 | [CDS data, access and extraction troubleshooting](02-cds-data-and-extraction.md) | Draft, untested in SAP |
| 3 | [RAP behavior, save and concurrency troubleshooting](03-rap-behavior-and-save.md) | Draft, untested in SAP |
| 4 | [Fiori launchpad, metadata and OData troubleshooting](04-fiori-launchpad-and-odata.md) | Draft, untested in SAP |
| 5 | [BTP runtime, identity and connectivity troubleshooting](05-btp-runtime-identity-and-connectivity.md) | Draft, untested in SAP |
| 6 | [Integration delivery, retries and recovery troubleshooting](06-integration-delivery-and-recovery.md) | Draft, untested in SAP |

## Related folders

See the full map in the [README](../README.md) and the generated [INDEX.md](../INDEX.md).
