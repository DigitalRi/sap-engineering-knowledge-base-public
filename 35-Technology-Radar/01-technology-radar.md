---
id: SAP-RADAR-OVERVIEW-001
title: "SAP technology radar for ABAP and S/4HANA professionals: what to adopt, learn, evaluate, maintain and retire, with 12-month to 10-year outlooks"
domain: RADAR
type: reference
difficulty: intermediate
priority: P0
prerequisites: [SAP-ARCH-DEPLOYMENT-001]
related_topics:
  - SAP-RADAR-METHOD-001
  - SAP-REL-MATRIX-001
  - SAP-ARCH-DEPLOYMENT-001
  - SAP-ARCH-RELEASES-001
  - SAP-ARCH-EXTENSIONS-001
  - SAP-ARCH-LANDSCAPE-001
  - SAP-DATA-BDC-001
  - SAP-RETAIL-FUTURE-001
  - SAP-EA-FRAMEWORKS-001
  - SAP-PATTERN-CATALOGUE-001
  - SAP-PATTERN-DATA-001
deployment_models: [ECC, S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD, BTP_ABAP_ENVIRONMENT, BTP_CLOUD_FOUNDRY, BTP_KYMA]
clean_core_status: context_dependent
verification_status: expert_judgment
last_verified: 2026-12-15
review_frequency: quarterly
volatility: volatile
estimated_hours: 3
tags: [technology-radar, future-readiness, career, abap-cloud, rap, cap, clean-core, ai, joule, forecast, skills]
aliases: [tech radar, future of ABAP, skills radar, what should I learn]
sources: [SRC-REL-001, SRC-REL-002, SRC-REL-003, SRC-REL-005, SRC-REL-006, SRC-REL-007, SRC-REL-010, SRC-CC-001, SRC-CC-002, SRC-CC-003, SRC-AI-001, SRC-AI-002, SRC-AI-003, SRC-ARCH-001, SRC-ARCH-002, SRC-ARCH-003, SRC-ARCH-006, SRC-ARCH-007, SRC-ARCH-008, SRC-ARCH-009, SRC-ARCH-010, SRC-ARCH-012, SRC-RADAR-001, SRC-RADAR-002, SRC-RADAR-003]
---

# SAP technology radar

| Attribute | Value |
| --- | --- |
| Audience | ABAP developers moving towards clean core architect or enterprise architect roles |
| Entries | 52 technologies, techniques and skills in 4 quadrants and 7 rings |
| Machine-readable copy | [`metadata/technology-radar.json`](../metadata/technology-radar.json) |
| Method | [Radar method](02-radar-method.md) (SAP-RADAR-METHOD-001) |
| Last reviewed | 2026-12-15 |
| Review frequency | Quarterly |

> **Expert judgment:** Ring placements are this knowledge base's judgment, not SAP's. Each entry says what its rationale rests on (`basis`): an SAP statement (`sap_official`), independent analysis (`independent_analysis`), a forecast (`forecast`) or a mix (`mixed`). An SAP statement can support a placement without SAP having made the placement.

## 1. Three kinds of statement, kept apart

This radar mixes three kinds of statement. They are marked so you can weigh them.

| Kind | Marker in this page | Example |
| --- | --- | --- |
| SAP official strategy | `sap_official` basis, or a **SAP official:** callout, with a source ID | "SAP recommends ABAP Cloud for all new extensions" (SRC-REL-001) |
| Independent analysis | `independent_analysis` basis, or an **Expert judgment:** callout | "Functional process knowledge becomes more valuable as AI writes routine code" |
| Forecast | Every outlook cell; **Forecast:** callouts | "Agents do most of the typing in 10 years" |

> **Forecast:** All 12-month, 3-year, 5-year and 10-year outlook cells in section 4 are forecasts, even when the entry's basis is `sap_official`. They restate an SAP date only where a dated SAP announcement exists (for example ECC maintenance end dates). Longer horizons are more uncertain; treat the 10-year column as a scenario, not a prediction.

## 2. Rings and quadrants

| Ring | Meaning for an ABAP professional |
| --- | --- |
| Adopt | Use by default now. Not knowing it is a gap |
| Implement selectively | Use where the conditions in the rationale hold; not a default |
| Learn | Invest study time now; it will matter for your work soon |
| Evaluate | Try in a sandbox or pilot with measured outcomes before committing |
| Monitor | Watch release notes and the market; no investment yet |
| Maintain | Keep existing use running; do not start new use |
| Retire where appropriate | Plan to remove; move off when the business case allows |

Quadrants: **Languages and frameworks** (what you write code in), **Platforms** (where it runs), **Tools** (what you work with), **Techniques** (how you work, including skills).

