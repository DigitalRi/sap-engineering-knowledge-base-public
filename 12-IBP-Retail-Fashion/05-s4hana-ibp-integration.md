---
id: SAP-IBP-INTEGRATION-001
title: "S/4HANA and SAP IBP integration in depth: CI-DS, SAP Cloud Integration with the supply chain add-on, Real-Time Integration, OData, extension points and retail specifics"
domain: IBP
type: module
difficulty: expert
priority: P0
prerequisites:
  - SAP-IBP-MODEL-001
  - SAP-RETAIL-ARTICLE-001
  - SAP-CDS-CDC-001
related_topics:
  - SAP-IBP-MODEL-001
  - SAP-RETAIL-ARTICLE-001
  - SAP-SCM-PROCESSES-001
  - SAP-RETAIL-INTEGRATION-001
  - SAP-RETAIL-COOKBOOK-001
  - SAP-RETAIL-FUTURE-001
  - SAP-CDS-CDC-001
  - SAP-CC-DECISIONS-001
  - SAP-CC-WRAPPER-001
  - SAP-RAP-PROJECTS-001
  - SAP-ARCH-LANDSCAPE-001
  - SAP-RETAIL-LANDSCAPE-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
minimum_release: "SAP IBP help version 2611; S/4HANA supply chain integration add-on for SAP IBP 2.0 (SP level as documented in SAP Help); harmonized planning area scenarios from IBP 2508"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: volatile
estimated_hours: 20
tags: [ibp, s4hana, integration, ci-ds, cloud-integration, integration-suite, rti, real-time-integration, cif, bgrfc, sdi, odata, planning-data-api, key-figure-delta, supply-chain-integration-add-on, extractors, badi, harmonized-planning-area, order-based-planning, time-series, retail, fashion, clean-core]
aliases: [S4-IBP integration, IBP add-on, /IBP/ namespace, CI-DS, SCI, RTI, IBP OData, SAP_COM_0720, SAPIBP2, SAP7F]
sources: [SRC-RETAIL-001, SRC-RETAIL-002, SRC-RETAIL-003, SRC-RETAIL-004, SRC-RETAIL-005, SRC-RETAIL-006, SRC-RETAIL-007, SRC-RETAIL-008, SRC-RETAIL-009, SRC-RETAIL-010, SRC-RETAIL-011, SRC-RETAIL-014, SRC-RETAIL-015, SRC-RETAIL-024, SRC-CDS-016]
---

# S/4HANA and SAP IBP integration in depth

| Attribute | Value |
| --- | --- |
| Difficulty | Expert |
| Estimated effort | 20 hours (at 10 h/week: about two weeks) |
| Market relevance | Very high for supply chain developers; IBP integration is a standard part of every IBP project and the main area where an S/4HANA developer adds value |
| Future relevance | High but volatile - SAP is consolidating on SAP Cloud Integration and RTI, CI-DS is moving platforms, SDI for order-based planning is ending (SRC-RETAIL-008, SRC-RETAIL-015) |
| Clean Core relevance | High - the add-on runs inside S/4HANA; custom extractors, BAdIs and CDS feeds must be placed on the clean core scale |
| Products and releases | SAP IBP (quarterly cloud releases), S/4HANA and ECC supply chain integration add-on for SAP IBP, SAP Integration Suite (Cloud Integration), CI-DS, SAP Connectivity service and Cloud Connector |
| Deployment models | S/4HANA on-premise and private cloud (full add-on scenarios); public edition (API-based scenarios, verify per release) |

## 1. Executive summary

There is no single "S/4HANA to IBP interface". SAP Help (version 2611) distinguishes two use cases
(SRC-RETAIL-001):

- **Periodic transfer for tactical planning** (all IBP applications except IBP for response): master
  data, time series and key figures, through **SAP Cloud Integration** with the **S/4HANA supply chain
  integration add-on for SAP IBP**, or by file upload.
- **Automatic transfer for operational planning** (IBP for response and order-based planning):
  master data, inventory and orders, through **Real-Time Integration (RTI)**, which uses CIF functions
  with bgRFC from S/4HANA on-premise or ECC.

On top of that, SAP lists CI-DS (any source, also APO), CSV upload with the Data Integration Jobs app,
OpenAPI via SDI (order-based only), OData services, and cXML/Business Network for collaboration
(SRC-RETAIL-001).

The current direction, from SAP sources:

| Statement | Source |
| --- | --- |
| No plan to sunset CI-DS; it moves from the Neo to the Kyma runtime | SAP Community blog by SAP product management, 2025-03-12 (SRC-RETAIL-008) |
| New option announced for H2 2025: RTI for master data, orders and stock plus SAP Cloud Integration for key figures, for ERP / S/4HANA on-premise and private cloud | SRC-RETAIL-008 |
| Harmonized planning area: RTI for master data, orders, stock; SAP Cloud Integration for new customers and CI-DS for existing customers for time series; no plans for RTI for time series | SAP Learning (SRC-RETAIL-009) |
| RTI is the primary integration method for order-based planning going forward | SAP Help RTI (SRC-RETAIL-003) |
| SDI for order-based planning not supported after 2027-12-31 (announced with IBP 2505) | Consultant article (SRC-RETAIL-015) - verify in SAP's own deprecation notes |

