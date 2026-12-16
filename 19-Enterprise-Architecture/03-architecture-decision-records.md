---
id: SAP-EA-ADR-001
title: "Architecture decision records (ADRs) for SAP programmes, with an SAP-flavoured template and worked examples"
domain: EA
type: module
difficulty: intermediate
priority: P0
prerequisites:
  - SAP-EA-ROLE-001
  - SAP-CC-LEVELS-001
related_topics:
  - SAP-EA-ROLE-001
  - SAP-EA-FRAMEWORKS-001
  - SAP-EA-NFR-001
  - SAP-EA-STAKEHOLDERS-001
  - SAP-PATTERN-CATALOGUE-001
  - SAP-PATTERN-EXTENSION-001
  - SAP-PATTERN-INTEGRATION-001
  - SAP-PATTERN-DATA-001
  - SAP-CC-DECISIONS-001
  - SAP-CC-WRAPPER-001
  - SAP-CC-ATC-001
  - SAP-CDS-CDC-001
deployment_models: [NOT_APPLICABLE]
minimum_release: not applicable
clean_core_status: context_dependent
verification_status: expert_judgment
last_verified: 2026-12-15
review_frequency: annual
volatility: stable
estimated_hours: 6
tags: [adr, architecture-decision-record, decision-log, governance, design-authority, clean-core, template]
aliases: [ADR, architecture decision record, decision log, architecture decision catalog, MADR, Y-statement]
sources: [SRC-EA-001, SRC-EA-008, SRC-EA-009, SRC-CC-001, SRC-CC-002, SRC-CC-024, SRC-CC-025, SRC-RAP-002, SRC-CDS-009, SRC-PATTERN-013]
---

# Architecture decision records (ADRs) for SAP programmes

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 6 hours, then 20-30 minutes per ADR in daily work |
| Market relevance | High for lead and architect roles - "documented decisions" is a recurring interview topic (judgment) |
| Future relevance | High - written decisions are also the context AI coding agents need to stay within the architecture (judgment) |
| Clean Core relevance | High - every Level B, C or D extension and every ATC exemption should trace to a decision |
| Products and releases | Product-neutral |
| Deployment models | Not applicable |

## 1. Executive summary

An **architecture decision record (ADR)** captures **one** architecturally significant
decision together with its rationale; the collection of ADRs is the project's **decision log**
(SRC-EA-008). The format was popularised by Michael Nygard in 2011 with five sections: title,
status, context, decision, consequences (SRC-EA-009, cited via SRC-EA-008). SAP's EA
Methodology has the same idea under the name **Architecture Decision Catalog**, one of its
standard artifacts (SRC-EA-001).

In SAP programmes, ADRs pay off in four situations:

1. **Clean Core.** Each extension that is not Level A, each wrapper and each ATC exemption
   needs a recorded reason, owner and review trigger (SRC-CC-001, SRC-CC-002).
2. **Turnover.** SAP programmes run for years with changing consultants; ADRs stop the same
   debate recurring every six months.
3. **Upgrades and audits.** "Why is this BAdI implementation here and when can it go?" has an
   answer.
4. **AI-assisted development.** An agent that reads the ADRs in the repository can follow the
   decisions instead of inventing its own (judgment).

This module gives an **SAP-flavoured ADR template** (adds Clean Core level, released-API
evidence, deployment model and release, NFR impact, retirement trigger), a lifecycle, a
lightweight governance process and three complete worked examples from the learner's domain.

## 2. Learning objectives

1. Decide whether a decision is architecturally significant and deserves an ADR.
2. Write an ADR with the SAP template, including options, consequences and Clean Core impact.
3. Run an ADR lifecycle (proposed, accepted, superseded, deprecated, rejected) in Git.
4. Link ADRs to ATC exemptions, wrappers, technical specifications and patterns.
5. Review someone else's ADR and find missing options and unstated consequences.

## 3. Prerequisites

[SAP-EA-ROLE-001](01-architect-roles-and-growth-path.md);
[SAP-CC-LEVELS-001](../03-Clean-Core/01-clean-core-levels.md).

