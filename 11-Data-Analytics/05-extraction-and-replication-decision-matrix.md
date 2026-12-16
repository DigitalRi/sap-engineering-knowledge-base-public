---
id: SAP-DATA-REPLICATION-001
title: "Extraction and replication from SAP: ODP, CDS extraction and CDC, SLT, Datasphere replication flows, data products and APIs - decision matrix"
domain: DATA
type: module
difficulty: advanced
priority: P0
prerequisites:
  - SAP-CDS-CDC-001
  - SAP-INT-OVERVIEW-001
related_topics:
  - SAP-DATA-BDC-001
  - SAP-DATA-DATASPHERE-001
  - SAP-DATA-BW-001
  - SAP-DATA-EMBEDDED-001
  - SAP-DATA-SAC-001
  - SAP-CDS-CDC-001
  - SAP-CDS-ANALYTICS-001
  - SAP-CDS-VDM-001
  - SAP-CC-DECISIONS-001
  - SAP-INT-OVERVIEW-001
  - SAP-INT-EVENTS-001
  - SAP-INT-PATTERNS-001
  - SAP-INT-IDOC-RFC-001
deployment_models:
  - ECC
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "Depends on mechanism: ODP from NetWeaver 7.x with current notes; CDS extraction with CDC from S/4HANA 1909 (see SAP-CDS-CDC-001); replication flows require current ABAP integration prerequisites (SAP Note 2890171, not read)"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: volatile
estimated_hours: 12
tags: [data-extraction, replication, odp, odq, cds-extraction, cdc, slt, replication-flows, data-products, delta-handling, reconciliation, api-policy, odp-rfc, datasphere, business-data-cloud, bw4hana, non-sap-targets]
aliases: [ODP, ODQ, ODQMON, SLT, SAP LT Replication Server, replication flow, ABAP CDC, data product, extraction decision, SAP Note 3255746, delta queue]
sources: [SRC-DATA-005, SRC-DATA-006, SRC-DATA-011, SRC-DATA-012, SRC-INT-009, SRC-INT-010, SRC-CDS-008, SRC-CDS-009, SRC-CDS-010, SRC-CDS-018, SRC-CC-001]
---

# Extraction and replication decision matrix

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 12 hours (at 10 h/week: about 1.5 weeks) |
| Market relevance | Very high - every analytics, AI and planning programme needs SAP data outside the ERP |
| Future relevance | High - the options are changing fast (data products, zero-copy sharing, API Policy) |
| Clean Core relevance | High - released CDS extraction views are Level A; custom extraction on SAP tables Level C; ODP-RFC by third-party tools is not permitted (SRC-INT-010) |
| Products and releases | S/4HANA all editions, ECC, BW/4HANA, Datasphere, Business Data Cloud, SLT (DMIS) |
| Deployment models | All SAP ERP deployments as sources |

> **Scope note:** The ABAP side of CDS extraction (annotations, CDC mapping, the two CDC runtimes, monitoring
> with ODQMON and DHCDCMON, IBP options) is explained in depth in
> [CDS extraction and CDC](../05-CDS/06-cds-extraction-and-cdc.md) (SAP-CDS-CDC-001). This module compares
> **all extraction and replication options** and gives a decision matrix.

## 1. Executive summary

Getting data out of SAP for analytics, planning, AI or other applications has five main families:

| Family | Mechanism | Typical target | Delta | Clean Core |
| --- | --- | --- | --- | --- |
| **ODP** (Operational Data Provisioning) | Providers: classic extractors (ODP_SAPI), CDS views (ODP_CDS), BW InfoProviders (ODP_BW), SLT (ODP_SLT); delta via the operational delta queue (ODQ) | BW/4HANA, BW, Datasphere, SAP Data Services | Yes | Released CDS extraction views: A; classic extractors: B-like (classic); custom extractors on SAP tables: C |
| **ABAP CDC for CDS extraction views** | Trigger-based capture on tables behind a CDS extraction view; in replication flows without ODQ | Datasphere / BDC replication flows | Yes | Released views: A; custom CDS extraction views on SAP tables: C (SAP-CDS-CDC-001) |
| **SLT** (SAP Landscape Transformation Replication Server) | Database triggers and logging tables, real-time table replication; DMIS add-on | HANA, BW, Datasphere (SLT container), custom targets via SDK (SRC-DATA-011) | Real time | Table-level replication of SAP tables: treat as Level C (expert judgment) |
| **Data products** (Business Data Cloud) | SAP-managed pipelines (Foundation Services) build governed datasets from CDS views, stored in an object store, shared by Delta Sharing (SRC-DATA-005) | BDC: Datasphere, SAP Databricks, partner platforms through BDC Connect | Managed by SAP | Level A by design (SAP-managed) |
| **APIs and events** | Released OData APIs, business events | Applications, small volumes, near-real-time signals | Via event + API | Level A |