For a retail developer the decisive work is not the transport technology but the **content**: which
master data types, at which grain, from which released views or extractors, and how retail specifics
(variants, listing, DC -> store lanes, POS history, segmentation) are mapped.

## 2. Learning objectives

- Choose the integration technology for a given planning area and landscape and justify it with
  SAP sources.
- Explain the add-on architecture: extractors, staging tables, transactions, BAdIs, change capture.
- Explain RTI architecture and setup steps.
- Use SAP Cloud Integration packages for S/4HANA and IBP and know what they cover.
- Extend standard extraction (append fields, private fields, BAdIs) and place each extension on the
  clean core scale.
- Design custom feeds for retail gaps (DC -> store lanes, POS history, colour-level aggregation) with
  CDS and CDC (SAP-CDS-CDC-001).
- Read results back from IBP (forecast as PIRs, supply as orders, OData extraction).

## 3. Prerequisites

- [IBP planning model for developers](04-ibp-planning-model-for-developers.md) (SAP-IBP-MODEL-001).
- [Article master data model](02-article-master-data-model.md) (SAP-RETAIL-ARTICLE-001).
- [CDS extraction and CDC](../05-CDS/06-cds-extraction-and-cdc.md) (SAP-CDS-CDC-001), especially
  section 4.7 on IBP options.

## 4. Conceptual explanation

### 4.1 Options matrix

| Option | Data | Direction | Planning type | Runs where | Status (2026-12-15) | Source |
| --- | --- | --- | --- | --- | --- | --- |
| SAP Cloud Integration + S/4HANA add-on | Master data, key figures (time series) | Both | Time series | Integration Suite tenant; add-on in S/4HANA | Recommended for new time-series customers | SRC-RETAIL-001, SRC-RETAIL-002, SRC-RETAIL-009 |
| CI-DS | Master data, key figures | Both | Time series (and generic ETL) | CI-DS tenant + on-premise agent | Supported; no sunset planned; moving to Kyma | SRC-RETAIL-001, SRC-RETAIL-008 |
| Real-Time Integration (RTI) | Master data, orders, stock (plus calendar, UoM, currency) | Both | Order based, harmonized | IBP + Cloud Connector + S/4HANA CIF | Primary method for OBP | SRC-RETAIL-003, SRC-RETAIL-010 |
| OpenAPI via SDI | Orders | Both | Order based | SDI agent | Ending (consultant: after 2027-12-31) | SRC-RETAIL-001, SRC-RETAIL-015 |
| CSV / Data Integration Jobs app | Master data, key figures | Inbound | Any | IBP | Manual and small volumes | SRC-RETAIL-001 |
| OData (planning data, master data APIs) | Key figures, master data | Read (and write for master data, verify) | Any | IBP | Current | SRC-RETAIL-004, SRC-RETAIL-014 |
| cXML / Business Network | Supplier collaboration | Both | Supply | Business Network | Current | SRC-RETAIL-001 |

### 4.2 The S/4HANA supply chain integration add-on

The add-on (namespace `/IBP/`) is installed in S/4HANA or ECC and provides **extractors**, **staging
tables**, **transactions** and **BAdIs** used by SAP Cloud Integration iFlows and by CI-DS
(SRC-RETAIL-005, SRC-RETAIL-006, SRC-RETAIL-007).

**Master data extractors** (SRC-RETAIL-005):

| IBP master data | Extractor | Notes |
| --- | --- | --- |
| Location (plant, customer, vendor) | `/IBP/LOCATION_ATTR` | Selection by transaction `/IBP/ECC_INT_LOC` |
| Product | `/IBP/PRODUCT_ATTR`, `/IBP/PRODUCT_TEXT` | Selection by `/IBP/ECC_INT_MAT` |
| Location product | `/IBP/LOCATIONPRODUCT_ATTR` | Plant-level product data |
| UoM conversion | `/IBP/PRODUCT_UOM_ATTR` | |
| Resource, resource text, resource location | `/IBP/RESOURCE_ATTR`, `/IBP/RESOURCE_TEXT`, `/IBP/RESOURCELOCATION_ATTR` | From work centres (`/IBP/ECC_INT_WC`) |
| Capacity supply | `/IBP/CAPASUPPLY_KF` | Key figure |
| Production source (PDS) | `/IBP/SOURCEPRODUCTION_ATTR`, `/IBP/PRODUCTIONSOURCEITEM_ATTR`, `/IBP/PRODUCTIONRESOURCE_ATTR` | `/IBP/ECC_INT_PDS` |
| Location source (transportation lane) | `/IBP/SOURCELOCATION_ATTR` | From purchasing info records; `/IBP/ECC_INT_TLANE` |
| UoM, currency, exchange rates | Dedicated extractors, `/IBP/EXCHANGE_RATES_KF` | |

