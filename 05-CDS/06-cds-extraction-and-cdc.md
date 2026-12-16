---
id: SAP-CDS-CDC-001
title: CDS-based extraction, ODP and change data capture (CDC)
domain: CDS
type: module
difficulty: expert
priority: P0
prerequisites:
  - SAP-CDS-VIEW-ENTITIES-001
  - SAP-CDS-ANNOTATIONS-001
  - SAP-CDS-VDM-001
related_topics:
  - SAP-CDS-ANNOTATIONS-001
  - SAP-CDS-VDM-001
  - SAP-CDS-ANALYTICS-001
  - SAP-HANA-CDS-PERF-001
  - SAP-HANA-SQL-ANALYSIS-001
  - SAP-INT-EVENTS-001
  - SAP-DATA-DATASPHERE-001
  - SAP-DATA-BW-001
  - SAP-DATA-REPLICATION-001
  - SAP-RETAIL-ARTICLE-001
  - SAP-IBP-MODEL-001
  - SAP-IBP-INTEGRATION-001
  - SAP-RETAIL-INTEGRATION-001
  - SAP-RETAIL-COOKBOOK-001
  - SAP-EA-ADR-001
  - SAP-PATTERN-CATALOGUE-001
  - SAP-PATTERN-DATA-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
minimum_release: "CDS extraction with generic delta: S/4HANA 1809 era (verify); CDC: S/4HANA Cloud 1905 and S/4HANA 1909 FPS01"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: volatile
estimated_hours: 14
tags: [cds, extraction, odp, cdc, change-data-capture, delta, datasphere, replication-flow, bw, ibp, business-data-cloud, retail, purchasing]
aliases: [CDS CDC, Analytics.dataExtraction, CDC mapping, generic delta, ODP CDS extraction, DHCDCMON, replication flow CDC]
sources: [SRC-CDS-008, SRC-CDS-009, SRC-CDS-010, SRC-CDS-011, SRC-CDS-016, SRC-CDS-017, SRC-CDS-018, SRC-CDS-001]
---

# CDS-based extraction, ODP and change data capture (CDC)

| Attribute | Value |
| --- | --- |
| Difficulty | Expert |
| Estimated effort | 14 hours (at 10 h/week: about 1.5 weeks) |
| Market relevance | High - data integration to SAP Datasphere, Business Data Cloud, BW/4HANA and IBP runs on CDS extraction |
| Future relevance | High - SAP positions CDS extraction as the S/4HANA source for its data platform; runtime details are changing |
| Clean Core relevance | Context dependent - extraction from released SAP views or custom views on released views is Level A; custom views on tables are Level C |
| Products and releases | S/4HANA 1909 FPS01+ on-premise, S/4HANA Cloud 1905+ for CDC |
| Deployment models | On-premise, private cloud, public cloud |

## 1. Executive summary

A CDS view becomes an extraction source by annotation. `@Analytics.dataExtraction.enabled: true` makes it
available through the Operational Data Provisioning (ODP) framework and to SAP Datasphere replication. Delta
comes from one of two mechanisms:

- **Generic (timestamp) delta** with `@Analytics.dataExtraction.delta.byElement`: the extractor selects rows
  whose date or UTC timestamp element is newer than the last extraction, minus a safety interval.
- **Change data capture (CDC)** with `@Analytics.dataExtraction.delta.changeDataCapture`: database triggers
  record changed keys in the underlying tables; a job re-reads the view for those keys and sends the new
  image. Deletions are sent as key-only records with a deletion indicator.

You know this from on-premise practice. This module adds the parts that are easy to get wrong or that
changed recently:

1. **Annotation names and mapping rules,** checked against the current SAP annotation reference
   (SRC-CDS-008), including a spelling difference between SAP sources for deletion detection.
2. **Two different CDC runtimes:** the ODQ-based path used by BW and other ODP consumers, and the SAP
   Datasphere replication flow path that bypasses ODQ and uses its own logging tables and buffer
   (SRC-CDS-010).
3. **Semantic traps:** time-dependent filters, to-many joins and calculated keys break CDC silently.
4. **Targets:** Datasphere and Business Data Cloud, BW/4HANA, and SAP IBP, with clear labels on what is
   verified.

> **SAP official:** CDC for ABAP CDS views is available from SAP S/4HANA Cloud 1905 and SAP S/4HANA 1909
> FPS01 (SRC-CDS-009, SRC-CDS-011).

## 2. Learning objectives

1. Enable a CDS view for full and delta extraction with the correct annotations.
2. Choose between generic delta and CDC and justify the choice.
3. Write CDC mappings for views with several tables, including filters for fixed key values.
4. Explain both CDC runtimes and monitor them (ODQMON, DHCDCMON, DHRDBMON).
5. Design delta-safe extraction views for retail articles and purchasing documents.
6. Choose an integration path to SAP IBP and say which parts are verified.
7. Reconcile and troubleshoot delta problems.