## 4. Conceptual explanation

### 4.1 What makes a decision architecturally significant

A decision deserves an ADR if **any** of these is true (judgment, consistent with the notion of
architecturally significant requirements in SRC-EA-008):

- It is **expensive to reverse** (more than a few days of rework, or data migration).
- It affects a **quality attribute**: performance, availability, security, upgrade stability,
  cost.
- It sets a **Clean Core level** other than A, creates a wrapper, or needs an ATC exemption.
- It **crosses a boundary**: another system, team, vendor or licence.
- It sets a **standard** others must follow (naming, error handling, event format).
- Someone will **ask "why?"** in six months.

Not ADR material: class names, internal refactoring, choice of a local helper method.

### 4.2 Anatomy of an ADR

| Section | Purpose | Common failure |
| --- | --- | --- |
| Title | Short, decision-shaped: "Use RAP on-stack for article enrichment" | Topic-shaped: "Article enrichment" |
| Status | Proposed, accepted, rejected, superseded by ADR-x, deprecated | Never updated |
| Context | Forces: requirement, constraints, NFRs, facts with evidence | Missing facts; assumptions presented as facts |
| Options | At least two real options plus "standard / do nothing" | Straw-man alternatives |
| Decision | The choice, stated actively | Hedged wording |
| Consequences | Positive, negative, and follow-up work | Only positives |

### 4.3 SAP-specific additions

The generic format misses things SAP architects always need. The template in section 9 adds:

| Field | Why |
| --- | --- |
| Deployment model and release | A released API in 2025 may not exist in 2023; Public Edition rules differ from on-premise |
| Clean Core level of the chosen option | Governance, KPIs and upgrade risk (SRC-CC-001) |
| Released-API evidence | Name the object, release contract and where it was verified (ADT, Cloudification Repository) |
| ATC exemption / wrapper reference | Traceability from code finding to decision |
| NFR impact | Performance, availability, security, cost |
| Licence or subscription impact | BTP services, Integration Suite messages, Datasphere capacity |
| Retirement trigger | The event that makes the decision obsolete (for example "SAP releases a successor API") |
| Review date | Decisions about non-released dependencies should be reviewed at least with every upgrade |

### 4.4 Lifecycle

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
stateDiagram-v2
  [*] --> Proposed
  Proposed --> Accepted: design authority approves
  Proposed --> Rejected: not approved
  Accepted --> Superseded: newer ADR replaces it
  Accepted --> Deprecated: no longer relevant
  Superseded --> [*]
  Deprecated --> [*]
  Rejected --> [*]
```

> **Recommended practice:** ADRs are **immutable once accepted**, except for status and links.
> To change a decision, write a new ADR that supersedes the old one. This preserves the
> history of why the system looks the way it does (widely used convention, SRC-EA-008).

### 4.5 Where ADRs live

| Option | Pros | Cons | Recommendation (judgment) |
| --- | --- | --- | --- |
| Markdown in the Git repository of the extension (`docs/adr/0007-....md`) | Versioned with the code; visible to developers and AI agents; reviewed in pull requests | ABAP code in classic CTS has no Git repo by default | Default for BTP, CAP and abapGit/gCTS-managed ABAP |
| Central architecture repository (Git) | One decision log for the programme | Further from the code | For cross-system decisions |
| EA tool decision catalogue | Linked to applications and capabilities (SRC-EA-001) | Developers rarely read it | Link from Git, do not duplicate |
| Wiki or document management | Familiar | Drifts, no review | Only if nothing else is allowed |

## 5. Internal working: an ADR process that works in SAP programmes

```mermaid
sequenceDiagram
  participant Dev as Developer / lead
  participant Arch as Clean core or solution architect
  participant DA as Design authority
  participant Repo as Git repository
  Dev->>Arch: Need: requirement + options sketch
  Arch->>Dev: Pair on options, facts to verify
  Dev->>Repo: Pull request with ADR (status Proposed)
  Arch->>Repo: Review comments
  Repo->>DA: Weekly slot: proposed ADRs
  DA->>Repo: Accepted / Rejected / Conditions
  Dev->>Repo: Status update, links to tech spec, ATC exemption