Customising for the add-on is under IMG node `/IBP/PAR_PROC/` (SRC-RETAIL-005).

**Transactional (key figure) extractors** (SRC-RETAIL-006):

| Key figure data | Extractor | Notes |
| --- | --- | --- |
| Orders (sales, purchase, planned, STO) | `/IBP/ORDER_KF` | Staging table `/IBP/ORDER_EXT` |
| Open orders revision | `/IBP/OPEN_ORDERS_REV_KF` | |
| Stock | `/IBP/STOCK_KF` | Staging table `/IBP/STOCK_EXT` |
| Sales history (actuals) | `/IBP/ACTUALS_QTY_CI_KF` | Enhancement implementation `/IBP/ETS_SEL_ACTUALS_QTY_CI` |
| Forecast | `/IBP/FORECAST_QTY_CI_KF` | |
| Total demand | via `/IBP/ETS_SEL_TOTDEMAND_QTY_CI` | |
| Inventory optimisation inputs | `/IBP/INV_SLT_TRANSPORTATION_KF`, `/IBP/INV_SLT_PRODUCTION_KF`, `/IBP/INV_SLT_SUPPLIER_KF` | Lead time variability |

Aggregation: key figure extractors deliver `KEYFIGUREDATE` and can aggregate with a time profile
(`TIMEPROFILEID`, `TIMEPROFILELEVEL`); time profiles are uploaded with `/IBP/ETSTP` into
`/IBP/ETS_TIMEPRF` (SRC-RETAIL-006).

**Operational transactions** (SRC-RETAIL-005, SRC-RETAIL-006): `/IBP/ECC_INT_TRANS` (initial
transfer), `/IBP/ECC_REC_TRANS` (reconciliation, verify exact spelling in your system),
`/IBP/ECC_DEL_ALL` (delete). Change capture for delta uses business transaction events (BTEs) that
fill staging tables; BAdIs `/IBP/ECC_MODEL_CHECK` and `/IBP/ECC_TRANS_DELTA` let you influence model
checks and delta handling.

**Extension mechanisms** (SRC-RETAIL-007):

1. **Append fields** to the extract structures of the extractors (with the DataSource
   maintenance known from BW, `RSA6`), unhide them and reload the CI-DS datastore or the iFlow
   metadata. SAP Help lists component `SCM-IBP-INT-ECC-TS-IO` for master data and `SCM-IBP-INT-ECC-TS`
   for key figures.
2. **Private fields** through customer includes (`CI_IBP_ETS_..._PRI`) in the `/IBP/S_ETS_*_ALL`
   structures, filled in BAdI `/IBP/BADI_ES_ETS_SELECTION`.
3. **BAdIs** for selection, model check and delta (above).

> **Expert judgment:** The add-on extension points are SAP-delivered but they are classic enhancement
> techniques (DataSource appends, classic BAdIs in a separate add-on). Classify each one with ATC and
> the Cloudification Repository for your system. If an object is not classified, treat custom code that
> uses it as Level C and record it in the exception register (SAP-CC-DECISIONS-001, tree 6.14).

### 4.3 SAP Cloud Integration packages

SAP Help describes two relevant content packages (SRC-RETAIL-002):

- **"SAP IBP - Integration with SAP S/4HANA Cloud Private Edition or SAP S/4HANA or SAP ERP"**:
  standard flows, for example sales order history inbound to IBP and demand forecast outbound as
  planned independent requirements, designed for planning areas based on `SAPIBP2`.
- **"SAP IBP Add-On - Reusable Integration flows"**: generic flows such as a generic read process that
  can be configured for any extractor.

The iFlows call the add-on in S/4HANA (through Cloud Connector) and the IBP APIs. SAP Note 3655387 is
referenced on the help page for this content; it was not read for this module.

### 4.4 Real-Time Integration (RTI)

From SAP Help and SAP Learning (SRC-RETAIL-003, SRC-RETAIL-010):

- RTI reuses **CIF** (Core Interface) functions in S/4HANA and transfers **asynchronously** with bgRFC.
- Connectivity: **SAP Connectivity service** plus **Cloud Connector** (on BTP; SAP Help notes this is
  licensed separately).
- Inbound to IBP: master data, orders, stock. Outbound from IBP: planning results (for example planned
  orders, purchase requisitions, STOs), periodically or in real time.
- Setup includes the **RTI Profiles** app, master data type and key figure mappings, the application job
  "Real-Time Integration (Calendar, UoM, Currency)", global parameter
  `RTI_ENABLE_REAL_TIME_OUTBOUND`, and monitoring in the **Message Monitoring** app.
- During order-based planning job chains real-time outbound should be disabled (SRC-RETAIL-003).
- Prerequisite SAP Note 3106619 is named; it was not read for this module.
- RTI is documented for `SAP7F`-based and `SAPIBP2`-based planning areas.
- Order data appears in IBP as external key figures that are not editable (SRC-RETAIL-011).