## 3. Prerequisites

- [CDS view entities](01-cds-view-entities.md), [annotations](03-annotations.md),
  [VDM and released views](05-vdm-and-released-cds-views.md).
- ODP concepts (ODQ, subscriptions, delta queues, ODQMON).
- Basic knowledge of SAP Datasphere replication flows or BW ODP source systems.

## 4. Conceptual explanation

### 4.1 Extraction enablement

| Annotation | Purpose |
| --- | --- |
| `@Analytics.dataCategory` | `#FACT`, `#DIMENSION`, `#CUBE`; describes the content for analytic consumers |
| `@Analytics.dataExtraction.enabled: true` | Makes the view available for extraction (full load) |
| `@Analytics.dataExtraction.filter` | Array of fixed filters `{ viewElement, operator, value, highValue }` applied at extraction |

Text views are classified with `@ObjectModel.dataCategory: #TEXT` and can be extracted as well.

> **Expert judgment:** Extraction views should not have parameters, because extraction frameworks do not
> supply parameter values. Use extraction filters or design a parameter-free view. Check the annotation
> documentation of your release if you need parameters.

### 4.2 Generic delta (by element)

| Annotation | Meaning |
| --- | --- |
| `@Analytics.dataExtraction.delta.byElement.name` | Element holding a date or UTC timestamp of the last change |
| `@Analytics.dataExtraction.delta.byElement.maxDelayInSeconds` | Safety interval for commits after the timestamp was taken; default 1800 seconds |
| `@Analytics.dataExtraction.delta.byElement.detectDeletedRecords` | Detect deletions by comparing extracted keys |
| `@Analytics.dataExtraction.delta.byElement.ignoreDeletionAfterDays` | Ignore deletions of records older than this |

How it works (SRC-CDS-009): each delta request selects records with a timestamp greater than the last
upper limit minus the safety interval. Records in the overlap are compared by hash, so unchanged ones
are not sent again. Deletion detection keeps all extracted keys and compares them, which is only feasible
for small volumes (the SAP author mentions roughly up to a million records), master data or texts.

> **Unverified:** The SAP annotation reference (version 202510) spells the deletion annotation
> `detectDeletedRecords`. The 2019 SAP blog uses `detectDeletions`. Use the form that ADT code completion
> offers in your release; treat the help page spelling as current.

Limits of generic delta:

- One element only. If the view joins several tables, a change in a joined table does not move the
  timestamp of the main table, so the change is missed.
- Records with an empty change date are extracted only in the initial load.
- The element must be persisted; a calculated "latest of two timestamps" does not work reliably.

### 4.3 CDC: automatic and mapped

| Annotation | Meaning |
| --- | --- |
| `@Analytics.dataExtraction.delta.changeDataCapture.automatic: true` | System derives the table-to-view key mapping; for simple views such as projections on one table |
| `@Analytics.dataExtraction.delta.changeDataCapture.mapping` | Explicit mapping for views with joins |

Mapping entries (SRC-CDS-008):

| Property | Meaning |
| --- | --- |
| `table` | Underlying database table |
| `role` | `#MAIN` (exactly one) or `#LEFT_OUTER_TO_ONE_JOIN` |
| `viewElement` | Array of view elements that hold the table's key values |
| `tableElement` | Array of the table's key fields, same length and order as `viewElement` |
| `filter` | Array `{ tableElement, operator, value, highValue }` fixing table key fields not exposed in the view (operators `#EQ`, `#NOT_EQ`, `#GT`, `#GE`, `#LT`, `#LE`, `#BETWEEN`, `#NOT_BETWEEN`) |

Rules from the SAP author (SRC-CDS-009):

- Every key field of every mapped table must be in the view (exposed by an element or fixed by a filter).
  Hide technical key elements from analytic consumers with `@Analytics.hidden: true` if needed.
- Only one main table and left outer to-one joins are supported.
- `viewElement` and `tableElement` must have the same number of entries in the same order.
- Map only the tables whose changes should trigger a delta. SAP's own sample view for sales document
  items deliberately omits company code and sales organization configuration tables.
- The client field is not part of the mapping (implicit).

### 4.4 What CDC really captures

CDC captures **changes to mapped tables**, then re-reads the view by key. Consequences:

1. A record that leaves or enters the view because of time (for example `where valid_to >= $session.system_date`)
   produces no delta, because no table changed. The target diverges silently.
2. A change in an unmapped table (for example a text or customizing table you did not map) produces no
   delta for affected rows.
