---
id: SAP-ARCH-LANDSCAPE-001
title: "SAP landscape overview: S/4HANA, SAP Business AI Platform (formerly BTP), Integration Suite, Business Data Cloud and Datasphere, SAP Build and Joule"
domain: ARCH
type: module
difficulty: intermediate
priority: P1
prerequisites: [SAP-ARCH-DEPLOYMENT-001]
related_topics:
  - SAP-ARCH-DEPLOYMENT-001
  - SAP-ARCH-RELEASES-001
  - SAP-ARCH-EXTENSIONS-001
  - SAP-RADAR-OVERVIEW-001
  - SAP-BTP-ACCOUNT-MODEL-001
  - SAP-BTP-CONNECTIVITY-001
  - SAP-INT-OVERVIEW-001
  - SAP-INT-SUITE-001
  - SAP-DATA-BDC-001
  - SAP-RETAIL-LANDSCAPE-001
  - SAP-IBP-INTEGRATION-001
  - SAP-DEVOPS-TRANSPORT-001
  - SAP-EA-ROLE-001
  - SAP-EA-FRAMEWORKS-001
deployment_models: [S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD, BTP_ABAP_ENVIRONMENT, BTP_CLOUD_FOUNDRY, BTP_KYMA]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: volatile
estimated_hours: 4
tags: [architecture, landscape, business-ai-platform, btp, integration-suite, business-data-cloud, datasphere, sap-build, joule, ai, business-suite]
aliases: [SAP Business Suite landscape, BTP landscape, BAIP, SAP Business AI Platform, intelligent enterprise map]
sources: [SRC-ARCH-007, SRC-ARCH-008, SRC-ARCH-009, SRC-ARCH-010, SRC-ARCH-012, SRC-REL-004, SRC-REL-006, SRC-REL-007, SRC-AI-001, SRC-AI-002, SRC-CC-002, SRC-RADAR-003]
---

# SAP landscape overview

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 4 hours |
| Market relevance | High - architects and senior consultants are expected to place S/4HANA in this picture |
| Future relevance | High - SAP's AI and data strategy is built on these components |
| Clean Core relevance | Context dependent - the platform is where Level A side-by-side extensions live |
| Products and releases | SAP Cloud ERP (S/4HANA editions), SAP Business AI Platform, Integration Suite, Business Data Cloud, SAP Build, Joule (state as of 2026-12-15) |
| Deployment models | All S/4HANA editions plus platform runtimes |

> **Forecast / volatility warning:** Product names and bundles in this area changed
> several times between 2023 and 2026 (BTP became SAP Business AI Platform in 2026;
> S/4HANA Cloud editions are marketed as SAP Cloud ERP and SAP Cloud ERP Private; Business
> Data Cloud launched in 2025). Re-check names quarterly. Items marked *planned* are
> SAP announcements, not delivered features.

## 1. Executive summary

From an ABAP developer's point of view, the SAP landscape in late 2026 has five layers:

1. **Applications (SAP Business Suite):** S/4HANA in its editions (marketed as SAP Cloud
   ERP and SAP Cloud ERP Private), plus line-of-business clouds such as SuccessFactors,
   Ariba and planning (IBP). SAP Learning lists "SAP Business Suite" and "SAP Cloud ERP
   Private" as commercial packages (SRC-ARCH-007).
2. **Platform:** **SAP Business AI Platform**, the 2026 name of SAP Business Technology
   Platform (SRC-ARCH-010). It contains the runtimes (ABAP environment, Cloud Foundry,
   Kyma) and services for integration, application development, data and AI.
3. **Integration:** **SAP Integration Suite** (Cloud Integration, API Management, event
   broker capabilities, B2B), the strategic successor of SAP Process Orchestration, whose
   NetWeaver 7.5 base leaves mainstream maintenance at the end of 2027 (SRC-ARCH-012).
