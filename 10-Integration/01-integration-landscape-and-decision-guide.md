---
id: SAP-INT-OVERVIEW-001
title: "SAP integration technology landscape and decision guide: RFC, BAPI, IDoc, SOAP, REST, OData V2/V4, events, files and APIs with their Clean Core level"
domain: INT
type: module
difficulty: advanced
priority: P0
prerequisites:
  - SAP-CC-LEVELS-001
  - SAP-CLOUD-RELEASED-APIS-001
related_topics:
  - SAP-INT-SUITE-001
  - SAP-INT-API-CONSUMPTION-001
  - SAP-INT-EVENTS-001
  - SAP-INT-IDOC-RFC-001
  - SAP-INT-SECURITY-001
  - SAP-INT-PATTERNS-001
  - SAP-DATA-REPLICATION-001
  - SAP-CC-DECISIONS-001
  - SAP-RAP-ODATA-001
  - SAP-RAP-EVENTS-001
  - SAP-ARCH-LANDSCAPE-001
  - SAP-ARCH-EXTENSIONS-001
  - SAP-PATTERN-INTEGRATION-001
deployment_models:
  - ECC
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
  - BTP_CLOUD_FOUNDRY
minimum_release: "Technology-dependent; RAP business events from S/4HANA 2022 on-premise (SRC-INT-011); bgPF from 2023 on-premise (SRC-INT-008)"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: moderate
estimated_hours: 12
tags: [integration, decision-guide, rfc, bapi, idoc, ale, soap, rest, odata, odata-v4, events, file-interface, api-policy, clean-core, synchronous, asynchronous, api-lifecycle, versioning]
aliases: [integration decision tree, integration technology selection, interface technology matrix, which integration technology, SAP API strategy]
sources: [SRC-INT-001, SRC-INT-008, SRC-INT-009, SRC-INT-010, SRC-INT-011, SRC-INT-012, SRC-INT-013, SRC-CC-001, SRC-ARCH-012, SRC-RAP-002, SRC-CLOUD-004]
---

# SAP integration technology landscape and decision guide

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 12 hours (at 10 h/week: a bit over 1 week) |
| Market relevance | High - every S/4HANA programme has dozens to hundreds of interfaces; integration design is a core expectation for senior technical consultants and architects |
| Future relevance | High - SAP's API Policy (2026), the move from PI/PO to Integration Suite and event-driven patterns are changing how interfaces must be built |
| Clean Core relevance | Context dependent - released APIs and events are Level A; IDocs and classic BAPIs are Level B; custom RFC modules on SAP tables are Level C or D |
| Products and releases | S/4HANA on-premise and Private Edition 2022+, Public Edition, BTP ABAP environment, ECC (assessment and legacy) |
| Deployment models | All; public cloud and the ABAP environment allow only released interfaces |

> **Volatility warning:** Product names in this area changed in 2025 and 2026 (BTP is now SAP Business AI
> Platform; S/4HANA Cloud editions are marketed as SAP Cloud ERP and SAP Cloud ERP Private). The SAP API
> Policy was published on 2026-04-27 (SRC-INT-010). Re-check this module every quarter.

## 1. Executive summary

An SAP integration design answers five questions: **who starts the exchange, how fast the answer is
needed, how much data moves, which contract SAP guarantees, and who runs it in production**. The
technology follows from the answers, not the other way round.

The technology families an ABAP developer and architect must master are:

| Family | Members | Typical direction and style |
| --- | --- | --- |
| Remote function calls | RFC (synchronous), tRFC, qRFC, bgRFC, BAPIs as RFC-enabled function modules | System to system, mostly SAP to SAP |
| Message documents | IDoc, ALE distribution, change pointers | Asynchronous, document-based, partner profiles |
| Web services | SOAP (enterprise services, proxies), REST (plain HTTP and JSON) | Synchronous or asynchronous, any partner |
| OData | OData V2 (SAP Gateway, SEGW, CDS-based) and OData V4 (RAP) | Synchronous, entity-oriented, UI and A2A |
| Events | S/4HANA business events, RAP business events, CloudEvents through SAP Event Mesh or Advanced Event Mesh | Asynchronous notification, publish/subscribe |
| Files | Flat files, CSV, XML, SFTP, object stores | Batch, bulk, legacy partners |
| Data replication | ODP, CDS extraction with CDC, SLT, Datasphere replication flows, BDC data products | Bulk and delta data, analytics and planning (see SAP-DATA-REPLICATION-001) |

Three statements summarise the current SAP position:

1. **Use published, released APIs and events.** The SAP API Policy says that customer and third-party
   applications must not call APIs that are not published on the SAP Business Accelerator Hub or in product
   documentation, with documented exceptions such as custom ABAP interfaces in private cloud and on-premise
   (SRC-INT-009).
2. **Integration Suite is the middleware.** SAP recommends SAP Integration Suite for all new integration
   projects and the migration of PI/PO scenarios (SRC-INT-001); the NetWeaver 7.5 base of PO leaves
   mainstream maintenance at the end of 2027 (SRC-ARCH-012).
3. **Events complement APIs; they do not replace them.** S/4HANA business events are mostly notifications
   with keys; consumers read details through APIs (SRC-INT-012).

This module is the entry point to the 10-Integration folder. It gives the landscape, a decision guide with
the clean core level of each option, and the cross-cutting rules (synchronous versus asynchronous, API
versioning and lifecycle). Details live in the linked modules.

## 2. Learning objectives

After this module you can:

1. Name each SAP integration technology, its transport, its delivery guarantee and its typical use.
2. Assign a Clean Core level (A to D) to an interface design and justify it.
3. Choose between synchronous and asynchronous communication for a requirement and state the consequences
   for error handling and consistency.
4. Use a decision tree to select a technology for inbound, outbound, event and bulk data scenarios.
5. Explain what the SAP API Policy changes for third-party tools, AI agents and data extraction.
6. Explain API versioning and lifecycle for released SAP APIs and for your own custom APIs.
7. Write an interface register entry and an architecture decision for a new interface.