```

Rules that keep it light (judgment):

- One page is the norm; three pages is the limit.
- The person closest to the problem writes the draft; the architect reviews.
- The design authority sees only ADRs with cross-team impact, Clean Core Level C/D, new
  platform services or cost impact; others are accepted by the responsible architect.
- Every ATC exemption request quotes an ADR number; no ADR, no exemption.

## 6. Business use cases

- Audit asks why a modification exists in a financial process: ADR shows the decision, the
  approver and the retirement plan.
- A new system integrator takes over: the decision log is the fastest onboarding document.
- Steering committee wants the cost of technical debt: ADRs with Level C/D and retirement
  triggers are the input list.

## 7. Technical use cases

- Choosing extension style ([extension patterns](../31-Architecture-Patterns/02-extension-patterns.md)).
- Choosing integration style and event payload ([integration patterns](../31-Architecture-Patterns/03-integration-and-event-patterns.md)).
- Choosing data movement ([data patterns](../31-Architecture-Patterns/04-data-and-processing-patterns.md)).
- Setting standards: application log object naming, error handling, background processing.

## 8. Step-by-step: writing an ADR

1. Write the **title as a decision** ("Use X for Y").
2. Write the **context** in five to ten sentences: requirement, constraints, NFRs. Mark every
   fact with its evidence; mark assumptions as assumptions.
3. List **options**, including standard or configuration. For each: description, Clean Core
   level, effort range, main risks.
4. **Evaluate** against explicit criteria (functional fit, Clean Core, NFRs, effort, run cost,
   skills, time).
5. State the **decision** and the main reason in one sentence.
6. List **consequences**: positive, negative, follow-up tasks with owners.
7. Fill the SAP fields: release, released-API evidence, exemptions, retirement trigger, review
   date.
8. Open a pull request; ask one reviewer who disagrees with you.

## 9. The SAP-flavoured ADR template

| Attribute | Value |
| --- | --- |
| SAP product | Any |
| Target release | Any |
| ABAP language version | Not applicable (Markdown template) |
| Deployment model | All |
| Required objects | None |
| Required released APIs | None |
| Clean Core | Not applicable |
| Known limitations | Template; adapt field names to the programme's conventions |
| Verification | Illustrative or pseudocode |

```markdown
# ADR-NNNN: <Use X for Y>

- Status: Proposed | Accepted | Rejected | Superseded by ADR-NNNN | Deprecated
- Date: YYYY-MM-DD
- Deciders: <roles, not names in public repos>
- Consulted: <roles>
- Scope: <system / capability / programme>
- Related: <requirement ID, gap ID, tech spec, pattern P-xx, other ADRs>

## Context
<Requirement in plain words. Business driver. Constraints.>

| Fact | Evidence | Verified? |
| --- | --- | --- |
| <API I_xxx is released C1 for cloud development in 2023 FPS02> | <ADT API state / Cloudification Repository commit> | yes / assumed |
| <Volume: 40,000 articles x 12 variants> | <table count, date> | yes |

### SAP landscape facts
- Deployment model / release: <S/4HANA 2023 FPS02, Private Edition>
- Clean Core policy: <e.g. Level A by default; C needs design authority approval>
- Licences / subscriptions affected: <Integration Suite messages, Datasphere capacity, none>

### Non-functional requirements in scope
<Response time, throughput, availability, data freshness, security, upgrade stability, cost>

## Options
### Option 1: <name>
- Description:
- Clean Core level: <A | B | C | D> (per dependency if mixed)
- Effort: <range, days>
- Pros / Cons:

### Option 2: <name>
...

### Option 0: Standard or configuration only
...