4. **Data:** **SAP Business Data Cloud (BDC)**, launched February 2025, combining SAP-managed
   data products, insight apps and Databricks; SAP Datasphere, SAP Analytics Cloud and SAP
   BW are positioned within or alongside it (SRC-ARCH-008; component details in the
   11-Data-Analytics folder).
5. **AI:** **Joule** (assistant and agents), **Joule Studio** for building agents, the
   generative AI hub in SAP AI Core, and **Joule for Developers, ABAP AI capabilities** in
   ADT (SRC-ARCH-009, SRC-AI-001).

The ABAP developer's anchor points are S/4HANA (on-stack), the ABAP environment
(side-by-side and central ATC), Integration Suite (interfaces), BDC (extraction and data
products, relevant for IBP and analytics work) and Joule for Developers (tooling).

## 2. Learning objectives

1. Draw the landscape and place each component in a layer.
2. Explain which component to use for extension, integration, analytics and AI
   requirements.
3. Distinguish delivered capabilities from announced ones.
4. Relate the platform rename to what changed (names) and what did not (licences,
   features) for ABAP.

## 3. Prerequisites

- [Deployment models](01-deployment-models.md), [Extension architecture](03-extension-architecture.md).

## 4. Conceptual explanation

### 4.1 Components and their role

| Component | Role | Relevance for an ABAP developer | Status |
| --- | --- | --- | --- |
| S/4HANA (Cloud ERP, Cloud ERP Private, on-premise) | Transactional core | On-stack ABAP Cloud and classic code | Delivered |
| SAP Business AI Platform (formerly BTP) | Platform for extensions, integration, data, AI | Where side-by-side code and central ATC run | Renamed 2026 (SRC-ARCH-010) |
| ABAP environment | ABAP Cloud PaaS | Side-by-side RAP apps, central ATC, ABAP AI Hub metering (SRC-AI-002) | Delivered, quarterly releases |
| Cloud Foundry / Kyma | Polyglot runtimes | CAP (Node.js / Java), UI5 apps | Delivered |
| SAP Integration Suite | Integration platform | Replaces PI/PO; iFlows, APIs, events | Delivered; MCP API exposure and PI/PO migration agent announced for 2026 (SRC-ARCH-009) |
| SAP Business Data Cloud | Data products, insight apps, Databricks | Data extraction and data products instead of custom extractors | Delivered 2025 (SRC-ARCH-008); agentic capabilities in private preview (SRC-ARCH-009) |
| SAP Datasphere | Data warehousing / modelling in BDC context | Replication flows from CDS views | Delivered |
| SAP Build | Low-code apps, process automation, Work Zone, code-based tooling | Citizen extensions; Fiori/CAP developer tools | Delivered |
| Joule / Joule Work / Joule Studio | Assistant, agents, agent builder | Agents may call your released APIs | Joule Studio GA planned Q3 2026 at Sapphire (SRC-ARCH-009); current state requires verification |
| Generative AI hub (SAP AI Core) | Model access for apps | Used by ABAP AI SDK and Joule for Developers | Delivered (SRC-AI-002) |
| Joule for Developers, ABAP AI capabilities | AI in ADT (Eclipse, VS Code), ABAP MCP server, agentic tools | Daily development tool | GA June 2026 (SRC-AI-001) |
| ADT for VS Code | Second ABAP IDE | Focus on ABAP Cloud and RAP UI services | Released June 2026 (SRC-REL-007), extended in 2611 (SRC-REL-006) |

