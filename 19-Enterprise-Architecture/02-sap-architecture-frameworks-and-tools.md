---
id: SAP-EA-FRAMEWORKS-001
title: "SAP architecture frameworks and tools: SAP EA Framework and Methodology, SAP Architecture Center, reference architectures, SAP LeanIX, SAP Signavio, SAP Activate and TOGAF"
domain: EA
type: module
difficulty: intermediate
priority: P1
prerequisites:
  - SAP-EA-ROLE-001
related_topics:
  - SAP-EA-ROLE-001
  - SAP-EA-ADR-001
  - SAP-EA-NFR-001
  - SAP-EA-STAKEHOLDERS-001
  - SAP-PATTERN-CATALOGUE-001
  - SAP-ARCH-LANDSCAPE-001
  - SAP-ARCH-EXTENSIONS-001
  - SAP-RADAR-OVERVIEW-001
deployment_models: [NOT_APPLICABLE]
minimum_release: not applicable
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: semiannual
volatility: moderate
estimated_hours: 6
tags: [enterprise-architecture, sap-ea-framework, togaf, leanix, signavio, sap-activate, cloud-alm, architecture-center, reference-architecture, isa-m, capability-map]
aliases: [SAP EA Framework, SAP EAF, SAP Enterprise Architecture Methodology, SAP Architecture Center, TOGAF in SAP, LeanIX, Signavio]
sources: [SRC-EA-001, SRC-EA-002, SRC-EA-003, SRC-EA-004, SRC-EA-005, SRC-EA-006, SRC-EA-007, SRC-EA-010, SRC-EA-011, SRC-EA-012, SRC-EA-013, SRC-CC-015, SRC-ARCH-010, SRC-PATTERN-004]
---

# SAP architecture frameworks and tools

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 6 hours (plus the free SAP Learning lessons it points to) |
| Market relevance | Medium-High - solution and enterprise architect postings ask for TOGAF, LeanIX or SAP methodology knowledge; developer postings rarely do (judgment from the December 2026 sample in [SAP-CAREER-DEMAND-001](../20-Career-Market-Research/02-skill-demand-analysis.md)) |
| Future relevance | High - SAP is investing in methodology content, reference architectures and the LeanIX/Signavio portfolio (judgment) |
| Clean Core relevance | Indirect - extension and integration methodologies are where Clean Core decisions are made |
| Products and releases | SAP LeanIX, SAP Signavio, SAP Cloud ALM, SAP Architecture Center (state 2026-12-15) |
| Deployment models | Not applicable |

> **Release note:** Product and methodology names in this area change often. In 2026 SAP BTP
> was renamed **SAP Business AI Platform** (SRC-ARCH-010); several SAP Architecture Center
> pages still say "SAP BTP". Names below were checked on 2026-12-15.

## 1. Executive summary

An SAP architect works with three kinds of tools:

1. **Methods** that say how to do architecture work: the **SAP Enterprise Architecture (EA)
   Framework** with its **EA Methodology** (built on TOGAF, BPMN, UML and the APQC process
   classification), the **SAP Application Extension Methodology**, the **SAP Integration
   Solution Advisory Methodology (ISA-M)**, the **SAP Data and Analytics Advisory
   Methodology**, and **SAP Activate** for implementation projects (SRC-EA-001, SRC-EA-010,
   SRC-EA-011, SRC-EA-013).
2. **Reference content**: SAP's **Reference Business Architecture** and **Reference Solution
   Architecture** (SRC-EA-002), and the open, GitHub-based **SAP Architecture Center** with
   reference architectures by technology domain (SRC-EA-003).
3. **Tools** that hold the architecture: **SAP LeanIX** for enterprise architecture management
   (application portfolio, capability mapping, technology risk), **SAP Signavio** for process
   analysis and modelling, and **SAP Cloud ALM** for implementation and operations, including
   Clean Core KPIs (SRC-EA-005, SRC-EA-006, SRC-CC-015).

**TOGAF** (The Open Group Architecture Framework, current edition: the TOGAF Standard, 10th
Edition, SRC-EA-007) is the vendor-neutral standard behind SAP's methodology; SAP's
architecture development cycle follows the TOGAF ADM (SRC-EA-001).

For the learner the priority order is: Application Extension Methodology and SAP Architecture
Center first (directly useful for extension decisions), then the EA Methodology artifacts,
then ISA-M, then TOGAF and LeanIX as preparation for solution and enterprise architect roles.