## Evaluation
| Criterion (weight) | Option 1 | Option 2 | Option 0 |
| --- | --- | --- | --- |
| Functional fit (3) | | | |
| Clean Core / upgrade stability (3) | | | |
| NFRs (2) | | | |
| Effort and time (2) | | | |
| Run cost and skills (1) | | | |

## Decision
We will <option> because <main reason>.

## Consequences
- Positive:
- Negative / accepted risks:
- Follow-up tasks (owner, date):

## Clean Core and governance
- Resulting Clean Core level: <...>
- Wrapper / exemption references: <wrapper ZCL_..., ATC exemption ID>
- Retirement trigger: <event that makes this obsolete>
- Review date: <date or "at next upgrade">
```

## 10. Worked examples

All object names are example custom objects; API names must be checked in the target system.

### Example ADR-0007: on-stack RAP for article sustainability attributes

```markdown
# ADR-0007: Use an on-stack RAP business object in ABAP Cloud for article sustainability attributes

- Status: Accepted
- Date: 2026-11-20
- Deciders: Solution architect (merchandising), clean core architect
- Scope: S/4HANA Private Edition 2023, merchandise management
- Related: GAP-RF-014, pattern P01 on-stack RAP extension, ADR-0008 (PIM events)

## Context
Category managers must maintain six sustainability attributes (material origin, recycled
share, certification ID, ...) for generic articles; values are inherited by variants unless
overridden. Changes need four-eyes approval and must reach the external PIM within 15 minutes.
About 40,000 generic articles, 450,000 variants, ~2,000 changes a day, peaks of 10,000 at
season start.

| Fact | Evidence | Verified? |
| --- | --- | --- |
| A released CDS view for article basic data is available for read access | ADT, API state "released, use in cloud development" on the dev system | yes (dev system 2026-11-12) |
| Key user custom fields on the article could hold the attributes but not the approval status flow | Fit-to-standard workshop 2026-10-30 | yes |
| No released API to write article master custom fields from ABAP Cloud | Search in ADT and Cloudification Repository | assumed - spike S-12 |

## Options
1. On-stack RAP BO (ABAP Cloud) with own tables keyed by article, draft and approval action.
   Clean Core Level A. Effort 25-35 days.
2. Side-by-side CAP app on SAP Business AI Platform with own database, reading article data
   through an OData API. Level A. Effort 35-50 days; new runtime to operate.
3. Classic Z table with SM30 and a BAdI on article save. Level B/C depending on the BAdI
   classification. Effort 10-15 days; no approval flow; not cloud-ready.
0. Standard: key user custom fields only. Effort 3 days; no approval, no variant inheritance.

## Evaluation (summary)
Option 1 scores best on functional fit (transactional consistency with article data,
approval with draft), Clean Core (Level A) and run cost (no new runtime). Option 2 adds
operational cost without a business benefit; the team has no CAP operations experience.

## Decision
We will build an on-stack RAP business object in ABAP Cloud (Option 1) because it meets the
approval and inheritance requirements at Level A without a new runtime.

## Consequences
- Positive: Level A; Fiori elements UI; events available for the PIM (ADR-0008).
- Negative: attributes live in custom tables, not in the article master; reports must join.
- Follow-up: spike S-12 (write API), CDS read model for reports (pattern P13), owner TL, 2026-12-05.

## Clean Core and governance
- Resulting level: A.
- Retirement trigger: SAP delivers sustainability attributes on the article in standard.
- Review date: next upgrade.
```

### Example ADR-0011: wrapper for a non-released purchasing function

```markdown
# ADR-0011: Wrap the purchase requisition creation BAPI for use from ABAP Cloud until a released API is adopted

- Status: Superseded by ADR-0019
- Date: 2025-06-02
- Scope: S/4HANA 2022 on-premise, purchasing
- Related: pattern P03 wrapper / anti-corruption layer, SAP tutorial on wrapping BAPI_PR_CREATE

## Context
A RAP-based replenishment proposal app must create purchase requisitions. In the target
release the team could not use a released EML-based API for purchase requisitions in time.
SAP's own tutorial shows wrapping BAPI_PR_CREATE in a class released for cloud development
(SRC-CC-024).