```mermaid
%%{init: {"quadrantChart": {"chartWidth": 720, "chartHeight": 520, "pointLabelFontSize": 13}}}%%
quadrantChart
    title Urgency and long-term value (expert judgment)
    x-axis Low urgency now --> High urgency now
    y-axis Low long-term value --> High long-term value
    quadrant-1 Invest now
    quadrant-2 Prepare
    quadrant-3 Watch
    quadrant-4 Needed now, fading
    ABAP Cloud: [0.85, 0.9]
    RAP: [0.85, 0.85]
    Clean core levels: [0.8, 0.8]
    Functional knowledge: [0.7, 0.92]
    CAP: [0.35, 0.6]
    ADT MCP and agents: [0.45, 0.8]
    Joule for Developers: [0.5, 0.7]
    Classic ABAP: [0.8, 0.25]
    ECC: [0.75, 0.08]
    Kyma: [0.15, 0.35]
```

The chart places a few entries by two judgments: how urgently a working ABAP developer needs them now, and how long the value lasts. Positions are illustrative.

## 3. The radar

### Ring: Adopt (13)

| ID | Technology | Quadrant | Basis | Rationale | Sources |
| --- | --- | --- | --- | --- | --- |
| RADAR-ABAP-CLOUD | ABAP Cloud development model | Languages and frameworks | sap_official | SAP recommends ABAP Cloud for all new extensions on every ABAP-based product; it is mandatory in Public Edition and the ABAP environment and available on-premise from S/4HANA 2022. | SRC-REL-001, SRC-REL-002, SRC-CC-001 |
| RADAR-RAP | ABAP RESTful Application Programming Model (RAP) | Languages and frameworks | sap_official | RAP is the transactional programming model of ABAP Cloud; every release adds RAP features (draft, side effects, events, change operations) and SAP's own new apps use it. | SRC-REL-001, SRC-REL-005, SRC-REL-006 |
| RADAR-CDS-VIEW-ENTITIES | CDS view entities | Languages and frameworks | sap_official | Replacement for DDIC-based CDS views; the only CDS view type allowed in ABAP Cloud; ADT ships a migration tool. | SRC-REL-002, SRC-REL-009 |
| RADAR-FIORI-ELEMENTS | SAP Fiori elements on RAP OData V4 | Languages and frameworks | sap_official | Default UI for RAP business objects; SAP keeps adding floorplan features (tree views, analytical table). | SRC-REL-001, SRC-REL-005 |
| RADAR-BGPF | Background processing framework (bgPF) | Languages and frameworks | sap_official | Released way to run asynchronous work from RAP and ABAP Cloud since ABAP Platform 2023. | SRC-REL-002 |
| RADAR-ABAP-UNIT | ABAP Unit with test doubles (CDS, SQL, AMDP) | Techniques | sap_official | Test double frameworks for CDS, ABAP SQL and, from 2025, AMDP make RAP and CDS logic testable; tests also protect AI-generated changes. | SRC-REL-001 |
| RADAR-CLEAN-CORE-LEVELS | Clean core extensibility Levels A to D | Techniques | sap_official | SAP's August 2025 guide grades all extensions into Levels A-D; it is the shared language for clean core governance. | SRC-CC-001 |
| RADAR-ATC-CLEAN-CORE | ATC clean core checks and central ATC | Tools | sap_official | Clean core ATC checks and variants measure Level A-D compliance; SAP recommends a central ATC system on the platform. | SRC-CC-002 |
| RADAR-CLOUDIFICATION-REPO | Cloudification Repository and released API catalogue | Tools | sap_official | Lists released and classic APIs and successors; the ATC and migration apps use it. | SRC-CC-003 |
| RADAR-ADT-ECLIPSE | ABAP development tools for Eclipse | Tools | sap_official | Main IDE for ABAP Cloud and the only one with full object coverage; also hosts the ADT MCP server. | SRC-REL-006, SRC-REL-007 |
| RADAR-S4-PRIVATE | S/4HANA Cloud Private Edition (RISE) | Platforms | sap_official | Main target for ECC customers who need brownfield conversion and custom code; SAP's maintenance commitment for S/4HANA runs to 2040. | SRC-ARCH-002, SRC-ARCH-007 |
| RADAR-INTEGRATION-SUITE | SAP Integration Suite | Platforms | sap_official | SAP's integration platform and successor to PI/PO; Sapphire 2026 announced MCP API exposure and a PI/PO migration agent. | SRC-ARCH-012, SRC-ARCH-009 |
| RADAR-FUNCTIONAL-DOMAIN | Functional process knowledge (for example purchasing, retail, supply chain) | Techniques | independent_analysis | Clean core and AI move value from writing code to knowing which process and which released API solves the business problem. | none (expert judgment) |

### Ring: Implement selectively (9)

