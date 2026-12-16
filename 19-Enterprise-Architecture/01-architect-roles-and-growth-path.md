---
id: SAP-EA-ROLE-001
title: "Solution and enterprise architect roles in SAP programmes, and how an ABAP developer grows into them"
domain: EA
type: module
difficulty: advanced
priority: P0
prerequisites:
  - SAP-ARCH-EXTENSIONS-001
  - SAP-CC-LEVELS-001
related_topics:
  - SAP-CAREER-PATHS-001
  - SAP-EA-FRAMEWORKS-001
  - SAP-EA-ADR-001
  - SAP-EA-NFR-001
  - SAP-EA-STAKEHOLDERS-001
  - SAP-PATTERN-CATALOGUE-001
  - SAP-CC-DECISIONS-001
  - SAP-ARCH-LANDSCAPE-001
  - SAP-CERT-ROADMAP-001
deployment_models: [NOT_APPLICABLE]
minimum_release: not applicable
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: semiannual
volatility: moderate
estimated_hours: 10
tags: [enterprise-architecture, solution-architect, technical-lead, clean-core-architect, career, consulting-skills, estimation, feasibility, stakeholder-management]
aliases: [SAP architect role, solution architect, enterprise architect, design authority, developer to architect]
sources: [SRC-EA-001, SRC-EA-010, SRC-EA-012, SRC-EA-013, SRC-CERT-004, SRC-CC-001, SRC-CC-007]
---

# Solution and enterprise architect roles in SAP programmes, and how an ABAP developer grows into them

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced (the content is not hard to read; it is hard to practise) |
| Estimated effort | 10 hours to work through, plus 18-36 months of deliberate practice on real projects |
| Market relevance | High - architect and lead titles were about a third of the December 2026 job sample ([SAP-CAREER-PATHS-001](../20-Career-Market-Research/05-career-paths.md)) |
| Future relevance | High - design, decision and governance work is the least exposed part of SAP technical work to AI automation (expert judgment) |
| Clean Core relevance | Context dependent - the architect is the person who decides and defends the Clean Core level of each extension |
| Products and releases | Product-neutral; examples use S/4HANA 2023/2025 (on-premise, Private Edition), SAP Business AI Platform (formerly SAP BTP), Integration Suite, IBP |
| Deployment models | Not applicable (role knowledge) |

> **Expert judgment:** Role names in SAP programmes are not standardised. One company's
> "solution architect" is another's "technical architect". This module uses the role
> definitions from SAP's Enterprise Architecture Methodology (SRC-EA-001) and the personas of
> the SAP Application Extension Methodology (SRC-EA-010) as anchors, and fills the gaps with
> judgment that is labelled as such.

## 1. Executive summary

An architect in an SAP programme is the person accountable for **decisions that are expensive
to reverse**: which extension style, which integration style, which data path, which
non-functional targets, which risks the business accepts. The code is not the deliverable;
the **decision, its reasons and its consequences** are.

SAP's own Enterprise Architecture Methodology names four architect roles (SRC-EA-001):

- the **enterprise architect**, who owns the holistic view across business, solution and
  technology architecture;
- the **business architect**, focused on business goals, organisation and requirements;
- the **solution architect**, responsible for all architecture domains within the scope of a
  specific solution;
- **IT architects** such as integration and data architects, who focus on solution and
  technology architecture.

For an experienced ABAP developer the realistic route runs through **technical lead** and
**clean core (extensibility) architect** before solution architect, as described in the
career path document. This module explains what each role does in practice, which artifacts
it produces, where it acts in an SAP Activate project, and how to collect evidence for the
next step: written decisions, feasibility assessments, estimates, NFRs, specification
reviews, presentations and mentoring.

The single most useful habit to start this week: **write down every non-trivial technical
decision you make as a short architecture decision record**
([SAP-EA-ADR-001](03-architecture-decision-records.md)).

## 2. Learning objectives

After this module you can:

1. Describe the architect roles in an SAP programme, their scope and the decisions each owns.
2. Place architecture work in the SAP Activate phases and name the artifacts expected in each.
3. Run a technical feasibility assessment and give an estimate with a stated confidence range.
4. Review a functional specification for architectural risk and write a technical
   specification that records design decisions rather than only listing objects.
5. Explain the difference between being the best developer in the room and being the person
   who makes the room decide well.
6. Build a 24-month evidence plan to move from senior developer to clean core architect and
   then solution architect.

## 3. Prerequisites

- Extension architecture and Clean Core levels: [SAP-ARCH-EXTENSIONS-001](../01-SAP-Architecture/03-extension-architecture.md),
  [SAP-CC-LEVELS-001](../03-Clean-Core/01-clean-core-levels.md).