## Options
1. Classic wrapper class (interface + factory) around BAPI_PR_CREATE, released C1 for cloud
   development; RAP app stays ABAP Cloud. Wrapper part: Level B if the BAPI is a classic API,
   otherwise C (SRC-CC-001).
2. Build the whole app in classic ABAP. Whole app Level B/C.
3. Wait for the released API. Delays the business case by one release.

## Decision
We will implement Option 1 because it keeps the application Level A and isolates the
non-released dependency in one object.

## Consequences
- Wrapper registered in the wrapper register; ATC finding exempted with reference ADR-0011.
- Retirement trigger: released purchase requisition BO interface available and tested.
- Superseded 2026-03-10 by ADR-0019 (switch to the released API after upgrade), as in
  SAP's follow-up tutorial (SRC-CC-025).
```

### Example ADR-0015: data path for IBP supply data

```markdown
# ADR-0015: Use CDS-based delta extraction for stock and purchase order data to IBP; evaluate data products for analytics only

- Status: Accepted
- Date: 2026-09-15
- Scope: S/4HANA 2023 on-premise, IBP for supply chain
- Related: SAP-CDS-CDC-001, patterns P14 and P15

## Context
Planners need stock, open purchase orders and in-transit quantities by article variant and
site by 05:30 daily, and hourly during the season peak. Full loads take 4h10m at 2x volume.

| Fact | Evidence | Verified? |
| --- | --- | --- |
| CDS-based extraction supports delta through CDC for suitable views | SAP blog on CDS delta handling (SRC-CDS-009) | yes (documentation) |
| SAP-managed data products are read-only, provider-managed and consumed via Datasphere or Databricks | SAP Learning, Business Data Cloud (SRC-PATTERN-013) | yes (documentation) |
| IBP inbound tooling in use supports the chosen extraction | Integration team confirmation | assumed |

## Options
1. Keep full loads, add hardware. Level A/B unchanged; does not meet hourly need.
2. CDS-based delta extraction (CDC) of custom view entities on released views into the
   existing IBP integration. Level A for the views. Effort 20-30 days.
3. Business Data Cloud data products as the source for IBP. Unclear fit for operational
   planning feeds and timing; requires BDC subscription.

## Decision
Option 2 now; Option 3 re-evaluated for the analytics use case in Q3 2027.

## Consequences
- Delta queue monitoring becomes an operations task; alert at 05:00.
- Custom views must be designed for CDC (key, change detection on joined tables).
```

## 11. Explanation of the examples

- ADR-0007 shows the "standard first" option (Option 0) and an explicit verified/assumed column;
  the spike makes the weakest assumption visible.
- ADR-0011 shows the lifecycle: a sensible wrapper decision with a retirement trigger,
  later superseded, exactly as SAP's wrapper-then-replace tutorials describe (SRC-CC-024,
  SRC-CC-025).
- ADR-0015 shows a decision made now with a planned re-evaluation, which is honest about a
  fast-moving product area.

## 12. Diagrams

How ADRs connect to other artifacts:

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  GAP[Gap / requirement] --> ADR[ADR]
  PAT[Pattern P-xx] --> ADR
  NFR[NFR catalogue] --> ADR
  ADR --> TS[Technical specification]
  ADR --> EX[ATC exemption]
  ADR --> WR[Wrapper register]
  ADR --> KPI[Clean Core KPI report]
  ADR -. superseded by .-> ADR2[Newer ADR]
```

## 13. Best practices

1. Number ADRs sequentially and never reuse numbers.
2. Keep each ADR to **one** decision.
3. Include **"standard / do nothing"** as an option every time.
4. Write **negative consequences**; reviewers trust ADRs that admit costs.
5. Use **evidence links** for SAP facts (ADT API state, SAP Help page, Cloudification
   Repository commit) and mark assumptions.
6. Add a **retirement trigger** to every non-Level-A decision.
7. Put ADRs where developers and AI agents read them: the repository, referenced from
   `AGENTS.md` or equivalent instruction files.