### 4.2 How they fit together

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TB
    subgraph Apps[SAP Business Suite applications]
        S4[S/4HANA editions<br/>Cloud ERP, Cloud ERP Private, on-premise]
        LOB[LoB clouds: SuccessFactors, Ariba, IBP]
    end
    subgraph Platform[SAP Business AI Platform - formerly BTP]
        ABAPENV[ABAP environment<br/>side-by-side, central ATC]
        CFK[Cloud Foundry and Kyma<br/>CAP, UI5]
        BUILD[SAP Build<br/>apps, process automation, Work Zone]
        INT[Integration Suite<br/>iFlows, APIs, events]
        AICORE[AI Core and generative AI hub]
        JS[Joule Studio - agents]
    end
    subgraph Data[SAP Business Data Cloud]
        DP[Data products]
        DSP[Datasphere, SAC, BW]
        DBX[Databricks]
    end
    J[Joule assistant and agents]
    DEV[Developers: ADT Eclipse and VS Code<br/>Joule for Developers, ABAP MCP server]

    S4 <--> INT
    LOB <--> INT
    S4 -- released APIs, events --> ABAPENV
    S4 -- released APIs, events --> CFK
    S4 -- data products, replication --> DP
    DP --- DSP
    DP --- DBX
    BUILD --> INT
    J --> S4
    J --> JS
    JS --> AICORE
    DEV --> S4
    DEV --> ABAPENV
    DEV -. AI requests metered .-> AICORE
```

> **Unverified:** The exact containment of Datasphere, SAP Analytics Cloud and BW inside
> Business Data Cloud is shown as described in SAP marketing material at a high level; the
> BDC launch press release read for this module (SRC-ARCH-008) names Databricks and data
> products but not those components. See 11-Data-Analytics for the verified composition.

### 4.3 Where the platform rename matters

> **SAP official:** At Sapphire 2026 SAP renamed SAP BTP to SAP Business AI Platform; the
> ABAP environment's official name is now "SAP Business AI Platform, ABAP environment".
> The change does not affect existing licences, product features and the strategic
> positioning of the ABAP environment (SRC-ARCH-010).

> **Expert judgment:** For CVs, interviews and searches, use both names for the next
> year or two: "SAP Business AI Platform (BTP)". Job postings, SAP Learning content and
> certifications will lag behind the rename. A community member reads the rename as a
> signal that AI agents become the platform's primary consumers (SRC-RADAR-003); treat
> that as opinion.

## 5. Internal working and architecture

- **Connectivity:** cloud runtimes reach on-premise or Private Edition systems through
  Cloud Connector and destinations, or through communication arrangements in ABAP Cloud.
- **Identity:** SAP Cloud Identity Services handle users and trust; ABAP AI developer
  access is also managed through Cloud Identity Service (SRC-AI-002).
- **Eventing:** S/4HANA raises business events (including RAP business events); event
  brokers in Integration Suite distribute them.
- **Governance:** central ATC on the ABAP environment checks custom code in connected
  S/4HANA and ECC systems (SRC-CC-002).

## 6. Business use cases

| Need | Component |
| --- | --- |
| Connect S/4HANA to a WMS and an e-commerce platform | Integration Suite |
| Self-service app for store managers | SAP Build Apps or RAP on the ABAP environment |
| Planning data feed to IBP | Released CDS extraction or BDC data products, plus IBP integration tools (12-IBP-Retail-Fashion) |
| Finance analytics across SAP and non-SAP | Business Data Cloud |
| Agent that drafts purchase requisitions | Joule agent built with Joule Studio calling released APIs (planned / emerging) |

## 7. Technical use cases

- Running ATC clean core checks centrally for ECC and S/4HANA systems.
- Exposing a RAP service in S/4HANA and consuming it from a CAP app.
- Replacing a PI/PO interface with an Integration Suite iFlow.
- Calling an LLM from ABAP through the ABAP AI SDK (via the generative AI hub).

## 8. Step-by-step: placing a new requirement

1. Is it core transactional logic in S/4HANA data? On-stack (ABAP Cloud first).
2. Does it connect systems? Integration Suite.
3. Is it analytics across sources? Business Data Cloud / Datasphere.
4. Does it need its own UI, users or lifecycle? Side-by-side (ABAP environment, CAP or
   SAP Build).
5. Does it need natural-language interaction or autonomous steps? Joule / agents, built on
   released APIs.
6. Record the decision and the clean core level.

## 9. Code examples

No code is needed for this overview. Code for each component lives in its folder (for
example RAP in 06-RAP, CAP in 09-CAP-Fullstack, Integration in 10-Integration). Example 3
of [Extension architecture](03-extension-architecture.md) shows a side-by-side call.

## 10. Explanation of the code

Not applicable.

## 11. Diagrams

See section 4.2. A second view for an ABAP developer's daily tools:

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
    DEV[Developer] --> ADTE[ADT for Eclipse]
    DEV --> ADTV[ADT for VS Code]
    ADTE --> MCP[ADT MCP server]
    ADTV --> MCP
    MCP --> AGENTS[SAP or third-party agents and LLMs]
    ADTE --> SYS[S/4HANA or ABAP environment]
    ADTV --> SYS
    SYS --> ATC[Central ATC on ABAP environment]
```