## 2. Learning objectives

1. Explain the five pillars of the SAP EA Framework and the core concepts of the EA
   Methodology (concepts, artifacts, techniques, domains).
2. Map SAP's architecture development cycle to the TOGAF ADM.
3. Use the SAP Architecture Center and reference solution architectures as starting points
   for a design.
4. Apply the three phases of the SAP Application Extension Methodology to an extension request.
5. Describe what SAP LeanIX, SAP Signavio and SAP Cloud ALM each contribute, without
   overstating product details.
6. Build a simple business capability map and link applications and extensions to it.

## 3. Prerequisites

[SAP-EA-ROLE-001](01-architect-roles-and-growth-path.md) for roles;
[SAP-ARCH-LANDSCAPE-001](../01-SAP-Architecture/04-landscape-overview.md) for the product landscape.

## 4. Conceptual explanation

### 4.1 The SAP Enterprise Architecture Framework

> **SAP official:** The SAP EA Framework has five pillars: **Methodology, Reference
> Architecture Content, Tooling, Practices and Services** (SRC-EA-001).

The **EA Methodology** is one pillar. It is based on industry standards (TOGAF, BPMN, UML and
the APQC Process Classification Framework) and aims at a uniform language across the software
lifecycle (SRC-EA-001). Its building blocks:

| Element | Meaning (paraphrased from SRC-EA-001) | Example |
| --- | --- | --- |
| Concepts | Abstract entities used to build artifacts | Business capability, solution component, data flow, communication channel |
| Artifacts | Work products that capture or communicate architecture: catalogs, diagrams (maps), models, specifications | Business capability map, solution component diagram |
| Techniques | Guidelines and processes for producing work products | Capability-based planning, stakeholder management, architecture road mapping |
| Meta-model | Concepts, attributes and relationships; mainly for tool builders | - |
| Principles | Content fluency, reuse of industry standards, extensibility, mapping to other disciplines | - |

**Domains.** Business architecture and solution architecture are central, each with four
views: capability, process, data and organization. Business architecture is written in
business language and independent of any vendor; solution architecture shows how SAP,
partner or third-party solutions support it. Further domains: strategy and motivation,
technology architecture, opportunities and migration, architecture principles and vision,
and requirements, risks and architecture decisions (SRC-EA-001).

**Artifacts named by SAP** (SRC-EA-001):

| Artifact | Type | Used by (judgment) |
| --- | --- | --- |
| Stakeholder map | Diagram | Solution and enterprise architects |
| Business context diagram | Diagram | All architects |
| Solution value flow diagram | Diagram | Solution architect |
| Solution component diagram | Diagram | Solution architect, clean core architect |
| Business capability map | Map | Enterprise and business architect |
| Solution process flow | Diagram | Solution architect, functional leads |
| Data flow diagram | Diagram | Data and integration architects |
| Product map | Map | Enterprise architect |
| Requirements catalog | Catalog | Solution architect |
| Architecture principles catalog | Catalog | Enterprise architect |
| Risk catalog | Catalog | Solution architect |
| Architecture decision catalog | Catalog | All; maps to ADRs ([SAP-EA-ADR-001](03-architecture-decision-records.md)) |

> **SAP official:** SAP states that enterprise architecture "does not govern other
> architecture disciplines" but collaborates with them (integration, landscape, data) through
> a shared kernel of common concepts (SRC-EA-001).

### 4.2 SAP's architecture development cycle and TOGAF

SAP's cycle follows the **TOGAF Architecture Development Method (ADM)** with requirements
management at the centre (SRC-EA-001):

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  PRE[Preliminary] --> A[A Architecture vision]
  A --> B[B Business architecture]
  B --> C[C Application and data architecture]
  C --> D[D Technology architecture]
  D --> E[E Opportunities and solutions]
  E --> F[F Migration planning]
  F --> G[G Implementation governance]
  G --> H[H Architecture change governance]
  H --> A
  RM((Requirements<br/>management)) --- A
  RM --- C
  RM --- E
  RM --- G