> **SAP official:** SAP Help calls RTI the primary integration method for order-based planning going
> forward (SRC-RETAIL-003).

> **Technical restriction:** RTI covers master data, orders and stock. SAP Learning states there are no
> plans for RTI for time-series key figures (SRC-RETAIL-009). A harmonized landscape therefore needs
> two channels.

### 4.5 CI-DS

CI-DS is an ETL service with an on-premise agent. It reads the add-on extractors (or tables, views,
files) and loads IBP staging tables through IBP's data integration. Existing landscapes often use it
for everything. The SAP blog of 2025-03-12 states that CI-DS is not being sunset and moves from Neo to
Kyma; new customers are guided to SAP Cloud Integration for time series (SRC-RETAIL-008,
SRC-RETAIL-009).

> **Unverified:** SAP-CDS-CDC-001 section 4.7 marks CI-DS reading CDS views as unverified. This module
> adds that CI-DS reads the add-on extractors (SRC-RETAIL-007 describes reloading the CI-DS datastore
> after appending extractor fields). Reading a custom CDS view directly from CI-DS remains to be
> verified for your agent version.

### 4.6 Outbound from IBP to S/4HANA

| Result | Channel | Lands in S/4HANA as |
| --- | --- | --- |
| Demand forecast (time series) | SAP Cloud Integration package | Planned independent requirements (SRC-RETAIL-002) |
| Supply plan (OBP) | RTI outbound | Planned orders, PRs, STOs (CIF-based) (SRC-RETAIL-003) |
| Key figures for custom use | OData read + custom inbound | Custom tables or BO, PIRs, replenishment parameters |
| Safety stock targets | Cloud Integration / CI-DS | Article x site MRP data (verify target fields) |

### 4.7 OData services in IBP

- `PLANNING_DATA_API_SRV`: read key figures by planning area, version and scenario; `$select`
  mandatory; ~50,000 records per page recommended; key figure delta function imports;
  `_isNull` properties; delta query results valid for 20 minutes (SRC-RETAIL-004). See
  SAP-IBP-MODEL-001 section 9 for request examples.
- `MASTER_DATA_API_SRV` with communication scenario `SAP_COM_0720` (SRC-RETAIL-014).

### 4.8 Retail specifics

| Retail topic | Standard coverage | Gap and design |
| --- | --- | --- |
| Variants | Products extracted per material; variant is a material | Decide grain: variant or aggregated (colour). Variant-creating values need a wrapper (SAP-RETAIL-ARTICLE-001 9.4) |
| Generic article attributes | Product attributes from material master; append for more | Append extractor fields or custom feed through released views |
| Sites | `/IBP/LOCATION_ATTR` covers plants | Store clusters, regions: append or custom attribute feed |
| Listing | Location product from plant data | Filter by listing validity; plant data exists for listed articles in many configurations, verify |
| DC -> store lanes | `/IBP/SOURCELOCATION_ATTR` from info records (external) | Internal lanes from retail supply source determination need a custom feed (expert judgment) |
| Sales history | `/IBP/ACTUALS_QTY_CI_KF` from sales documents | POS sales (from POS DM / CAR or goods issues) need a custom key figure feed |
| Segmentation | Not covered in this module's sources | Model segments as attributes or aggregate; verify add-on support |
| Seasons | Not standard | Product attribute via append or custom feed |
| STOs as supply | `/IBP/ORDER_KF` (time series) or RTI orders | Verify document types included |

## 5. Internal working and architecture

