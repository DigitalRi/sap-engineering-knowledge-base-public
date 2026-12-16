---
id: SAP-SWE-DOCS-001
title: Technical documentation and architecture decision records for SAP teams
domain: SWE
type: module
difficulty: intermediate
priority: P1
prerequisites: []
related_topics:
  - SAP-SWE-DESIGN-001
  - SAP-SWE-REVIEW-001
  - SAP-SWE-REFACTOR-001
  - SAP-DEVOPS-GIT-001
  - SAP-DEVOPS-BRANCHING-001
  - SAP-ABAP-CLEAN-001
deployment_models:
  - NOT_APPLICABLE
minimum_release: "Not release-bound; ABAP Doc requires ADT"
clean_core_status: not_applicable
verification_status: expert_judgment
last_verified: 2026-12-15
review_frequency: annual
volatility: stable
estimated_hours: 4
tags: [documentation, adr, architecture-decision-record, abap-doc, docs-as-code, arc42, c4-model, knowledge-transfer, runbook]
aliases: [ADR, decision log, docs as code, technical design document]
sources: [SRC-SWE-001, SRC-SWE-002, SRC-SWE-004, SRC-ABAP-006]
---

# Technical documentation and architecture decision records for SAP teams

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 4 hours |
| Market relevance | High - SAP landscapes outlive their teams; documentation quality decides handover cost. |
| Future relevance | High - documentation in Git is also the best context for AI assistants. |
| Clean Core relevance | Indirect - ADRs record why an extension uses a given level (A-D) and when to revisit. |
| Products and releases | Any |
| Deployment models | Not applicable |

## 1. Executive summary

SAP teams traditionally write long functional and technical specification documents that are outdated soon after go-live. A more durable approach separates documentation by **lifetime and audience**:

| Kind | Lifetime | Where | Owner |
| --- | --- | --- | --- |
| API contract and intent of classes/methods | Lives with code | ABAP Doc comments in the source | Developer |
| Architecture decisions (why) | Permanent, append-only | ADRs in Git or wiki | Lead developer / architect |
| Overview (context, building blocks, interfaces) | Updated per release | Short architecture document, diagrams as code | Architect |
| Operations (runbooks, jobs, monitoring, recovery) | Updated per change | Runbook per solution | Dev and operations |
| Functional specification | Project phase | Requirements tool | Functional consultant |

An **architecture decision record** (ADR) is a short document that captures one significant decision, its context and its consequences (SRC-SWE-001, SRC-SWE-002). ADRs answer the question every new team member asks: "Why is it built this way?"

## 2. Learning objectives

1. Choose the right documentation kind for each audience.
2. Write ABAP Doc comments that add value beyond the signature.
3. Write and maintain ADRs for SAP decisions.
4. Keep diagrams as code (Mermaid, PlantUML) next to the source.
5. Produce a handover/knowledge-transfer package.

## 3. Prerequisites

None. Helpful: [SAP-SWE-DESIGN-001](01-design-principles-and-modularisation.md).

## 4. Conceptual explanation

### 4.1 ABAP Doc

ABAP Doc comments (`"!`) directly before a declaration are shown in ADT element info. Use them for public APIs: purpose, parameter meaning and units, exceptions and when they are raised. Do not restate what names already say (Clean ABAP guidance on comments: SRC-ABAP-006).

### 4.2 ADRs

A widely used template (Nygard style, via SRC-SWE-001):

- **Title** - short, numbered (`ADR-007: Use RAP managed BO for store replenishment`)
- **Status** - proposed, accepted, superseded by ADR-n, deprecated
- **Context** - forces, constraints, options considered
- **Decision** - what was decided
- **Consequences** - positive, negative, follow-ups

ADRs are immutable once accepted: a change of mind is a new ADR that supersedes the old one, so the history stays readable.

Typical SAP decisions worth an ADR: extension style (key user, developer, side-by-side), Clean Core level exceptions, RAP managed vs unmanaged, transport vs Git strategy, OData V2 vs V4, use of a non-released API with a wrapper and a review date, integration pattern (API, event, IDoc).

### 4.3 Docs as code

Store ADRs and architecture overviews as Markdown in a Git repository - with abapGit or gCTS repositories the documentation can live next to the code (SRC-SWE-004). Reviews then cover documentation changes together with code changes (see [SAP-SWE-REVIEW-001](03-code-review-and-static-analysis.md)). Where code is not in Git, a dedicated documentation repository or wiki with page history works.

### 4.4 Architecture overview

