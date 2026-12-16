---
id: SAP-TMPL-DEPLOYMENT-AND-TRANSPORT-001
title: "Deployment and transport checklists"
domain: TMPL
type: template
difficulty: intermediate
priority: n/a
prerequisites: [SAP-DEVOPS-TRANSPORT-001]
deployment_models: [NOT_APPLICABLE]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: expert_judgment
last_verified: '2026-12-16'
review_frequency: annual
volatility: stable
tags: [template, deployment]
sources: [SRC-DEVOPS-008, SRC-DEVOPS-016]
---

# Deployment and transport checklists

Copy the form that matches the change. Use both for a coordinated release
with a runtime deployment and an SAP transport. Record the exact target,
approvals and recovery ownership for each.

## Deployment checklist

### Blank deployment form

| Field | Entry |
| --- | --- |
| Candidate and target | Immutable artifact or digest, environment, runtime and responsible operator |
| Approvals | Change window, approver, affected service owners and communication |
| Preflight | Dependencies, configuration drift, secret references only, state migration |
| Stop and recover | Threshold, last safe point, approved data recovery and recovery owner |
| Acceptance | Exact deployed revision, role smoke checks, logs/metrics and observation interval |
| Disposition | Proceed / hold / revert / forward-fix; time, evidence and approver |

- [ ] Compare artifact identity with the reviewed candidate.
- [ ] Confirm recovery for state changes before deploying.
- [ ] Check health and one allowed and denied action.
- [ ] Observe for the agreed interval and hand over to operations.

### Filled deployment example: Supplier status app

Illustrative; not deployed. In a fictional Cloud Foundry test space,
candidate R3 needs an approved digest, endpoint connectivity test and role
checks. No schema change is planned. Platform operator stops after two failed
health checks in the synthetic ten-minute window, and restores the last
reviewed package only if compatible with current state. Decision: hold
until digest, tests and recovery evidence are recorded.

## Transport checklist

### Blank transport form

| Field | Entry |
| --- | --- |
| Change scope | Request references, content types, versions and owners |
| Route | Source and target aliases, approved mechanism and permissions |
| Order | Prerequisite requests, import sequence and cross-team coupling |
| Pre-import | Approval, release checks, queue state and reconciliation baseline |
| Post-import | Import status/logs, changed-object checks and behavior verification |
| Stop and recover | Blocking status, approved correction or recovery approach, escalation |
| Acceptance | Owner, approver, time, unresolved issues and evidence links |

- [ ] Check request scope and dependency order before promotion.
- [ ] Verify requests reached the approved target and inspect import logs.
- [ ] Prove expected behavior, including a denied action where relevant.
- [ ] If a prerequisite fails, stop dependent imports and follow the recovery plan.

### Filled transport example: Permission before action

Illustrative; not imported. In a synthetic test route, request BASE precedes
ACTION; these are fictional labels. The release owner confirms BASE import
success before ACTION, then validates one permitted and one denied request
action. On a failed BASE import, hold ACTION. Recovery is a separately
reviewed correction after impact analysis, not an assumed undo operation.
Decision: hold until route and both import/test records exist.

See [transport management](../15-DevOps/01-transport-management.md),
[SAP Cloud Transport Management help](https://help.sap.com/docs/cloud-transport-management/sap-cloud-transport-management/what-is-sap-cloud-transport-management) (SRC-DEVOPS-008)
and [CAP deployment to Cloud Foundry](https://cap.cloud.sap/docs/guides/deploy/to-cf) (SRC-DEVOPS-016).