- Landscape overview: [SAP-ARCH-LANDSCAPE-001](../01-SAP-Architecture/04-landscape-overview.md).
- Delivery experience on at least one S/4HANA project (the learner profile has this).

## 4. Conceptual explanation

### 4.1 What "architecture" means in an SAP programme

Architecture is the set of **significant decisions** about structure, technology and
qualities of a system, plus the reasons for them. In SAP programmes those decisions cluster in
five areas:

| Architecture area | Typical decisions | Where the knowledge base covers it |
| --- | --- | --- |
| Business and process | Fit-to-standard vs gap, process variants, organisational design | SAP Activate, SAP Signavio ([SAP-EA-FRAMEWORKS-001](02-sap-architecture-frameworks-and-tools.md)) |
| Application and extension | Key-user vs on-stack vs side-by-side; RAP vs CAP; Clean Core level per extension | [SAP-CC-DECISIONS-001](../03-Clean-Core/03-clean-core-decision-trees.md), [patterns](../31-Architecture-Patterns/02-extension-patterns.md) |
| Integration | API vs event, sync vs async, middleware or direct, error handling | [Integration patterns](../31-Architecture-Patterns/03-integration-and-event-patterns.md) |
| Data | Extraction, CDC, data products, replication vs federation, ownership | [Data patterns](../31-Architecture-Patterns/04-data-and-processing-patterns.md) |
| Technology and operations | Landscape, availability, DR, security, monitoring, cost | [SAP-EA-NFR-001](04-non-functional-requirements.md) |

### 4.2 The roles

The table combines SAP's role descriptions (SRC-EA-001, SRC-EA-010) with practice
observations (expert judgment, marked in the last column).

| Role | Scope | Owns decisions about | Main artifacts | Source |
| --- | --- | --- | --- | --- |
| Technical lead (development lead) | One team or work-stream | Coding standards, ATC gates, review rules, build plan, object design | Development guidelines, technical specifications, estimates, review records | Practice (judgment) |
| Clean core / extensibility architect | All custom code and extensions of one S/4HANA landscape | Extension style per requirement, Clean Core level, wrappers and exemptions, custom-code retirement | Extension strategy, extension catalogue, ADRs, ATC governance set-up, Clean Core KPI reports | Practice (judgment); KPIs per SRC-CC-007 |
| Integration architect | Interfaces of a programme | Integration style, middleware, API and event contracts, error handling, monitoring | Interface catalogue, integration guidelines (often ISA-M based), sequence diagrams | SRC-EA-001 (IT architects), SRC-EA-011 |
| Data architect | Data flows, analytics, master data | Extraction and replication, data products, data ownership, retention | Data flow diagrams, data catalogue, lineage | SRC-EA-001 (IT architects) |
| Solution architect | One solution or business capability end to end (for example "merchandise planning with IBP and S/4HANA") | All architecture domains in that scope: functional fit, extensions, integration, data, NFRs, cost | Solution component diagram, solution process and data flow diagrams, requirements, risk and decision catalogues | SRC-EA-001, SRC-EA-010 |
| Enterprise architect | Whole enterprise landscape, multi-year | Target landscape, principles, standards, portfolio, roadmaps across programmes | Business capability map, architecture principles, roadmaps, application portfolio assessments | SRC-EA-001 |
| Business architect | Business side of the enterprise | Capabilities, value streams, organisation | Capability and value maps, business context diagrams | SRC-EA-001 |

> **SAP official:** SAP's Enterprise Architecture Methodology describes the solution architect
> as responsible for **all architecture domains within a specific solution's scope**, and the
> enterprise architect as owning the **holistic view** across business, solution and technology
> architecture (SRC-EA-001).

> **SAP official:** In the SAP Application Extension Methodology the solution architect takes
> part in all three phases (assess use case, assess technology, define target solution) and
> leads the target solution together with a software architect (SRC-EA-010).

### 4.3 Decision rights: who decides what

Ambiguous decision rights are a common cause of slow architecture. A simple RACI, agreed at
project start, removes most of the friction. The table is an **example** (expert judgment),
not an SAP standard.

| Decision | Developer | Technical lead | Clean core architect | Solution architect | Enterprise architect / board |
| --- | --- | --- | --- | --- | --- |
| Internal object design (classes, CDS layering) | R | A | C | I | - |
| Clean Core level of a new extension | C | R | A | C | I |
| Exemption for a Level C or D object | C | R | R | A | I (or A if a principle is broken) |
| Integration style for a new interface | I | C | C | A | C |
| New platform service (for example a new BTP service) | I | C | C | R | A |
| NFR targets (availability, response time) | I | C | C | R | A (with business owner) |
| Build vs buy for a capability | - | C | C | R | A |