| ID | Technology | Quadrant | Basis | Rationale | Sources |
| --- | --- | --- | --- | --- | --- |
| RADAR-CDS-TABLE-ENTITIES | CDS table entities | Languages and frameworks | sap_official | Tables defined as CDS repository objects, new in ABAP Platform 2025 and the cloud; indexes and extensibility are still being added per the SAP ABAP roadmap. | SRC-REL-001, SRC-REL-003, SRC-REL-006 |
| RADAR-ABAP-SQL-AMDP | Modern ABAP SQL and AMDP | Languages and frameworks | mixed | Modern ABAP SQL is standard; AMDP is restricted in ABAP Cloud and the roadmap plans cloud-ready schema access, so use it for proven performance needs only. | SRC-REL-003, SRC-REL-001 |
| RADAR-SAPUI5-FREESTYLE | Freestyle SAPUI5 | Languages and frameworks | independent_analysis | Needed when Fiori elements cannot meet a requirement; costs more to build and maintain. | none (expert judgment) |
| RADAR-RAP-EVENTS | RAP business events and event-driven integration | Techniques | mixed | RAP business events with local and remote consumption decouple extensions from the core; useful where loose coupling pays off, overhead otherwise. | SRC-REL-002, SRC-REL-001 |
| RADAR-CUSTOM-WRAPPERS | Custom wrappers for unreleased SAP objects | Techniques | sap_official | Bridge from ABAP Cloud to classic functionality where no released API exists; adds technical debt to track. | SRC-CC-001 |
| RADAR-S4-PUBLIC | S/4HANA Cloud Public Edition (GROW) | Platforms | sap_official | Standardised SaaS ERP for new customers and two-tier subsidiaries; only ABAP Cloud and key-user extensibility. | SRC-ARCH-006, SRC-ARCH-007 |
| RADAR-BAIP-ABAP-ENV | SAP Business AI Platform, ABAP environment (formerly BTP ABAP environment) | Platforms | sap_official | Cloud ABAP runtime for side-by-side apps and central ATC; quarterly releases bring features first; renamed in 2026 with no licence change. | SRC-ARCH-010, SRC-REL-006, SRC-RADAR-003 |
| RADAR-SAP-BUILD | SAP Build (low-code and process automation) | Platforms | sap_official | Low-code apps and workflows; RAP integrates with SAP Build Process Automation since 2023; suitable for simple workflows near the core. | SRC-REL-002 |
| RADAR-ABAPGIT | abapGit | Tools | independent_analysis | Open-source Git client widely used for sharing and backing up ABAP code; community-supported on-premise. | none (expert judgment) |

### Ring: Learn (10)

| ID | Technology | Quadrant | Basis | Rationale | Sources |
| --- | --- | --- | --- | --- | --- |
| RADAR-CAP | SAP Cloud Application Programming Model (CAP) | Languages and frameworks | mixed | SAP's model for side-by-side apps in Node.js or Java on the platform; useful for ABAP developers who build extensions outside the core. | SRC-CC-001 |
| RADAR-JS-TS | JavaScript and TypeScript | Languages and frameworks | independent_analysis | Needed for CAP Node.js, UI5 and most tooling; the most transferable language for an ABAP developer. | none (expert judgment) |
| RADAR-PYTHON | Python | Languages and frameworks | independent_analysis | Lingua franca of data and AI work and handy for scripting around SAP (APIs, metadata, test data); not used inside the ABAP stack. | none (expert judgment) |
| RADAR-CHANGELOG-SAP-OBJECTS | Changelog for SAP objects (Level C governance) | Techniques | sap_official | SAP's approach to manage Level C code by tracking changes to the SAP objects it uses; tool availability still to be verified per release. | SRC-CC-001 |
| RADAR-ADT-VSCODE | ABAP development tools for VS Code | Tools | sap_official | First version June 2026; focuses on ABAP Cloud and RAP UI services; object coverage grows each release. | SRC-REL-007, SRC-REL-006 |
| RADAR-THIRD-PARTY-AGENTS | General-purpose coding agents with SAP context (MCP) | Tools | independent_analysis | SAP supports third-party LLMs and agents via the ABAP MCP server; general agents are strong at code but weak at SAP specifics without good context. | SRC-AI-001 |
| RADAR-GENAI-HUB | Generative AI hub on SAP AI Core | Platforms | sap_official | Central access to LLMs on the SAP platform, used by the ABAP AI SDK and side-by-side AI apps. | SRC-AI-002 |
| RADAR-BDC | SAP Business Data Cloud (with Datasphere) | Platforms | sap_official | SAP's data platform since 2025 with data products and Databricks partnership; affects how ABAP data reaches analytics and AI. | SRC-ARCH-008, SRC-ARCH-009 |
| RADAR-CLOUD-ALM | SAP Cloud ALM | Tools | mixed | SAP's ALM tool for cloud and RISE customers and the expected successor to SAP Solution Manager; dates for Solution Manager were not re-checked here. | none (expert judgment) |
| RADAR-ENTERPRISE-ARCH | Enterprise and clean core architecture practice | Techniques | independent_analysis | Customers need people who can decide extension placement, governance and landscape design across S/4HANA and the platform. | SRC-CC-001, SRC-CC-002 |