Keep it short: context diagram (systems and users), building blocks (software components and packages), key interfaces, cross-cutting concepts (authorization, logging, error handling), and a link to the ADR list. Templates such as arc42 and the C4 model are common structuring aids.

> **Unverified:** arc42 and C4 are named here as widely used structures; their current template versions were not checked for this document.

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
    CODE[ABAP source + ABAP Doc] --> ADT[ADT element info]
    ADR[ADRs in Git] --> REVIEW[Reviewed with code changes]
    OVERVIEW[Architecture overview] --> ADR
    RUNBOOK[Runbook] --> OPS[Operations / support]
```

## 6. Business use cases

- Handover from project team to support organisation.
- Audit questions about why a non-released API is used.
- Onboarding of new developers in weeks instead of months.

## 7. Technical use cases

- Recording the decision to wrap a classic BAPI and when to replace it.
- Documenting job chains and restart procedures.

## 8. Step-by-step implementation

1. Create a `docs/adr/` folder in the solution repository (or a wiki space).
2. Add ADR-001 "Record architecture decisions".
3. Write ADRs for current significant decisions (backfill the top five).
4. Add ABAP Doc to all public interfaces of the solution.
5. Write a one-page overview with a context diagram as code.
6. Add a runbook: jobs, monitoring, typical incidents, recovery steps.
7. Make "ADR needed?" a question in the review checklist.

## 9. Code examples

### 9.1 ABAP Doc on a public interface

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA or BTP ABAP environment |
| Target release | ADT with ABAP Doc support |
| ABAP language version | ABAP for Cloud Development or Standard ABAP |
| Deployment model | Any |
| Required objects | Interface `ZIF_STORE_REPLENISHMENT` (synthetic) |
| Required released APIs | None |
| Clean Core | Level A |
| Known limitations | Synthetic API |
| Verification | Illustrative or pseudocode |

```abap
"! <p class="shorttext synchronized">Store replenishment proposal</p>
"! Calculates order proposals for one store. Quantities are in the
"! article's base unit of measure.
INTERFACE zif_store_replenishment PUBLIC.
  "! Proposes order quantities for all listed articles of a store.
  "! @parameter store    | Store (plant) to plan for
  "! @parameter horizon  | Planning horizon in days, 1 to 28
  "! @parameter result   | One line per article with quantity > 0
  "! @raising   zcx_replenishment | Store not found or horizon out of range
  METHODS propose
    IMPORTING store         TYPE werks_d
              horizon       TYPE i DEFAULT 7
    RETURNING VALUE(result) TYPE zif_store_replenishment=>tt_proposal
    RAISING   zcx_replenishment.
  TYPES: BEGIN OF ty_proposal,
           article  TYPE matnr,
           quantity TYPE menge_d,
         END OF ty_proposal,
         tt_proposal TYPE STANDARD TABLE OF ty_proposal WITH EMPTY KEY.
ENDINTERFACE.
```

> **Technical restriction:** In ABAP for Cloud Development, data elements such as `werks_d`, `matnr` and `menge_d` can be used only if released; check their release state in your system or define your own.

### 9.2 ADR (Markdown)

| Attribute | Value |
| --- | --- |
| SAP product | Any |
| Target release | Not applicable |
| ABAP language version | Not applicable |
| Deployment model | Any |
| Required objects | None |
| Required released APIs | None |
| Clean Core | Not applicable |
| Known limitations | Synthetic decision |
| Verification | Illustrative or pseudocode |

```markdown
# ADR-007: Wrap classic stock read for store replenishment

Status: Accepted (2026-11-02). Review by: 2027-06-30.

## Context
The replenishment app runs in ABAP Cloud packages (Level A). It needs
store stock per article. No released API covering our stock categories
was found in the target release. Options: (1) wait for a released API,
(2) read the classic stock function in a Standard ABAP wrapper package
and release the wrapper for cloud development, (3) side-by-side replica.

## Decision
Option 2. The wrapper ZCL_STOCK_READER lives in package ZRETAIL_WRAPPERS,
exposes only the fields we need and is the only place using the classic API.

## Consequences
+ Replenishment logic stays Level A and testable with a double.
- Wrapper is Level B/C and must be checked on each upgrade.
- Follow-up: check each feature pack for a released stock API; replace the
  wrapper and supersede this ADR when available.
```

## 10. Explanation of the code

ABAP Doc in 9.1 documents units, ranges and error conditions - information the signature cannot express. The ADR in 9.2 records options, the chosen trade-off and an explicit review date, which turns a technical debt item into a managed decision (see [SAP-CC-WRAPPER-001](../03-Clean-Core/04-wrapper-pattern.md) for the pattern itself).

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
stateDiagram-v2
    [*] --> Proposed
    Proposed --> Accepted
    Proposed --> Rejected
    Accepted --> Superseded: new ADR
    Accepted --> Deprecated
```