R = responsible, A = accountable, C = consulted, I = informed.

### 4.4 Skills that define the architect (from specification section 4.19)

The specification lists the consulting and architecture skills this domain must cover. They
group into six competencies. Each links to the module that teaches it.

| Competency | Skills in the specification | Module |
| --- | --- | --- |
| Frameworks and methods | SAP Activate, SAP EA Framework, TOGAF, SAP LeanIX, SAP Signavio, SAP Cloud ALM, business capability mapping | [SAP-EA-FRAMEWORKS-001](02-sap-architecture-frameworks-and-tools.md) |
| Architecture domains | Solution, integration, data and application architecture | This module, [pattern catalogue](../31-Architecture-Patterns/01-pattern-catalogue-overview.md) |
| Governance and decisions | Architecture governance, build vs buy, technical feasibility | [SAP-EA-ADR-001](03-architecture-decision-records.md), section 8 below |
| Qualities | NFRs, scalability, reliability, availability, DR, cost optimisation | [SAP-EA-NFR-001](04-non-functional-requirements.md) |
| Delivery craft | Estimation, requirement gathering, functional spec reviews, technical spec writing | Section 8 and 9 below |
| Leadership and communication | Stakeholder management, presentations, technical leadership, mentoring, communicating risk | [SAP-EA-STAKEHOLDERS-001](05-presenting-architecture-to-stakeholders.md) |

## 5. Internal working: where architects act in an SAP Activate project

SAP Activate organises a project in six phases: **Discover, Prepare, Explore, Realize, Deploy,
Run** (SRC-EA-013). Explore runs **fit-to-standard workshops** to validate standard
functionality and identify gaps; Realize is the build phase in one or more waves; Deploy
includes cutover (SRC-EA-012). Task content and accelerators are embedded in SAP Cloud ALM
(SRC-EA-013).

| Phase | Architecture work | Typical architect artifacts | Who leads (judgment) |
| --- | --- | --- | --- |
| Discover | Value case, target landscape options, deployment model (on-premise, Private Edition, Public Edition) | Landscape options, high-level capability map, first principles | Enterprise / solution architect |
| Prepare | Architecture governance set-up, design authority, standards, tooling | Architecture principles, decision log, development guidelines, ATC governance plan | Solution architect, clean core architect |
| Explore | Fit-to-standard, gap classification, extension and integration design per gap | Gap list with extension style and Clean Core level, interface catalogue, NFR catalogue, first ADRs | Solution architect, clean core and integration architects |
| Realize | Design reviews, build governance, spikes, performance tests | Technical specifications, ADRs, ATC reports, test evidence | Technical lead, clean core architect |
| Deploy | Cutover design, performance and DR tests, operational readiness | Cutover plan inputs, runbooks, monitoring set-up | Technical lead, solution architect |
| Run | Continuous improvement, upgrade planning, technical debt reduction | Clean Core KPI trend, exemption review, retirement plan | Clean core architect |

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  D[Discover<br/>options, value] --> P[Prepare<br/>principles, governance]
  P --> E[Explore<br/>fit-to-standard, gaps]
  E --> R[Realize<br/>design reviews, build]
  R --> DP[Deploy<br/>cutover, NFR tests]
  DP --> RN[Run<br/>debt, upgrades]
  E -.decisions.-> LOG[(Decision log<br/>ADRs)]
  R -.decisions.-> LOG
  RN -.reviews.-> LOG
