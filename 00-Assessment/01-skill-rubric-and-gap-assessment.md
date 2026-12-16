---
id: SAP-ASSESS-SKILL-RUBRIC-001
title: Skill rubric and personal gap assessment
domain: ASSESS
type: assessment
difficulty: mixed
priority: P1
deployment_models: [NOT_APPLICABLE]
minimum_release: not_applicable
clean_core_status: not_applicable
verification_status: expert_judgment
last_verified: 2026-12-16
review_frequency: semiannual
volatility: moderate
tags: [skill-assessment, gap, learning, evidence]
aliases: [skills score, personal gap list, competency rubric]
sources: [SRC-ASSESS-001, SRC-ASSESS-002]
---

# Skill rubric and personal gap assessment

Use this to find your next two things to practise. It is a learning rubric,
not a hiring screen, certification equivalent, or claim about salary or demand.
Score yourself for a stated target, for example “RAP on a compatible S/4HANA
test system,” not “all SAP.” Change the target when the work changes.

## Score from evidence, not familiarity

| Level | Label | Minimum evidence |
| --- | --- | --- |
| Blank | Not assessed | No scoring attempt yet. Put it in the assessment queue, not at zero. |
| 0 | New | You assessed the skill and cannot yet explain when you would use it. |
| 1 | Beginner | Explain one suitable use, one poor fit and a known constraint from the docs. |
| 2 | Guided practitioner | Complete a small task with a guide; explain what failed and what you changed. |
| 3 | Independent developer | Deliver a representative task without step-by-step help. Show expected and failure cases and state target limits. |
| 4 | Senior engineer | Diagnose a realistic fault, choose between alternatives, and defend the fix with measurements or negative tests. |
| 5 | Architect | Make and review a cross-system or cross-team decision with ownership, lifecycle, NFRs, trade-offs, reversal criteria, and follow-up evidence. |

Score the highest level you can show today. A module marked complete,
a certification or a polished design is useful evidence but does not on its
own prove reliable execution. If a test system is unavailable, record
`design-only` or `local mock`. For an implementation competency, leave the
target execution check outstanding; a dry-run is not activation evidence.
Existing [interview scoring](../22-Interview-Preparation/11-interview-competency-rubric.md)
is useful as a second opinion, not a substitute for practical work.

## Find your next actions

1. **Pick a role.** Starter examples: developer targets level 3 in ABAP, CDS,
   RAP and testing; legacy modernizer targets level 4 in diagnosis and
   migration, 3 in Clean Core and released APIs; architect targets level 5
   in architecture and level 4 in the platform, integration, security and
   delivery skills relevant to the assignment. Other rows may have no target.
2. **Set role impact.** Use 3 if the skill blocks a core deliverable,
   2 for useful recurring work, 1 for optional growth. Record a dated,
   sanitized evidence pointer and what the evidence actually establishes.
3. **Rank the gaps.** `gap = max(0, target − current)`;
   `priority score = gap × impact`. Assess unscored high-impact rows early;
   leave unspecified targets out. If scores tie, do the skill that unblocks
   more work first. Do not average away a security or data-integrity gap.
4. **Pick one or two gaps.** Tie each to a project or case, an artifact,
   and a review date. Re-score after seeing the evidence, not after
   spending the planned hours. Recheck after a material release change.

| Skill | Current | Target | Impact | Gap × impact | Next useful evidence |
| --- | --- | --- | --- | --- | --- |
| RAP | 2 | 4 | 3 | 6 | Activate the sandbox BO, show a saved instance and an authorization denial. |
| CDS | 3 | 4 | 2 | 2 | Compare the same fixture before/after the performance fix and prove the row grain did not change. |
| BTP | not assessed | 3 | 3 | not scored | Review a synthetic deployment trace and identify which layer failed; then set a score. |

Use the generated tracker's **Skills** sheet or a private copy of the
[learning-progress template](../metadata/learning-progress-template.json)
for dated topic evidence. Keep actual learner scores and private evidence
out of Git. The [curated skill matrix](../metadata/skill-matrix.json) uses
a separate 1–10 editorial ranking for learning priority; its current
entries are judgment and deliberately neutral on unevidenced demand, salary
and automation exposure. Do not treat that score as your competency.

## Evidence prompts across the modules