### Ring: Evaluate (4)

| ID | Technology | Quadrant | Basis | Rationale | Sources |
| --- | --- | --- | --- | --- | --- |
| RADAR-ADT-MCP | ADT MCP server (agent access to ABAP tools) | Tools | sap_official | Lets AI agents in Eclipse and VS Code use ADT functions; disabled by default; ABAP environment 2611 lists it. | SRC-REL-006, SRC-REL-007, SRC-AI-001 |
| RADAR-JOULE-DEV | Joule for Developers, ABAP AI capabilities | Tools | sap_official | Generally available since June 2026 with agentic features and AI Units; availability on-premise depends on release and RISE conditions. | SRC-AI-001, SRC-AI-002, SRC-AI-003 |
| RADAR-ABAP-AI-SDK | ABAP AI SDK (ISLM) | Languages and frameworks | sap_official | API for calling LLMs from ABAP; available in the cloud and on 2025, earlier releases via correction instructions. | SRC-AI-002, SRC-REL-006 |
| RADAR-AGENTIC-CODE-MIGRATION | Agentic custom code migration | Techniques | sap_official | SAP offers agentic support for custom code migration and plans an ABAP application modernization agent; results need human review. | SRC-AI-002, SRC-AI-003 |

### Ring: Monitor (5)

| ID | Technology | Quadrant | Basis | Rationale | Sources |
| --- | --- | --- | --- | --- | --- |
| RADAR-AI-UNITS | AI Units commercial model | Techniques | sap_official | Agentic tools consume AI Units; cost per task is not yet well known in the market. | SRC-AI-002 |
| RADAR-JOULE-STUDIO | Joule Studio and Joule agents | Platforms | sap_official | SAP's tool to build custom Joule skills and agents; the Sapphire 2026 guide planned GA for Q3 2026 (current status not verified); ABAP developers' role is to expose clean APIs. | SRC-ARCH-009 |
| RADAR-KYMA | SAP BTP Kyma runtime | Platforms | independent_analysis | Kubernetes runtime for cloud-native extensions; useful in specific cases; most ABAP-centric teams will not need it. | none (expert judgment) |
| RADAR-GCTS | git-enabled CTS (gCTS) | Tools | mixed | SAP's Git-based transport option since S/4HANA 1909; adoption in projects appears limited; check SAP's current direction before investing. | SRC-REL-010 |
| RADAR-TYPED-LITERALS-BOOL | New ABAP language features: typed literals and boolean type | Languages and frameworks | sap_official | On the SAP ABAP roadmap for 2702 cloud releases and S/4HANA 2027; not yet usable on-premise. | SRC-REL-003 |

### Ring: Maintain (6)

| ID | Technology | Quadrant | Basis | Rationale | Sources |
| --- | --- | --- | --- | --- | --- |
| RADAR-CLASSIC-ABAP | Classic ABAP (Standard ABAP language version) | Languages and frameworks | mixed | Huge installed base in ECC and S/4HANA on-premise; still needed for remediation and for Level B-C code, but SAP's recommendation for new work is ABAP Cloud. | SRC-CC-001, SRC-ARCH-002 |
| RADAR-SEGW | SAP Gateway Service Builder (SEGW) OData V2 | Tools | mixed | Still runs many existing Fiori apps on-premise; not part of ABAP Cloud, where RAP business services replace it. | SRC-REL-002 |
| RADAR-WEB-DYNPRO-DYNPRO | Web Dynpro ABAP and classic dynpro (SAP GUI) development | Languages and frameworks | mixed | Not available in ABAP Cloud or Public Edition; needed only to keep existing transactions running. | SRC-ARCH-006, SRC-CC-001 |
| RADAR-CLASSIC-ENHANCEMENTS | Classic BAdIs, user exits and customer exits | Techniques | sap_official | Classic enhancement points remain in the core and are graded B or C depending on their classification; new work should prefer released BAdIs. | SRC-CC-001 |
| RADAR-S4-ONPREM | S/4HANA on-premise (customer-managed) | Platforms | mixed | Still supported with releases 2023, 2025 and 2027 planned; SAP's focus and many innovations go to cloud editions first. | SRC-ARCH-003, SRC-REL-003 |
| RADAR-CDS-EXTRACTION | CDS-based data extraction (ODP and CDC) | Techniques | independent_analysis | Widely used for BW, Datasphere and planning integration; the SAP target picture moves towards data products, so keep but do not expand bespoke pipelines without a plan. | SRC-ARCH-008 |

### Ring: Retire where appropriate (5)