8. Review the decision log before each upgrade.

## 14. Common mistakes

| Mistake | Better |
| --- | --- |
| Writing ADRs after go-live for documentation | Write at decision time; retroactive ADRs lose rejected options |
| ADR as essay | One page; link details |
| No status updates | Status is part of the definition of done for related work |
| Hidden assumption about API release state | Fact table with evidence column |
| Editing accepted ADRs | Supersede with a new ADR |

## 15. Anti-patterns

- **Decision laundering:** writing an ADR to justify a decision already implemented, with
  straw-man options.
- **ADR for everything:** dozens of trivial ADRs bury the important ones.
- **Orphan exemptions:** ATC exemptions without a decision reference; nobody knows when they
  can go.

## 16. Performance and security considerations

ADRs should state the expected performance envelope and the security model for the chosen
option (identity propagation, technical users, authorization checks). A later performance or
security incident can then be traced to a wrong assumption rather than a vague design.
Do not put credentials, system host names or production data in ADRs, particularly in
repositories shared with partners or AI tools.

## 17. Testing strategies

- Each "assumed" fact in an ADR should have a spike or test that converts it to "verified".
- Fitness functions (ATC checks, CI rules) enforce accepted ADRs; reference the ADR number in
  the check's documentation or exemption.

## 18. Troubleshooting the decision process

| Problem | Fix |
| --- | --- |
| Design authority backlog | Delegate low-impact ADRs to responsible architects; time-box reviews |
| Endless debate | Decision owner and deadline in the ADR header; escalate on the deadline |
| Nobody reads ADRs | Link them from technical specs, pull requests and exemption requests; add an index |

## 19. Alternatives and trade-offs

| Format | When |
| --- | --- |
| Nygard ADR (title, status, context, decision, consequences) | Default; minimal (SRC-EA-009) |
| MADR (Markdown ADR with options and pros/cons) | When options must be compared explicitly (SRC-EA-008) |
| Y-statement (one sentence) | Quick decisions, slide summaries (SRC-EA-008) |
| SAP EA Methodology architecture decision catalog | Enterprise level, in an EA tool (SRC-EA-001) |
| SAP template in this module | SAP extension and integration decisions |

## 20. Real-world enterprise scenario

A programme with 15 developers across two partners introduces ADRs in Explore. After nine
months it has 64 ADRs, 11 of them with Level C or D consequences, each linked to an ATC
exemption with a retirement trigger. Before the first upgrade, the clean core architect
filters ADRs by "review at next upgrade", checks the changelog for affected objects
(see [SAP-CC-ATC-001](../03-Clean-Core/02-atc-clean-core-governance.md)) and finds that two
wrappers can be replaced by newly released APIs; two superseding ADRs are written and the
exemptions closed. (Illustrative scenario; numbers are examples.)

## 21. Hands-on exercises

1. Write ADR-0001 for your own repository: "Record architecture decisions in Markdown ADRs".
2. Convert a past decision from your work into an ADR with the SAP template (anonymised).
3. Write a superseding ADR for ADR-0011 after SAP releases a purchase requisition API.
4. Review a colleague's ADR using the checklist in section 13.

## 22. Exercises with reference solutions

**Exercise.** A developer proposes an ADR titled "Purchasing enhancements". What is wrong and
how should it look?

*Reference solution:* It is a topic, not a decision, and probably contains several decisions.
Split it, for example "ADR-0021: Implement released BAdI X for purchase order checks instead
of user exit Y" and "ADR-0022: Use application log object Z_PURCH for all purchasing
extensions".

**Exercise.** The design authority asks you to approve an ATC exemption for a direct `UPDATE`
on an SAP standard table. Which ADR content do you require?

*Reference solution:* Business need; evidence that no released or classic API, BAdI or BO
interface exists (search documented); Level D classification (SRC-CC-001); data consistency
and upgrade risk; compensating controls (tests, monitoring); SAP influence request;
retirement trigger; review date; approver above the normal level.