3. Aggregating views, unions and to-many joins do not fit the key-based re-read model and are outside the
   mapping roles that SAP documents.
4. When the re-read finds no row for a changed key, the consumer must receive a deletion.

> **Unverified:** Point 4 is how CDC is described to behave for rows that disappear from the view (for
> example when a filter field changes); confirm with a test in your system before you rely on it for rows
> leaving the view through a `WHERE` condition on a joined table.

### 4.5 Two CDC runtimes

**ODQ-based (BW/4HANA and other ODP consumers):** triggers on mapped tables write changed keys to logging
tables. A background job reads the view for those keys and writes the after-images into the operational
delta queue (ODQ). The subscriber requests deltas from ODQ; ODQMON shows queues, subscriptions and
requests. When no subscriber remains, the triggers are removed (SRC-CDS-009).

**SAP Datasphere replication flows (SRC-CDS-010):** the replication flow uses ABAP CDC without ODQ (ODQMON
stays empty).

- Triggers write into master logging tables `/1DH/ML*` and subscriber logging tables `/1DH/SL*`.
- Jobs `/1DH/OBSERVE_LOGTAB` and `/1DH/PUSH_CDS_DELTA` rebuild the payload into a resilient data buffer
  (`/1DH/RDB*`), which is purged after the target acknowledges.
- The initial load reads the view directly, not through the logging tables.
- Pausing a flow keeps capturing changes into the buffer.
- Monitoring: transaction DHCDCMON (subscriptions, triggers, logging tables), DHRDBMON (buffer), and job
  monitoring in SM37.
- In Datasphere, CDS sources appear in the source container `CDS_EXTRACTION`; load type *Initial and
  Delta*. On-premise sources connect through the SAP Cloud Connector.
- SAP Note 2890171 is the central note for ABAP integration prerequisites (SRC-CDS-018; content not read).

### 4.6 Targets

| Target | Path | Status in this module |
| --- | --- | --- |
| SAP BW/4HANA, BW on HANA | ODP source system, CDS view as ODP provider (ODQ-based delta) | Documented, well established |
| SAP Datasphere | Replication flow (CDC without ODQ) or data flow | Documented (SRC-CDS-010) |
| SAP Business Data Cloud | SAP-managed data products; custom extraction through Datasphere inside BDC | Requires verification for custom CDS views |
| SAP IBP | See 4.7 | Partly verified |
| Third-party tools | ODP API (RFC) or vendor connectors | Licensing and support rules apply; verify with SAP notes |

> **Release note:** Use of the ODP RFC API by third-party tools is subject to SAP's published policy on
> ODP API use. Check the current SAP note before designing such a path; it was not read for this module.

### 4.7 IBP integration options

From the SAP Learning lesson on IBP data import (SRC-CDS-016):

| Option | What it is | Relevance for CDS extraction |
| --- | --- | --- |
| Web UI / SFTP flat files | Manual or scheduled file loads | Export from a CDS view by program; no delta logic in IBP |
| SAP Cloud Integration for data services (CI-DS) | ETL service bundled with IBP; agent connects to on-premise ERP and HANA | Standard IBP integration for time series and master data; can read SAP sources through its adapters |
| SAP Cloud Integration (Integration Suite) | iFlows, used for S/4HANA Cloud public edition | APIs or CDS-based OData, not ODP |
| Real-time integration (RTI) for order-based planning | bgRFC-based, no add-on | Transactional supply and demand for order-based planning |
| Excel add-in, Fiori apps, OData | Manual or API loads | - |

> **Unverified:** Whether CI-DS reads ABAP CDS extraction views through ODP, and with which delta
> mechanism, was not confirmed from SAP documentation for this module. SAP published an asset on
> integrating S/4HANA Cloud with IBP through SAP Integration Suite (search excerpt only). Treat CDS views
> as the modelling layer that any of these paths can read, and verify the connector capability for your
> IBP and CI-DS release.

> **Expert judgment:** For time-series IBP (demand, supply planning with key figures), the pattern that
> works in practice is: one flat CDS view per IBP master data type or key figure input, one row per IBP
> key, to-one joins only, stable codes instead of texts, and delta through CDC where the integration tool
> supports it, otherwise full loads with filters by planning horizon.

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  subgraph S4[S/4HANA]
    T1[(EKKO)] -- trigger --> LOG[(Logging tables)]
    T2[(EKPO)] -- trigger --> LOG
    T3[(EKET)] -- trigger --> LOG
    LOG --> JOB[CDC job: read view by changed keys]
    V[CDS extraction view] --> JOB
    JOB --> ODQ[(ODQ - BW and ODP consumers)]
    JOB --> RDB[(Resilient data buffer /1DH/RDB* - Datasphere)]
  end
  ODQ --> BW[BW/4HANA]
  RDB --> DSP[Datasphere replication flow]
  DSP --> BDC[Business Data Cloud]
  V -. full / generic delta .-> CIDS[CI-DS / other tools - verify]
  CIDS --> IBP[SAP IBP]