| ID | Technology | Quadrant | Basis | Rationale | Sources |
| --- | --- | --- | --- | --- | --- |
| RADAR-CDS-DDIC-VIEWS | CDS DDIC-based views | Languages and frameworks | sap_official | Obsolete view type, not allowed in ABAP Cloud; SAP provides a migration path to view entities. | SRC-REL-002 |
| RADAR-BOPF | BOPF (Business Object Processing Framework) | Languages and frameworks | sap_official | Superseded by RAP; SAP ships a BOPF-to-RAP migration tool and BOPF is not available in ABAP Cloud. | SRC-REL-002 |
| RADAR-MODIFICATIONS | Modifications and implicit enhancements | Techniques | sap_official | Level D in SAP's model; they block upgrades and cost money at every release. | SRC-CC-001 |
| RADAR-ECC | SAP ECC 6.0 | Platforms | sap_official | Mainstream maintenance ends 31 Dec 2027, optional extended maintenance to 2030, transition option 2031-2033 with conditions; third-party support exists. | SRC-ARCH-001, SRC-ARCH-002, SRC-RADAR-001, SRC-RADAR-002 |
| RADAR-PIPO | SAP Process Orchestration (PI/PO) | Platforms | sap_official | NetWeaver 7.5 based; mainstream maintenance ends 2027 and extended maintenance 2030; SAP's path is Integration Suite. | SRC-ARCH-012, SRC-ARCH-002 |


## 4. Outlooks (all forecasts)

> **Forecast:** Every cell in this table is a forecast made on 2026-12-15. Where a cell repeats an SAP date, the date is SAP's; the consequence drawn from it is ours.