## 3. Prerequisites

- [Clean Core Levels A to D](../03-Clean-Core/01-clean-core-levels.md) (SAP-CC-LEVELS-001).
- [Released APIs and release contracts](../04-ABAP-Cloud/02-released-apis-and-release-contracts.md)
  (SAP-CLOUD-RELEASED-APIS-001).
- Practical experience with at least one of: IDoc processing (WE02, BD87), RFC (SM59), Gateway (SEGW,
  /IWFND/MAINT_SERVICE).

## 4. Conceptual explanation

### 4.1 The landscape at a glance

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  subgraph S4[S/4HANA]
    API[Released OData and SOAP APIs]
    RAPS[Custom RAP services]
    EVT[Business events]
    IDOC[IDoc / ALE]
    RFC[RFC / BAPI / bgRFC]
    EXT[CDS extraction / CDC]
  end
  subgraph IS[SAP Integration Suite]
    CI[Cloud Integration iFlows]
    APIM[API Management]
    EM[Event Mesh capability]
    EIC[Edge Integration Cell]
  end
  AEM[Advanced Event Mesh]
  DS[Datasphere / Business Data Cloud]
  P1[Partners, WMS, e-commerce, banks]
  SBS[Side-by-side apps: ABAP environment, CAP]

  API <--> CI
  RAPS <--> CI
  IDOC <--> CI
  RFC <--> CI
  EVT --> EM
  EVT --> AEM
  CI <--> P1
  APIM --> API
  APIM --> RAPS
  EM --> SBS
  AEM --> SBS
  API <--> SBS
  EXT --> DS
