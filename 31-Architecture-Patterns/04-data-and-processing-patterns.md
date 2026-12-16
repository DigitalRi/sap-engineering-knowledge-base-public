---
id: SAP-PATTERN-DATA-001
title: "Data and processing patterns: CQRS-style read model with CDS, data product consumption, replication vs federation, background processing with application jobs and bgPF"
domain: PATTERN
type: catalogue
difficulty: advanced
priority: P1
prerequisites:
  - SAP-PATTERN-CATALOGUE-001
  - SAP-CDS-VDM-001
  - SAP-CDS-CDC-001
related_topics:
  - SAP-PATTERN-CATALOGUE-001
  - SAP-PATTERN-EXTENSION-001
  - SAP-PATTERN-INTEGRATION-001
  - SAP-CDS-VDM-001
  - SAP-CDS-CDC-001
  - SAP-CDS-ANALYTICS-001
  - SAP-HANA-PUSHDOWN-001
  - SAP-HANA-SQL-ANALYSIS-001
  - SAP-RAP-BEHAVIOR-001
  - SAP-EA-NFR-001
  - SAP-EA-ADR-001
  - SAP-RADAR-OVERVIEW-001
deployment_models: [S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD, BTP_ABAP_ENVIRONMENT]
minimum_release: "Application jobs: ABAP Platform 2021 or higher on-premise; bgPF: 2023; Business Data Cloud: subscription-based (see each pattern)"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: semiannual
volatility: moderate
estimated_hours: 4
tags: [architecture-patterns, cqrs, cds, read-model, data-products, business-data-cloud, datasphere, replication, federation, application-jobs, bgpf]
aliases: [read model, data products, replication vs federation, background jobs]
sources: [SRC-CDS-009, SRC-CDS-010, SRC-CDS-012, SRC-PATTERN-001, SRC-PATTERN-002, SRC-PATTERN-003, SRC-PATTERN-006, SRC-PATTERN-013, SRC-PATTERN-014, SRC-ARCH-008, SRC-HANA-001]
---

# Data and processing patterns (P13-P16)

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 4 hours |
| Market relevance | High - read performance, analytics feeds and background processing appear in most S/4HANA projects (judgment) |
| Future relevance | High - SAP Business Data Cloud and data products change how analytics data leaves S/4HANA (SRC-PATTERN-013) |
| Clean Core relevance | Level A when built on released CDS views, released APIs and SAP-managed data products |
| Products and releases | S/4HANA 2021+ (application jobs), 2023+ (bgPF), SAP Datasphere, SAP Business Data Cloud, SAP Databricks |
| Deployment models | See each pattern |

---

## P13 CQRS-style read model with CDS

**Context.** A worklist or report reads large volumes (thousands of proposals with
aggregated stock and sales figures), while changes affect single documents. Loading the
transactional RAP model for reading is slow and couples read and write concerns.

**Problem.** How do you serve fast, flexible reads without compromising the transactional
model?

**Forces.** Performance and flexibility of reads versus a second model to maintain; real-time
data versus precomputed data.

**Solution.** Separate the read side from the write side, in the spirit of Command Query
Responsibility Segregation (CQRS, described by Fowler together with related event patterns,
SRC-PATTERN-006). In S/4HANA this is usually **not** a separate database: the read model is a
set of CDS view entities (or analytical CDS queries) evaluated on the same HANA tables, with
code pushdown ([SAP-HANA-PUSHDOWN-001](../07-HANA-Performance/01-code-pushdown.md)). Writes
go through the RAP BO; reads go through read-only CDS-based services or analytical queries.
Build the read model on released CDS views and on your own custom tables to stay Level A
([SAP-CDS-VDM-001](../05-CDS/05-vdm-and-released-cds-views.md), SRC-CDS-012). Only when the
read side has different scale or must combine several systems, materialise it elsewhere (P15).

**Clean Core level.** A on released views and custom tables; C if built on non-released SAP
tables or views.

**SAP technologies.** CDS view entities, analytical CDS (cubes, queries), custom entities for
computed reads, read-only OData V4 services, SAP Fiori elements list reports or analytical
apps.

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  subgraph WRITE[Command side]
    UIW[Object page] --> BO[RAP BO<br/>ZR_REPL_PROPOSAL]
    BO --> T[(Custom tables)]
  end
  subgraph READ[Query side]
    UIR[Worklist / analytics] --> RS[Read-only service]
    RS --> RV[CDS read model<br/>ZC_REPL_WORKLIST]
    RV --> T
    RV --> REL[Released CDS views<br/>stock, product]
  end