Two 2026 policy facts shape every design:

> **SAP official:** The SAP API Policy (version 4.2026a) allows only published APIs, forbids circumventing it
> through intermediaries or custom code, and forbids systematic large-scale extraction except through
> SAP-endorsed pathways (SRC-INT-009). SAP's overview of the policy names the **ODP RFC** interface as not
> permitted for customer and partner use (SRC-INT-010).

> **Unverified:** A third-party vendor document identifies the related SAP Note as **3255746**
> (SRC-DATA-012). The note itself was not read; confirm its content and current version before citing it in
> a design.

The default recommendations for 2026:

1. **SAP analytics target (BW/4HANA):** ODP with released CDS extraction views; classic extractors only where
   no CDS alternative exists.
2. **Datasphere / BDC:** SAP-managed **data products** where they exist; otherwise **replication flows** with
   released CDS extraction views (container `CDS_EXTRACTION`); SLT container for tables without suitable views.
3. **Non-SAP lakehouse (Databricks, Snowflake, Fabric, BigQuery):** through **BDC and BDC Connect** (zero copy)
   or Datasphere replication flows with non-SAP targets, rather than third-party tools using ODP-RFC.
4. **Applications needing a few records or signals:** APIs and events, not replication.

## 2. Learning objectives

1. Explain each extraction family, its delta mechanism and its monitoring tools.
2. Pick the right mechanism for a given source, target, volume and latency requirement.
3. Evaluate a proposed third-party extraction design against the SAP API Policy.
4. Design delta handling, deletions, reconciliation and recovery.
5. Explain the role of the ABAP developer in extraction projects (CDS modelling, CDC mapping, performance, authorizations).

## 3. Prerequisites

- [CDS extraction and CDC](../05-CDS/06-cds-extraction-and-cdc.md) (SAP-CDS-CDC-001).
- [Integration landscape and decision guide](../10-Integration/01-integration-landscape-and-decision-guide.md) (SAP-INT-OVERVIEW-001).

## 4. Conceptual explanation

### 4.1 ODP and ODQ

ODP is a framework in the ABAP stack that exposes **providers** to **subscribers** through one interface.
ODQ (operational delta queue) stores delta records per subscriber; ODQMON is the monitor.

| ODP context | Provider type | Notes |
| --- | --- | --- |
| ODP_SAPI | Classic BW DataSources (extractors) | Many released for ODP; S/4HANA has a whitelist of supported extractors (verify current note) |
| ODP_CDS (ABAP_CDS) | CDS views with `@Analytics.dataExtraction.enabled` | Preferred in S/4HANA; delta via CDC or generic timestamp (SAP-CDS-CDC-001) |
| ODP_BW | BW InfoProviders (aDSOs, CompositeProviders) | BW as a source for other systems |
| ODP_SLT | SLT replication through ODQ | Real-time tables into BW |

ODP is consumed by **SAP BW/4HANA and BW** (ODP source system), **SAP Datasphere** (replication flows with
containers `ODP_SAPI` and `ODP_BW`, SRC-DATA-006), and **SAP Data Services**. The ODP **RFC** API used by
non-SAP tools is the interface the 2026 API Policy communication calls out (SRC-INT-010).

### 4.2 CDS extraction with CDC

S/4HANA delivers released CDS views annotated for extraction (for example the `I_*` views in the VDM with
extraction enablement; check the C1/extraction release in the View Browser). Delta comes from:

- **Generic delta** by a timestamp element, or
- **Change data capture (CDC)**, automatic for simple projections or mapped for joins.