```

The middle column is the mediation layer. Direct point-to-point connections still exist (for example a
side-by-side ABAP environment app calling an S/4HANA OData API through a communication arrangement), but
mapping, routing, partner protocols and monitoring belong in the middleware.

### 4.2 Technology catalogue

The table states what SAP guarantees, not only what works technically. "Clean Core level" refers to the
**S/4HANA side of the interface** (the code or object you build or use in S/4HANA).

| Technology | Transport and style | Delivery guarantee | Typical use | Clean Core level (S/4HANA side) | Available in public cloud / ABAP environment |
| --- | --- | --- | --- | --- | --- |
| Released OData V2/V4 API (Business Accelerator Hub, communication scenario) | HTTPS, synchronous, entity-oriented | None by protocol; caller retries | Master data and document create, read, update; side-by-side apps | **A** | Yes, main inbound route |
| Custom RAP service (OData V4, Web API binding) on released objects | HTTPS, synchronous | None by protocol | Custom API where SAP has none | **A** | Yes |
| SEGW (Gateway Service Builder) project with classic ABAP | HTTPS, OData V2 | None by protocol | Existing custom Fiori and API services | **B or C** depending on what the data provider class uses (expert judgment) | No |
| Released SOAP API | HTTPS, synchronous or asynchronous (with Web Service Reliable Messaging where supported) | Asynchronous variants: exactly once (verify per service) | B2B, legacy middleware, enterprise services | **A** | Yes |
| Custom SOAP proxy (SPROXY) with classic code | HTTPS or XI protocol | Depends on PI/PO or WS-RM | PI/PO-era interfaces | **B or C** (expert judgment) | No |
| BAPI called by RFC | RFC (synchronous) | None; caller commits with BAPI_TRANSACTION_COMMIT | SAP-to-SAP, middleware, legacy | **B** when the BAPI is a nominated classic API (SRC-CC-001) | Only remote, through released destination APIs (SRC-INT-007) |
| Custom RFC function module | RFC, tRFC, qRFC, bgRFC | tRFC: exactly once; qRFC/bgRFC queues: exactly once in order | Custom SAP-to-SAP calls | **C** (reads internal objects) or **D** (writes SAP tables) | No on the provider side |
| bgRFC / bgPF | Background RFC; bgPF wraps it for ABAP Cloud | Exactly once, optionally in order | Decoupled asynchronous processing inside one system or across systems | **A** when through bgPF released APIs (SRC-INT-008) | Yes (bgPF) |
| IDoc with ALE | tRFC, file or HTTP(S) via middleware | Exactly once (tRFC); in order with serialisation or queue processing | Master data distribution, logistics documents, EDI | **B**, including IDoc extensions (SRC-CC-001) | Public cloud supports selected IDoc scenarios only (verify per scope item) |
| Change pointers | Database records written on master data change, read by BD21 | n/a | Triggers delta IDocs for master data | **B** as part of ALE (expert judgment) | No (on-stack classic) |
| S/4HANA business event / RAP business event | CloudEvents over AMQP, MQTT, HTTP via Event Mesh or AEM | At least once to queues (SRC-INT-001) | Notify other systems of state changes | **A** (SRC-RAP-002) | Yes |
| Plain REST (JSON over HTTP) outbound from ABAP Cloud | HTTPS | None by protocol | Calling third-party APIs | **A** with released HTTP client APIs (see SAP-INT-API-CONSUMPTION-001) | Yes |
| File interface (custom report with OPEN DATASET) | File system, SFTP via middleware | Depends on file handling | Banks, legacy, mass loads | **C or D** depending on what the report touches; ABAP Cloud has no application server file access (expert judgment) | No |
| CDS extraction with CDC / ODP | ODP or replication flow | Exactly once by delta queue / buffer | Analytics, planning, data platforms | **A** on released extraction views, **C** on custom views over tables (SAP-CC-DECISIONS-001) | Released extraction views only |
| ODP-RFC by third-party tools | RFC | - | Third-party ETL | **Not permitted** for customer or partner use per SAP (SRC-INT-010) | No |

> **SAP official:** The API Policy prohibits systematic large-scale data extraction or replication except
> through SAP-endorsed pathways, and prohibits bypassing API controls through intermediaries, custom code,
> proxies or gateways (SRC-INT-009). The SAP API Policy overview names ODP-RFC as the concrete interface an
> SAP Note classifies as unpermitted for customer or partner use, with a temporary suspension option until
> 2026-12-31 (SRC-INT-010).

> **Expert judgment:** The "SEGW" and "custom SOAP proxy" rows are not classified in a source read for this
> module. They are not technologies with a clean core level of their own; the level comes from the code
> inside the data provider or proxy class. SAP Note 3578329 lists frameworks and technologies by level
> (restricted; see SAP-CC-LEVELS-001). Check it before you publish a classification in your governance.

### 4.3 RFC family in one paragraph each

- **Synchronous RFC (sRFC):** the caller waits. Simple, but couples availability of both systems. Use for
  short reads and validations, never for long postings across a WAN.
- **Transactional RFC (tRFC):** the call is recorded in the sender's LUW and executed exactly once in the
  receiver. No order guarantee between calls.
- **Queued RFC (qRFC):** tRFC plus named queues; calls in the same queue run in order. Used by ALE
  serialisation, CIF to APO and many SAP-to-SAP scenarios.
- **Background RFC (bgRFC):** the successor of tRFC and qRFC with better scheduling and monitoring
  (SBGRFCMON). Units are of type t (transactional) or q (queued). bgPF builds on it for ABAP Cloud
  (SRC-INT-008).
- **BAPIs** are RFC-enabled function modules with a business object contract; most are **classic APIs
  (Level B)**, not released ABAP Cloud APIs. Details in [IDoc and RFC in a clean core world](05-idoc-rfc-in-a-clean-core-world.md).

### 4.4 OData V2 versus V4 in integration

OData is the default synchronous API protocol of S/4HANA. RAP services are OData V4 by default; most
released S/4HANA A2X APIs on the Business Accelerator Hub are still OData V2, with a growing V4 share.

| Aspect | OData V2 | OData V4 |
| --- | --- | --- |
| Main producer in S/4HANA | SAP Gateway (SEGW, CDS with `@OData.publish` in older releases), RAP V2 bindings | RAP service bindings, released V4 APIs |
| Batch | `$batch` with change sets | `$batch` with JSON format option and atomicity groups |
| Deep insert | Supported | Supported, better standardised |
| Actions and functions | Function imports | Bound and unbound actions and functions |
| Consumer from ABAP Cloud | Service consumption model, `/iwbep/cl_cp_factory_remote=>create_v2_remote_proxy` (SRC-INT-003) | Service consumption model, V4 client proxy (verify factory method in your release) |
| Recommendation | Only when a consumer or a released SAP API requires it | Default for new services (see SAP-RAP-ODATA-001) |

> **Recommended practice:** For a new custom API, publish a RAP service with an OData V4 **Web API**
> binding, not a UI binding, wrap it in a communication scenario, and expose it through API Management when
> external partners consume it. A Web API binding has no UI annotations and is the integration contract.

### 4.5 Synchronous versus asynchronous

| Criterion | Synchronous (OData, SOAP sync, sRFC) | Asynchronous (events, IDoc, tRFC/bgRFC, queues, SOAP async) |
| --- | --- | --- |
| Caller needs the result to continue | Yes | No |
| Coupling of availability | Both systems must be up | Receiver may be down; middleware or queue buffers |
| Error handling | Immediate error to the caller | Monitoring, retry and reprocessing needed |
| Consistency | Can be checked immediately | Eventual consistency; reconciliation needed |
| Throughput under load | Limited by the slowest system | Smoothed by queues |
| Ordering | Implicit per call | Must be designed (EOIO, queues, sequence numbers) |
| Typical SAP example | Availability check from e-commerce, price simulation | Goods movement to WMS, business partner replication, purchase order to supplier |

> **Expert judgment:** Default to asynchronous for anything that crosses a company boundary or a WAN, posts
> a document, or can wait more than a few seconds. Use synchronous only when a user or a process step is
> actually blocked until the answer arrives. Most "real-time" requirements are "within minutes" when you ask
> the business.

### 4.6 Quality of service vocabulary

Cloud Integration and PI/PO use three quality of service levels (SRC-INT-001):

| QoS | Meaning | SAP technologies that implement it |
| --- | --- | --- |
| BE (best effort) | Synchronous; sender waits | sRFC, synchronous SOAP, OData |
| EO (exactly once) | Asynchronous, no order | tRFC, bgRFC type t, IDoc via tRFC, SOAP with WS-RM, JMS queues |
| EOIO (exactly once in order) | Asynchronous, ordered per queue | qRFC, bgRFC type q, serialised IDocs, ordered JMS queues |

> **Technical restriction:** "Exactly once" is only true between the two endpoints that share the protocol.
> Once a message leaves for a REST endpoint without idempotency support, you are back to at-least-once or
> at-most-once. Design idempotent receivers (see [integration patterns](07-integration-patterns-error-handling-monitoring.md)).

### 4.7 API versioning and lifecycle

**Released SAP APIs.** SAP publishes APIs with a state on the Business Accelerator Hub (active, deprecated,
decommissioned) and names successors in the documentation. The API Policy states that deprecation schedules
are set in product documentation and on the hub, not in the policy itself (SRC-INT-009). ABAP-level released
objects (C1 contract) can be deprecated with a successor in the Cloudification Repository (SRC-CLOUD-004).

> **Unverified:** A specific minimum support period for deprecated S/4HANA Cloud APIs (often quoted as two
> years in third-party summaries) was not confirmed from an SAP document in this research. Check the API's
> page on the Business Accelerator Hub and the product documentation.

**Your own APIs.** Apply the same discipline:

| Rule | How in S/4HANA / ABAP Cloud |
| --- | --- |
| Version in the contract, not only in documentation | New service binding version or new service for breaking changes; RAP service bindings support versions (verify per release) |
| Additive changes are non-breaking | New optional fields, new entities, new actions |
| Breaking changes need a new major version | Renamed or removed fields, changed semantics, changed keys |
| Publish a deprecation date | In the API Management developer portal and interface register |
| Run old and new in parallel | Two bindings or two API proxies until consumers have moved |
| Measure usage before retiring | API Management analytics, gateway logs, Cloud ALM |

### 4.8 What changed in 2026: the SAP API Policy

The SAP API Policy (version v.4.2026a) is the first SAP-wide policy statement on API use (SRC-INT-009,
SRC-INT-010):

- **Published APIs only** for customer and third-party applications, with documented exceptions (custom ABAP
  interfaces in private cloud and on-premise are named as such an exception).
- **No circumvention** of API controls through intermediaries, custom code, proxies or gateways.
- **Large-scale extraction** only through SAP-endorsed pathways; limits for bulk extraction are set in product
  documentation.
- **AI agents** that plan and execute sequences of API calls are allowed only within SAP-endorsed
  architectures; the overview deck names A2A and MCP, and MCP Gateway in Integration Suite (SRC-INT-010).
- **Existing integrations** that use published APIs for their documented purpose are not expected to be
  affected (SRC-INT-010).

> **Expert judgment:** For a brownfield on-premise customer, the policy mostly matters in three places:
> third-party ETL tools that use ODP-RFC, AI agents built outside SAP's endorsed architecture that call
> S/4HANA directly, and custom RFC wrappers written to give a third-party product access to internal data
> (which could count as circumvention). Custom RFC and OData interfaces for your own integration remain
> allowed on-premise, but their Clean Core level is still C or D if they touch internal objects.

## 5. Internal working and architecture

### 5.1 Where each technology runs in the ABAP stack

| Technology | Runtime components | Key monitors |
| --- | --- | --- |
| RFC, tRFC, qRFC | RFC layer, gateway (`sapgw`), SM59 destinations | SM58 (tRFC), SMQ1/SMQ2 (qRFC), ST22 |
| bgRFC / bgPF | bgRFC scheduler, inbound/outbound destinations (SBGRFCCONF) | SBGRFCMON |
| IDoc / ALE | Partner profiles (WE20), ports (WE21), distribution model (BD64), change pointers (BD50, BD61, BD21) | WE02/WE05, BD87, SM58 |
| SOAP | SOA Manager (SOAMANAGER), Web Service Runtime | SRT_MONI, SRT_UTIL, SRT_LOG |
| OData | SAP Gateway (hub and backend components), ICF | /IWFND/ERROR_LOG, /IWBEP/ERROR_LOG, /IWFND/TRACES |
| Events | Enterprise Event Enablement channels (/IWXBE/CONFIG), outbound and inbound bindings (SRC-INT-011) | Event monitor (verify transaction in your release) |
| Communication management (ABAP Cloud) | Communication scenarios, systems, users, arrangements | Fiori apps for communication management; application logs |

### 5.2 Request path from the outside world

```mermaid
sequenceDiagram
  participant P as Partner system
  participant APIM as API Management
  participant CI as Cloud Integration
  participant CC as Cloud Connector
  participant GW as S/4HANA ICF / Gateway
  participant BO as RAP BO or BAPI
  P->>APIM: HTTPS + OAuth token
  APIM->>APIM: Verify token, quota, spike arrest
  APIM->>CI: Forward to iFlow (optional)
  CI->>CI: Map partner format to SAP API format
  CI->>CC: Call on-premise virtual host
  CC->>GW: Principal propagation or technical user
  GW->>BO: OData request -> EML / BAPI
  BO-->>GW: Result or messages
  GW-->>CI: HTTP status + payload
  CI-->>APIM: Mapped response
  APIM-->>P: Response