| ID | 12 months | 3 years | 5 years | 10 years |
| --- | --- | --- | --- | --- |
| RADAR-ABAP-CLOUD | Default for new custom code in S/4HANA 2023+ projects and all cloud work. | Most new S/4HANA extension work is expected to be ABAP Cloud; classic code is mainly legacy. | Classic-only skills cover a shrinking maintenance market. | ABAP Cloud, or its successor, is the normal meaning of 'ABAP development'. |
| RADAR-RAP | Essential for any new transactional app or API in ABAP. | Core interview topic for S/4HANA developer roles. | Expected to be as basic as ABAP Objects is today. | Stable core of the ABAP stack unless SAP replaces the stack. |
| RADAR-CDS-VIEW-ENTITIES | Use for all new data models. | DDIC-based views mostly migrated in active systems. | Baseline skill. | Baseline skill. |
| RADAR-CDS-TABLE-ENTITIES | Use in 2025 or cloud greenfield objects where tooling is complete; keep DDIC tables elsewhere. | Expected to be the normal way to define new persistence once extensibility ships (planned S/4HANA 2027). | Likely default for new tables. | Forecast: DDIC tables remain for SAP standard and legacy. |
| RADAR-CDS-DDIC-VIEWS | Migrate when touching a view or when a consumer needs ABAP Cloud. | Few left in maintained code. | Mostly gone outside frozen legacy. | Historical. |
| RADAR-ABAP-SQL-AMDP | Push-down via CDS first; AMDP only with measured need. | AMDP options in ABAP Cloud expected to grow (planned items on the roadmap). | Performance skill remains valuable. | Forecast: database push-down stays a differentiator. |
| RADAR-CLASSIC-ABAP | High maintenance and migration demand (ECC to S/4HANA). | Demand stays high through the 2027-2030 ECC deadlines, then declines. | Mainly remediation and legacy support. | Forecast: niche, like COBOL maintenance today. |
| RADAR-BOPF | No new BOPF objects. | Migrate when objects need change. | Legacy only. | Historical. |
| RADAR-SEGW | Maintain existing services; build new ones with RAP. | Replaced when apps are rebuilt. | Legacy. | Historical. |
| RADAR-WEB-DYNPRO-DYNPRO | Maintain only. | Shrinking. | Legacy. | Historical. |
| RADAR-FIORI-ELEMENTS | Default UI for transactional apps. | Default. | Default. | Forecast: UI may be partly replaced by conversational and agent interfaces, but metadata-driven UI remains. |
| RADAR-SAPUI5-FREESTYLE | Use for special UX only. | Same. | Same. | Uncertain. |
| RADAR-CAP | Learn the basics; build one sample app. | Useful second skill for architects designing side-by-side extensions. | Expected to stay SAP's main non-ABAP app model. | Forecast: uncertain. |
| RADAR-JS-TS | Learn to read and write basic code. | Working skill. | Working skill. | Transferable beyond SAP. |
| RADAR-PYTHON | Scripting level. | Useful for AI and data integration work. | Useful. | Transferable beyond SAP. |
| RADAR-BGPF | Use instead of classic background RFC or job tricks in ABAP Cloud. | Standard. | Standard. | Standard. |
| RADAR-RAP-EVENTS | Use for integration and side-by-side triggers. | More SAP standard events expected. | Common integration style. | Forecast: event-driven and agent-driven integration dominate. |
| RADAR-ABAP-UNIT | Make tests part of every RAP object. | Expected in code reviews. | Required to use AI agents safely. | Standard. |
| RADAR-CLEAN-CORE-LEVELS | Classify all new and existing extensions. | Used in RISE contracts and reviews. | Standard architecture vocabulary. | Forecast: the levels may be renamed; the principle stays. |
| RADAR-ATC-CLEAN-CORE | Run in every S/4HANA 2023+ system; readiness checks for ECC. | Enforced in transport release. | Standard. | Standard. |
| RADAR-CLOUDIFICATION-REPO | Look up every SAP object before use. | Standard. | Standard. | Standard. |
| RADAR-CUSTOM-WRAPPERS | Use with a register and a retirement plan. | Fewer needed as SAP releases more APIs. | Rare. | Rare. |
| RADAR-CLASSIC-ENHANCEMENTS | Keep existing ones; use released BAdIs for new work. | Gradually replaced. | Legacy. | Historical. |
| RADAR-MODIFICATIONS | Inventory and plan retirement. | Removed in clean core programmes. | Rare. | Historical. |
| RADAR-CHANGELOG-SAP-OBJECTS | Understand the concept. | Expected in tooling. | Standard governance. | Uncertain. |
| RADAR-ADT-ECLIPSE | Main IDE. | Main IDE alongside VS Code. | Shared with VS Code. | Forecast: may be overtaken by VS Code or agent-first tools. |
| RADAR-ADT-VSCODE | Try it for RAP work; keep Eclipse for full coverage. | Likely to reach parity for ABAP Cloud work. | Possible main IDE. | Uncertain. |
| RADAR-ADT-MCP | Pilot in a sandbox with clear rules on what agents may change. | Expected to become a normal part of developer work. | Agent-driven development common. | Forecast: core interface for coding agents. |
| RADAR-JOULE-DEV | Evaluate on real tasks; measure quality and cost. | Expected to be standard in SAP-run landscapes. | Expected to handle much routine code. | Forecast: development work shifts towards review and design. |
| RADAR-THIRD-PARTY-AGENTS | Learn prompting, context files and review discipline. | Normal tool for developers. | Normal. | Forecast: agents do most typing; humans own design, review and accountability. |
| RADAR-ABAP-AI-SDK | Prototype one AI feature with clear value. | Common in custom apps. | Common. | Uncertain. |
| RADAR-AGENTIC-CODE-MIGRATION | Pilot on a subset of findings. | Likely standard part of migration projects. | Mature. | Forecast: migration effort shifts from rework to validation. |
| RADAR-AI-UNITS | Track consumption in pilots. | Pricing likely to change. | Uncertain. | Uncertain. |
| RADAR-JOULE-STUDIO | Watch; expose RAP services that agents can use. | Agents call business APIs at scale. | Common. | Forecast: agents are a primary consumer of APIs. |
| RADAR-GENAI-HUB | Learn the concepts. | Standard backend for custom AI. | Standard. | Uncertain. |
| RADAR-S4-PRIVATE | Main destination of ECC moves. | Peak migration demand before 2030. | Most large customers on it. | Forecast: uncertain what follows 2040. |
| RADAR-S4-PUBLIC | Choose for fit-to-standard scenarios. | Growing share of new deals. | Expected to grow. | Forecast: uncertain share versus Private Edition. |
| RADAR-S4-ONPREM | Supported; upgrade to 2025. | Fewer new innovations, more cloud-first features. | Smaller share. | Forecast: uncertain. |
| RADAR-ECC | Plan the move; run clean core readiness. | Heavy migration work until 2030. | Small remaining base on third-party support. | Historical. |
| RADAR-BAIP-ABAP-ENV | Use for central ATC and side-by-side ABAP apps. | Common in landscapes. | Common. | Uncertain. |
| RADAR-INTEGRATION-SUITE | Use for new integrations. | Standard. | Standard. | Forecast: integration and agent orchestration merge. |
| RADAR-PIPO | Plan migration. | Migrated. | Historical. | Historical. |
| RADAR-BDC | Learn the data product idea; map CDS extraction to it. | Expected to replace many classic extraction set-ups. | Common. | Uncertain. |
| RADAR-CDS-EXTRACTION | Keep running; design new ones with data products in mind. | Partly replaced by data products. | Smaller. | Uncertain. |
| RADAR-SAP-BUILD | Use for workflows and simple apps. | Grows with AI-assisted building. | Uncertain. | Uncertain. |
| RADAR-KYMA | Watch. | Niche. | Niche. | Uncertain. |
| RADAR-ABAPGIT | Use for open-source and learning code. | Stays useful. | Uncertain. | Uncertain. |
| RADAR-GCTS | Watch. | Uncertain. | Uncertain. | Uncertain. |
| RADAR-CLOUD-ALM | Learn basics for project work. | Standard ALM in RISE. | Standard. | Uncertain. |
| RADAR-TYPED-LITERALS-BOOL | Watch release notes. | Usable after S/4HANA 2027. | Normal syntax. | Normal syntax. |
| RADAR-FUNCTIONAL-DOMAIN | Deepen one or two process areas. | Key differentiator. | More valuable as AI writes routine code. | Forecast: most durable skill. |
| RADAR-ENTERPRISE-ARCH | Learn Levels A-D, extension placement and governance. | Strong demand during migration waves. | High value. | Forecast: durable career path. |

