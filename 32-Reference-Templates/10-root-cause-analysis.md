---
id: SAP-TMPL-ROOT-CAUSE-ANALYSIS-001
title: Root cause analysis template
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
tags: [template, root-cause-analysis, incident-review, prevention]
sources: [SRC-ENH-013, SRC-ENH-015]
---

# Root cause analysis template

Distinguish what triggered the incident, what allowed it, and why it was
not detected earlier. Evidence is stronger than timing alone.

## Copy and fill in

- **Header:** [incident reference, UTC window, affected versions, owner,
  confidence or investigation status].
- **Impact:** [affected processes/users/data, duration, recoverability and
  verification of residual impact].
- **Timeline:** [events and decisions with timestamp, source, confidence].
- **Hypotheses:** [cause, supporting and disconfirming evidence, controlled
  re-test; explicitly mark unknowns].
- **Mechanism:** [trigger → failure path → control/detection gap; relevant
  scope and limits of proof].
- **Recovery and prevention:** [containment, data reconciliation, corrective
  and preventive actions, owner/due date, recurrence and closure evidence].

## Worked example: duplicate messages after a timeout

> **Illustrative:** Fictional incident and evidence; no real service activity.

- **Header:** RCA-07, 08:00–08:25 UTC in a synthetic exercise. Integration
  lead owns; cause/proof language below describes the exercise only.
- **Impact:** 12 of 120 fixture notifications duplicated; no business object
  updates duplicated. All 120 keys reconciled separately.
- **Timeline:** 08:00 noisy timeout; 08:02 retry inflow rises; 08:15 consumer
  paused; 08:25 fixture reconciliation and operator handback.
- **Hypotheses:** Source duplicate ruled out in fixture by one source event ID
  per case. Same ID reaches the receiver twice only when the response is
  lost after commit. Stable receiver idempotency blocks the second effect.
- **Mechanism:** Response lost after receiver acceptance → sender retries →
  receiver has no persisted operation-level deduplication. Alert reported
  HTTP failures but did not measure duplicated effects.
- **Actions:** Operations holds replay until key reconciliation. Integration
  owner implements atomic receipt marking with the receiver effect before
  release; QA tests duplicate delivery and post-commit timeout. Close when
  reconciliation and repeat tests show one effect per key.

See [root cause and incident preparation](../13-Enhancements-Debugging/06-root-cause-analysis-and-incident-preparation.md)
and [integration delivery and recovery](../28-Troubleshooting/06-integration-delivery-and-recovery.md).