```

**Design authority.** Most large programmes run a design authority or architecture board that
approves significant decisions. Its inputs are short decision papers (ADRs), its outputs are
approved, rejected or conditionally approved decisions with owners and review dates. A
developer who prepares good decision papers is visible to the board long before holding an
architect title (judgment).

## 6. Business use cases

| Situation | Why an architect is needed |
| --- | --- |
| Brownfield move of a Retail and Fashion system to S/4HANA Private Edition | Thousands of custom objects must be classified (keep, rebuild, retire), each with a Clean Core level and an owner |
| New demand planning process with SAP IBP | Data must flow from S/4HANA (articles, variants, stock, purchase orders) on a schedule the planners trust; extraction, timing and error handling are architecture decisions |
| Merger: two ERP systems, one target | Capability map, application portfolio and phased roadmap are needed before any build |
| Vendor proposes a third-party add-on | Build vs buy decision with total cost of ownership and upgrade impact |
| Board asks "how clean is our core?" | Someone must translate ATC findings into a KPI and a funded plan (SRC-CC-007) |

## 7. Technical use cases

- Choosing between an on-stack RAP extension and a side-by-side CAP application for a
  purchasing approval app ([pattern catalogue](../31-Architecture-Patterns/01-pattern-catalogue-overview.md)).
- Deciding whether IBP should receive data through CDS-based CDC extraction or another route
  ([SAP-CDS-CDC-001](../05-CDS/06-cds-extraction-and-cdc.md)).
- Defining the error-handling and monitoring standard for all asynchronous interfaces.
- Setting ATC blocking rules and the exemption process for a landscape
  ([SAP-CC-ATC-001](../03-Clean-Core/02-atc-clean-core-governance.md)).

## 8. Step-by-step: the core crafts and how to practise them

### 8.1 Technical feasibility assessment

A feasibility assessment answers "can this be built, with what risk, at roughly what cost,
under our constraints?" It must be short and must end with a recommendation.

1. **Restate the requirement** in one paragraph and list the acceptance criteria you assume.
2. **List constraints**: deployment model, release, Clean Core policy, licences, deadlines,
   team skills.
3. **Identify options** (at least two, usually three, including "standard or configuration
   only").
4. **Check each option against facts**: released APIs (Cloudification Repository, ADT API
   state), extension points, events, data volumes, NFRs. Mark each fact as verified or
   assumed.
5. **Rate risk** per option: technical, delivery, operational, upgrade.
6. **Estimate** each option roughly (section 8.2).
7. **Recommend** one option, state the conditions under which you would change your mind, and
   list the spikes that would retire the biggest assumption.

Template:

```text
FEASIBILITY ASSESSMENT  <ID>  <date>  <author>
Requirement:      <one paragraph>
Constraints:      <deployment model, release, clean core policy, deadline, skills>
Options:          A <...>  B <...>  C <standard/config only>
Facts checked:    <API X released C1 in 2023 FPS02: verified in ADT> <volume 2M rows/day: assumed>
Risks per option: A <...>  B <...>  C <...>
Estimate:         A <O/M/P days>  B <...>  C <...>
Recommendation:   <option> because <reasons>; revisit if <condition>
Spikes:           <2-day spike to prove event payload contains variant keys>
```

### 8.2 Estimation

Use at least two techniques and compare them; a single number from one technique is a guess
with a decimal point.

| Technique | How | Good for | Watch out |
| --- | --- | --- | --- |
| Analogy | Compare with delivered objects of similar size | Early phases | Needs honest historical data |
| Bottom-up (work breakdown) | List objects (CDS, BDEF, classes, tests, roles, transport, docs), estimate each | Realize planning | Forgets integration testing, defects, reviews |
| Three-point (PERT) | Optimistic O, most likely M, pessimistic P; expected E = (O + 4M + P) / 6 | Communicating uncertainty | P must be honestly pessimistic |
| Complexity classes | Classify objects (simple, medium, complex) with agreed effort per class | Large gap lists in Explore | Class definitions must be calibrated per team |

> **Recommended practice:** Always present an estimate as a range with the assumptions that
> drive it, for example "12 to 20 days, assuming the released purchase order API covers the
> fields in the gap list; 25 to 35 days if a wrapper is needed". The three-point formula is a
> widely used project-management convention, not an SAP-specific rule.

Effort items that ABAP estimates commonly miss (judgment, from delivery experience): ABAP Unit
tests and test doubles, authorization objects and roles, ATC remediation, translation,
transport and cutover steps, performance testing with production-like volumes, integration
testing with the other side, documentation and handover, and the review cycle itself.

### 8.3 Reviewing a functional specification

The architect reads a functional specification looking for decisions the author made
without noticing. Checklist:

- Does the gap really exist? Was fit-to-standard done and documented (SRC-EA-012)?
- Is there a **key user** or configuration option that was not considered?
- Volumes and frequencies: how many documents per day, peak hour, growth?
- Timing: real time, near real time, daily? Who suffers if it is late?
- Data ownership: which system is the system of record for each field?
- Error handling: what happens when the other side is down? Who fixes failed messages?
- Authorization: who may see and do what? Any segregation-of-duties conflict?
- Upgrade sensitivity: does the requirement depend on SAP internals (tables, user exits)?
- Non-functional requirements stated with numbers, or only "fast" and "reliable"?
- Retirement: when will this requirement no longer be needed?

### 8.4 Writing a technical specification that records design

A technical specification that only lists objects is a build list. An architect-grade
specification adds:

1. **Context and drivers**: the requirement, the NFRs, constraints.
2. **Options considered** and why the chosen one won (or a link to the ADR).
3. **Clean Core classification** of every object and every dependency
   ([SAP-CC-LEVELS-001](../03-Clean-Core/01-clean-core-levels.md)).
4. **Component and sequence diagrams** (Mermaid in the repository, or the team's tool).
5. **Data model** (CDS layers, keys, associations) and **behaviour** (RAP operations,
   determinations, validations, events).
6. **Error handling, logging, monitoring**: application log objects, retry, alerting.
7. **Security**: authorization objects, CDS access control, technical users.
8. **Test approach**: unit tests with doubles, integration tests, performance tests.
9. **Operations**: jobs, background processing, transport and cutover steps.
10. **Open risks and follow-ups**, each with an owner.

### 8.5 A 24-month growth plan from senior developer

The plan below assumes the learner profile (strong classic S/4HANA development, CDS, CDC,
IBP integration, Retail and Fashion) and about 10 hours of deliberate practice a week next to
project work. Time ranges are judgment.

| Period | Goal | Concrete evidence to produce |
| --- | --- | --- |
| Months 0-3 | Think in decisions | 10 ADRs about your own current work; one feasibility assessment; read SAP's EA methodology lesson (SRC-EA-001) |
| Months 3-6 | Own a design end to end | One extension redesigned to Clean Core Level A (for example an article enrichment app in RAP) with ADR, NFRs and test evidence |
| Months 6-12 | Lead a work-stream | Run code reviews and ATC gates; mentor two developers; present one decision to the design authority |
| Months 12-18 | Clean core architect scope | Custom-code classification for a landscape or a large package; exemption process; Clean Core KPI report (SRC-CC-007) |
| Months 18-24 | Solution architect scope | Solution design across S/4HANA, BTP and IBP for one capability; NFR catalogue; integration and data flow diagrams; business-facing presentation |

> **Recommended practice:** Keep an **architecture portfolio**: anonymised ADRs, diagrams,
> feasibility notes and a short story per decision (situation, options, decision, outcome).
> In interviews for lead and architect roles this beats a list of technologies (judgment).

Certifications can support but do not replace this evidence. The SAP certification aimed at
solution architects on the platform is *SAP Certified - Solution Architect - SAP Business AI
Platform* (SRC-CERT-004); see [SAP-CERT-ROADMAP-001](../21-Certifications/01-certification-roadmap.md)
for the volatile details.

## 9. Worked artifact examples

There is no code in this module. The examples below are artifact snippets; all names are
fictitious.

**Example 1: decision statement for the design authority (Y-statement style)**

```text
In the context of the article enrichment gap (GAP-RF-014, generic articles with variants),
facing the need to let category managers maintain sustainability attributes with approval,
we decided for an on-stack RAP business object in ABAP Cloud (Clean Core Level A)
and neglected a side-by-side CAP application and a classic Z-table with SM30,
to achieve transactional consistency with article master data and low run cost,
accepting that the app shares the S/4HANA upgrade and transport cycle.
```

**Example 2: risk statement for a business audience**

```text
Risk:        Nightly IBP data load may finish after the planners' 06:00 start
             during the season peak (3x volume).