## 5. Answers to the future-readiness questions

Each answer separates what SAP has said, what independent analysis suggests, and what is forecast.

### 5.1 What is the future of classical ABAP?

> **SAP official:** SAP recommends ABAP Cloud for all new extensions in every ABAP-based product and grades classic code as Levels B to D in its clean core model (SRC-CC-001, SRC-REL-001). Public Edition and the ABAP environment accept only ABAP Cloud. ECC mainstream maintenance ends on 31 Dec 2027, with optional extended maintenance to 2030 and a conditional transition option to 2033 (SRC-ARCH-001, SRC-ARCH-002).

> **Expert judgment:** Classic ABAP will keep many people busy for years: ECC conversions, remediation of custom code, Level B and C code that stays in Private Edition systems. Independent coverage notes that third-party support can keep ECC running beyond SAP's dates (SRC-RADAR-002), which stretches the tail.

> **Forecast:** 12 months: strong demand, driven by migration deadlines. 3 years: still strong until about 2030, shifting from writing to remediating. 5 years: a shrinking maintenance niche. 10 years: comparable to COBOL maintenance today - stable for a few, not a growth path.

### 5.2 How important will ABAP Cloud become?

> **SAP official:** ABAP Cloud is the only model in the cloud editions and the recommended model on-premise from S/4HANA 2022 (SRC-REL-002). Each release adds ABAP Cloud features first in the cloud (SRC-REL-003).

> **Forecast:** Within 3 years, "ABAP developer" in job descriptions is likely to mean ABAP Cloud and RAP by default. Within 5 years, classic-only skills will be a disadvantage for new project roles.

### 5.3 How will clean core affect traditional development?

> **SAP official:** Extensions are graded Levels A to D; ATC clean core checks and the `ABAP_CLEAN_CORE_DEVELOPMENT` variant enforce the grading (SRC-CC-001, SRC-CC-002).

> **Expert judgment:** Traditional development changes in three ways. First, every SAP object you touch needs a release-state lookup. Second, design work moves to deciding where an extension lives (on-stack, side-by-side, key-user, standard). Third, code reviews become governance reviews with measurable findings. Developers who used modifications and implicit enhancements freely will need to unlearn that habit. See [Extension architecture](../01-SAP-Architecture/03-extension-architecture.md).

### 5.4 Will RAP become essential for ABAP developers?

> **SAP official:** RAP is the programming model of ABAP Cloud and receives new features in every release (SRC-REL-001, SRC-REL-005, SRC-REL-006).

> **Expert judgment:** Yes. For transactional apps and APIs there is no released alternative in ABAP Cloud. BOPF and SEGW are legacy (section 3). RAP is ring Adopt.

### 5.5 Should an ABAP developer learn CAP?

> **Expert judgment:** Learn the basics, yes; become a CAP specialist only if you want to work side-by-side regularly. For an architect, CAP matters because side-by-side extensions are one of the main clean core placement options, and you need to judge effort and fit. One sample app in Node.js or Java is enough to start. Ring: Learn.

### 5.6 Should an ABAP developer learn JavaScript or Python?

> **Expert judgment:** Both, at different depths. JavaScript or TypeScript is needed for CAP Node.js, SAPUI5 and most tooling around ADT for VS Code. Python is the common language of data and AI work and is useful for scripting against SAP APIs and metadata (as this knowledge base does). Neither replaces ABAP inside the core. Both reduce dependence on one vendor (see 5.13).

### 5.7 How much functional knowledge is required?

> **Expert judgment:** More than before. With clean core, the question is often "which released API, BAdI or standard feature covers this process step?", which needs process knowledge. With AI writing routine code, the developer's value shifts to knowing what the business needs and checking that the code does it. A useful target: be able to walk through the end-to-end process of one or two areas (for example procure-to-pay, retail article and assortment management, supply chain planning integration) in business terms and name the main objects, apps and APIs.

### 5.8 Which SAP skills are becoming commoditized?

> **Forecast:** Skills most exposed to AI assistance and standardisation: writing simple reports and ALV lists, boilerplate CRUD logic, simple CDS views from a specification, routine syntax conversions in code remediation, and SE11/SE80 craft knowledge. AI tools already target these (SRC-AI-001 describes agentic generation and migration support). Commoditized does not mean worthless: someone still needs to review the output.

### 5.9 Which skills are becoming more valuable?

