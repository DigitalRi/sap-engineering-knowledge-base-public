---
id: SAP-TMPL-UPGRADE-IMPACT-ASSESSMENT-001
title: "Upgrade impact assessment template"
domain: TMPL
type: template
difficulty: intermediate
priority: n/a
prerequisites: [SAP-MIG-CUSTOM-CODE-001]
deployment_models: [NOT_APPLICABLE]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: expert_judgment
last_verified: '2026-12-16'
review_frequency: annual
volatility: stable
tags: [template, upgrade]
sources: [SRC-MIG-002]
---

# Upgrade impact assessment template

Compare a known source with a defined target. Record missing version or
route information as an open prerequisite, never as “no impact.”

## Blank form

| Field | Entry |
| --- | --- |
| Scope and baseline | Product, edition, source/target release and FPS/SPS/patch, usage and dependencies |
| Input evidence | Official release/simplification findings, compatibility checks, ATC variant and dates |
| Affected boundaries | Custom code, CDS/extractors, jobs, Fiori, identities, APIs and downstream consumers |
| Regression and cutover | Representative fixture, recovery checkpoints, stop/go criteria, owner and approver |

| Dependency | Observed evidence | Impact | Mitigation | Test/owner | Status |
| --- | --- | --- | --- | --- | --- |
| Dependency/signature | Source + target evidence or unknown | Business impact | Retain / remediate / retire | Test case and owner | Verified / unknown / blocked |

## Filled example: Outbound catalog upgrade

Illustrative; no upgrade or checks were run. Scope: fictional on-premise
catalog handoff and consuming job. Source release inventory and target
FPS are still pending, so no compatibility verdict can be issued.

| Dependency | Observed evidence | Impact | Mitigation | Test/owner | Status |
| --- | --- | --- | --- | --- | --- |
| Custom export view | Synthetic dependency diagram only; target support unconfirmed | CSV row grain may change if the projection changes | Confirm source/target object and supported projection before changing code | Compare keys, nulls and field types with fixed fixture; data owner | Blocked on target |
| Import job | Fictional downstream transformation assumes positive quantities | Replayed deletes could be out of scope for this feed | Confirm operation semantics with consumer before upgrade | Reconcile at agreed cutoff; integration owner | Not run |
| Access | Role inventory not yet captured | Existing support operator could lose job visibility | Capture least-privilege needs and verify positive/denied controls | Sandbox role tests; access reviewer | Not run |

Decision: hold until the exact target, dependency evidence, upgrade
rehearsal and fallback are reviewed. Do not mark an unexecuted run green.

See [custom code migration](../17-Migration/02-custom-code-migration-process.md)
and [SAP Custom Code Migration Guide](https://help.sap.com/doc/9dcbc5e47ba54a5cbb509afaa49dd5a1/2025.000/en-US/CustomCodeMigration_EndToEnd.pdf) (SRC-MIG-002).
Use the guide for its stated target; choose the matching edition and release for a real assessment.