```

Illustrative read model over example custom tables, with aggregation pushed down to HANA.

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA or SAP BTP ABAP environment |
| Target release | S/4HANA 2022 or higher |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, BTP_ABAP_ENVIRONMENT |
| Required objects | Example custom objects ZI_REPL_PROPOSAL, ZI_REPL_PROPOSAL_ITEM |
| Required released APIs | None (joins to released SAP views would be added per target release) |
| Clean Core | Level A |
| Known limitations | No access control shown; add a DCL role; currency/unit handling simplified |
| Verification | Illustrative or pseudocode |

```sql
@EndUserText.label: 'Replenishment worklist (read model)'
@AccessControl.authorizationCheck: #CHECK
define view entity ZC_REPL_WORKLIST
  as select from ZI_REPL_PROPOSAL as Proposal
    inner join   ZI_REPL_PROPOSAL_ITEM as Item
      on Item.ProposalUUID = Proposal.ProposalUUID
{
  key Proposal.ProposalUUID,
      Proposal.MerchandiseCategory,
      Proposal.Site,
      Proposal.Status,
      count( * )                as ItemCount,
      @Semantics.quantity.unitOfMeasure: 'Unit'
      sum( Item.ProposedQuantity ) as TotalQuantity,
      Item.Unit
}
group by Proposal.ProposalUUID, Proposal.MerchandiseCategory,
         Proposal.Site, Proposal.Status, Item.Unit
```

**Example.** Buyers filter 5,000 open proposals by category and site in a list report built
on the read model; opening one proposal switches to the transactional object page.

**Consequences.**
- (+) Fast reads through pushdown; transactional model stays lean; separate authorisation and
  tuning for reads.
- (-) Two models to keep consistent in meaning; complex CDS needs performance analysis
  ([SAP-HANA-SQL-ANALYSIS-001](../07-HANA-Performance/02-sql-performance-analysis.md),
  SRC-HANA-001).

**When not to use.** Simple CRUD apps where the RAP projection already reads efficiently;
cross-system analytics (use P14/P15).

**Related patterns.** P01, P15, P14.

---

## P14 Data product consumption

**Context.** Analytics, planning or AI use cases need S/4HANA data outside the transactional
system. Traditionally each project built extractors and pipelines.

**Problem.** How do you consume curated, governed SAP business data for analytics without
building and maintaining custom extraction?

**Forces.** Speed and governance versus flexibility of custom models; cost of subscriptions
versus cost of own pipelines; data product coverage of your needs.

**Solution.** Use **data products** in SAP Business Data Cloud (BDC). SAP-managed data
products are read-only, provider-managed data sets built on CDS models of S/4HANA, provided
through BDC foundation services and discoverable via Open Resource Discovery; they can be
shared without copying (zero-copy, Delta Sharing) to SAP Datasphere and SAP Databricks
(SRC-PATTERN-013, SRC-ARCH-008). Customer-managed data products can be built in Datasphere on
top. Consumers build analytics and models on data products instead of on raw tables.

> **Unverified:** Coverage of data products per S/4HANA deployment model and line of business,
> and their commercial terms, change frequently. Check the current BDC documentation and the
> [technology radar](../35-Technology-Radar/01-technology-radar.md) before relying on a
> specific data product.

**Clean Core level.** A (no custom code in S/4HANA for SAP-managed data products).

**SAP technologies.** SAP Business Data Cloud, SAP Datasphere, SAP Databricks, Delta Sharing,
Open Resource Discovery, BDC foundation services.

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  S4[S/4HANA<br/>CDS-based extraction<br/>managed by SAP] --> FS[BDC foundation services]
  FS --> DP[SAP-managed data products<br/>read-only]
  DP -->|zero-copy share| DS[Datasphere<br/>customer-managed data products]
  DP -->|Delta Sharing| DB[SAP Databricks / ML]
  DS --> BI[Analytics / planning]
```

**Example.** Sell-through analytics for the fashion assortment uses a sales data product and
a product master data product in Datasphere, joined with store footfall data, instead of a
custom extractor.

**Consequences.**
- (+) No extraction code to maintain; governance and semantics defined by SAP.
- (-) Dependent on product coverage and subscription; custom fields and Z data still need
  their own path (P15 with custom CDS extraction).

**When not to use.** Operational (transactional) use cases needing current data in
milliseconds (use APIs or events); data not covered by data products.

**Related patterns.** P15, P13.

---

## P15 Replication vs federation

**Context.** Data from S/4HANA must be combined with other data in a data platform such as
SAP Datasphere, or fed to a planning system such as IBP.

**Problem.** Should the data be copied (replicated) to the target or queried remotely
(federated) at read time?

**Forces.** Freshness versus source load; performance of joins versus storage cost;
availability coupling; license and network constraints; delta capabilities of the source.