## 23. Interview questions and answers

1. **Q: What is an ADR?** A: A short record of one architecturally significant decision with
   context, options, decision and consequences; the set forms the decision log (SRC-EA-008).
2. **Q: Why not just put decisions in the technical specification?** A: Specifications change
   and mix many topics; ADRs are immutable, single-decision and searchable, and specs can link
   to them.
3. **Q: What do you add to ADRs in SAP projects?** A: Release and deployment model, Clean Core
   level, released-API evidence, exemption and wrapper references, licence impact, retirement
   trigger, review date.
4. **Q: How do you change an accepted decision?** A: Write a new ADR that supersedes it and
   update the old status.
5. **Q: Who writes ADRs?** A: The person closest to the problem drafts; the architect reviews;
   the design authority approves significant ones.
6. **Q: How do ADRs support clean core governance?** A: Each non-Level-A extension and
   exemption traces to a decision with a retirement trigger, which makes technical debt
   visible and reviewable before upgrades.
7. **Q: What makes an ADR untrustworthy?** A: Straw-man options, no negative consequences,
   assumptions presented as facts, no status maintenance.
8. **Q: Where do you store ADRs for ABAP code in classic CTS?** A: In a programme architecture
   Git repository or with abapGit/gCTS-managed packages; link from transport and spec
   documents.
9. **Q: How do ADRs help with AI coding assistants?** A: Agents that read repository context
   can follow recorded decisions (for example "no direct table writes; use wrapper X"),
   reducing architecture drift in generated code (judgment).
10. **Q: What is a Y-statement?** A: A one-sentence decision format: in the context of, facing,
    we decided for, and neglected, to achieve, accepting that (SRC-EA-008).
11. **Q: How many options should an ADR list?** A: At least two real options plus standard or
    do nothing.

## 24. Mastery checklist

- [ ] I can judge whether a decision needs an ADR.
- [ ] I have written ADRs with the SAP template, including Clean Core and retirement fields.
- [ ] I can run the lifecycle, including superseding.
- [ ] I link ADRs to ATC exemptions, wrappers and specs.
- [ ] I can review an ADR and find missing options and consequences.

## 25. Related topics

[SAP-EA-ROLE-001](01-architect-roles-and-growth-path.md),
[SAP-EA-NFR-001](04-non-functional-requirements.md),
[SAP-EA-STAKEHOLDERS-001](05-presenting-architecture-to-stakeholders.md),
[SAP-PATTERN-CATALOGUE-001](../31-Architecture-Patterns/01-pattern-catalogue-overview.md),
[SAP-CC-DECISIONS-001](../03-Clean-Core/03-clean-core-decision-trees.md),
[SAP-CC-WRAPPER-001](../03-Clean-Core/04-wrapper-pattern.md),
[SAP-CC-ATC-001](../03-Clean-Core/02-atc-clean-core-governance.md),
[SAP-CDS-CDC-001](../05-CDS/06-cds-extraction-and-cdc.md).

## 26. Official documentation and references

| Source ID | Supports |
| --- | --- |
| SRC-EA-008 | ADR definition, decision log, templates (Nygard, Y-statement, MADR) |
| SRC-EA-009 | Nygard's original format (cited via SRC-EA-008) |
| SRC-EA-001 | Architecture decision catalog in SAP's EA Methodology |
| SRC-CC-001, SRC-CC-002 | Clean Core levels; ATC governance and exemptions |
| SRC-CC-024, SRC-CC-025 | Wrapper and replacement tutorials used in ADR-0011 |
| SRC-CDS-009, SRC-PATTERN-013 | Facts used in ADR-0015 |
| SRC-RAP-002 | RAP business events referenced in ADR-0007 |

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for the ADR concept (stable, widely documented); Medium for the SAP-specific
  template (expert judgment).
- Not verified: Nygard's original post was not read directly (cited through adr.github.io).
  Worked examples are illustrative; all API statements in them must be verified in the
  reader's system.