```

For a public cloud or Private Edition system reachable from the internet through SAP-managed networking,
the Cloud Connector hop disappears; the communication arrangement still controls authentication.

## 6. Business use cases

| Business need | Recommended technology | Why |
| --- | --- | --- |
| Send purchase orders to suppliers (EDI) | IDoc ORDERS or released SOAP/OData API + Integration Suite B2B (Integration Advisor, Trading Partner Management) | Partner formats, mapping guidelines, exactly-once |
| Replicate article master (generic and variant articles) to a POS or e-commerce platform | Business events for "changed" + API read, or IDoc ARTMAS for existing interfaces | Notification plus pull keeps payloads small; IDoc is Level B and acceptable |
| Real-time availability check from web shop | Synchronous released API or custom RAP query exposed through API Management | User is waiting |
| Goods receipt from a warehouse management system | Asynchronous inbound API call through Integration Suite with retry, or IDoc WMMBXY in existing landscapes | Receiver must not block the WMS |
| Supply and demand data to IBP | CI-DS, Integration Suite, RTI for order-based planning (see SAP-CDS-CDC-001 section 4.7) | Planning-specific integration tools |
| Finance data to a data platform | Datasphere replication flows or BDC data products (see SAP-DATA-REPLICATION-001) | Bulk and delta, endorsed pathway |
| Notify a side-by-side approval app when a purchase requisition is created | Business event to Event Mesh, app subscribes | Loose coupling, Level A |

## 7. Technical use cases

- Replacing a custom RFC that reads `MARA`/`MARC` for a middleware with a released product API or a custom
  RAP query on released CDS views.
- Moving a PI/PO SOAP scenario to Cloud Integration with the Migration Assessment and Migration Tool
  (SRC-INT-001).
- Converting a nightly file export of open purchase orders into a CDS extraction view with CDC.
- Adding a business event to a custom RAP BO so that downstream systems no longer poll.
- Placing API Management in front of S/4HANA OData APIs to give partners keys, quotas and analytics.

## 8. Step-by-step: designing a new interface

1. **Capture the requirement** in the interface register: business process, sender, receiver, trigger,
   frequency, volume per run and peak, latency, data classification, error owner.
2. **Search for SAP standard content first**: Business Accelerator Hub for released APIs and events, SAP
   standard iFlow packages in Integration Suite, IDoc message types, SAP-delivered extraction views.
3. **Choose the style**: synchronous only if a caller is blocked; event if many receivers need to know;
   asynchronous message otherwise; replication for bulk data.
4. **Choose the technology** with the decision guide in section 11.
5. **Determine the Clean Core level** of the S/4HANA side and record it.
6. **Design security**: technical or business user, OAuth, certificates, principal propagation
   (see SAP-INT-SECURITY-001).
7. **Design reliability**: idempotency key, retries, ordering, dead-letter handling, reconciliation
   (see SAP-INT-PATTERNS-001).
8. **Design monitoring**: who sees errors, where, and how they reprocess (Cloud ALM, AIF, SRT_MONI, BD87).
9. **Write the architecture decision** (section 9.2) and get it reviewed.
10. **Build, test with production-like volumes, and document the runbook.**

## 9. Code examples

### 9.1 Interface register entry

| Attribute | Value |
| --- | --- |
| SAP product | Any (documentation artefact) |
| Target release | n/a |
| ABAP language version | n/a |
| Deployment model | All |
| Required objects | None |
| Required released APIs | API_PRODUCT_SRV (example of a released product master API; verify name and version on the Business Accelerator Hub) |
| Clean Core | Records the level of the S/4HANA side |
| Known limitations | Field names are a suggestion, not a standard |
| Verification | Illustrative or pseudocode |

```yaml
# interface-register/INT-0042.yaml  (example custom artefact, synthetic data)
id: INT-0042
name: Article master to e-commerce platform
business_process: Retail assortment publication
direction: outbound
sender: S/4HANA (Retail)
receiver: E-commerce platform (third party)
trigger: event              # event | schedule | user action | partner call
style: asynchronous         # synchronous | asynchronous | replication
technology:
  notify: "S/4HANA business event, product changed (verify event type on the hub)"
  read: "Released product API, OData (verify)"
  middleware: "SAP Integration Suite, Cloud Integration"