**Solution.** Decide per data set with explicit criteria:

| Criterion | Prefer federation | Prefer replication |
| --- | --- | --- |
| Volume read per query | Small | Large |
| Joins with other sources | Few, small | Many, large |
| Freshness | Must be live | Minutes to hours acceptable |
| Source load tolerance | Source can serve queries | Source must be protected |
| Availability | Target may fail if source is down | Target must work independently |
| Delta capability | Not needed | Source supports delta (CDC) |

In SAP Datasphere, remote tables give federation (no replication) or can be switched to
snapshot or real-time replication; replication flows move data with initial and delta loads
into local tables or targets (SRC-PATTERN-014). For S/4HANA sources, use CDS views enabled for
extraction with delta, preferably change data capture
([SAP-CDS-CDC-001](../05-CDS/06-cds-extraction-and-cdc.md), SRC-CDS-009, SRC-CDS-010), on
released views or custom views on released views.

**Clean Core level.** A when sources are released CDS views or custom views on released
views; C when extraction reads non-released tables.

**SAP technologies.** SAP Datasphere remote tables and replication flows, CDS extraction with
CDC, Cloud Connector or Data Provisioning Agent depending on connection, SAP Business Data
Cloud (P14) as an alternative.

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  Q[Data set needed in target] --> V{Large volume<br/>or heavy joins?}
  V -- no --> F{Live data<br/>required?}
  F -- yes --> FED[Federation:<br/>remote table, no replication]
  F -- no --> SNAP[Remote table snapshot<br/>or scheduled replication]
  V -- yes --> D{Source supports delta<br/>CDS CDC?}
  D -- yes --> REP[Replication flow<br/>initial + delta]
  D -- no --> FIX[Add extraction-enabled<br/>CDS view with delta<br/>on released views]
  FIX --> REP
```

**Example.** For the IBP feed (ADR-0015 in
[SAP-EA-ADR-001](../19-Enterprise-Architecture/03-architecture-decision-records.md)) weekly
sales by article and site are replicated with delta; article attributes used only in a few
dashboards are federated.

**Consequences.**
- (+) Explicit trade-off documented; avoids copying "just in case".
- (-) Federation couples availability and load to the source; replication adds storage,
  latency and pipeline operations.

**When not to use.** When a data product covers the need (P14); transactional integration
(use events and APIs, P08-P12).

**Related patterns.** P14, P13, P09.

---

## P16 Background processing (application jobs and bgPF)

**Context.** Work is too long for a dialog request, must run periodically, or must run after
a transaction (mass creation of purchase requisitions, nightly recalculation, follow-up
processing after approval). In ABAP Cloud, classic `SUBMIT ... VIA JOB` and SM36 reports are
not the target model.

**Problem.** How do you run deferred or scheduled work reliably and in a Clean Core way?

**Forces.** User experience versus processing time; scheduling and monitoring by business
users versus technical control; transactional coupling to a RAP save.

**Solution.** Choose by trigger:

| Need | Use | Key facts |
| --- | --- | --- |
| Scheduled or user-started mass processing with parameters | **Application job** | Job class implements `IF_APJ_DT_EXEC_OBJECT~GET_PARAMETERS` and `IF_APJ_RT_EXEC_OBJECT~EXECUTE`; job catalog entry and job template; scheduled in the Application Jobs app or via `CL_APJ_RT_API=>SCHEDULE_JOB`; logs via application log (`CL_BALI_LOG_DB`) (SRC-PATTERN-002, SRC-PATTERN-003) |
| Asynchronous continuation of a RAP transaction | **bgPF** | Started in the save sequence; runs after commit; exactly once; queued in-order processing from 2505 (SRC-PATTERN-001) |
| Event-driven reaction in the same system | RAP local event handler (see P08) | Runs asynchronously in its own transaction ([SAP-RAP-EVENTS-001](../06-RAP/07-business-events.md)) |

Application jobs are available on-premise from ABAP Platform 2021 (SRC-PATTERN-003). Fiori
apps include Application Jobs (F1240) and application job templates (F2058); authorisations
use objects such as S_APJ_TPL (SRC-PATTERN-003). Design jobs to be restartable: process in
packages, commit per package, record progress, and make each package idempotent.

**Clean Core level.** A.

**SAP technologies.** Application jobs (job catalog entry, job template, `CL_APJ_RT_API`),
application log (`CL_BALI_LOG_DB`), bgPF, Application Jobs and Application Logs Fiori apps.

Illustrative application job class skeleton. Method signatures follow the SAP sample
repository (SRC-PATTERN-002); newer releases may offer different parameter types.

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA or SAP BTP ABAP environment |
| Target release | ABAP Platform 2021 or higher on-premise; ABAP environment current |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD, BTP_ABAP_ENVIRONMENT |
| Required objects | Example custom objects ZCL_REPL_MASS_JOB, job catalog entry and job template |
| Required released APIs | IF_APJ_DT_EXEC_OBJECT, IF_APJ_RT_EXEC_OBJECT, CL_BALI_LOG_DB (logging, not shown) |
| Clean Core | Level A |
| Known limitations | Parameter definitions, logging and package processing omitted; check signatures in your release |
| Verification | Documentation-verified but unexecuted; requires target-system verification |

```abap
CLASS zcl_repl_mass_job DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_apj_dt_exec_object.   " design time: parameters
    INTERFACES if_apj_rt_exec_object.   " runtime: execution