```

The TOGAF Standard, 10th Edition is split into **Fundamental Content** and **Series Guides**
(SRC-EA-007). An SAP architect does not need to apply the whole ADM; the useful parts are the
phase vocabulary, the separation of business, application, data and technology architecture,
and architecture governance.

> **Expert judgment:** For a developer moving towards architect roles, TOGAF certification is
> useful as a signal for enterprise architect roles and in some markets (for example the
> Middle East, government and large corporates), but is rarely decisive for solution or
> technical architect roles in SAP delivery. Learn the vocabulary first; certify when a target
> role asks for it.

### 4.3 Reference architecture content

SAP's reference content covers both business and solution architecture (SRC-EA-002):

| Content | What it gives you |
| --- | --- |
| Reference Business Architecture (RBA) | Solution-agnostic business capability model and business process model |
| High-level Reference Solution Architecture (RSA) | Recommended mapping from business architecture to SAP products for the full business scope |
| Detailed RSA | For selected scope: solution process flows, data flows, integration detail and APIs, validated via integration tests |

APIs used in detailed RSAs are published in the **SAP Business Accelerator Hub** (SRC-EA-002).

### 4.4 SAP Architecture Center

The **SAP Architecture Center** (architecture.learning.sap.com) publishes reference
architectures and guidance grouped into technology domains: AI and machine learning,
application development and automation, data and analytics, integration, and operation and
security. It also has partner architectures (hyperscalers and data platforms), community
content, solution diagram templates and infrastructure-as-code templates. The site is open
source under the Apache-2.0 licence with contributions through GitHub (SRC-EA-003, SRC-EA-004).

> **Recommended practice:** Treat a reference architecture as a **starting point and a
> checklist**, not as an approved design. Check the "last updated" date; some pages carry a
> notice that they are more than a year old and may not reflect the latest products
> (observed on SRC-PATTERN-004).

### 4.5 Methodologies for extension, integration and data

| Methodology | Purpose | Phases or structure | Source |
| --- | --- | --- | --- |
| SAP Application Extension Methodology | Company-specific extension strategy; clean core, cloud readiness | 1 Assess extension use case; 2 Assess extension technology (extension styles, technology-agnostic tasks, building blocks); 3 Define extension target solution (solution diagram) | SRC-EA-010 |
| SAP Integration Solution Advisory Methodology (ISA-M) | Integration strategy and hybrid integration platform | Assess integration strategy; design hybrid integration platform; define integration best practices; enable a practice of empowerment | SRC-EA-011 |
| SAP Data and Analytics Advisory Methodology | Data and analytics architecture | Covered in the same SAP Learning course; details not read in this session | SRC-EA-011 |
| SAP Activate | Implementation projects | Discover, Prepare, Explore, Realize, Deploy, Run; fit-to-standard in Explore | SRC-EA-012, SRC-EA-013 |

The extension methodology distinguishes a **core solution extension domain** (extensions on
S/4HANA itself) and a **side-by-side extension domain** (extensions on the platform), and maps
technology-agnostic extension tasks to technical building blocks (SRC-EA-010). This is the
same decision the [pattern catalogue](../31-Architecture-Patterns/01-pattern-catalogue-overview.md)
supports at a finer level.

### 4.6 Tools: SAP LeanIX, SAP Signavio, SAP Cloud ALM

SAP groups SAP LeanIX, SAP Signavio and WalkMe as **business transformation management**
(SRC-EA-006).

| Tool | What SAP says it does | Why an SAP technical architect cares (judgment) |
| --- | --- | --- |
| SAP LeanIX | Cloud-based enterprise architecture management: application inventory, technical and functional fit assessment, technology lifecycle risk, business capability model with applications mapped to it (SRC-EA-005) | Source for "which applications and interfaces exist, who owns them, which are end of life"; target landscape planning in brownfield moves |
| SAP Signavio | Process analysis: shows how processes run and where inefficiencies are (SRC-EA-006) | Process models and mining evidence that justify or reject a custom extension; fit-to-standard input |
| WalkMe | Digital adoption: where users struggle with technology (SRC-EA-006) | Adoption problems that are sometimes solved without new code |
| SAP Cloud ALM | Implementation and operations platform; holds SAP Activate task content and accelerators (SRC-EA-013); Clean Core adoption support including KPI dashboards (SRC-CC-015) | Clean Core Share and technical debt tracking; project tasks; operations monitoring |

> **Unverified:** Detailed integrations between SAP LeanIX, SAP Signavio and SAP Cloud ALM
> (which objects are synchronised and how) change with releases and were not checked in this
> session. Verify in the current product documentation before designing around them.

### 4.7 Business capability mapping

A **business capability** is what the business does (for example "Manage merchandise
assortment", "Plan demand", "Procure merchandise"), independent of how and by which system.
A capability map is a hierarchy of capabilities; heat-mapping it (business importance,
current fit, investment) is one of the most effective enterprise architecture
communication tools (judgment). SAP's Reference Business Architecture provides a capability
model to start from (SRC-EA-002); SAP LeanIX maps applications to capabilities (SRC-EA-005).

For a technical architect the map's value is to **link every extension and interface to the
capability it serves**. That turns "we have 4,000 Z objects" into "Procure merchandise has 900
custom objects, 40 % Level C or D, and 3 critical interfaces", which management can act on.

## 5. Internal working: how the pieces fit together

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TB
  subgraph Method[Methods]
    EAM[SAP EA Methodology<br/>TOGAF-based]
    AEM[Application Extension<br/>Methodology]
    ISAM[ISA-M]
    ACT[SAP Activate]
  end
  subgraph Content[Reference content]
    RBA[Reference Business<br/>Architecture]
    RSA[Reference Solution<br/>Architecture]
    AC[SAP Architecture Center<br/>reference architectures]
  end
  subgraph Tools[Tools]
    LX[SAP LeanIX<br/>portfolio, capabilities]
    SIG[SAP Signavio<br/>processes]
    CALM[SAP Cloud ALM<br/>project, Clean Core KPIs]
    REPO[Git repository<br/>ADRs, diagrams as code]
  end
  EAM --> RBA
  EAM --> RSA
  AEM --> AC
  ISAM --> AC
  RBA --> LX
  RSA --> SIG
  ACT --> CALM
  AEM --> REPO
```