> **Expert judgment:** Extension placement and clean core governance; RAP design (behavior, draft, authorizations, events); CDS data modelling and performance; integration design (events, APIs, Integration Suite); testability and test automation; security and authorization design; functional process knowledge; and the ability to direct and review AI agents safely (context, rules, tests, review). Migration experience from ECC with large custom code bases is valuable for the next few years.

### 5.10 How will AI change SAP development work?

> **SAP official:** Joule for Developers ABAP AI capabilities became generally available in June 2026 with agentic features in Eclipse and VS Code, an ABAP MCP server, support for third-party LLMs and agents, and an AI Unit consumption model; SAP plans further agents such as an ABAP application modernization agent (SRC-AI-001, SRC-AI-002, SRC-AI-003).

> **Forecast:** 12 months: AI assists explanation, unit tests, simple generation and migration findings; teams set rules for agent use. 3 years: agents routinely make multi-file changes through ADT and MCP; review, testing and governance become the bottleneck. 5 to 10 years: much of the typing is done by agents; human roles concentrate on design, process understanding, review, accountability and operation. Organisations that lack automated tests and ATC governance will struggle to use agents safely.

### 5.11 What will differentiate an average ABAP developer from an exceptional SAP technical professional?

> **Expert judgment:** The exceptional professional:

- explains a design in business terms and in clean core terms (which level, why, what it costs at upgrade);
- knows the release and feature availability of their landscape (see [Release compatibility matrix](../36-Release-Compatibility/01-release-compatibility-matrix.md)) and does not design on features the system lacks;
- writes testable RAP and CDS code, with tests;
- measures performance instead of guessing;
- uses AI tools with discipline: gives them context, constrains them, verifies output;
- reads SAP sources critically and marks what is verified and what is not;
- can explain trade-offs to architects, functional consultants and managers.

### 5.12 Which SAP career paths offer strong long-term prospects?

> **Forecast:** Strongest, in our judgment: clean core or enterprise architect for S/4HANA landscapes; ABAP Cloud and RAP lead developer; integration architect (Integration Suite, events, APIs); SAP data and AI engineer (CDS, Business Data Cloud, AI SDK); migration and modernisation specialist until about 2030-2033. Weaker long-term: classic-only ABAP maintenance and PI/PO-only integration. The 10-year view is uncertain because it depends on SAP's post-2040 S/4HANA plans, which are not public.

### 5.13 How can an ABAP developer reduce dependency on a single vendor ecosystem?

> **Expert judgment:** Build skills that transfer: a general-purpose language (TypeScript, Python, or Java), SQL and data modelling beyond HANA, REST and event-driven integration patterns, Git and CI/CD, testing practice, cloud basics, and AI agent tooling. Pair them with SAP process knowledge, which transfers across SAP products and partly to other ERP systems. Keep a portfolio of open work (for example abapGit repositories or sample apps) that shows these skills.

## 6. Personal action plan for the learner profile

> **Expert judgment:** For an experienced on-premise S/4HANA developer aiming at clean core architecture, in order:

1. Adopt: ABAP Cloud, RAP (including draft, side effects, events), CDS view entities, Levels A-D, ATC clean core checks, Cloudification Repository.
2. Learn: CDS table entities and the 2025 features, ADT for VS Code, CAP basics, TypeScript, Business Data Cloud concepts (link to existing CDS extraction experience), enterprise architecture practice.
3. Evaluate: Joule for Developers and the ADT MCP server with your existing AI tools, under clear rules.
4. Maintain: classic ABAP and BAdI skills for migration work; retire habits that rely on modifications.

## 7. Review history

| Date | Change |
| --- | --- |
| 2026-12-15 | First version: 52 entries |

## 8. Related topics

- [Radar method](02-radar-method.md) (SAP-RADAR-METHOD-001)
- [Release compatibility matrix](../36-Release-Compatibility/01-release-compatibility-matrix.md) (SAP-REL-MATRIX-001)
- [Deployment models](../01-SAP-Architecture/01-deployment-models.md) (SAP-ARCH-DEPLOYMENT-001)
- [Release strategy](../01-SAP-Architecture/02-release-strategy.md) (SAP-ARCH-RELEASES-001)
- [Extension architecture](../01-SAP-Architecture/03-extension-architecture.md) (SAP-ARCH-EXTENSIONS-001)
- [Landscape overview](../01-SAP-Architecture/04-landscape-overview.md) (SAP-ARCH-LANDSCAPE-001)

## 9. Verification

| Item | Status |
| --- | --- |
| Verification status | Expert judgment (placements and outlooks); SAP facts in rationales are taken from the cited sources |
| Last verified | 2026-12-15 |
| Unverified | Joule Studio GA status after Q3 2026; gCTS direction; Kyma and SAP Build positioning; Cloud ALM and Solution Manager dates; any statement about job market demand (no market data source cited) |
| Next review | 2027-03 |