ENDCLASS.

CLASS zcl_repl_mass_job IMPLEMENTATION.
  METHOD if_apj_dt_exec_object~get_parameters.
    " define selection parameters, e.g. merchandise category and site
  ENDMETHOD.
  METHOD if_apj_rt_exec_object~execute.
    " read parameters, select open proposals in packages,
    " create requisitions via released API (or P03 wrapper), log per package
  ENDMETHOD.
ENDCLASS.
```

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  subgraph SCHED[Scheduled / mass]
    KU[Key user] --> APJ[Application Jobs app]
    APJ --> TPL[Job template] --> JC[Job class<br/>EXECUTE]
    JC --> LOG[Application log]
  end
  subgraph ASYNC[After a RAP save]
    BO[RAP save_modified] --> BG[bgPF process<br/>after commit]
    BG --> OP[Operation class]
  end
  JC --> API[Released APIs]
  OP --> API
```

**Example.** Approved replenishment proposals are converted to purchase requisitions every
night by an application job; urgent single approvals trigger a bgPF process immediately after
save.

**Consequences.**
- (+) Business-user scheduling and monitoring; Clean Core; reliable post-commit processing.
- (-) Asynchronous results need status fields and notifications; job design must handle
  restarts and partial failures.

**When not to use.** Short synchronous work (< a few seconds) users must see immediately;
cross-system orchestration (use Integration Suite or workflow tools).

**Related patterns.** P10, P12, P01.

---

## Interview questions and answers

1. **Q: What is CQRS in an S/4HANA context?** A: Separate read models (CDS views, analytical
   queries) from the transactional RAP model, usually on the same HANA tables with pushdown.
2. **Q: Why might you not build an extractor any more?** A: SAP-managed data products in
   Business Data Cloud may already provide the data, governed and shareable without copying.
3. **Q: Replication or federation for a daily sales feed to IBP?** A: Replication with delta
   (CDS CDC): volume is large, IBP must not depend on S/4HANA availability at read time.
4. **Q: Application job or bgPF?** A: Application job for scheduled or parameterised mass work
   with business monitoring; bgPF for asynchronous continuation of a RAP transaction.
5. **Q: How do you make a mass job restartable?** A: Package processing, commit per package,
   progress status, idempotent package processing, application log.

## Exercises with reference solutions

**Exercise 1.** A dashboard needs live open purchase order values (a few hundred rows per
query) combined with a small external budget table. Replicate or federate?
*Reference:* Federate (remote table on an extraction-enabled or released CDS view) because
volume is small and data must be live; replicate the external budget table if it is not in a
remote-capable source.

**Exercise 2.** Redesign a classic report that runs 3 hours in SM36 for ABAP Cloud.
*Reference:* Application job with parameters, package processing via released APIs, CDS read
model (P13) for selection, application log, restartability; consider splitting into parallel
jobs per site.

## References

| Source ID | Supports |
| --- | --- |
| SRC-CDS-012 | VDM and released CDS views |
| SRC-CDS-009, SRC-CDS-010 | CDS extraction, delta and CDC |
| SRC-PATTERN-006 | CQRS and event patterns (Fowler) |
| SRC-PATTERN-013, SRC-ARCH-008 | Business Data Cloud data products |
| SRC-PATTERN-014 | Replication flows vs remote tables in Datasphere |
| SRC-PATTERN-001 | bgPF |
| SRC-PATTERN-002, SRC-PATTERN-003 | Application jobs |
| SRC-HANA-001 | Performance analysis |

## Verification

- Last verification date: 2026-12-15
- Documentation-verified: application job interfaces and apps (from SAP sample and blog),
  bgPF facts, Datasphere replication vs remote table, BDC data product characteristics.
- Requires target-system verification: application job method signatures in your release,
  data product coverage and licensing, connection options (Cloud Connector vs Data
  Provisioning Agent) per source.