Impact:      Planners work on yesterday's stock for up to 2 hours; replenishment
             proposals for about 5% of articles may be wrong that day.
Likelihood:  Medium (load test at 2x volume took 4h10m against a 5h window).
Mitigation:  Delta extraction instead of full load for stock (in progress, owner: TL);
             alert at 05:00 if load not finished.
Decision needed: Accept the risk until the delta load is live (target: 15 March)?
```

**Example 3: estimate with confidence**

```text
Item: Purchasing approval app (RAP, Fiori elements, 2 approval levels)
O = 15 days, M = 22 days, P = 40 days  ->  E = (15 + 88 + 40) / 6 = 23.8 days
Main driver of P: no released API for the release-strategy check -> wrapper needed (+10-15 days)
Spike proposed: 2 days to check API availability in the target release.
```

## 10. Explanation of the examples

- Example 1 forces the author to name the rejected options and the accepted downside; a
  reviewer can challenge each part separately. The Y-statement format comes from the ADR
  community (SRC-EA-008).
- Example 2 translates a technical fact (load duration) into business impact, likelihood and
  a decision request. Business stakeholders decide on risk; they cannot decide on "bgRFC
  queue throughput".
- Example 3 shows the pessimistic value is dominated by one assumption; the spike converts an
  unknown into a known before the estimate becomes a commitment.

## 11. Diagrams

Role relationships in a typical S/4HANA programme (judgment):

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TB
  EA[Enterprise architect<br/>landscape, principles, roadmap]
  BA[Business architect<br/>capabilities, processes]
  SA[Solution architect<br/>end-to-end solution]
  CCA[Clean core architect<br/>extensions, ATC, debt]
  IA[Integration architect<br/>APIs, events, middleware]
  DA[Data architect<br/>extraction, data products]
  TL[Technical lead<br/>team, standards, build]
  DEV[Developers]
  EA --> SA
  BA --> SA
  SA --> CCA
  SA --> IA
  SA --> DA
  CCA --> TL
  IA --> TL
  TL --> DEV
```