### 5.1 Time-series landscape with SAP Cloud Integration

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  subgraph S4[S/4HANA Retail]
    EX[/IBP/ extractors/]
    ST[(Staging tables<br/>/IBP/*_EXT)]
    BTE[BTE change capture] --> ST
    ST --> EX
    CDS[Custom CDS feeds<br/>released views]
    PIR[PIR creation]
  end
  CC[Cloud Connector]
  subgraph IS[SAP Integration Suite]
    IF1[iFlow: master data and key figures]
    IF2[iFlow: forecast to PIR]
  end
  subgraph IBP[SAP IBP]
    STG[Staging / data integration]
    PA[Planning area SAPIBP2-based]
  end
  EX --> CC --> IF1 --> STG --> PA
  CDS --> CC
  PA --> IF2 --> CC --> PIR
```

### 5.2 Order-based landscape with RTI

```mermaid
sequenceDiagram
  participant S4 as S/4HANA (CIF, bgRFC)
  participant CC as Cloud Connector / Connectivity service
  participant IBP as SAP IBP (RTI)
  S4->>CC: Initial transfer master data, orders, stock (integration model)
  CC->>IBP: Inbound queues
  IBP->>IBP: Map to MDTs and external key figures (RTI profile)
  S4-->>IBP: Delta changes (orders, stock) asynchronous
  IBP->>IBP: Supply planning operator (OBP job chain, real-time outbound off)
  IBP->>CC: Outbound planned orders / PRs / STOs
  CC->>S4: CIF inbound -> documents created or changed
  Note over IBP: Monitor in Message Monitoring app
```

### 5.3 Harmonized two-channel landscape

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TB
  S4[S/4HANA] -->|RTI: master data, orders, stock| IBP[IBP harmonized planning area]
  S4 -->|Cloud Integration or CI-DS: time-series key figures| IBP
  IBP -->|RTI outbound: supply| S4
  IBP -->|Cloud Integration: forecast as PIR| S4
  IBP -->|OData delta| DP[Data platform / cockpit]
```

## 6. Business use cases

- Weekly demand planning on POS history with forecasts returned as PIRs for DC MRP.
- Daily order-based supply planning for DCs with STOs and POs created by RTI outbound.
- Inventory optimisation for basics with lead-time variability from the add-on.
- Exception cockpit combining IBP alerts with S/4HANA stock (SAP-RAP-PROJECTS-001, project P3).

## 7. Technical use cases

- Append retail attributes (season, brand, merchandise category hierarchy level) to the product
  extractor.
- Custom CDS feed for DC -> store lanes.
- Custom key figure feed for POS sales aggregated to week x article x DC region.
- Delta extraction of consensus demand into a data platform with the key figure delta API.
- Reconciliation reports: S/4HANA listing vs IBP location products.

## 8. Step-by-step implementation

### 8.1 Choosing the technology

1. Identify the planning area base (`SAPIBP2`-based, `SAP7F`-based, or custom time series).
2. For orders, stock and master data in OBP/harmonized: RTI.
3. For time-series key figures: SAP Cloud Integration with the add-on (new), CI-DS (existing).
4. For external consumers of IBP data: OData planning data API with delta.
5. Check the SDI dependency of existing OBP integrations and plan migration (SRC-RETAIL-015).

### 8.2 Adding a retail attribute to product master data (add-on path)

1. Check whether a standard extractor field already carries it (SRC-RETAIL-005).
2. If not, append the field to the extractor's extract structure; fill it in the documented BAdI or
   enhancement (SRC-RETAIL-007).
3. Read the value from released views (for example `I_ProductRetail`) inside the enhancement, or
   through your wrapper.
4. Unhide the field; reload iFlow or CI-DS metadata; map it to the IBP attribute.
5. Classify the enhancement and record it (Level B/C).

### 8.3 Custom feed through CDS (released-view path)

1. Build a flat CDS view entity per IBP MDT or key figure input on released views (SAP-CDS-CDC-001).
2. Enable extraction with CDC where supported; otherwise, full loads with reconciliation.
3. Expose it to the integration tool (ODP for CI-DS or Datasphere, OData for Cloud Integration).
4. Map columns to IBP attributes in the integration flow.

## 9. Code examples

### 9.1 DC -> store lane feed (custom CDS view)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA Retail |
| Target release | S/4HANA 2022 or higher |
| ABAP language version | Standard ABAP (reads a retail customising or supply source table) |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom object `ZI_IbpRetailLane`; source of DC assignment per site and article (retail supply source determination; table and fields require verification) |
| Required released APIs | `I_ProductPlantBasic` (released) for listing check; no released view for retail supply source determination was found |
| Clean Core | Level C (internal retail table) - isolate and record |
| Known limitations | `zretail_supply_source` stands for the real supply source table, which must be identified in your system; lead time column illustrative |
| Verification | Illustrative or pseudocode |

```cds
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'IBP location source DC to store (example)'
@Analytics.dataExtraction.enabled: true
define view entity ZI_IbpRetailLane
  as select from zretail_supply_source as Src            -- placeholder for the real supply source table
    inner join   I_ProductPlantBasic   as Listed
      on  Listed.Product = Src.article
      and Listed.Plant   = Src.store
{
  key Src.article           as PRDID,
  key Src.store             as LOCID,
  key Src.supplying_site    as LOCFR,
      Src.planned_lead_days as TLEADTIME              -- illustrative attribute name
}
where Src.valid_to >= $session.system_date
```

### 9.2 POS sales history key figure feed

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA Retail |
| Target release | S/4HANA 2022 or higher |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD |
| Required objects | Example custom object `ZI_IbpPosSalesDay` |
| Required released APIs | `I_MaterialDocumentItem_2` (released, SRC-RETAIL-024) |
| Clean Core | Level A |
| Known limitations | Assumes POS sales are posted as goods issues with a specific movement type (`251` is commonly used for POS sales - verify); element names require verification; week calculation must match the IBP time profile |
| Verification | Requires target-system verification |

```cds
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'POS sales per article, site and day for IBP (example)'
define view entity ZI_IbpPosSalesDay
  as select from I_MaterialDocumentItem_2
{
  key Material         as PRDID,
  key Plant            as LOCID,
  key PostingDate      as KEYFIGUREDATE,
      MaterialBaseUnit as UOMID,
      @Semantics.quantity.unitOfMeasure: 'UOMID'
      sum( QuantityInBaseUnit ) as ACTUALSQTY
}
where GoodsMovementType = '251'          -- verify movement type for POS sales in your system
  and GoodsMovementIsCancelled = ''      -- verify element name
group by Material, Plant, PostingDate, MaterialBaseUnit
```

Name note: the view is `ZI_IbpPosSalesDay` (daily grain); aggregate to the time profile in the
integration flow or with the add-on's time profile aggregation.

### 9.3 Filling a private field in the add-on selection BAdI

| Attribute | Value |
| --- | --- |
| SAP product | S/4HANA supply chain integration add-on for SAP IBP |
| Target release | Add-on 2.0 (verify SP) |
| ABAP language version | Standard ABAP |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | BAdI `/IBP/BADI_ES_ETS_SELECTION` (SRC-RETAIL-007); customer include `CI_IBP_ETS_..._PRI` in a `/IBP/S_ETS_*_ALL` structure |
| Required released APIs | `I_ProductRetail` for the value |
| Clean Core | Level B or C depending on the add-on's classification; check ATC |
| Known limitations | Interface, method and parameter names below are placeholders; take them from the BAdI definition |
| Verification | Illustrative or pseudocode |

```abap
CLASS zcl_ibp_ets_season DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_badi_interface.
    " INTERFACES /ibp/if_badi_es_ets_selection.  " placeholder: check BAdI definition
    METHODS fill_season
      CHANGING ct_data TYPE STANDARD TABLE.        " placeholder for /IBP/S_ETS_*_ALL table
ENDCLASS.

CLASS zcl_ibp_ets_season IMPLEMENTATION.
  METHOD fill_season.
    " Idea: for each extracted row, read season attributes from released views
    " (or the season wrapper from SAP-RETAIL-ARTICLE-001) and fill the private field
    " ZZSEASON of the customer include. Buffer reads per package, never per row.
  ENDMETHOD.
ENDCLASS.
```

### 9.4 Reconciliation: listed article x site vs IBP location products

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA Retail and SAP IBP |
| Target release | Any |
| ABAP language version | ABAP for Cloud Development (S/4HANA side) |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD |
| Required objects | Example class `ZCL_IBP_LP_RECON`; outbound HTTP to IBP through a communication arrangement |
| Required released APIs | `I_ProductPlantBasic`; IBP `MASTER_DATA_API_SRV` |
| Clean Core | Level A on the S/4HANA side |
| Known limitations | IBP call shown as pseudocode; entity names of the master data API to check in its metadata |
| Verification | Illustrative or pseudocode |

```abap
CLASS zcl_ibp_lp_recon DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_lp, product TYPE c LENGTH 40, plant TYPE c LENGTH 4, END OF ty_lp,
           tt_lp TYPE SORTED TABLE OF ty_lp WITH UNIQUE KEY product plant.
    METHODS run IMPORTING iv_plant TYPE ty_lp-plant
                RETURNING VALUE(rv_missing_in_ibp) TYPE i.
  PRIVATE SECTION.
    METHODS read_ibp IMPORTING iv_plant TYPE ty_lp-plant RETURNING VALUE(rt_lp) TYPE tt_lp.
ENDCLASS.

CLASS zcl_ibp_lp_recon IMPLEMENTATION.
  METHOD run.
    SELECT FROM i_productplantbasic
      FIELDS product, plant
      WHERE plant = @iv_plant
      INTO TABLE @DATA(lt_s4).
    DATA(lt_ibp) = read_ibp( iv_plant ).
    LOOP AT lt_s4 INTO DATA(ls_s4).
      IF NOT line_exists( lt_ibp[ product = ls_s4-product plant = ls_s4-plant ] ).
        rv_missing_in_ibp += 1.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD read_ibp.
    " Pseudocode: call IBP MASTER_DATA_API_SRV (SAP_COM_0720) for the location product MDT
    " filtered by LOCID = iv_plant, page through results, map PRDID/LOCID to rt_lp.
  ENDMETHOD.
ENDCLASS.
```

## 10. Explanation of the code

- **9.1** fills the most common retail gap: internal lanes. It filters by listing so that IBP does not
  get lanes for unlisted combinations. Because it reads an internal retail table, it is Level C and
  belongs in a wrapper package with an exception record.
- **9.2** shows that POS history can be fed from released goods movement views if POS sales are posted
  as goods issues. If sales come from a POS data management layer (CAR), take them from there instead
  (SAP-RETAIL-INTEGRATION-001).
- **9.3** shows where to put retail attributes into standard extraction: private fields filled in the
  selection BAdI, with reads buffered per data package.
- **9.4** is a reconciliation pattern every IBP project needs: compare what S/4HANA says exists with
  what IBP plans.

## 11. Diagrams

See section 5 (time-series landscape, RTI sequence, harmonized landscape). Decision tree:

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  Q1{Which data?} -->|Orders, stock, master data for OBP or SAPIBP2| RTI[RTI]
  Q1 -->|Time-series key figures| Q2{New or existing landscape?}
  Q2 -->|New| SCI[SAP Cloud Integration + add-on]
  Q2 -->|Existing CI-DS| CIDS[Keep CI-DS, plan Kyma move]
  Q1 -->|IBP results to external consumers| OD[OData planning data API with delta]
  Q1 -->|Retail gap: lanes, POS, seasons| CUST[Custom CDS feed or extractor append]
  CUST --> CL{Released views cover it?}
  CL -->|Yes| A[Level A]
  CL -->|No| C[Wrapper, Level C, exception register]
```

## 12. Best practices

- Start from the planning area contract (SAP-IBP-MODEL-001 section 8).
- Use standard extractors and iFlows first; extend with appends and private fields; build custom feeds
  only for real gaps.
- Read custom values from released views even inside add-on enhancements.
- Separate channels by data type in harmonized planning (RTI for orders, Cloud Integration for key
  figures).
- Build reconciliation from day one.
- Monitor in IBP (Message Monitoring for RTI, data integration job logs) and in S/4HANA (bgRFC, CIF
  queues).
- Disable RTI real-time outbound during OBP job chains (SRC-RETAIL-003).

## 13. Common mistakes

- Assuming RTI also moves time-series key figures (SRC-RETAIL-009).
- Expecting the add-on to create DC -> store lanes from retail supply sources.
- Sending variant x store x day history to a planning level of style x region x week without
  aggregation.
- Forgetting deletion: delisted articles stay in IBP unless the feed handles removal.
- Building new OBP integrations on SDI.

## 14. Anti-patterns

- A custom RFC that writes directly into IBP staging through undocumented paths.
- One mega-iFlow per planning area that mixes master data, orders and key figures.
- Duplicate change capture (custom triggers on tables plus add-on BTEs).
- Pulling the full planning area through OData daily instead of using delta.

## 15. Performance considerations

- Use the add-on's time profile aggregation to reduce key figure rows (SRC-RETAIL-006).
- Paginate OData (~50,000 records per call, SRC-RETAIL-004).
- Initial RTI transfer of large retail networks needs planned windows and queue monitoring.
- Custom CDS feeds: push filters (listing, horizon) to the database; avoid calculated fields on huge
  tables (SAP-HANA-CDS-PERF-001).

## 16. Security considerations

- Separate communication users and arrangements per scenario.
- Cloud Connector access control: expose only needed RFC functions and paths.
- Planning data (supplier volumes, margins) is confidential; restrict IBP roles and data platform
  consumers.

## 17. Testing strategies

- Small test planning area with a few styles, variants, stores, DCs and suppliers.
- Contract tests on feed outputs (columns, types, keys).
- End-to-end tests for each outbound document type (PIR, planned order, PR, STO).
- Reconciliation counts after every load.

## 18. Debugging and troubleshooting

| Symptom | Likely cause | Check |
| --- | --- | --- |
| RTI messages stuck | Cloud Connector, bgRFC queues | Message Monitoring app, bgRFC monitor |
| Orders missing in IBP | Integration model selection, RTI profile mapping | RTI profile, CIF integration model |
| Key figure load rejected | Master data missing | Load order |
| Appended field empty | Field hidden or BAdI not filling | `RSA6`, BAdI implementation |
| Delta not picked up | Staging tables not filled (BTE) | `/IBP/*_EXT` tables |
| Forecast not visible as PIR | iFlow mapping, version/requirements type | Cloud Integration monitor, PIR transaction |

## 19. Alternatives and trade-offs

| Decision | Option A | Option B | Trade-off |
| --- | --- | --- | --- |
| Time-series channel | SAP Cloud Integration | CI-DS | Strategic direction for new customers vs existing investment |
| Retail attributes | Extractor append | Separate custom feed | Single flow vs cleaner separation and Level A reads |
| IBP data for analytics | OData delta | Export to data platform through Business Data Cloud (verify availability) | Control vs managed |
| POS history | From goods movements | From POS data management / CAR | Simplicity vs richer data (returns, promotions) |

## 20. Real-world enterprise scenarios

**Migrating a fashion retailer from CI-DS to the harmonized setup (illustrative).** The retailer ran
time-series demand planning with CI-DS and wanted order-based supply planning for DCs. The target
design kept CI-DS for time series for the first year (supported, SRC-RETAIL-008), introduced RTI for
master data, orders and stock, and moved iFlows to SAP Cloud Integration in a second phase. Custom
feeds for DC -> store lanes and POS history were rebuilt on released views where possible.

**Variant explosion (illustrative).** A first load sent all variants of all generic articles for all
stores; IBP planning objects grew far beyond the sizing. The fix aggregated demand to style x colour x
DC and limited location products to listed combinations.

## 21. Hands-on exercises

1. Draw your landscape and assign each data object to a channel with a source reference.
2. List the add-on extractors you need and mark gaps.
3. Design the DC -> store lane feed for your system (identify the real supply source table).
4. Write the RTI setup checklist from SAP Help (SRC-RETAIL-003) for your landscape.

## 22. Exercises with reference solutions

**Exercise 1.** A new customer wants order-based supply planning and time-series demand planning in a
`SAPIBP2`-based planning area. Which channels?
*Solution:* RTI for master data, orders and stock; SAP Cloud Integration with the add-on for
time-series key figures (SRC-RETAIL-009).

**Exercise 2.** Where do you add a season attribute to extracted product data?
*Solution:* Append the field to the extractor structure or use a private field in the customer include
and fill it in `/IBP/BADI_ES_ETS_SELECTION`, reading the value from released views or a wrapper
(SRC-RETAIL-007).

**Exercise 3.** Why do DC -> store lanes often need a custom feed?
*Solution:* The standard location source extractor derives lanes from purchasing info records, which
represent external suppliers (SRC-RETAIL-005); internal retail supply sources are not covered in the
documented extractor.

**Exercise 4.** An existing OBP integration uses SDI. What do you plan?
*Solution:* Migration to RTI before the announced end of SDI support (SRC-RETAIL-015, verify date in
SAP's deprecation information).

## 23. Interview questions and answers

1. **Name the S/4HANA-IBP integration options.** Cloud Integration with add-on, CI-DS, RTI, SDI
   (ending for OBP), CSV, OData, cXML (SRC-RETAIL-001).
2. **What does the add-on provide?** Extractors, staging tables, transactions, change capture, BAdIs
   (SRC-RETAIL-005 to SRC-RETAIL-007).
3. **What is RTI technically?** CIF-based asynchronous integration with bgRFC through Cloud Connector
   and Connectivity service (SRC-RETAIL-003).
4. **Does RTI support time-series key figures?** No; SAP has no plans for it (SRC-RETAIL-009).
5. **Is CI-DS being retired?** SAP product management said no and announced a move to Kyma
   (SRC-RETAIL-008).
6. **How do forecasts return to S/4HANA?** As planned independent requirements through the Cloud
   Integration package (SRC-RETAIL-002).
7. **How do you extend extraction?** Append fields (`RSA6`), private fields with BAdI
   `/IBP/BADI_ES_ETS_SELECTION` (SRC-RETAIL-007).
8. **How do you read IBP data incrementally?** Key figure delta API of `PLANNING_DATA_API_SRV`.
9. **What is special about retail?** Variant grain, listing, internal lanes, POS history,
   segmentation, seasons.
10. **Where is the clean core risk?** Add-on enhancements and custom feeds on internal tables; classify
    and record them (SAP-CC-DECISIONS-001).
11. **Why disable real-time outbound during OBP job chains?** To avoid partial results being sent while
    planning runs (SRC-RETAIL-003).
12. **What would you reconcile?** Listed article x site vs location products, open orders, stock totals.

## 24. Mastery checklist

- [ ] I can choose the channel per data type with sources.
- [ ] I can list and extend add-on extractors.
- [ ] I can explain RTI setup and monitoring.
- [ ] I can design retail custom feeds and classify them.
- [ ] I can extract IBP data with delta.

## 25. Related topics

SAP-IBP-MODEL-001, SAP-RETAIL-ARTICLE-001, SAP-SCM-PROCESSES-001, SAP-RETAIL-INTEGRATION-001,
SAP-RETAIL-COOKBOOK-001, SAP-CDS-CDC-001 (CDS extraction, section 4.7), SAP-CC-DECISIONS-001 (tree 6.14).

## 26. Official documentation and references

- SAP Help IBP 2611: data integration scenarios (SRC-RETAIL-001), Cloud Integration with S/4HANA
  (SRC-RETAIL-002), RTI (SRC-RETAIL-003), planning data API (SRC-RETAIL-004), add-on master data,
  transactional data and extensions (SRC-RETAIL-005, SRC-RETAIL-006, SRC-RETAIL-007).
- SAP Community blog on integration direction (SRC-RETAIL-008).
- SAP Learning: harmonized planning area (SRC-RETAIL-009), RTI (SRC-RETAIL-010), IBP data import
  options (SRC-CDS-016).
- Master data API with SAP_COM_0720 (SRC-RETAIL-014), SDI discontinuation article (SRC-RETAIL-015).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for the options and RTI facts from SAP Help; Medium for add-on object names (taken from SAP Help, not checked in a system); Low for the SDI end date (consultant source)
- Verified against: SRC-RETAIL-001 to SRC-RETAIL-010, SRC-RETAIL-014, SRC-RETAIL-015, SRC-CDS-016
- Not verified: SAP Notes 3655387 and 3106619 (named, not read); exact spelling of the reconciliation transaction; BAdI interface names; movement type for POS sales; retail supply source table; public edition coverage of the add-on scenarios. No code was executed, syntax-checked or activated.