The ADT MCP server is available for Eclipse and VS Code (SRC-REL-006); SAP supports
third-party agentic IDEs, orchestrators and LLMs side-by-side (SRC-AI-001).

## 12. Best practices

- Keep the core clean and let the platform absorb custom applications and integrations.
- Prefer events and released APIs as the contract between layers.
- Distinguish GA from announced features in architecture documents; cite the date.
- Budget platform consumption (credits, AI Units) early; Joule for Developers agentic
  tools consume AI Units (SRC-AI-002).

## 13. Common mistakes

1. Treating BTP and SAP Business AI Platform as different products.
2. Designing on announced Sapphire features as if they were GA.
3. Using the platform as a data copy store without data ownership rules.
4. Ignoring Integration Suite and writing point-to-point ABAP RFC integrations for new
   interfaces.

## 14. Anti-patterns

- **"Everything in Joule":** expecting agents to replace well-defined APIs and processes.
- **Shadow integration:** new interfaces built on PI/PO in 2026.
- **Analytics in the transactional core** for cross-system data that belongs in BDC.

## 15. Performance considerations

- Cross-platform calls add latency; design coarse-grained APIs and use events.
- Data products avoid repeated extraction loads on S/4HANA (SRC-ARCH-008).

## 16. Security considerations

- Every platform component needs its own role design; least privilege for technical
  users.
- AI requests leave the ABAP system for the generative AI hub; check data protection
  rules before enabling AI features (see 18-AI-Engineering).

## 17. Testing strategies

- Contract tests on released APIs; end-to-end tests across Integration Suite flows.
- Separate test subaccounts and tenants mirroring the S/4HANA landscape.

## 18. Debugging and troubleshooting

- Use Integration Suite message monitoring and S/4HANA application logs together.
- For side-by-side calls, check communication arrangements, destinations and Cloud
  Connector logs before debugging code.

## 19. Alternatives and trade-offs

| Area | SAP component | Alternative | Trade-off |
| --- | --- | --- | --- |
| Integration | Integration Suite | Third-party iPaaS | SAP content packages vs existing enterprise standard |
| Data | Business Data Cloud | Customer data lakehouse with own extraction | Semantics and data products vs control and existing investment |
| Side-by-side apps | ABAP environment / CAP | Hyperscaler-native apps | SAP integration and security vs freedom of stack |
| AI | Joule, generative AI hub | Direct LLM integration | Grounding in SAP context and governance vs flexibility |

## 20. Real-world enterprise scenarios

1. **Fashion retailer after conversion to Private Edition:** PI/PO interfaces migrated to
   Integration Suite by 2027; planning data moved from custom extractors to released CDS
   extraction and data products; store apps built with RAP; central ATC in the ABAP
   environment.
2. **Two-tier ERP group:** Public Edition subsidiaries integrated through Integration
   Suite; group reporting in BDC.

## 21. Hands-on exercises

1. Draw your current landscape with the five layers and mark every custom component's
   clean core level.
2. List every PI/PO interface you know and its likely Integration Suite replacement.