volume:
  per_day: 25000
  peak_per_hour: 8000
latency_target: "15 minutes"
ordering: "per article; older versions must not overwrite newer ones"
idempotency_key: "article number + change timestamp"
clean_core_level: A
security:
  inbound_to_s4: "OAuth 2.0 client credentials, communication user"
  partner: "API key + OAuth via API Management"
error_owner: "Retail master data team"
monitoring: ["Cloud Integration message monitor", "SAP Cloud ALM integration monitoring"]
reconciliation: "Daily count of active articles per sales channel, S/4HANA vs platform"
decision_record: ADR-INT-0042
```

### 9.2 Architecture decision record for the same interface

| Attribute | Value |
| --- | --- |
| SAP product | Any |
| Target release | n/a |
| ABAP language version | n/a |
| Deployment model | All |
| Required objects | None |
| Required released APIs | None |
| Clean Core | Documents the decision |
| Known limitations | Template, adapt to your ADR format |
| Verification | Illustrative or pseudocode |

```markdown
# ADR-INT-0042: Article master to e-commerce via event + API pull

## Context
Today a custom RFC (Z_READ_ARTICLE_FULL) is called every 30 minutes by middleware and reads
MARA, MARC, MVKE, WLK1 directly. Clean Core level C. The e-commerce team needs changes
within 15 minutes; volume peaks at 8,000 changes per hour during season changes.

## Options
1. Keep the RFC (level C), add change pointers for delta.
2. IDoc ARTMAS with change pointers (level B), mapped in Integration Suite.
3. Business event "product changed" + released product API read (level A).

## Decision
Option 3 for the steady state. Option 2 as fallback for site-specific listing data that
the released API does not expose (gap recorded in the clean core exception register).

## Consequences
+ No custom code in S/4HANA for the main flow; upgrade-stable.
+ Receivers can be added without touching S/4HANA.
- Event payload contains keys only: one API read per event; API Management quota needed.
- Order of events is not guaranteed across queues: receiver compares change timestamps.
- Requires Event Mesh capability or Advanced Event Mesh licence.
```

### 9.3 OData V2 and V4 calls to the same kind of resource

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA (any edition) |
| Target release | Service-dependent |
| ABAP language version | n/a (HTTP) |
| Deployment model | All |
| Required objects | Example custom RAP service ZUI_SEASON_O4 (example custom object) |
| Required released APIs | API_PURCHASEORDER_PROCESS_SRV (V2) as an example of a released API name; verify on the Business Accelerator Hub |
| Clean Core | Level A (released API; custom RAP service on released objects) |
| Known limitations | Host names, service paths and entity names are placeholders |
| Verification | Illustrative or pseudocode |

```http
### OData V2 - read one purchase order with items (released API, V2 path pattern)
GET https://s4.example.com/sap/opu/odata/sap/API_PURCHASEORDER_PROCESS_SRV/A_PurchaseOrder('4500000001')?$expand=to_PurchaseOrderItem
Accept: application/json
Authorization: Bearer <token>

### OData V4 - read one season with its articles (custom RAP Web API binding, V4 path pattern)
GET https://s4.example.com/sap/opu/odata4/sap/zapi_season_o4/srvd_a2x/sap/zapi_season/0001/Season('SS27')?$expand=_Article($select=Article,Category)
Accept: application/json
Authorization: Bearer <token>

### OData V4 - bound action on a RAP BO
POST https://s4.example.com/sap/opu/odata4/sap/zapi_season_o4/srvd_a2x/sap/zapi_season/0001/Season('SS27')/com.sap.gateway.srvd_a2x.zapi_season.v0001.release
Content-Type: application/json
If-Match: W/"20261215093000"
Authorization: Bearer <token>

