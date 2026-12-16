---
id: SAP-TMPL-ENHANCEMENT-ANALYSIS-001
title: Enhancement analysis template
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
tags: [template, enhancement-analysis, badi, extension-point]
sources: [SRC-ENH-004, SRC-ENH-014, SRC-CLOUD-016]
---

# Enhancement analysis template

Find the supported extension point that actually executes at the business
boundary. A matching name, activated implementation or visible UI hook does
not prove it covers background and API channels.

## Copy and fill in

- **Process and target:** [transaction/process, required timing, channels,
  product/edition/FPS, language version, clean-core policy].
- **Candidate evidence:** [standard/configuration first; extension point
  identifier/type, state and release contract or classic classification,
  doc, filter and call timing; record unknowns].
- **Execution map:** [call path per channel, process phase, context/input,
  permitted output, side effects or restrictions, test/instrumentation].
- **Decision and regression:** [chosen option or no verified fit, reject
  reasons, positive/negative channel tests, data/authorization and upgrade
  risk, rollback/disable procedure, owner].

## Worked example: prevent a blank warehouse reason code on save

> **Illustrative:** Fictional enhancement analysis; no SAP BAdI name or
> execution result is asserted.

- **Process and target:** Reject save when a change to an exception status
  lacks a reason. Must cover Fiori and API on S/4HANA Cloud Private Edition;
  exact FPS and language context pending.
- **Candidate evidence:** Verify whether standard field controls enforce a
  save rule in both channels. Search for a released validation hook for the
  actual business object; capture ADT release state, extension contract and
  applicability filters before selection.
- **Execution map:** Observe a scoped authorized sandbox trace for each
  entry point. A UI-only hook fails the API requirement. A late asynchronous
  hook cannot prevent save. Keep the validation read-only except for
  returning its supported error response.
- **Decision and regression:** Hold selection until one supported hook runs
  before save on both paths. Test valid reason, blank reason, unrelated
  status and existing data. Roll back the custom implementation through its
  approved deployment path if unrelated saves are rejected.

See [extension-point discovery and diagnostics](../13-Enhancements-Debugging/02-finding-extension-points-and-troubleshooting.md)
and [key-user vs developer extensibility](../25-Decision-Matrices/11-key-user-vs-developer-extensibility.md).