| Skill | Start here | Produce or review |
| --- | --- | --- |
| SAP landscapes and release boundaries | [SAP-ARCH-DEPLOYMENT-001](../01-SAP-Architecture/01-deployment-models.md) | Identify the deployment and linguistic/API constraints for two target systems; compare a verified release or edition boundary. |
| Modern ABAP and SQL | [SAP-ABAP-SYNTAX-001](../02-Modern-ABAP/01-modern-abap-syntax.md) | Modernize a synthetic report and use tests to preserve key, sort, empty-result and exception semantics. |
| Clean Core decisions and ATC | [SAP-CC-LEVELS-001](../03-Clean-Core/01-clean-core-levels.md) | Inventory five dependencies, classify them with evidence and supply a consequence and exit plan for an exception. |
| ABAP Cloud and released APIs | [SAP-CLOUD-RELEASED-APIS-001](../04-ABAP-Cloud/02-released-apis-and-release-contracts.md) | Check exact object contract, visibility and signature on the chosen target, then record a fallback if no released interface fits. |
| CDS modeling and access | [SAP-CDS-VIEW-ENTITIES-001](../05-CDS/01-cds-view-entities.md) | Verify row grain before and after associations and demonstrate expected results for allowed and denied users. |
| RAP and service lifecycle | [SAP-RAP-MANAGED-001](../06-RAP/02-managed-business-objects.md) | Demonstrate successful save and denied action on a synthetic BO; explain where validation, authorization and save take effect. |
| HANA and ABAP performance | [SAP-HANA-SQL-ANALYSIS-001](../07-HANA-Performance/02-sql-performance-analysis.md) | Capture before/after evidence on the same fixture and show that the performance fix does not change row semantics. |
| BTP platform operations | [SAP-BTP-RUNTIMES-001](../08-BTP/02-btp-runtimes-compared.md) | Choose a runtime and map entitlements, deployment identities, telemetry and what happens when a dependency is unavailable. |
| CAP and Fiori app delivery | [SAP-CAP-OVERVIEW-001](../09-CAP-Fullstack/01-cap-overview.md) | Demonstrate an independently tested CAP service or explain the SAP target checks still needed; test one denied UI/service path. |
| Integration and recovery | [SAP-INT-OVERVIEW-001](../10-Integration/01-integration-landscape-and-decision-guide.md) | Compare API, IDoc and events for the same use case; show duplicate handling, reconciliation and recovery ownership. |
| Data and analytics | [SAP-DATA-BDC-001](../11-Data-Analytics/01-sap-business-data-cloud.md) | Define the read/replicate decision, row grain, freshness ownership and independent reconciliation evidence. |
| IBP, Retail and Fashion | [SAP-RETAIL-ARTICLE-001](../12-IBP-Retail-Fashion/02-article-master-data-model.md) | Use synthetic generic and variant articles; show the lowest valid grain and trace reject, retry and reconciliation. |
| Enhancements and debugging | [SAP-ENH-CATALOGUE-001](../13-Enhancements-Debugging/01-enhancement-techniques-catalogue.md) | Isolate a call path with a defensible trace and compare a released extension mechanism with the existing modification. |
| Testing and software design | [SAP-SWE-TEST-001](../14-Software-Engineering/02-test-strategy-and-test-pyramid.md) | Add a failing test before a correction, separate unit from integration evidence and explain one intentional seam. |
| Transports and release engineering | [SAP-DEVOPS-TRANSPORT-001](../15-DevOps/01-transport-management.md) | Lay out dependency order, approval and reversal; name the evidence needed to authorize the next step. |
| Authorization and secure design | [SAP-SEC-AUTH-001](../16-Security/01-authorization-concept.md) | Write a role and data-scope matrix with positive, denied and cross-scope tests; separate identity from authorization. |
| Legacy migration and modernization | [SAP-MIG-CUSTOM-CODE-001](../17-Migration/02-custom-code-migration-process.md) | Build a retain/remediate/replace/retire inventory and propose a reversible wave with a reconciliation gate. |
| Evidence-based AI engineering | [SAP-AI-MCP-001](../18-AI-Engineering/02-abap-mcp-and-agentic-development.md) | Evaluate an agent against synthetic ABAP tasks, count fabricated identifiers, and demonstrate an appropriate abstention. |
| Solution and enterprise architecture | [SAP-EA-ROLE-001](../19-Enterprise-Architecture/01-architect-roles-and-growth-path.md) | Defend two alternatives with system of record, availability, cost, recovery, accountable owner and revisit triggers. |

Use the [project library](../23-Hands-On-Projects/README.md) to turn
the gap into practice. For an architectural role, have another reader
challenge what would change your recommendation or require a reversal.

## Sources

The prompts draw on SAP's developer and architecture learning journeys.
The rubric, role targets and priority calculation are repository guidance.

- [Building Transactional Apps with the ABAP RESTful Application Programming Model](https://learning.sap.com/courses/building-transactional-apps-with-the-abap-restful-application-programming-model) (SRC-ASSESS-001)
- [Becoming an SAP Enterprise Architect](https://learning.sap.com/learning-journeys/becoming-an-sap-enterprise-architect) (SRC-ASSESS-002)