Typical flow in a programme (judgment): the enterprise architect keeps the capability map and
application portfolio in SAP LeanIX; process owners model and analyse processes in SAP
Signavio; the project runs on SAP Activate in SAP Cloud ALM; solution and clean core
architects make extension and integration decisions with the extension methodology and
ISA-M, starting from SAP Architecture Center reference architectures, and record decisions as
ADRs next to the code.

## 6. Business use cases

- **Brownfield rationalisation:** capability map plus application portfolio shows duplicate
  applications and retirement candidates before an S/4HANA move.
- **Process-driven extension decisions:** process mining evidence that a custom approval step
  is used for 2 % of documents supports retiring it.
- **Integration strategy:** ISA-M produces company integration guidelines (which style for
  which use case), so each project does not reinvent them.

## 7. Technical use cases

- Using the SAP Architecture Center event-driven reference architecture as a checklist for a
  first event-based extension (SRC-PATTERN-004).
- Using the extension methodology's three phases to document why a requirement became a RAP
  on-stack extension rather than a side-by-side app.
- Feeding Clean Core KPIs from ATC into SAP Cloud ALM (see
  [SAP-CC-ATC-001](../03-Clean-Core/02-atc-clean-core-governance.md)).

## 8. Step-by-step: applying the extension methodology to one request

1. **Assess the use case** (SRC-EA-010): system context (S/4HANA Private Edition 2023, IBP,
   PIM), business context and requirement, and the use case as scenes: actions, application
   logic, systems, required data.
2. **Assess the technology**: identify extension styles per layer (presentation, application,
   data), list technology-agnostic tasks (for example "store new attribute", "validate on
   save", "notify external system"), then map tasks to building blocks (custom field, RAP BO,
   business event, CAP service).
3. **Define the target solution**: choose building blocks per task using extensibility guides
   and reference architectures, draw the solution diagram, and record the choices as ADRs.

## 9. Example artifacts

**Capability map extract with extension heat (Markdown table, illustrative data)**

| Level 1 capability | Level 2 capability | Custom objects | Level C/D share | Critical interfaces |
| --- | --- | --- | --- | --- |
| Source and procure | Procure merchandise | 900 | 40 % | 3 |
| Source and procure | Manage supplier collaboration | 120 | 10 % | 2 |
| Plan | Plan demand | 60 | 5 % | 4 (IBP) |
| Merchandise management | Maintain article master (generic and variant) | 450 | 35 % | 2 |

**Solution component diagram (Mermaid, illustrative)**

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  U[Category manager] --> FE[Fiori elements app]
  FE --> RAP[RAP BO Z article enrichment<br/>ABAP Cloud, Level A]
  RAP --> API[Released article API]
  RAP -- business event --> AEM[Advanced event mesh]
  AEM --> PIM[External PIM]
  S4[(S/4HANA article master)] --- API
