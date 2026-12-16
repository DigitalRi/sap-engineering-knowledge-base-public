---
id: SAP-PLAN-TWELVE-MONTH-ROADMAP-001
title: Twelve-month SAP engineering roadmap
domain: PLAN
type: plan
difficulty: advanced
priority: P1
prerequisites: [SAP-PLAN-SIX-MONTH-ROADMAP-001]
deployment_models: [ECC, S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD, BTP_ABAP_ENVIRONMENT, BTP_CLOUD_FOUNDRY]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: expert_judgment
last_verified: '2026-12-16'
review_frequency: quarterly
volatility: moderate
tags: [learning-plan, roadmap, architecture, abap, portfolio]
sources: [SRC-EA-001, SRC-CAP-001, SRC-INT-014]
---

# Twelve-month SAP engineering roadmap

**Outcome:** Present an architecture recommendation, evidence from at least
one vertical slice, and a migration and operations plan that a second
engineer can challenge. This sequence develops architecture judgment; it
does not award an architect competency level on elapsed time.

## Months 1–6: Build a credible baseline

Use the [six-month roadmap](03-six-month-roadmap.md) for detailed tasks and
interview practice. The gates below are the minimum handoff into the second
half; an experienced learner can substitute equivalent non-confidential
evidence and start at the first unmet gate.

| Month | Checkpoint | Evidence gate |
| --- | --- | --- |
| 1 | Name target and constraints | Edition/release decision, skill gap, and one alternative ADR. |
| 2 | Specify behavior and access | Synthetic fixture plus explicit outcomes for happy path, empty input and a denied action. |
| 3 | Deliver the smallest useful slice | Reviewable slice or model plus exact sandbox checks still owed. Keep SAP activation separate from runtime. |
| 4 | Diagnose one problem | Sanitary trace summary, controlled A/B measurement, or executable local repro explicitly limited to its layer. |
| 5 | Rehearse one integration failure | One duplicate or interrupted path with an operator decision and recovery criterion. |
| 6 | Make the release reversible | Rollout/rollback rehearsal or tabletop, evidence from one failed-change scenario, updated risk register. |

## Months 7–12: Own a design decision across teams