## 12. Best practices

1. One decision per ADR, one to two pages at most.
2. Write the ADR when deciding, not months later.
3. Include options you rejected and why.
4. Put review dates on decisions that depend on SAP roadmap items.
5. Diagrams as code, versioned with the text.
6. Documentation changes go through the same review as code.

## 13. Common mistakes

- 80-page technical specifications nobody updates.
- ABAP Doc that repeats parameter names.
- Decisions recorded only in meeting minutes or chat.
- Screenshots of diagrams without source.

## 14. Anti-patterns

| Anti-pattern | Better |
| --- | --- |
| Editing accepted ADRs to reflect new decisions | New ADR superseding the old |
| Documentation in a separate tool with no link to code | Docs as code in the same repository |

## 15. Performance considerations

Record performance-relevant decisions (for example volume assumptions, chosen access paths) in ADRs so later changes can be checked against them.

## 16. Security considerations

Never put credentials, system passwords or personal data in documentation; describe where secrets are stored, not their values (see [SAP-SEC-SECRETS-001](../16-Security/05-secrets-privacy-and-audit-logging.md)).

## 17. Testing strategies

Executable documentation - well-named unit tests - is the most reliable description of behaviour; link ADRs to the tests that enforce the decision where possible.

## 18. Debugging and troubleshooting

Runbooks should contain the first steps for typical incidents: which application log object, which job, which monitoring app.

## 19. Alternatives and trade-offs

| Option | Trade-off |
| --- | --- |
| ADRs in Git | Reviewed with code; needs Git access |
| ADRs in wiki | Accessible to all; drifts from code |
| Classic specifications | Familiar to SAP projects; poor maintenance |

## 20. Real-world enterprise scenarios

A retail team took over a replenishment solution with no documentation. They backfilled eight ADRs in two weeks by interviewing the former lead; three decisions had review triggers that had already passed, leading to the replacement of two wrappers with released APIs.

## 21. Hands-on exercises

1. Write ADR-001 for your team.
2. Backfill one ADR for a decision in your current landscape.
3. Add ABAP Doc to one public interface and check element info in ADT.

## 22. Exercises with reference solutions

**Exercise.** Your team switches from managed to unmanaged RAP for one BO. What happens to the earlier ADR?

*Solution:* It stays unchanged with status "Superseded by ADR-n"; the new ADR explains why the context changed.

## 23. Interview questions and answers

1. **What is an ADR?** A short record of one significant decision with context, decision and consequences.
2. **Why are ADRs immutable?** To keep the history of reasoning; changes are new ADRs.
3. **What belongs in ABAP Doc?** Purpose, units, ranges, exceptions - what the signature cannot say.
4. **Where should architecture docs live?** Close to code, versioned and reviewed.
5. **What goes in a runbook?** Jobs, monitoring, typical incidents, recovery steps.

## 24. Mastery checklist

- [ ] I have written at least three ADRs.
- [ ] Public APIs in my solution have useful ABAP Doc.
- [ ] Our diagrams are versioned as code.

## 25. Related topics

- [SAP-SWE-DESIGN-001](01-design-principles-and-modularisation.md)
- [SAP-SWE-REVIEW-001](03-code-review-and-static-analysis.md)
- [SAP-SWE-REFACTOR-001](04-refactoring-legacy-abap.md)
- [SAP-DEVOPS-GIT-001](../15-DevOps/02-git-abapgit-and-gcts.md)
- [SAP-DEVOPS-BRANCHING-001](../15-DevOps/03-branching-and-release-management.md)
- [SAP-ABAP-CLEAN-001](../02-Modern-ABAP/05-clean-abap.md)

## 26. Official documentation and references

- SRC-SWE-001 - Architecture decision record collection and templates
- SRC-SWE-002 - Nygard, "Documenting Architecture Decisions" (cited via SRC-SWE-001)
- SRC-SWE-004 - abapGit
- SRC-ABAP-006 - Clean ABAP style guide (comments)

## 27. Verification

| Item | Value |
| --- | --- |
| Last verification date | 2026-12-15 |
| Confidence | Medium - practice guidance is expert judgment; ADR structure cited |
| Verified against | SRC-SWE-001 (read partially), SRC-ABAP-006 |
| Not verified | Original Nygard article (host unreachable); arc42/C4 current versions; ABAP Doc tag syntax beyond the common tags shown. No code was executed. |