## 22. Exercises with reference solutions

**Exercise A.** Which component hosts central ATC for clean core governance?
*Solution:* The ABAP environment on SAP Business AI Platform (SRC-CC-002).

**Exercise B.** A team wants to use agentic AI in ADT. Which commercial unit applies?
*Solution:* AI Units; only the agentic tools consume them (SRC-AI-002).

## 23. Interview questions and answers

1. **Q: What is SAP Business AI Platform?** A: The 2026 name of SAP BTP; features and
   licences unchanged (SRC-ARCH-010).
2. **Q: What replaces SAP PI/PO?** A: SAP Integration Suite; PI/PO's NetWeaver 7.5 base has
   mainstream maintenance to end of 2027 (SRC-ARCH-012).
3. **Q: What is SAP Business Data Cloud?** A: SAP's data offering launched February 2025
   with SAP-managed data products, insight apps and embedded Databricks (SRC-ARCH-008).
4. **Q: Where does an ABAP developer build side-by-side apps?** A: In the ABAP environment
   (ABAP Cloud, RAP) or, for other stacks, CAP on Cloud Foundry/Kyma.
5. **Q: What is the ADT MCP server?** A: SAP's MCP server for ABAP development, available
   in ADT for Eclipse and VS Code, letting agents use ABAP tools (SRC-REL-006).
6. **Q: Can third-party LLMs be used with Joule for Developers?** A: SAP supports
   side-by-side consumption of SAP and third-party agentic IDEs, orchestrators and LLMs
   (SRC-AI-001).
7. **Q: How do you distinguish announced from delivered?** A: Check the GA statement and
   date in SAP's official source; Sapphire guides mark items as GA now or planned
   (SRC-ARCH-009).
8. **Q: Where should cross-system analytics live?** A: In Business Data Cloud /
   Datasphere, not in custom S/4HANA reports.
9. **Q: Why is Integration Suite relevant for clean core?** A: It keeps integration logic
   out of the core and uses released APIs and events.
10. **Q: How does Joule relate to your RAP services?** A: Agents act through APIs; clean,
    released, well-documented APIs make your extensions usable by agents (judgment).

## 24. Mastery checklist

- [ ] I can draw the five-layer landscape.
- [ ] I know the 2026 platform name and what it changed.
- [ ] I can place a requirement in the right component.
- [ ] I can tell GA from announced items and cite the source.

## 25. Related topics

- [Deployment models](01-deployment-models.md) (SAP-ARCH-DEPLOYMENT-001)
- [Release strategy](02-release-strategy.md) (SAP-ARCH-RELEASES-001)
- [Extension architecture](03-extension-architecture.md) (SAP-ARCH-EXTENSIONS-001)
- [Technology radar](../35-Technology-Radar/01-technology-radar.md) (SAP-RADAR-OVERVIEW-001)

## 26. Official documentation and references

| Source ID | Title |
| --- | --- |
| SRC-ARCH-007 | SAP Learning: GROW and RISE |
| SRC-ARCH-008 | SAP Business Data Cloud launch |
| SRC-ARCH-009 | Sapphire 2026 Innovation News Guide |
| SRC-ARCH-010 | SAP Business AI Platform, ABAP environment: new name |
| SRC-ARCH-012 | SAP Learning: PI/PO to Integration Suite |
| SRC-AI-001 / 002 | Joule for Developers GA; ABAP AI FAQ |
| SRC-REL-006 / 007 | ABAP environment 2611; ADT for VS Code |

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: Medium. Names and statuses change frequently; Sapphire items were read from
  a guide (partially).
- Verified against: SRC-ARCH-008, SRC-ARCH-009, SRC-ARCH-010, SRC-AI-001, SRC-AI-002,
  SRC-REL-006, SRC-REL-007.
- Not verified: current GA state of Joule Studio and Integration Suite items announced for
  Q2-Q4 2026; exact BDC component composition.