| Month | Module and applied work | Evidence gate | Interview drill |
| --- | --- | --- | --- |
| 7: Migration and coexistence | Read [custom code migration](../17-Migration/02-custom-code-migration-process.md), compare [SAP R/3 and ECC constraints](../17-Migration/06-sap-r-3-and-ecc-maintenance-and-transition.md) where relevant, and use the [migration portfolio project](../23-Hands-On-Projects/11-clean-core-migration-portfolio.md). | Inventory five fictional dependencies, assign owner/usage/evidence, propose retire/retain/refactor/replace and set a rollback checkpoint. | [Migration/debugging/architecture](../22-Interview-Preparation/09-migration-debugging-and-architecture.md#architect). |
| 8: Data serving and correctness | Use [CDS extraction/CDC](../05-CDS/06-cds-extraction-and-cdc.md), [CDC reconciliation](../23-Hands-On-Projects/07-cdc-extraction-reconciliation.md), and optionally the [retail/IBP case](../24-Case-Studies/07-retail-seasons-and-ibp-feed.md). | State grain and product keys; show reconciliation for create, update, delete, and replay if in scope. Log unsupported/unverified mapping and an alternative delivery method. | [IBP/Retail/analytics](../22-Interview-Preparation/07-ibp-retail-and-analytics.md#expert) or [CDS/HANA/extraction](../22-Interview-Preparation/03-cds-hana-and-extraction.md#architect). |
| 9: Identity and operations | Read [BTP identity/security](../08-BTP/04-btp-identity-and-security.md) and [secrets, privacy and audit logging](../16-Security/05-secrets-privacy-and-audit-logging.md). Model two identities across one integration boundary. | Threat model and a least-privilege test matrix; show a redacted correlation path and a failed identity test or tabletop script. | [Security/DevOps/delivery](../22-Interview-Preparation/08-security-devops-and-delivery.md#architect). |
| 10: Evaluate alternatives | Read [non-functional requirements](../19-Enterprise-Architecture/04-non-functional-requirements.md) and [ADR guidance](../19-Enterprise-Architecture/03-architecture-decision-records.md). Compare two paths via the [split extension capstone](../23-Hands-On-Projects/12-architecture-capstone-for-a-split-extension.md). | Score both paths on the same workload and constraints. Record operating risks, assumptions, decision owner, and the evidence or threshold that would reverse your choice. | [BTP/CAP/platform operations](../22-Interview-Preparation/05-btp-cap-and-platform-operations.md#architect) or [RAP/OData/Fiori](../22-Interview-Preparation/04-rap-odata-and-fiori.md#architect). |
| 11: Validate the hardest assumption | Use the [cross-edition evidence playbook](../36-Release-Compatibility/02-cross-edition-evidence-playbook.md). Optional: compare an agent proposal with primary docs and manual review per [AI governance](../18-AI-Engineering/04-ai-governance-and-security.md). | One focused, repeatable test or tabletop. Record expected, observed, or not run; update the ADR and specify an owner and date for each residual risk. | [AI engineering and engineering judgment](../22-Interview-Preparation/10-ai-engineering-and-engineering-judgment.md#architect). |
| 12: Defend and hand over | Use [presenting architecture](../19-Enterprise-Architecture/05-presenting-architecture-to-stakeholders.md) and the [interview competency rubric](../22-Interview-Preparation/11-interview-competency-rubric.md). | Deliver a short design note, architecture/identity diagram, evidence ledger, runbook, one reversible next step and three unresolved questions. Record a reviewer challenge if possible. | Conduct a timed mock panel: one migration question, one data/identity failure, and one trade-off. Score evidence, not vocabulary. |

## Track choices for the capstone

- **Modern ABAP:** Compare on-stack RAP with side-by-side CAP under the same
  data ownership and latency assumptions. Confirm release, binding, access,
  and save semantics on the chosen target; do not transfer proof between
  editions.
- **Legacy modernization:** Start with the specific SAP R/3 or ECC baseline.
  Contrast a behavior-preserving remediation with phased replacement; include
  cutover dependencies, reconciliation and a timed rollback decision.
- **BTP/platform:** Compare a local CAP proof with a deployment design that
  accounts separately for service entitlement, network path, identity and
  ownership. A local mock does not demonstrate those boundary conditions.

## Weekly budget and quarterly review

| Available | Typical split | Keep this scope |
| --- | --- | --- |
| 5 hours | 1 hour source review, 3 delivery, 1 reflection | One capstone track, one boundary, one defensible fallback. Combine low-priority gates if necessary, not release or authorization evidence. |
| 10 hours | 2 hours source review, 5 delivery, 3 verification/review | One capstone and one competing architecture; include an incident rehearsal. |
| 15 hours | 3 hours source review, 8 delivery, 4 verification/review | Add a second edition or data/identity boundary only if you can obtain comparable evidence. |

At months 3, 6, 9 and 12, re-score using the
[skill rubric](../00-Assessment/01-skill-rubric-and-gap-assessment.md).
Use the tracker for focus and evidence; set the next three gaps and stop
adding new scope until the first gate has a clear verdict.

> **Unverified:** Without a compatible non-production SAP system, show
> documentation checks, local runs and tabletop outcomes separately. Do not
> claim SAP activation, runtime, authorization, production-grade performance
> or deployment from those artifacts.

## Sources

- [SAP Learning: Investigating the SAP Enterprise Architecture Methodology](https://learning.sap.com/courses/sap-enterprise-architecture-framework-foundation-introduction/investigating-the-sap-enterprise-architecture-methodology) (SRC-EA-001).
- [SAP CAP documentation: Getting Started](https://cap.cloud.sap/docs/get-started/) (SRC-CAP-001).
- [SAP Support: integration monitoring content for SAP S/4HANA and SAP Business Suite](https://support.sap.com/en/alm/sap-cloud-alm/operations/expert-portal/integration-monitoring/calm-s4-onprem.html) (SRC-INT-014).