```

```mermaid
sequenceDiagram
  participant User as Buyer
  participant EKPO as Table EKPO
  participant Trg as DB trigger
  participant Log as Logging table
  participant Job as CDC job
  participant View as Extraction view
  participant Tgt as Target
  User->>EKPO: Change quantity of PO 4500000001 item 10
  EKPO->>Trg: Row update
  Trg->>Log: Key (4500000001, 00010)
  Job->>Log: Read new keys
  Job->>View: SELECT ... WHERE key IN (...)
  View-->>Job: After-image (or no row: deletion)
  Job->>Tgt: Delta record
```

## 6. Business use cases

- **Purchasing analytics in Datasphere:** open PO items, schedule lines and goods receipts with near
  real-time delta.
- **Retail article master to IBP:** generic and variant articles with merchandise category and planning
  attributes per site.
- **Stock transport order supply for IBP:** STO schedule lines as supply input.
- **BW/4HANA migration:** replacing classic extractors (2LIS, generic DataSources) with CDS extraction
  views when moving to S/4HANA.

## 7. Technical use cases

- Replacing SLT for selected tables when only a modelled view is needed.
- Delta-enabling a custom view on custom tables (for example a season master).
- Combining SAP-delivered extraction views with custom ones in Datasphere.

## 8. Step-by-step implementation

1. **Check SAP content first.** Look for SAP-delivered extraction-enabled views for your object (in
   Datasphere, browse the `CDS_EXTRACTION` container; in ADT, check the annotations of candidate `I_`
   views). Prefer them.
2. **Design the grain.** One row per key of the main table. Only left outer to-one joins.
3. **Choose delta.** Single table or projection: automatic CDC. Joins: CDC with mapping. Only if CDC is
   not possible and a reliable timestamp exists: generic delta.
4. **Expose all key fields** of every mapped table; hide technical ones with `@Analytics.hidden: true`.
5. **Write the mapping**, table by table, in key order. Use filters for fixed key values.
6. **Avoid time-dependent filters** in the view. Deliver validity dates and let the target filter.
7. **Activate and test** in a sandbox: initial load, change each mapped table, delete, check deltas.
8. **Monitor:** ODQMON for ODQ-based consumers; DHCDCMON, DHRDBMON and SM37 for Datasphere replication
   flows.
9. **Reconcile** regularly (counts and key sums by period).

## 9. Code examples

### 9.1 Automatic CDC on a projection of one table

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | S/4HANA 1909 FPS01 or higher; table entity requires 8.16 |
| ABAP language version | ABAP for Cloud Development or Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom objects `zseason_te` (or an equivalent DDIC table), `ZI_SeasonExtrEx` |
| Required released APIs | None |
| Clean Core | Level A (custom view on custom table) |
| Known limitations | Whether automatic CDC accepts a table entity as source was not verified; a DDIC table works per SAP's description |
| Verification | Documentation-verified but unexecuted |

```sql
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Season master for extraction (example)'
@Analytics.dataCategory: #DIMENSION
@Analytics.dataExtraction.enabled: true
@Analytics.dataExtraction.delta.changeDataCapture.automatic: true
define view entity ZI_SeasonExtrEx
  as select from zseason_te
{
  key season_year as SeasonYear,
  key season_code as SeasonCode,
      season_name as SeasonName,
      valid_from  as ValidFrom,
      valid_to    as ValidTo
}
```

### 9.2 CDC mapping: purchase order schedule lines for supply planning

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | S/4HANA 1909 FPS01 or higher |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Tables `EKET`, `EKPO`, `EKKO`; example custom object `ZI_PoSchedLineExtrEx` |
| Required released APIs | None (reads SAP tables) |
| Clean Core | Level C: custom extraction view on SAP tables |
| Known limitations | Field list simplified; document types and STO identification differ per system; `@Analytics.hidden` not needed here because all keys are business-relevant |
| Verification | Illustrative or pseudocode (annotation structure verified against SRC-CDS-008 and SRC-CDS-011) |

```sql
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PO schedule lines for extraction (example)'
@Analytics.dataCategory: #FACT
@Analytics.dataExtraction.enabled: true
@Analytics.dataExtraction.delta.changeDataCapture.mapping: [
  { table: 'EKET', role: #MAIN,
    viewElement:  [ 'PurchaseOrder', 'PurchaseOrderItem', 'ScheduleLine' ],
    tableElement: [ 'EBELN',         'EBELP',             'ETENR' ] },
  { table: 'EKPO', role: #LEFT_OUTER_TO_ONE_JOIN,
    viewElement:  [ 'PurchaseOrder', 'PurchaseOrderItem' ],
    tableElement: [ 'EBELN',         'EBELP' ] },
  { table: 'EKKO', role: #LEFT_OUTER_TO_ONE_JOIN,
    viewElement:  [ 'PurchaseOrder' ],
    tableElement: [ 'EBELN' ] }
]
define view entity ZI_PoSchedLineExtrEx
  as select from eket
    left outer to one join ekpo on  ekpo.ebeln = eket.ebeln
                                and ekpo.ebelp = eket.ebelp
    left outer to one join ekko on  ekko.ebeln = eket.ebeln
{
  key eket.ebeln  as PurchaseOrder,
  key eket.ebelp  as PurchaseOrderItem,
  key eket.etenr  as ScheduleLine,
      ekko.bsart  as PurchaseOrderType,
      ekko.lifnr  as Supplier,
      ekpo.matnr  as Material,
      ekpo.werks  as ReceivingPlant,
      ekpo.reswk  as SupplyingPlant,
      ekpo.loekz  as DeletionIndicator,
      eket.eindt  as DeliveryDate,
      @Semantics.quantity.unitOfMeasure: 'OrderQuantityUnit'
      eket.menge  as ScheduledQuantity,
      @Semantics.quantity.unitOfMeasure: 'OrderQuantityUnit'
      eket.wemng  as ReceivedQuantity,
      ekpo.meins  as OrderQuantityUnit
}
```

Design choices: the deletion indicator is delivered as a field instead of a `WHERE loekz = ''` filter, so
that a deletion flag set later arrives as a normal change. Open quantity is left to the target to avoid
calculated fields in the extraction view. Both STOs (supplying plant filled) and external POs are
delivered; the target separates them.

> **Unverified:** The `left outer to one join` syntax is used here to make the join cardinality explicit
> in a view entity. Confirm that your release supports the cardinality addition on joins; otherwise use a
> plain `left outer join`.

### 9.3 CDC mapping with a filter: article per site for an IBP location product feed

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA Retail / Fashion Management |
| Target release | S/4HANA 1909 FPS01 or higher |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Tables `MARC`, `MARA`, `MAKT`; example custom object `ZI_ArticleSiteExtrEx` |
| Required released APIs | None |
| Clean Core | Level C |
| Known limitations | Language fixed to English through the filter; MRP fields chosen as typical IBP inputs, check your planning design; `ATTYP` values to be checked |
| Verification | Illustrative or pseudocode (filter pattern from SRC-CDS-009) |

```sql
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Article per site for planning (example)'
@Analytics.dataCategory: #DIMENSION
@Analytics.dataExtraction.enabled: true
@Analytics.dataExtraction.delta.changeDataCapture.mapping: [
  { table: 'MARC', role: #MAIN,
    viewElement: [ 'Article', 'Site' ], tableElement: [ 'MATNR', 'WERKS' ] },
  { table: 'MARA', role: #LEFT_OUTER_TO_ONE_JOIN,
    viewElement: [ 'Article' ], tableElement: [ 'MATNR' ] },
  { table: 'MAKT', role: #LEFT_OUTER_TO_ONE_JOIN,
    viewElement: [ 'Article' ], tableElement: [ 'MATNR' ],
    filter: [ { tableElement: 'SPRAS', operator: #EQ, value: 'E' } ] }
]
define view entity ZI_ArticleSiteExtrEx
  as select from marc
    left outer join mara on mara.matnr = marc.matnr
    left outer join makt on  makt.matnr = marc.matnr
                         and makt.spras = 'E'
{
  key marc.matnr as Article,
  key marc.werks as Site,
      mara.satnr as GenericArticle,
      mara.attyp as ArticleCategory,
      mara.matkl as MerchandiseCategory,
      makt.maktx as ArticleName,
      marc.dismm as MRPType,
      marc.beskz as ProcurementType,
      marc.plifz as PlannedDeliveryDays
}
```

### 9.4 Generic delta on a custom table with a UTC timestamp

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | Any release with CDS extraction |
| ABAP language version | ABAP for Cloud Development or Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom table `zstore_fcst` with `last_changed_at` (UTC timestamp), view `ZI_StoreForecastExtrEx` |
| Required released APIs | None |
| Clean Core | Level A (custom on custom) |
| Known limitations | Deletions not detected (volume too high for key comparison) |
| Verification | Illustrative or pseudocode |

```sql
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Store forecast for extraction (example)'
@Analytics.dataCategory: #FACT
@Analytics.dataExtraction.enabled: true
@Analytics.dataExtraction.delta.byElement.name: 'LastChangedAt'
@Analytics.dataExtraction.delta.byElement.maxDelayInSeconds: 1800
define view entity ZI_StoreForecastExtrEx
  as select from zstore_fcst
{
  key site         as Site,
  key article      as Article,
  key period_start as PeriodStart,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      fcst_qty     as ForecastQuantity,
      base_unit    as BaseUnit,
      last_changed_at as LastChangedAt
}
```

### 9.5 Restricting extraction scope with an extraction filter

```sql
@Analytics.dataExtraction.filter: [
  { viewElement: 'PurchaseOrderType', operator: #EQ, value: 'UB' }
]
```

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | As for 9.2 |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | `ZI_PoSchedLineExtrEx` |
| Required released APIs | None |
| Clean Core | Level C |
| Known limitations | `UB` is a common STO document type, not a fixed value; how the filter interacts with CDC deltas when the filtered field changes was not verified |
| Verification | Illustrative or pseudocode |

### 9.6 Reconciliation query in ABAP

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | 7.55 or higher |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | `ZI_PoSchedLineExtrEx` |
| Required released APIs | None |
| Clean Core | Level C (through the view) |
| Known limitations | Compare with the same aggregation in the target |
| Verification | Illustrative or pseudocode |

```abap
SELECT FROM zi_poschedlineextrex
  FIELDS receivingplant,
         COUNT( * )               AS line_count,
         SUM( scheduledquantity ) AS total_scheduled
  WHERE deliverydate BETWEEN @lv_from AND @lv_to
  GROUP BY receivingplant
  INTO TABLE @DATA(lt_source_totals).
```

## 10. Explanation of the code

- **9.1** is the simplest case: one table, a projection, `automatic: true`. The system knows the key
  mapping.
- **9.2** shows a three-table mapping with the schedule line as main table. Each mapping repeats the view
  elements that carry that table's key. A change to the header (`EKKO`, for example a new supplier) fires
  the trigger on `EKKO`; the job re-reads all schedule lines of that purchase order.
- **9.3** fixes the language key of `MAKT` with a mapping filter, because the view exposes only one
  language. Without the filter, all key fields of `MAKT` would have to be exposed.
- **9.4** uses one persisted UTC timestamp. Because it is a single-table view, generic delta is safe;
  CDC would also work.
- **9.5** restricts what is extracted without changing the view.
- **9.6** produces control totals that you compare with the same aggregation in Datasphere, BW or IBP.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  Start[New extraction need] --> SAPV{SAP-delivered extraction view exists?}
  SAPV -- yes --> UseSAP[Use it; extend with C0 if needed]
  SAPV -- no --> One{One table / projection?}
  One -- yes --> Auto[CDC automatic]
  One -- no --> Joins{Only left outer to-one joins on one main table?}
  Joins -- yes --> Map[CDC with mapping]
  Joins -- no --> Split[Split into several views at main-table grain]
  Split --> Joins
  Map --> Time{Time-dependent filter in view?}
  Auto --> Time
  Time -- yes --> Remove[Remove filter; deliver dates to target]
  Time -- no --> Done[Test init, change, delete; monitor]
  Remove --> Done
```

## 12. Best practices

> **Recommended practice:** Prefer SAP-delivered extraction views. They are maintained across upgrades,
> and their CDC mappings are tested by SAP.

- Keep extraction views flat, at the grain of the main table, with to-one joins only.
- Map every table whose change matters; leave out configuration tables that change rarely and accept a
  periodic full reload for them.
- Deliver status and deletion flags as fields rather than filtering on them.
- Avoid calculated fields, conversions and texts in extraction views; transform in the target.
- Version extraction views: a new element or a changed key needs a coordinated re-initialization.
- Document each extraction view's consumers (Datasphere space, BW DataSource, IBP integration job).

## 13. Common mistakes

| Mistake | Effect |
| --- | --- |
| `WHERE valid_to >= $session.system_date` in a CDC view | Expired records never deleted in target |
| Mapping only the main table of a join view | Changes in joined tables missed |
| Key field of a mapped table not exposed and not filtered | Activation error or wrong deltas |
| `viewElement` and `tableElement` in different order | Wrong rows re-read |
| Generic delta on a view with joins | Changes in joined tables missed |
| Using a text join with all languages in a CDC view | Grain broken (one row per language) |
| Extracting a view with parameters | Not supported by extraction consumers (see 4.1) |

## 14. Anti-patterns

- **The universal extraction view:** one view for analytics UI, extraction and APIs. Annotations and
  performance needs conflict.
- **SLT habits in CDS:** replicating raw tables and rebuilding SAP logic in the target. Use VDM views when
  semantics matter, raw replication when it does not.
- **Delta by "changed on" date from header only:** misses item changes in purchasing.

## 15. Performance considerations

- Triggers add a small cost to every insert, update and delete on mapped tables. Map high-volume tables
  (for example `MATDOC`, `EKET`) consciously and monitor logging table growth.
- The CDC job re-reads the view by keys. A view that is slow per key (many joins, calculations) delays all
  deltas. Test the view with a `WHERE` on keys and check PlanViz.
- Initial loads of large views should be partitioned by the consumer (for example by plant or period)
  where the tool supports it.
- Generic delta with deletion detection does not scale beyond small volumes.
- Analyse with [SQL analysis](../07-HANA-Performance/02-sql-performance-analysis.md) and
  [CDS performance](../07-HANA-Performance/04-cds-performance.md).

## 16. Security considerations

- Extraction users usually need broad read access. CDS DCL does not travel with the data; define
  authorizations in the target (Datasphere spaces and data access controls, BW analysis authorizations,
  IBP planning area permissions).
- Avoid personal data in extraction views unless required; check data protection rules for supplier
  contact persons and user names (`ERNAM`).
- Communication users and Cloud Connector access should be restricted to the needed views.

## 17. Testing strategies

Test matrix for every CDC view:

| Case | Expected |
| --- | --- |
| Initial load | Row count equals view count |
| Insert in main table | One new record |
| Update in each mapped joined table | All affected rows sent again |
| Update in unmapped table | No delta (document this) |
| Delete in main table | Deletion record |
| Flag change (deletion indicator) | Normal update |
| Change outside working hours, many rows | Delta complete; job latency acceptable |

Use a sandbox subscriber (a test replication flow or a test ODP consumer). Reconcile with 9.6.

## 18. Debugging and troubleshooting

| Symptom | Check |
| --- | --- |
| No delta at all | Subscription exists; triggers active (DHCDCMON for Datasphere); job running (SM37); ODQMON for ODQ consumers |
| Some changes missing | Table not mapped; time-dependent filter; generic delta on join view |
| Duplicates in target | Target not using key-based merge; grain broken by to-many join |
| Deletions missing | Generic delta without deletion detection; target ignoring deletion flag |
| Delta latency high | Slow view per key; job scheduling; buffer backlog (DHRDBMON) |
| Logging tables growing | Subscriber paused or failed; no acknowledgement |

> **Unverified:** For classic ODP tests, report `RODPS_REPL_TEST` is often used to simulate extraction of
> an ODP provider. Confirm it exists and supports CDS providers in your release before relying on it.

## 19. Alternatives and trade-offs

| Option | Strengths | Weaknesses |
| --- | --- | --- |
| CDS + CDC | Modelled semantics, trigger-based delta, SAP-supported | Mapping rules, join restrictions |
| CDS + generic delta | Simple | Misses joined-table changes, deletions costly |
| Classic extractors (2LIS, generic DataSource) | Existing BW content | Not for ABAP Cloud; legacy |
| SLT / table replication | Complete raw data, real time | Logic rebuilt in target |
| OData APIs | Released, cloud-ready | Not built for mass delta |
| SAP Business Data Cloud data products | SAP-managed, curated | Scope limited to delivered products (verify) |

## 20. Real-world enterprise scenarios

**Retail: weekly season assortment into IBP.** The first design used a view with `where season_end >=
$session.system_date`. After the season ended, articles stayed in IBP because CDC produced no delta. Fix:
deliver season dates as fields, filter in the IBP integration job, and run a full reload of the assortment
dimension at each season start.

**Purchasing: STO supply in Datasphere.** A view on `EKPO` with generic delta on `EKKO-AEDAT` missed
quantity changes on items. Moving to CDC with mapping on `EKET`, `EKPO`, `EKKO` (9.2) fixed it. Logging
table growth was checked during peak replenishment runs; DHCDCMON showed stable volumes.

**BW/4HANA to Datasphere move.** Existing CDS extraction views used by BW (ODQ) were reused for replication
flows. Both consumers ran in parallel during the transition, each with its own subscription. Monitoring
had to cover ODQMON and DHCDCMON.

## 21. Hands-on exercises

1. Build 9.1 in a sandbox and run an initial and delta load with a test replication flow or ODP consumer.
2. Build 9.2, then change a PO header supplier and check which schedule lines are sent.
3. Add `where eket.eindt >= $session.system_date` to a copy of 9.2 and describe what goes wrong.
4. Find one SAP-delivered extraction view for purchasing in your system and read its CDC mapping.

## 22. Exercises with reference solutions

**Exercise 1.** A view joins `MARA` (main) and `MARC`. Why can it not be CDC-mapped as is?
*Solution:* `MARC` is to-many from `MARA`; only left outer to-one joins are supported and the grain would be
one row per plant. Make `MARC` the main table (9.3) or split the views.

**Exercise 2.** In 9.3, why is `SPRAS` in a filter and not in `viewElement`?
*Solution:* the view does not expose a language element; the filter fixes the `MAKT` key field `SPRAS` to
`'E'`, so all `MAKT` key fields are covered.

**Exercise 3.** Your Datasphere replication flow is paused for a weekend. What happens to changes?
*Solution:* they continue to be captured into the resilient data buffer (SRC-CDS-010) and are delivered
when the flow resumes; monitor buffer size in DHRDBMON.

**Exercise 4.** Where do you look when a BW delta is empty but changes exist?
*Solution:* ODQMON (queue and subscription), the CDC job in SM37, and whether the changed table is mapped.

## 23. Interview questions and answers

1. **Which annotation enables extraction?** `@Analytics.dataExtraction.enabled: true`.
2. **What are the two delta mechanisms?** Generic delta by element (`delta.byElement`) and CDC
   (`delta.changeDataCapture`).
3. **When is generic delta wrong?** When changes in joined tables or deletions must be captured, or when
   no reliable persisted timestamp exists.
4. **What does `maxDelayInSeconds` do?** Defines the safety interval for late commits; default 1800 seconds.
5. **What roles exist in a CDC mapping?** `#MAIN` and `#LEFT_OUTER_TO_ONE_JOIN`.
6. **Which key fields must the view expose?** All key fields of all mapped tables, unless fixed by a
   mapping filter.
7. **How are deletions sent with CDC?** As key-only records with a deletion indicator.
8. **How does the Datasphere replication flow CDC differ from BW extraction?** It bypasses ODQ and uses
   `/1DH/` logging tables and a resilient data buffer; monitored in DHCDCMON and DHRDBMON.
9. **Since when is CDC available?** S/4HANA Cloud 1905 and S/4HANA 1909 FPS01.
10. **Why are time-dependent filters dangerous in CDC views?** Records change visibility without a table
    change, so no delta is produced.
11. **How would you send article master data to IBP?** A flat view per IBP master data type at the right
    grain, with CDC if the integration path supports it, through CI-DS or the chosen integration tool;
    verify connector capabilities.
12. **What happens to triggers when the last subscriber is removed?** They are dropped.
13. **How do you reconcile a delta extraction?** Control totals (counts, sums by period and plant) in
    source and target, plus periodic full comparison.
14. **What is the difference between `automatic` and `mapping`?** Automatic derives the mapping for simple
    projections; mapping is explicit for joins.

## 24. Mastery checklist

- [ ] I can write a correct CDC mapping for a three-table view from memory.
- [ ] I can explain the ODQ-based and the Datasphere CDC runtimes and their monitors.
- [ ] I avoid time-dependent filters and to-many joins in CDC views.
- [ ] I can design an IBP feed and state which parts of the path are verified.
- [ ] I have a test matrix and a reconciliation method for every delta view.

## 25. Related topics

- [Annotations](03-annotations.md)
- [VDM and released views](05-vdm-and-released-cds-views.md)
- [Analytical models](07-analytical-cds-models.md)
- [CDS performance](../07-HANA-Performance/04-cds-performance.md)
- [SQL analysis](../07-HANA-Performance/02-sql-performance-analysis.md)

## 26. Official documentation and references

- Analytics annotations reference (SRC-CDS-008).
- CDS-based data extraction part II: delta handling (SRC-CDS-009).
- Under the hood of ABAP CDC in Datasphere replication flows (SRC-CDS-010).
- SAP TechEd 2022 DA281 exercise on CDS extraction (SRC-CDS-011).
- SAP Learning: IBP data import options (SRC-CDS-016).
- Data Intelligence ABAP integration guide on CDS replication (SRC-CDS-017).
- SAP Note 2890171 (SRC-CDS-018, restricted).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for annotation names and mapping structure (help page read in full, TechEd sample
  syntax), for CDC availability releases and for the Datasphere runtime objects; Medium for ODQ-based
  runtime details; Low for IBP connector capabilities and Business Data Cloud custom extraction.
- Verified against: SRC-CDS-008, SRC-CDS-009, SRC-CDS-010, SRC-CDS-011, SRC-CDS-016.
- Labelled as unverified: `detectDeletedRecords` versus `detectDeletions`; CDC behaviour when a row leaves
  the view through a `WHERE` on a joined table; extraction filter interaction with CDC; parameters in
  extraction views; `left outer to one join` syntax support; automatic CDC on table entities;
  `RODPS_REPL_TEST`; CI-DS reading CDS views through ODP; custom CDS extraction into Business Data Cloud;
  ODP API policy note; minimum release of generic delta; field values such as `ATTYP` and document type
  `UB`. No code was executed, syntax-checked or activated.