{}
```

### 9.4 A CloudEvent as it reaches a subscriber

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA (event producer), Event Mesh or Advanced Event Mesh |
| Target release | Event-dependent |
| ABAP language version | n/a |
| Deployment model | All S/4HANA editions |
| Required objects | None |
| Required released APIs | Business partner changed event (type name as shown in SRC-INT-012) |
| Clean Core | Level A |
| Known limitations | Attribute values are illustrative; the `data` structure differs per event |
| Verification | Illustrative or pseudocode |

```json
{
  "specversion": "1.0",
  "type": "sap.s4.beh.businesspartner.v1.BusinessPartner.Changed.v1",
  "source": "/default/sap.s4.beh/S4HCLNT100",
  "id": "6f1c2a8e-5b1d-4c0e-9a77-2f0e8b3c9d41",
  "time": "2026-12-15T09:30:12Z",
  "datacontenttype": "application/json",
  "data": {
    "BusinessPartner": "1000123"
  }
}
```

## 10. Explanation of the code

- **9.1** turns the five design questions into fields. `idempotency_key`, `ordering` and `reconciliation`
  are the fields most often missing in real registers and the ones that decide whether an interface
  survives production.
- **9.2** shows the expected form of an integration decision: options with their clean core level, a
  decision, and consequences including the negative ones (quota, ordering, licence).
- **9.3** shows the URL patterns: V2 under `/sap/opu/odata/sap/<service>`, V4 under
  `/sap/opu/odata4/...` with service group and version (see SAP-RAP-ODATA-001). The bound action call
  carries an ETag in `If-Match`, which a RAP BO with an ETag field requires for modifying operations.
- **9.4** follows the CloudEvents attribute set (`id`, `source`, `specversion`, `type` required)
  (SRC-INT-013). The payload holds only the key, which is the notification style of most S/4HANA business
  events (SRC-INT-012). A consumer must read details through the business partner API.

## 11. Diagrams: the decision guide

### 11.1 Master decision tree

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  A[New integration requirement] --> B{Bulk data for analytics,<br/>planning or AI?}
  B -- yes --> B1[Replication: CDS extraction/CDC,<br/>replication flows, BDC data products<br/>see SAP-DATA-REPLICATION-001]
  B -- no --> C{Does a caller wait<br/>for the result?}
  C -- yes --> D{Released SAP API<br/>covers it?}
  D -- yes --> D1[Released OData/SOAP API - Level A<br/>API Management for external callers]
  D -- no --> D2[Custom RAP service OData V4 Web API<br/>on released objects - Level A<br/>wrapper if gaps - Level B/C]
  C -- no --> E{Do several receivers need<br/>to know about a change?}
  E -- yes --> E1[Business event or RAP event - Level A<br/>Event Mesh / Advanced Event Mesh<br/>receivers read details via API]
  E -- no --> F{Existing standard IDoc<br/>and partner expects IDoc/EDI?}
  F -- yes --> F1[IDoc/ALE - Level B<br/>Integration Suite B2B for EDI]
  F -- no --> G{SAP-to-SAP asynchronous,<br/>same landscape?}
  G -- yes --> G1[bgRFC/bgPF or released async API<br/>avoid new custom RFC on tables]
  G -- no --> H[Asynchronous message via Integration Suite<br/>calling released API inbound - Level A]
```

### 11.2 Clean Core level of common interface designs

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  A[Level A] --- A1[Released OData/SOAP API]
  A --- A2[Custom RAP OData V4 on released views/BOs]
  A --- A3[Business events, RAP events]
  A --- A4[Outbound HTTP/SOAP/RFC calls from ABAP Cloud]
  B[Level B] --- B1[IDoc incl. extensions]
  B --- B2[Classic BAPI nominated as classic API]
  C[Level C] --- C1[Custom RFC or SEGW reading SAP tables]
  C --- C2[Custom CDS extraction view over SAP tables]
  D[Level D] --- D1[Custom RFC writing SAP tables]
  D --- D2[Interface logic in modifications or implicit enhancements]