Two runtimes exist: the ODQ-based one for ODP subscribers and the ABAP CDC without ODQ for Datasphere
replication flows, monitored with DHCDCMON and DHRDBMON (SRC-CDS-010; details in SAP-CDS-CDC-001).

### 4.3 SLT

SLT is NetWeaver-based, uses **trigger-based change data capture** on source tables and replicates in real time.
Targets include SAP HANA, SAP BW (ODP or table-based), and custom targets through an SDK BAdI from DMIS 2011
SP15 / DMIS 2018 SP00. Typical use cases are side-car scenarios (CAR), Central Finance and S/4HANA sources
including CDS and compatibility views (SRC-DATA-011). In Datasphere, SLT appears as source container `SLT`
with a **mass transfer ID** and requires the DMIS add-on (SRC-DATA-006).

> **Expert judgment:** SLT replicates **tables**, which exposes internal data models to consumers. When the
> table model changes in an upgrade, consumers break. Prefer CDS extraction views where they exist; use SLT
> for real-time needs on stable tables, for tables without CDS coverage, or for migration and Central Finance
> scenarios.

### 4.4 Datasphere replication flows

Replication flows copy data from source containers to targets with three load types: **Initial Only**,
**Initial and Delta**, **Delta Only**. For S/4HANA sources the containers are `CDS_EXTRACTION`, `SQL_SERVICE`,
`ODP_BW`, `ODP_SAPI` and `SLT`. Failed runs restart where they failed; flows can be paused and resumed; the
initial load can use up to 16 parallel jobs. Only simple projections (filters, column selection and mapping)
are allowed; complex logic belongs into transformation flows (SRC-DATA-006).

Targets include Datasphere local tables and, with additional capacity, non-SAP targets (object stores,
Kafka, other databases). The 2026 Datasphere roadmap deck lists new targets such as Microsoft SQL Server,
OneLake, SFTP and SAP Signavio, plus delta-only loads and views as sources (SRC-DATA-004).

> **Unverified:** Commercial terms for non-SAP targets ("premium outbound integration" capacity) and the
> exact target list per region change frequently; verify in the current Datasphere documentation.

### 4.5 Data products in Business Data Cloud

**Data products** are self-describing, read-only datasets with metadata, described through **Open Resource
Discovery (ORD)**. For S/4HANA, SAP's **Foundation Services** read CDS views and build pipelines for initial and
delta replication into an **SAP HANA Cloud data lake object store**; consumers **install** data products into
Datasphere or SAP Databricks; partners consume them through **Delta Sharing** without copying (zero copy).
Custom fields reach the object store but SAP's standard models ignore them. Customer-built data products use
the Datasphere object store (SRC-DATA-005). Details: SAP-DATA-BDC-001.

> **Unverified:** Which S/4HANA deployments (Private Edition versus on-premise) and releases are supported as
> sources for SAP-managed data products, and from which date, must be checked in the current BDC documentation.
> SAP's 2026 deck names S/4HANA Private Cloud Edition as a source for SAP-managed data products (SRC-DATA-002).

### 4.6 APIs and events for data

Released OData APIs are designed for **transactional** access, not mass extraction. Paging through millions of
records via OData is slow, burdens the application server and may violate rate limits. Use APIs for:

- small reference data sets,
- on-demand lookups,
- the "read details" step after a business event (SAP-INT-EVENTS-001).

### 4.7 Delta handling essentials

| Topic | What to decide |
| --- | --- |
| Delta method | CDC (after-image per key), generic timestamp, full load with filter, SLT trigger |
| Deletions | CDC and SLT capture deletions; generic timestamp delta does not unless a deletion flag exists |
| Initialisation | Initial load plus delta init without gaps (CDC and SLT handle this; manual approaches risk gaps) |
| Late changes | Changes to old periods (postings in closed periods, reversals) must flow as deltas |
| Re-initialisation | When structure changes, rerun initial loads; plan downtime or parallel load |
| Idempotency at target | Upsert by key; avoid insert-only targets for after-image deltas |

### 4.8 Reconciliation

Every replication needs a reconciliation control: record counts and key figure sums per period or
organisational unit, compared between source (via a released CDS view or API) and target. SAP-CDS-CDC-001
section 9.6 shows an ABAP reconciliation query; SAP-INT-PATTERNS-001 shows the target side.