```

## 10. Explanation

The capability table is how architecture work becomes a management conversation: it locates
technical debt in business terms. The component diagram is the extension methodology's
"target solution" in diagram form; each box should map to an ADR or a pattern.

## 11. Diagrams

See sections 4.2 and 5.

## 12. Best practices

1. Learn the **vocabulary** of the EA methodology and TOGAF; it is the shared language with
   enterprise architects and auditors.
2. Use SAP reference architectures as checklists; record deviations in ADRs.
3. Keep the **decision catalogue** in the same place as the code (Git) or link it from the
   EA tool; never only in slides.
4. Link extensions and interfaces to **capabilities**, not only to transactions or modules.
5. Check names and availability of products before every major document; this area renames
   often (SRC-ARCH-010).

## 13. Common mistakes

| Mistake | Better |
| --- | --- |
| Treating TOGAF as a process to follow step by step | Use it selectively; tailor to the programme |
| Copying a reference architecture as the design | Adapt to NFRs, landscape and licences; document differences |
| Buying an EA tool before having owners and data | Start with a capability map and an application list; then tool |
| Process models that do not match the system | Validate with process mining or system data where available |

## 14. Anti-patterns

- **Framework theatre:** producing every TOGAF artifact for a two-month project.
- **Tool-first architecture:** the EA repository becomes the goal; nobody uses its data.
- **Methodology as authority:** "the methodology says so" replaces reasoning. Methods support
  decisions; they do not make them.

## 15. Performance considerations

Frameworks do not make systems faster; they make sure performance is stated as a requirement
and traced to a decision. See [SAP-EA-NFR-001](04-non-functional-requirements.md).

## 16. Security considerations

EA repositories (LeanIX, Signavio, Cloud ALM, Git) hold sensitive information: system names,
interfaces, vulnerabilities, process weaknesses. Apply access control and avoid storing
credentials or production data in architecture documents.

## 17. Testing strategies

Test architecture content by use: can a new team member find which system owns article
master data and which interfaces carry it, within ten minutes? If not, the content is not
working (judgment).

## 18. Troubleshooting

| Problem | Likely cause | Fix |
| --- | --- | --- |
| EA repository outdated | No owner, no update trigger | Tie updates to change and transport processes |
| Reference architecture product names do not match the current portfolio | Renames | Check SAP Help and SAP Discovery Center; note the date |
| Business ignores capability map | Too detailed or too abstract | Two levels, heat-mapped, linked to money or risk |

## 19. Alternatives and trade-offs

| Need | SAP option | Alternative |
| --- | --- | --- |
| EA framework | SAP EA Framework and Methodology | TOGAF directly, ArchiMate modelling, lightweight C4 plus ADRs |
| EA repository | SAP LeanIX | Other EA tools; a well-kept spreadsheet for small landscapes |
| Process modelling | SAP Signavio | Other BPMN tools |
| Decision log | Architecture decision catalogue (EA tool) | ADRs in Git (recommended for technical decisions) |

## 20. Real-world enterprise scenario

A fashion retailer plans an S/4HANA Private Edition move. The enterprise architect builds a
two-level capability map from SAP's reference business architecture, loads applications and
interfaces into the EA tool and marks 30 end-of-life applications. The solution architect for
"merchandise planning" uses the reference solution architecture for planning with IBP, adapts
it to the customer's variant-article model, and records six ADRs (data path to IBP, event
versus batch for purchase orders, extension style for size curves, and so on). The clean core
architect links every custom object to a capability, which lets the steering committee fund
remediation for the two capabilities with most Level D objects first.

## 21. Hands-on exercises

1. Complete the SAP Learning lesson on the EA Methodology (SRC-EA-001) and list the twelve
   artifacts from memory.
2. Draw a two-level capability map for your current client's supply chain (generic names).
3. Pick one SAP Architecture Center reference architecture in the integration domain and list
   three decisions it leaves open.
4. Apply the three phases of the extension methodology to "add sustainability attributes to
   generic articles and send them to an external PIM".

## 22. Exercises with reference solutions

**Exercise.** Map these work products to TOGAF ADM phases: business capability map,
solution component diagram, migration roadmap, ATC governance rules, NFR catalogue.

*Reference solution:* Capability map: phase B (business architecture). Solution component
diagram: phase C (application and data). Migration roadmap: phase F (migration planning).
ATC governance rules: phase G (implementation governance). NFR catalogue: requirements
management (centre), refined in phases C and D.

**Exercise.** A stakeholder asks whether to buy SAP LeanIX to "fix" clean core. Answer.

*Reference solution:* LeanIX manages the application and capability landscape (SRC-EA-005);
clean core of custom ABAP is measured with ATC and reported in SAP Cloud ALM (SRC-CC-015). An
EA tool helps prioritise by capability and ownership but does not analyse ABAP code. Start
with ATC and a capability mapping; decide on the tool for portfolio reasons.

## 23. Interview questions and answers

1. **Q: What are the pillars of the SAP EA Framework?** A: Methodology, reference architecture
   content, tooling, practices and services (SRC-EA-001).
2. **Q: Which standards is SAP's EA Methodology based on?** A: TOGAF, BPMN, UML and the APQC
   Process Classification Framework (SRC-EA-001).
3. **Q: What is the difference between the high-level and detailed reference solution
   architecture?** A: High-level maps business architecture to SAP products for the full
   scope; detailed adds process flows, data flows, integration and APIs for selected scope
   and is validated via integration tests (SRC-EA-002).
4. **Q: Name the phases of the SAP Application Extension Methodology.** A: Assess extension use
   case, assess extension technology, define extension target solution (SRC-EA-010).
5. **Q: What is ISA-M for?** A: Defining an integration strategy and guidelines for a hybrid
   integration platform (SRC-EA-011).
6. **Q: What is a business capability and why map extensions to it?** A: What the business
   does, independent of system; mapping extensions to capabilities makes technical debt and
   investment decisions understandable for business owners.
7. **Q: What does SAP LeanIX do that ATC does not?** A: Portfolio and capability-level
   architecture management (applications, lifecycles, fit); ATC analyses code.
8. **Q: How do you use the SAP Architecture Center?** A: As a source of reference
   architectures and diagram templates to start and check a design; adapt and record
   deviations; check the date.
9. **Q: Which SAP Activate phase contains fit-to-standard?** A: Explore (SRC-EA-012).
10. **Q: Is TOGAF certification necessary for an SAP solution architect?** A: Not usually;
    knowledge of the vocabulary and governance concepts is; certification helps for
    enterprise architect roles in some markets (judgment).

## 24. Mastery checklist

- [ ] I can explain the EA Framework pillars and Methodology elements.
- [ ] I can map SAP artifacts to TOGAF ADM phases.
- [ ] I have used an SAP Architecture Center reference architecture as a checklist.
- [ ] I can apply the extension methodology's three phases to a requirement.
- [ ] I can explain the roles of SAP LeanIX, SAP Signavio and SAP Cloud ALM in one sentence each.
- [ ] I have drawn a capability map and linked custom code to it.

## 25. Related topics

[SAP-EA-ROLE-001](01-architect-roles-and-growth-path.md),
[SAP-EA-ADR-001](03-architecture-decision-records.md),
[SAP-EA-NFR-001](04-non-functional-requirements.md),
[SAP-PATTERN-CATALOGUE-001](../31-Architecture-Patterns/01-pattern-catalogue-overview.md),
[SAP-ARCH-LANDSCAPE-001](../01-SAP-Architecture/04-landscape-overview.md),
[SAP-RADAR-OVERVIEW-001](../35-Technology-Radar/01-technology-radar.md).

## 26. Official documentation and references

| Source ID | Supports |
| --- | --- |
| SRC-EA-001 | EA Framework pillars, Methodology elements, artifacts, ADM basis, roles |
| SRC-EA-002 | Reference business and solution architecture |
| SRC-EA-003, SRC-EA-004 | SAP Architecture Center |
| SRC-EA-005, SRC-EA-006 | SAP LeanIX, SAP Signavio, WalkMe |
| SRC-EA-007 | TOGAF Standard, 10th Edition structure |
| SRC-EA-010, SRC-EA-011 | Extension methodology, ISA-M |
| SRC-EA-012, SRC-EA-013 | SAP Activate |
| SRC-CC-015 | SAP Cloud ALM for clean core |
| SRC-PATTERN-004 | Example reference architecture (event-driven) |

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: Medium-High for methodology content (SAP Learning, read in full); Medium for
  product capabilities (product pages only).
- Not verified: content of the SAP Data and Analytics Advisory Methodology; integration
  between LeanIX, Signavio and Cloud ALM; whether an SAP EA Framework certification exists;
  TOGAF 10th Edition publication year (not stated on the page read).