```

## 12. Best practices

1. **Search before you build:** Business Accelerator Hub, SAP standard iFlow content and IDoc message types
   first.
2. **One owner per interface**, recorded in the register, with an on-call path.
3. **Middleware for mediation**, S/4HANA for business logic. Do not put partner mappings into ABAP.
4. **Asynchronous by default** for postings and cross-company flows.
5. **Every asynchronous receiver is idempotent.** Use a business key plus a version or timestamp.
6. **Publish custom APIs as Web API bindings** inside communication scenarios, with a version.
7. **Use API Management** for every API that leaves the company network.
8. **Record the clean core level** of each interface and review Level C and D interfaces before upgrades.
9. **Monitor centrally** (Cloud ALM, Integration Suite monitor, AIF) and define who reprocesses.
10. **Reconcile** high-value flows with counts and sums per period.

## 13. Common mistakes

| Mistake | Consequence | Better |
| --- | --- | --- |
| Choosing the technology the team knows (custom RFC) | Level C/D debt, no monitoring | Decision guide and register |
| Synchronous call chains across three systems | Timeouts, partial postings | Asynchronous with compensation |
| Event payloads used as full data replication | Large events, ordering problems | Notification plus API read, or replication |
| No idempotency on inbound APIs | Duplicate documents after retries | Idempotency key and duplicate check |
| Treating IDoc as "legacy that must go" | Costly rewrites with no business value | Keep stable IDoc flows; they are Level B |
| Third-party ETL with ODP-RFC | Policy violation, blocked by patch | Endorsed pathways (SAP-DATA-REPLICATION-001) |
| API Management missing for partners | No quotas, no key rotation, no analytics | API proxy per partner product |

## 14. Anti-patterns

- **Database-level integration:** a third-party tool reading S/4HANA tables through a database connection.
  Unsupported for writes, bypasses authorizations, and conflicts with the API Policy for extraction.
- **The universal RFC:** one function module that takes a table name and returns rows
  (`RFC_READ_TABLE`-style). Bypasses authorizations on business level and exposes internal structures.
- **Point-to-point spaghetti:** every system connected to every other without middleware or register.
- **Chatty APIs:** a receiver calling one OData entity per field or per line item instead of `$expand` or
  `$batch`.
- **Hidden synchronous dependency:** a BAdI in the posting path calling an external system synchronously.

## 15. Performance considerations

- Size interfaces with **peak** volume (season change, period close, mass price change), not averages.
- For OData, use `$select`, `$expand`, server-side paging and `$batch`; avoid per-row calls.
- For events, expect bursts after mass changes; the receiver must be able to drain a queue.
- For IDoc, use packet sizes and parallel processing in BD87/RBDAPP01 settings appropriate to volume.
- For bgRFC, configure queue scheduling and parallelism (SBGRFCCONF) to avoid starvation.
- Do not use APIs for bulk analytics loads; use replication.

## 16. Security considerations

- Technical (communication) users for system-to-system calls; business users with principal propagation
  when the user's authorizations must apply. See [integration security](06-integration-security-and-identity.md).
- OAuth 2.0 or certificates over basic authentication wherever the scenario supports it.
- Authorization checks inside custom APIs (RAP authorization control, `AUTHORITY-CHECK` in classic code).
- Data classification per interface: personal data needs purpose, minimisation and logging.

## 17. Testing strategies

| Test type | What to test | Tooling |
| --- | --- | --- |
| Contract test | Request and response structures against the API spec | API spec (EDMX, OpenAPI, AsyncAPI), Postman or similar |
| Unit test | Mapping logic, idempotency checks | ABAP Unit, Groovy script tests in Cloud Integration |
| Integration test | End-to-end with real middleware | Test tenant, test partner endpoints |
| Volume test | Peak load, queue drain | Generated test messages |
| Failure test | Receiver down, duplicate message, out-of-order message, expired certificate | Fault injection |
| Reconciliation test | Counts and sums match | Reconciliation report |

## 18. Debugging and troubleshooting

| Symptom | First place to look |
| --- | --- |
| HTTP 401/403 on inbound API | Communication arrangement, user, OAuth client, roles |
| HTTP 500 on OData | /IWFND/ERROR_LOG and /IWBEP/ERROR_LOG, ST22 |
| tRFC hanging | SM58; receiver availability; locks |
| qRFC/bgRFC queue stuck | SMQ1/SMQ2, SBGRFCMON; first failed unit blocks the queue |
| IDoc status 51 | WE02, BD87, application log of the inbound function module |
| SOAP error | SRT_MONI, SRT_UTIL error log |
| Event not received | Channel status (/IWXBE/CONFIG), outbound binding, queue subscription in Event Mesh |

## 19. Alternatives and trade-offs

| Decision | Option 1 | Option 2 | Trade-off |
| --- | --- | --- | --- |
| Master data to many systems | IDoc with change pointers | Event + API | IDoc: mature, Level B, heavy; event: Level A, needs API reads |
| Custom inbound API | RAP OData V4 | SOAP proxy | RAP: Level A, modern; SOAP: partner expectations, WS-RM |
| Middleware | Integration Suite (cloud) | Edge Integration Cell (customer-managed runtime) | Latency and data residency versus operations effort |
| Large data | Replication flow | API pagination | Replication: built for volume; API: simpler, but policy and performance limits |

## 20. Real-world enterprise scenarios

**Retail article and price publication.** A fashion retailer publishes generic articles with variants,
listing per store and sales prices to POS and e-commerce. The legacy design used three custom RFCs on
`MARA`, `WLK1` and `KONP` (Level C) called by PI every 15 minutes. The target design: business events for
product changes, released product and price APIs where they cover the data, and ARTMAS/WP_PLU IDocs (Level
B) for the store-specific parts the APIs did not cover. Integration Suite holds all mappings. Result: no
Level C code for the main flow, and a documented gap list reviewed each release.

**Purchasing with suppliers.** Purchase orders go out as IDoc ORDERS through Integration Suite B2B to EDI
partners (Integration Advisor mapping guidelines) and as a released purchase order API read for a supplier
portal. Order confirmations come back as IDoc ORDRSP. The architecture team kept the IDocs (Level B) and
invested instead in monitoring through Cloud ALM and reprocessing rules.

**Supply chain exception notifications.** A side-by-side RAP app on the ABAP environment subscribes to
delivery and stock events, reads details through released APIs, and raises exceptions for planners.
No code in S/4HANA; Level A end to end.

## 21. Hands-on exercises

1. Pick five existing interfaces in a system you know. Fill the register template (9.1) for each and assign
   a clean core level.
2. For one Level C interface, design a Level A or B replacement and write an ADR (9.2).
3. Browse the Business Accelerator Hub for the events of one business object you work with (for example
   purchase order or product) and note whether they are notification or data events.
4. Draw the request path (section 5.2) for one inbound API in your landscape, including users and
   certificates.

## 22. Exercises with reference solutions

**Exercise A.** A WMS sends goods receipts for inbound deliveries. Volume: 40,000 per day, peaks of 5,000
per hour. The WMS cannot retry reliably. Which design?

*Solution:* Asynchronous. The WMS posts to Integration Suite (JMS queue, EO), which calls a released
inbound delivery or goods movement API in S/4HANA with retries and an idempotency key (WMS document number).
Errors go to an alert and a reprocessing queue. If the landscape already runs IDoc WMMBXY or SHPCON, keep
the IDoc (Level B) and focus on monitoring. Avoid a synchronous call from the WMS.

**Exercise B.** A data science team wants all sales order items of the last five years daily in a cloud data
platform through their ETL tool, which uses ODP-RFC. What do you advise?

*Solution:* The ODP-RFC path is classified by SAP as unpermitted for third-party use (SRC-INT-010). Offer
endorsed pathways: Datasphere replication flows from a released extraction view or BDC data products with
BDC Connect to the platform (see SAP-DATA-REPLICATION-001). Record the decision.

**Exercise C.** Classify: (1) custom RAP OData V4 service on `I_PurchaseOrderAPI01`; (2) SEGW service whose
DPC reads `EKPO`; (3) inbound IDoc ORDRSP with a custom segment; (4) custom RFC that updates `EKET`.

*Solution:* (1) A, if the view is released for your use (verify C1 state). (2) C. (3) B (SRC-CC-001).
(4) D.

## 23. Interview questions and answers

1. **What decides between synchronous and asynchronous?** Whether a caller is blocked until the result
   arrives. Everything else (posting, cross-company, can wait) is asynchronous, because it decouples
   availability and allows retries.
2. **What is the difference between tRFC, qRFC and bgRFC?** tRFC: exactly once, no order. qRFC: exactly once
   in order per queue. bgRFC: successor framework with better scheduling and monitoring, supports both types;
   bgPF builds on it for ABAP Cloud.
3. **Is IDoc compatible with clean core?** Yes at Level B, including IDoc extensions, according to an SAP
   author (SRC-CC-001). Replace IDoc only when the partner or process changes, not for clean core alone.
4. **When would you use events instead of APIs?** When several receivers must react to a state change and the
   producer should not know them. Events usually carry keys; receivers read details through APIs.
5. **What does the SAP API Policy change for an on-premise customer?** It makes published APIs the norm,
   restricts large-scale extraction to endorsed pathways (ODP-RFC by third-party tools is the named example),
   and governs AI agent access. Custom ABAP interfaces on-premise remain possible as a documented exception.
6. **OData V2 or V4 for a new custom API?** V4 through RAP with a Web API binding; V2 only when a consumer
   requires it.
7. **What does EOIO mean and where do you get it in SAP?** Exactly once in order; qRFC queues, bgRFC queued
   units, serialised IDocs, ordered JMS queues in Cloud Integration.
8. **How do you version a custom API?** Additive changes in place; breaking changes as a new service binding
   version or service; parallel run; deprecation date; usage measured in API Management.
9. **Why is a generic table-read RFC an anti-pattern?** It bypasses business-level authorization, exposes
   internal structures (Level C at best), and can be seen as circumvention of API controls.
10. **What goes into an interface register?** Owner, sender, receiver, trigger, style, technology, volume,
    latency, ordering, idempotency key, security, clean core level, monitoring, reconciliation.
11. **Where do mappings belong?** In the middleware. S/4HANA exposes business semantics through APIs;
    partner formats are mapped in Integration Suite.
12. **How do you handle a receiver that cannot process messages out of order?** EOIO queues per business
    key, or version/timestamp checks in the receiver so that older messages are ignored.

## 24. Mastery checklist

- [ ] I can list each SAP integration technology with its guarantee and clean core level.
- [ ] I can apply the decision tree to a new requirement and defend the result.
- [ ] I can explain the API Policy's effect on ODP-RFC, third-party tools and AI agents.
- [ ] I can write an interface register entry and an ADR for an interface.
- [ ] I can explain API versioning for SAP APIs and for my own APIs.
- [ ] I can name the monitor for each technology.

## 25. Related topics

- [SAP Integration Suite](02-sap-integration-suite.md) (SAP-INT-SUITE-001)
- [API consumption and exposure from ABAP Cloud](03-abap-cloud-api-consumption.md) (SAP-INT-API-CONSUMPTION-001)
- [Event-driven architecture with S/4HANA](04-event-driven-architecture.md) (SAP-INT-EVENTS-001)
- [IDoc and RFC in a clean core world](05-idoc-rfc-in-a-clean-core-world.md) (SAP-INT-IDOC-RFC-001)
- [Integration security](06-integration-security-and-identity.md) (SAP-INT-SECURITY-001)
- [Patterns, error handling and monitoring](07-integration-patterns-error-handling-monitoring.md) (SAP-INT-PATTERNS-001)
- [Extraction and replication decision matrix](../11-Data-Analytics/05-extraction-and-replication-decision-matrix.md) (SAP-DATA-REPLICATION-001)
- [Clean core decision trees, scenario 6.8](../03-Clean-Core/03-clean-core-decision-trees.md) (SAP-CC-DECISIONS-001)
- [RAP OData V4](../06-RAP/08-odata-v4-and-fiori-elements.md) (SAP-RAP-ODATA-001), [RAP business events](../06-RAP/07-business-events.md) (SAP-RAP-EVENTS-001)

## 26. Official documentation and references

- SAP Learning, Exploring SAP Integration Suite Capabilities (SRC-INT-001).
- SAP API Policy v.4.2026a (SRC-INT-009) and SAP API Policy overview deck (SRC-INT-010).
- ABAP Extensibility Guide, August 2025 update, with author replies on IDoc (SRC-CC-001).
- PI/PO maintenance (SRC-ARCH-012).
- Business events in RAP (SRC-RAP-002); event processing on-premise tutorial (SRC-INT-011).
- Events in the SAP ecosystem (SRC-INT-012); CloudEvents specification (SRC-INT-013).
- Background Processing Framework (SRC-INT-008); Cloudification Repository (SRC-CLOUD-004).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: Medium-High for the landscape and policy statements; Medium for level classifications marked
  as expert judgment.
- Verified against: SRC-INT-001, SRC-INT-009, SRC-INT-010, SRC-INT-011, SRC-INT-012, SRC-CC-001, SRC-ARCH-012.
- Not verified: clean core level of SEGW and custom SOAP proxies (depends on code; SAP Note 3578329 not read);
  minimum deprecation period for released cloud APIs; exact release in which OData V4 client proxies are
  available in ABAP Cloud on-premise; public cloud IDoc scope; service and event names used as examples
  (check each on the Business Accelerator Hub).