### 4.9 SAP and non-SAP data integration

| Need | Recommended path |
| --- | --- |
| Combine SAP and non-SAP data for analytics | Datasphere or BDC as the semantic layer; non-SAP data through Datasphere connections, replication or federation |
| Non-SAP lakehouse needs SAP data | BDC Connect zero-copy sharing with supported partners, or SAP Databricks inside BDC (SAP-DATA-BDC-001) |
| SAP needs non-SAP data in transactions | APIs or events into S/4HANA, not replication into S/4HANA tables |
| Planning (IBP, SAC Planning) | Dedicated integrations (SAP-CDS-CDC-001 section 4.7; SAP-DATA-SAC-001) |

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  subgraph S4[S/4HANA / ECC]
    T[(Application tables)]
    CDS[Released CDS extraction views]
    EXT[Classic extractors]
    ODQ[(ODQ)]
    CDCB[(ABAP CDC buffers /1DH/*)]
    SLTT[SLT triggers + logging tables]
    T --> CDS
    T --> EXT
    T --> SLTT
    CDS -->|ODP_CDS delta| ODQ
    EXT -->|ODP_SAPI| ODQ
    CDS -->|CDC without ODQ| CDCB
  end
  ODQ --> BW[BW/4HANA ODP source system]
  ODQ --> DSP[Datasphere replication flow<br/>ODP_SAPI / ODP_BW containers]
  CDCB --> DSP2[Datasphere replication flow<br/>CDS_EXTRACTION container]
  SLTT --> SLT[SLT server / DMIS] --> DSP3[Datasphere SLT container / HANA / BW]
  CDS --> FS[BDC Foundation Services] --> OBJ[(HANA Cloud data lake object store)]
  OBJ -->|install| DSPB[Datasphere in BDC]
  OBJ -->|install| DBX[SAP Databricks]
  OBJ -->|Delta Sharing zero copy| PART[Partner platforms via BDC Connect]
  X[Third-party tool] -. ODP RFC: not permitted per API Policy .-> ODQ
```

## 6. Business use cases

- **Retail sales analytics:** POS and billing data from S/4HANA into Datasphere for margin analysis by article,
  store and season; reconciliation against finance.
- **Purchasing spend analytics:** purchase orders, goods receipts and invoices as data products or CDS
  extraction views, combined with supplier risk data from a non-SAP source.
- **Supply chain planning:** time series and master data to IBP (CI-DS or Integration Suite, see SAP-CDS-CDC-001).
- **Finance:** Central Finance replication through SLT.
- **AI:** feature tables in SAP Databricks built from data products.

## 7. Technical use cases

- Replacing nightly full extracts by custom ABAP reports with CDC-based delta flows.
- Migrating a BW on classic extractors to CDS-based ODP providers.
- Moving a third-party ODP-RFC extraction to a policy-compliant path.
- Defining custom CDS extraction views when no released view covers a need (Level C when built on SAP tables).

## 8. Step-by-step implementation (selection procedure)

1. **Define the requirement:** source system and release, entities, volume (initial and daily delta),
   latency, target, consumers, retention, data protection classification.
2. **Check SAP-managed content first:** data products in the BDC catalog (api.sap.com data products), BW/4HANA
   content, released CDS extraction views in the View Browser.
3. **Apply the decision matrix** (section 11) to pick the mechanism.
4. **Check policy and licence:** SAP API Policy, Datasphere/BDC capacity units for outbound targets, SLT licence.
5. **Design delta, deletions and reconciliation** (4.7, 4.8).
6. **Design monitoring:** ODQMON, DHCDCMON/DHRDBMON, SLT cockpit, Datasphere monitors, BW process chains.
7. **Prototype with realistic volume**, including a re-initialisation test.
8. **Document** in the interface register with owner and recovery procedure.

## 9. Code examples

### 9.1 Custom CDS extraction view on a released view (CDC-ready projection)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA (on-premise, Private Edition); S/4HANA Cloud Public Edition with developer extensibility |
| Target release | S/4HANA 2022+ (CDC annotations from 1909; see SAP-CDS-CDC-001) |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD |
| Required objects | Example custom view `ZC_PurchaseOrderItemExtract`; released source `I_PurchaseOrderItemAPI01` |
| Required released APIs | `I_PurchaseOrderItemAPI01` - its release state and whether CDC is supported on views that select from it must be checked in your system |
| Clean Core | Level A if all used views are released and the annotation combination is allowed for custom views in ABAP Cloud |
| Known limitations | Automatic CDC requires a projection whose key maps to a single table key; on a released API view, CDC support depends on SAP's annotations of that view. Element names follow common naming but must be checked |
| Verification | Requires target-system verification |

```abap
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Purchase order items for extraction'
@Analytics.dataCategory: #FACT
@Analytics.dataExtraction.enabled: true
@Analytics.dataExtraction.delta.changeDataCapture.automatic: true
define view entity ZC_PurchaseOrderItemExtract
  as select from I_PurchaseOrderItemAPI01
{
  key PurchaseOrder,
  key PurchaseOrderItem,
      Material,
      Plant,
      @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
      OrderQuantity,
      PurchaseOrderQuantityUnit,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      NetPriceAmount,
      DocumentCurrency,
      PurchasingDocumentDeletionCode
}
```

### 9.2 Replication requirement and decision record (YAML)

| Attribute | Value |
| --- | --- |
| SAP product | Any |
| Target release | n/a |
| ABAP language version | n/a |
| Deployment model | All |
| Required objects | None - documentation artefact |
| Required released APIs | None |
| Clean Core | n/a |
| Known limitations | Team convention |
| Verification | Illustrative or pseudocode |

```yaml
flow_id: DF-0012
purpose: Spend analytics by supplier, material group and plant
source: S/4HANA 2023 on-premise (Private Edition in 2027)
entities: purchase order items, goods receipts, supplier invoices
volume: initial 40 million rows; daily delta about 150,000 rows
latency: hourly
target: Datasphere (inside Business Data Cloud), space PURCHASING
consumers: SAC stories; SAP Databricks feature table for supplier risk model
options_considered:
  - data_product: "SAP-managed purchasing data products - check catalog; use if fields sufficient"
  - replication_flow_cds: "CDS_EXTRACTION container with released extraction views - chosen for invoice fields not in data product"
  - slt: "rejected - table level, no need for real time"
  - third_party_odp_rfc: "rejected - not permitted per SAP API Policy communication"
delta: CDC (initial and delta); deletions via CDC; late postings flow as delta
reconciliation: daily count and net amount per company code and month, alert on difference
monitoring: Datasphere flow monitor; DHCDCMON and DHRDBMON in source; SM37 for CDC jobs
clean_core: released views only (Level A); one custom extraction view on released views
owner: Data platform team; source-side ABAP owner: procurement extension team
```

### 9.3 Delta merge at a non-SAP target (SQL, illustrative)

| Attribute | Value |
| --- | --- |
| SAP product | Non-SAP target database or lakehouse receiving after-image deltas |
| Target release | n/a |
| ABAP language version | n/a |
| Deployment model | NOT_APPLICABLE |
| Required objects | Example tables `stg_po_item_delta` (with change mode column) and `po_item` |
| Required released APIs | None |
| Clean Core | n/a |
| Known limitations | The name and values of the change mode column depend on the replication tool and target; check what your flow writes |
| Verification | Illustrative or pseudocode |

```sql
MERGE INTO po_item AS t
USING (
  SELECT * FROM (
    SELECT d.*, ROW_NUMBER() OVER (PARTITION BY purchase_order, purchase_order_item
                                   ORDER BY change_sequence DESC) AS rn
    FROM stg_po_item_delta d
  ) WHERE rn = 1                                   -- keep latest after-image per key
) AS s
ON  t.purchase_order = s.purchase_order
AND t.purchase_order_item = s.purchase_order_item
WHEN MATCHED AND s.change_mode = 'D' THEN DELETE
WHEN MATCHED THEN UPDATE SET material = s.material, plant = s.plant,
                             order_quantity = s.order_quantity, net_price_amount = s.net_price_amount
WHEN NOT MATCHED AND s.change_mode <> 'D' THEN
  INSERT (purchase_order, purchase_order_item, material, plant, order_quantity, net_price_amount)
  VALUES (s.purchase_order, s.purchase_order_item, s.material, s.plant, s.order_quantity, s.net_price_amount);
```

## 10. Explanation of the code

- **9.1** builds on a released view so the extraction stays Level A. The deletion code is included so that
  logical deletions in purchasing are visible downstream. Whether CDC works on this projection depends on the
  annotations of the released view; if not, use a released extraction view directly or a mapped CDC view
  (SAP-CDS-CDC-001 section 9.2).
- **9.2** documents why a mechanism was chosen and why others were rejected, including the policy reason.
- **9.3** applies after-image deltas idempotently: duplicates of the same change overwrite with the same values,
  and deletions remove the row.

## 11. Diagrams

### 11.1 Decision matrix

| Criterion | Data products (BDC) | Replication flow, CDS_EXTRACTION | ODP to BW/4HANA (CDS or extractors) | SLT | Released OData API | Business events | Third-party via ODP RFC |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Typical target | Datasphere, SAP Databricks, partners via BDC Connect | Datasphere, selected non-SAP targets | BW/4HANA, BW | HANA, BW, Datasphere, custom via SDK | Applications | Applications | Non-SAP tools |
| Volume | High | High | High | High | Low | n/a (signals) | High |
| Latency | SAP-managed schedule (verify) | Configurable delta interval | Process chain schedule | Real time | On demand | Near real time | Tool-dependent |
| Delta | Managed | CDC | ODQ delta (CDC, generic, extractor delta) | Trigger-based | Application logic | Event-based | ODQ |
| Deletions | Managed | Yes (CDC) | Depends on provider | Yes | Manual | Event types | Depends |
| Modelling effort | Low (SAP content) | Medium (view choice) | Medium | Low on source, high downstream (table semantics) | High for bulk | Low | Medium |
| Clean Core | A | A with released views; C with custom views on SAP tables | A (released CDS) / classic extractors | C (table level, expert judgment) | A | A | Not permitted (SRC-INT-010) |
| Upgrade robustness | High | High | High for CDS; medium for extractors | Low-medium | High | High | n/a |
| Best for | Standard analytics and AI on SAP data | Gaps in data products, custom views | Existing BW landscapes | Real-time tables, Central Finance, migration | Lookups | Process triggers | Do not use |

### 11.2 Decision tree

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  A[Need SAP data outside the ERP] --> B{Few records or a process trigger?}
  B -- yes --> C[Released API / business event]
  B -- no --> D{SAP-managed data product covers the need?}
  D -- yes --> E[Install data product in BDC<br/>Datasphere or SAP Databricks; share via BDC Connect]
  D -- no --> F{Target is BW/4HANA?}
  F -- yes --> G[ODP with released CDS extraction views;<br/>classic extractors only if no CDS alternative]
  F -- no --> H{Real time on tables required?}
  H -- yes --> I[SLT, document Level C dependency]
  H -- no --> J[Datasphere replication flow<br/>CDS_EXTRACTION with released views]
  J --> K{Released view missing?}
  K -- yes --> L[Custom CDS extraction view:<br/>on released views = A, on SAP tables = C]
  A --> M{Proposal uses third-party ODP RFC?}
  M -- yes --> N[Stop: not permitted per SAP API Policy;<br/>move to an endorsed path]
```

## 12. Best practices

1. **Check SAP-managed data products and BW content first.**
2. Prefer **released CDS extraction views**; keep custom extraction views thin.
3. **One flow per business entity**, not one per report.
4. Always design **deletions and late changes**.
5. Build **reconciliation** in from day one.
6. Monitor source-side buffers (ODQ, CDC buffers, SLT logging tables); they grow when targets stop.
7. Keep **data protection** in mind: replicate only needed personal data; apply retention.

## 13. Common mistakes

| Mistake | Effect | Fix |
| --- | --- | --- |
| Using OData APIs for mass extraction | Slow, timeouts, application server load | Replication flow or data product |
| Generic timestamp delta without deletions | Deleted records stay in the target | CDC or deletion flags |
| Forgetting to stop subscriptions of retired flows | Logging tables and buffers keep growing | Remove subscriptions; monitor ODQMON/DHCDCMON |
| SLT on volatile tables consumed directly by reports | Breaks after upgrades | Semantic layer in Datasphere, or CDS views |
| No reconciliation | Silent data loss | Daily reconciliation |
| Third-party extraction via ODP RFC | Policy violation, support risk | Endorsed path |

## 14. Anti-patterns

- **"Copy every table"** data lakes without semantics, ownership or deletion handling.
- **Custom ABAP extract reports writing files** every night as the main data supply.
- **Shadow replication** set up by individual teams without registration.
- **Using replication to feed transactional processes** that should use APIs or events.

## 15. Performance considerations

- Initial loads of large entities: partitioning and parallel jobs (up to 16 for replication flows,
  SRC-DATA-006); schedule outside business peaks.
- CDC triggers add write overhead on source tables; monitor during mass processing (SAP-CDS-CDC-001 section 15).
- Mapped CDC views with many joins increase the cost of delta calculation.
- Delta intervals: shorter intervals mean more frequent small loads; balance latency and load.

## 16. Security considerations

- **Authorization:** extraction runs with a technical user; `@AccessControl` on extraction views does not filter
  replication the way it filters dialog access in all paths. Verify how DCL applies to your extraction path and
  apply target-side authorizations (Datasphere data access controls, BW analysis authorizations).
- **Personal data:** minimise; mask or pseudonymise where possible; retention in the target.
- **Network:** Cloud Connector for on-premise sources; restrict exposed resources.

## 17. Testing strategies

- Volume test of initial load with production-like data.
- Delta test: create, change, delete, late posting; check target.
- Restart test: stop target, accumulate deltas, resume; verify no loss or duplicates.
- Reconciliation test with an intentional difference.

## 18. Debugging and troubleshooting

| Symptom | Where to look |
| --- | --- |
| ODP delta missing | ODQMON queues and subscriptions; CDC jobs |
| Replication flow delta stalls | Datasphere flow monitor; DHCDCMON, DHRDBMON, SM37 for `/1DH/*` jobs (SRC-CDS-010) |
| SLT latency growing | SLT cockpit (LTRC), logging tables, background jobs |
| Counts differ | Deletions, filters, late changes, authorization filters on the extraction user |
| Prerequisite errors connecting S/4HANA to Datasphere | SAP Note 2890171 (ABAP integration prerequisites, SRC-CDS-018; not read) |

## 19. Alternatives and trade-offs

| Option | Strength | Weakness |
| --- | --- | --- |
| Federation (virtual access) instead of replication | No copy, current data | Load on source, latency, availability coupling |
| Data products | Governed, SAP-maintained, zero copy | Coverage and customisation limits (custom fields ignored by SAP models) |
| Replication flows | Flexible, CDC, many targets | You own modelling, monitoring and costs |
| SLT | Real time | Table semantics, Level C coupling |
| BW/4HANA | Mature EDW with content | Separate system; future in BDC context (SAP-DATA-BW-001) |

## 20. Real-world enterprise scenarios

**Fashion retailer, seasonal analytics.** Billing and POS data replicated through replication flows from
released CDS extraction views into Datasphere; article master and season attributes through a custom
extraction view on released views. A daily reconciliation against financial postings found a missing filter
on returns during the first week.

**Purchasing spend platform.** Purchasing data products installed in BDC cover most needs; supplier invoice
fields not in the data product come from a replication flow. SAP Databricks joins both with external supplier
risk data for a risk score shown in SAC.

**Moving off a third-party extractor.** A company using a third-party tool with ODP RFC moved to Datasphere
replication flows and BDC Connect to its existing lakehouse platform after the 2026 API Policy update. The
lakehouse team kept its tools; only the ingestion path changed.

## 21. Hands-on exercises

1. In the View Browser of an S/4HANA system, find five released CDS views enabled for extraction for
   purchasing; note their delta method.
2. Write the decision record (9.2) for a sales analytics requirement of your choice.
3. Implement the merge (9.3) in a local database with test deltas including deletions and duplicates.

## 22. Exercises with reference solutions

**Exercise A.** A data science team wants all S/4HANA finance line items in Databricks daily. What do you
propose?
*Solution:* Check SAP-managed finance data products in BDC and SAP Databricks (zero copy). If the team uses its
own Databricks workspace, use BDC Connect sharing. If fields are missing, add a replication flow from a
released CDS extraction view. Do not use ODP RFC third-party tools.

**Exercise B.** Central Finance needs real-time replication of postings from ECC. Which mechanism?
*Solution:* SLT is the standard technique in Central Finance scenarios (SRC-DATA-011).

**Exercise C.** A BW/4HANA system uses 2LIS classic extractors. Should it switch to CDS?
*Solution:* Not automatically. Classic extractors remain supported where listed for S/4HANA. Switch when a
released CDS extraction view provides the content, when the BW modernisation path (SAP-DATA-BW-001) moves data
to Datasphere/BDC, or when an extractor is not supported.

## 23. Interview questions and answers

1. **What is ODP and ODQ?** ODP is the provisioning framework exposing extractors, CDS views, BW and SLT as
   providers; ODQ stores deltas per subscriber; ODQMON monitors.
2. **How does CDC for CDS views work in Datasphere replication flows?** Triggers write changed keys to logging
   tables; jobs build after-images in a buffer; the flow reads deltas; no ODQ (SRC-CDS-010).
3. **When SLT?** Real-time table replication, Central Finance, side-car scenarios, tables without CDS coverage.
4. **What are data products in BDC?** SAP-managed or customer-built governed, read-only datasets with ORD
   metadata, stored in an object store and shared zero-copy.
5. **Why is ODP RFC in the news?** SAP's 2026 API Policy communication names it as not permitted for customer
   and partner tools (SRC-INT-010).
6. **Why not use OData APIs for bulk extraction?** They are designed for transactional access; paging large
   volumes is slow and may violate rate limits and the API Policy's extraction clause.
7. **How do you handle deletions?** CDC or SLT capture them; timestamp deltas need deletion flags.
8. **How do you prove completeness?** Reconciliation of counts and sums per period and organisational unit.
9. **What is the ABAP developer's role?** Modelling and releasing CDS extraction views, CDC mapping, performance
   analysis of views, authorization concept, source-side monitoring.
10. **Federation or replication?** Federation for small, current data with tolerant latency; replication for
    volume, history and performance.
11. **What does `Initial and Delta` mean in a replication flow?** Full initial load followed by continuous delta
    capture at the configured interval.
12. **What happens to custom fields in SAP-managed data products?** They reach the object store but SAP's standard
    models ignore them; customers extend with their own data products (SRC-DATA-005).

## 24. Mastery checklist

- [ ] I can explain every extraction family and its delta mechanism.
- [ ] I can apply the decision matrix to a real requirement.
- [ ] I can assess a design against the SAP API Policy.
- [ ] I can design deletions, late changes and reconciliation.
- [ ] I know the monitors on source and target side.

## 25. Related topics

- [CDS extraction and CDC](../05-CDS/06-cds-extraction-and-cdc.md) (SAP-CDS-CDC-001)
- [SAP Business Data Cloud](01-sap-business-data-cloud.md) (SAP-DATA-BDC-001)
- [SAP Datasphere](02-sap-datasphere.md) (SAP-DATA-DATASPHERE-001)
- [BW/4HANA and its future](03-bw4hana-and-its-future.md) (SAP-DATA-BW-001)
- [Clean Core decision trees](../03-Clean-Core/03-clean-core-decision-trees.md) (SAP-CC-DECISIONS-001)
- [Integration patterns](../10-Integration/07-integration-patterns-error-handling-monitoring.md) (SAP-INT-PATTERNS-001)

## 26. Official documentation and references

- SAP Learning: Foundation Services and data products (SRC-DATA-005); replication flows (SRC-DATA-006); SLT use
  cases (SRC-DATA-011).
- SAP API Policy and overview (SRC-INT-009, SRC-INT-010); vendor tech note naming SAP Note 3255746 (SRC-DATA-012).
- CDS extraction and CDC sources (SRC-CDS-008, SRC-CDS-009, SRC-CDS-010, SRC-CDS-018).
- Clean Core levels (SRC-CC-001).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: Medium. Mechanisms are documentation-based; policy and BDC coverage change frequently.
- Not verified: content of SAP Note 3255746 and Note 2890171; supported S/4HANA sources and releases for
  SAP-managed data products; commercial terms for non-SAP replication targets; CDC support on custom views over
  `I_PurchaseOrderItemAPI01`; how DCL applies in each extraction path; ODP_SAPI extractor whitelist for current
  S/4HANA releases; data product refresh frequency.