Developer-to-architect transitions and the main shift at each step:

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  A[Senior developer<br/>builds it right] --> B[Technical lead<br/>team builds it right]
  B --> C[Clean core architect<br/>builds the right kind of extension]
  C --> D[Solution architect<br/>builds the right solution]
  D --> E[Enterprise architect<br/>builds the right portfolio]
```

## 12. Best practices

1. **Write decisions down** at the moment you make them; reconstructing them later loses the
   rejected options ([SAP-EA-ADR-001](03-architecture-decision-records.md)).
2. **Separate facts from assumptions** in every assessment; verify released APIs in the target
   system, not in a blog.
3. **Start from standard**: fit-to-standard and key-user extensibility before developer
   extensibility (SRC-EA-012, SRC-CC-001).
4. **Quantify NFRs**; "fast" is not a requirement ([SAP-EA-NFR-001](04-non-functional-requirements.md)).
5. **Keep diagrams at the right level**: a context diagram for executives, a component
   diagram for the design authority, sequence diagrams for developers.
6. **Make governance cheap**: one-page decision papers, a fixed weekly slot, clear decision
   rights.
7. **Stay technical**: review code and ATC results regularly. Architects who stop reading
   code lose credibility with the team within a year (judgment).
8. **Mentor by delegation**: let juniors write the first draft of ADRs and specs, then review.

## 13. Common mistakes

| Mistake | Effect | Better |
| --- | --- | --- |
| Presenting one option | Board cannot judge; looks like advocacy | Always 2-3 options including "do nothing / standard" |
| Estimating as a single number | Number becomes a commitment | Range with assumptions |
| Designing for the happy path | Failed messages pile up in production | Explicit error handling and ownership per interface |
| Classifying Clean Core level only by language version | Hidden Level C/D dependencies | Classify every dependency ([SAP-CC-LEVELS-001](../03-Clean-Core/01-clean-core-levels.md)) |
| Taking over every hard task as the lead | Team does not grow, lead becomes bottleneck | Pair, review, delegate |
| Using vendor slides as evidence | Decisions on marketing claims | Verify in documentation and in the system |

## 14. Anti-patterns

- **Ivory tower architect:** produces principles and diagrams the team never sees. Fix: join
  stand-ups, review code, publish decisions in the repository.
- **Hero developer as architect:** solves every problem personally; decisions live in one
  head. Fix: decision log and delegation.
- **PowerPoint architecture:** diagrams that do not match the system. Fix: diagrams as code
  (Mermaid) next to the code, reviewed with it.
- **Decision by default:** the first developer's choice becomes the architecture because no
  one decided. Fix: a list of "decisions we must make" from Explore onwards.
- **Gold-plated governance:** a 20-page template for every change. Fix: proportionate
  governance; most ADRs fit on one page.

## 15. Performance considerations

Performance is a design property, not a test result. The architect sets measurable targets
(response time, throughput, batch window), chooses patterns that can meet them (code pushdown,
delta instead of full loads, asynchronous processing) and makes sure a production-like volume
test is planned. Details: [SAP-EA-NFR-001](04-non-functional-requirements.md) and
[SAP-HANA-PUSHDOWN-001](../07-HANA-Performance/01-code-pushdown.md).

## 16. Security considerations

The architect owns the **security architecture** of the solution in cooperation with the
security team: identity and authentication flows between S/4HANA, BTP and third parties;
technical users and principal propagation; authorization design (PFCG, CDS access control,
business roles); data protection (personal data in extensions and replicated data); secrets
handling. A frequent architect-level error is to approve a side-by-side extension without
deciding how the user's identity reaches S/4HANA (judgment).

## 17. Testing strategies

Architecture is tested too:

- **Spikes and proofs of concept** retire the largest assumptions early (for example "does
  the released API return variant-level data?").
- **Fitness functions**: automated checks that keep the architecture intact, such as ATC
  clean core checks in blocking mode (see [SAP-CC-ATC-001](../03-Clean-Core/02-atc-clean-core-governance.md))
  or a CI rule that no new object uses an exempted wrapper.
- **NFR tests**: load tests at peak volume, failover and restore tests, security tests.
- **Architecture reviews**: a second architect reviews significant ADRs before the board.

## 18. Debugging and troubleshooting (when the architecture goes wrong)

| Symptom | Likely architectural cause | First step |
| --- | --- | --- |
| Many production incidents on one interface | No idempotency, no retry design, unclear ownership | Map the message flow; add idempotency key and monitoring ([P12](../31-Architecture-Patterns/03-integration-and-event-patterns.md)) |
| Upgrade breaks custom code | Level C/D dependencies not tracked | Changelog check and ATC run before upgrade ([SAP-CC-ATC-001](../03-Clean-Core/02-atc-clean-core-governance.md)) |
| Decisions keep being reopened | No written rationale or unclear decision rights | ADR plus RACI |
| Estimates always overrun | Missing effort items, no ranges | Calibrate with actuals; add the missed items of section 8.2 |

## 19. Alternatives and trade-offs: other high-value paths

Not every strong ABAP developer should become an enterprise architect. Alternatives that
build on the same base (judgment):

| Path | Fit for this learner | Trade-off |
| --- | --- | --- |
| Integration architect (Integration Suite, events, APIs) | Good: IBP integration and CDC experience | Less business-process ownership |
| Data architect (CDS extraction, Datasphere, Business Data Cloud) | Good: CDC and extraction depth | Market moving with data products; keep up with BDC |
| Industry solution architect (Retail and Fashion, supply chain) | Very good: rare combination of variant articles, purchasing and IBP | Narrower market, higher rates in that niche |
| Principal developer / ABAP Cloud expert | Good | Fewer pure senior IC roles in SAP consulting |
| Pre-sales solution architect | Possible | Sales targets; less delivery |

## 20. Real-world enterprise scenarios

**Scenario A: retail brownfield, 6,000 custom objects.** A clean core architect classifies
objects by usage (from usage statistics), Clean Core level and business criticality, then
decides keep, rebuild or retire per group. Most value comes from retiring unused objects
before conversion; the rest gets an owner and a target level.

**Scenario B: IBP integration redesign.** Planners complain about late data. The solution
architect maps the data flow, finds full loads where delta is possible, writes an ADR to move
stock and purchase order extraction to CDS-based delta, defines an NFR "data available by
05:30 on 99 % of working days", and adds monitoring with an alert at 05:00.

**Scenario C: approval app request.** The business asks for a mobile approval app for
purchase requisitions. The technical lead proposes a custom app; the solution architect asks
whether the standard approval apps or a workflow configuration fit, finds that only a
notification gap remains and solves it with an event-driven extension instead of a full app.

## 21. Hands-on exercises

1. Take the last technical decision you made at work and write it as an ADR (anonymise it).
2. Draw the role map (section 11) for your current project with real role holders' titles
   (no names) and mark which decisions have no clear owner.
3. Write a feasibility assessment for "send article master changes to an external PIM in
   near real time".
4. Produce a three-point estimate for a RAP app you know well and compare it with the actual
   effort.
5. Review one functional specification with the checklist in 8.3 and list the questions you
   would send back.

## 22. Exercises with reference solutions

**Exercise 1.** A functional consultant writes: "Create a report that shows open purchase
orders per vendor; it must be fast." What do you ask?

*Reference solution:* Who uses it and how often; data volume (open POs, line items); what
"fast" means in seconds for which selection; is a standard app or analytical query
(for example a released analytical CDS query in a Fiori app) enough; filters and
authorizations (purchasing organisation, plant); export needs; real-time or yesterday's data.
Then propose standard first, analytical CDS query second, custom RAP list report third.

**Exercise 2.** Your estimate for an interface is 10 days; the project manager wants 6. What
do you do?

*Reference solution:* Do not negotiate the number; negotiate scope and risk. Show the work
breakdown and the three-point estimate; offer options: reduce scope (no reprocessing UI in
release 1, use standard monitoring), accept risk (skip volume test, documented), or add a
person for testing. Record the decision.

**Exercise 3.** A developer on your team wants to write directly to an SAP standard table
because "it is faster". How do you handle it?

*Reference solution:* Explain the Clean Core consequence (table write is Level D,
SRC-CC-001), ask for the business need, look for a released API or BO interface, then a
classic API or wrapper; if none exists, escalate as an exemption request with an expiry and
an SAP influence request. Use it as a mentoring moment, not a veto.

## 23. Interview questions and answers

1. **Q: What is the difference between a solution architect and an enterprise architect in
   an SAP context?** A: The solution architect owns all architecture domains within one
   solution's scope; the enterprise architect owns the holistic, multi-solution view:
   capability map, principles, portfolio and roadmaps (SRC-EA-001).
2. **Q: What does a clean core architect actually decide?** A: The extension style and Clean
   Core level of each extension, the wrapper and exemption policy, ATC governance and the
   retirement plan for legacy custom code.
3. **Q: How do you estimate under uncertainty?** A: Two techniques (for example bottom-up and
   three-point), a range with explicit assumptions, and spikes to retire the dominant
   assumption.
4. **Q: Where in SAP Activate does most architecture work happen?** A: In Explore
   (fit-to-standard, gap design, extension and integration decisions) and Prepare
   (principles, governance), with reviews in Realize (SRC-EA-012).
5. **Q: Tell me about a decision you reversed.** A: Use a real story: what you decided, what
   new fact appeared, how the ADR was superseded, what it cost, what you learned.
6. **Q: How do you get developers to follow architecture standards?** A: Make the right way
   the easy way: templates, generators, ATC checks in blocking mode, reviews, and explain the
   reasons; keep exemptions possible but visible.
7. **Q: How do you handle a stakeholder who wants a custom solution where standard fits?**
   A: Show the cost of ownership and upgrade impact, demo the standard, ask which business
   outcome the custom version adds, and escalate as a documented decision if needed.
8. **Q: What makes a good functional specification review?** A: It surfaces hidden decisions:
   volumes, timing, ownership of data, error handling, authorizations, upgrade sensitivity,
   and untested assumptions about standard.
9. **Q: How do you communicate a technical risk to a business owner?** A: In business impact,
   likelihood, mitigation and the decision you need from them, with a date.
10. **Q: What is a design authority and how do you make it effective?** A: A forum that
    approves significant decisions; effective with clear decision rights, one-page decision
    papers, a fixed cadence and a public decision log.
11. **Q: Build vs buy for a store-level replenishment add-on?** A: Compare functional fit,
    total cost over 5 years, upgrade and Clean Core impact, vendor viability, integration
    effort and skills; decide on a documented scoring, not on preference.
12. **Q: How do you stay technical as an architect?** A: Review code and ATC results, build
    spikes, keep a trial system, and read SAP release information each quarter.
13. **Q: How do you mentor a developer towards lead?** A: Delegate design drafts, review them,
    give them a decision to present, and give feedback on reasoning, not only on code.

## 24. Mastery checklist

- [ ] I can name the architect roles in an SAP programme and the decisions each owns.
- [ ] I have written at least 10 ADRs about real decisions.
- [ ] I can run a feasibility assessment that ends in a recommendation.
- [ ] I give estimates as ranges with assumptions, and I track actuals.
- [ ] I review functional specifications for hidden decisions.
- [ ] My technical specifications include options, Clean Core classification, error handling
      and operations.
- [ ] I have presented a decision to a design authority or steering group.
- [ ] I mentor at least one developer.
- [ ] I keep an anonymised architecture portfolio.

## 25. Related topics

- [SAP-CAREER-PATHS-001](../20-Career-Market-Research/05-career-paths.md) - stages, market signals, time ranges.
- [SAP-EA-FRAMEWORKS-001](02-sap-architecture-frameworks-and-tools.md) - SAP and industry frameworks.
- [SAP-EA-ADR-001](03-architecture-decision-records.md) - decision records with an SAP template.
- [SAP-EA-NFR-001](04-non-functional-requirements.md) - NFRs for SAP extensions.
- [SAP-EA-STAKEHOLDERS-001](05-presenting-architecture-to-stakeholders.md) - presenting architecture.
- [SAP-PATTERN-CATALOGUE-001](../31-Architecture-Patterns/01-pattern-catalogue-overview.md) - pattern catalogue.
- [SAP-CC-DECISIONS-001](../03-Clean-Core/03-clean-core-decision-trees.md) - clean core decision trees.
- [SAP-CERT-ROADMAP-001](../21-Certifications/01-certification-roadmap.md) - certifications.

## 26. Official documentation and references

| Source ID | What it supports |
| --- | --- |
| SRC-EA-001 | SAP EA Methodology: roles, artifacts, TOGAF ADM basis |
| SRC-EA-010 | SAP Application Extension Methodology: personas and phases |
| SRC-EA-012, SRC-EA-013 | SAP Activate phases, fit-to-standard, Cloud ALM |
| SRC-CERT-004 | Solution architect certification on SAP Business AI Platform |
| SRC-CC-001 | Clean Core levels |
| SRC-CC-007 | Clean Core KPIs in SAP Cloud ALM |

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: Medium. Role definitions and SAP Activate phases are from SAP Learning and SAP
  product pages; the RACI, growth plan, estimation advice and anti-patterns are expert judgment.
- Verified against: SRC-EA-001, SRC-EA-010, SRC-EA-012, SRC-EA-013, SRC-CERT-004.
- Not verified: whether SAP offers a dedicated certification for the SAP Enterprise
  Architecture Framework (not found in this session); typical team sizes and time ranges.
