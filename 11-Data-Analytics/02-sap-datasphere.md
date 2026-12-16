---
id: SAP-DATA-DATASPHERE-001
title: "SAP Datasphere and SAP HANA Cloud: spaces, semantic modeling, replication and transformation flows, catalog, governance, quality and lineage"
domain: DATA
type: module
difficulty: intermediate
priority: P1
prerequisites:
  - SAP-DATA-BDC-001
related_topics:
  - SAP-DATA-BDC-001
  - SAP-DATA-REPLICATION-001
  - SAP-DATA-BW-001
  - SAP-DATA-SAC-001
  - SAP-DATA-EMBEDDED-001
  - SAP-CDS-ANALYTICS-001
  - SAP-CDS-CDC-001
  - SAP-HANA-PUSHDOWN-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - ECC
  - BTP_CLOUD_FOUNDRY
minimum_release: "SAP Datasphere (SaaS, continuous delivery); standalone or as part of SAP Business Data Cloud"
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: volatile
estimated_hours: 8
tags: [datasphere, hana-cloud, spaces, semantic-modeling, analytic-model, replication-flow, transformation-flow, federation, catalog, data-governance, data-quality, data-lineage, data-marketplace, business-data-fabric]
aliases: [SAP Datasphere, SAP Data Warehouse Cloud, DWC, HANA Cloud, analytic model, transformation flow, data catalog]
sources: [SRC-DATA-001, SRC-DATA-004, SRC-DATA-005, SRC-DATA-006, SRC-CDS-010, SRC-CDS-018]
---

# SAP Datasphere and SAP HANA Cloud

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 8 hours |
| Market relevance | High - central data layer in SAP analytics and in BDC |
| Future relevance | High |
| Clean Core relevance | Moves analytics modelling and data persistence out of the ERP |
| Products | SAP Datasphere (formerly SAP Data Warehouse Cloud), SAP HANA Cloud |

## 1. Executive summary

**SAP Datasphere** is SAP's cloud data management service. It was previously called SAP Data Warehouse Cloud.
It is available **standalone** and as a **core component of SAP Business Data Cloud** (SRC-DATA-001,
SRC-DATA-004). It runs on **SAP HANA Cloud**, which provides in-memory storage and a data lake.

Main building blocks:

| Block | Purpose |
| --- | --- |
| **Spaces** | Isolated areas with their own storage (HANA), compute (Spark for flows, per 2026 deck) and users (SRC-DATA-004) |
| **Connections** | To S/4HANA, ECC, BW, HANA, cloud databases, object stores, non-SAP sources |
| **Data access** | Federation (remote tables), replication (replication flows, remote table replication), and data flows |
| **Transformation** | Views (SQL, graphical), transformation flows with SQL and Python, task chains (SRC-DATA-004) |
| **Semantic modeling** | Business entities, fact and dimension views, **analytic models** (stackable per 2026 deck), hierarchies, currency conversion |
| **Catalog and marketplace** | Discovery, glossary, KPIs, lineage, data sharing; converging with BDC data products |
| **Data access controls** | Row-level security on views |

## 2. Learning objectives

1. Explain spaces, connections, federation and replication.
2. Model an analytic model on replicated S/4HANA data.
3. Explain data governance, quality and lineage features and their limits.
4. Explain where HANA Cloud fits.
5. Describe the ABAP developer's and architect's role.

## 3. Prerequisites

- [SAP Business Data Cloud](01-sap-business-data-cloud.md) (SAP-DATA-BDC-001).

## 4. Conceptual explanation

### 4.1 Federation versus replication

| Mode | How | When |
| --- | --- | --- |
| Federation | Remote tables query the source at runtime | Small, current data; source can carry the load |
| Remote table replication | Snapshot or real-time replication of a remote table | Simple cases (verify current positioning versus replication flows) |
| Replication flow | Mass data movement with initial and delta loads (CDC), restartable (SRC-DATA-006) | S/4HANA and other large sources; also non-SAP targets |
| Data flow / transformation flow | ETL inside Datasphere | Transformations, delta-aware transformations |

### 4.2 Replication flows from S/4HANA

Containers: `CDS_EXTRACTION`, `SQL_SERVICE`, `ODP_BW`, `ODP_SAPI`, `SLT`. Load types: Initial Only, Initial
and Delta, Delta Only. Up to 16 parallel jobs for initial loads; only simple projections; restart after
failure; pause and resume (SRC-DATA-006). On-premise sources connect through Cloud Connector; ABAP-side
prerequisites are collected in SAP Note 2890171 (SRC-CDS-018, not read). Source-side CDC is described in
SAP-CDS-CDC-001. Decision guidance: SAP-DATA-REPLICATION-001.

### 4.3 Semantic modeling

Datasphere distinguishes **semantic usage** of views: fact, dimension, text, hierarchy and others. Facts carry
measures and associations to dimensions; **analytic models** add measures, calculated and restricted measures,
variables and currency conversion for consumption in SAC. The 2026 deck mentions **stacking** of analytic
models (SRC-DATA-004).

> **Expert judgment:** Treat the S/4HANA VDM as the source of semantics. Mirror its dimensions (company code,
> plant, material, supplier) as Datasphere dimensions with the same keys, and keep business logic in one layer.
> When the same logic exists in an S/4HANA analytical query and a Datasphere analytic model, decide which one is
> the master for each KPI.

### 4.4 Data governance, quality and lineage

| Topic | Datasphere features | Limits / additions |
| --- | --- | --- |
| Governance | Spaces, roles, data access controls, catalog with glossary and KPI definitions, ownership metadata | Organisational ownership must be defined by people |
| Quality | Validation in views and flows; consistency checks you build; SAP MDG for master data quality in BDC (SRC-DATA-001) | No complete data quality suite is assumed here; verify current features |
| Lineage | Impact and lineage analysis across Datasphere objects; catalog lineage for connected systems (crawling planned for more sources per 2026 deck) | Source-side lineage into ABAP CDS stacks is limited; document it in the interface register |
| Reconciliation | Build reconciliation views comparing source totals and target totals | See SAP-DATA-REPLICATION-001 |

### 4.5 SAP HANA Cloud

HANA Cloud is the managed HANA database on BTP / SAP Business AI Platform. It offers in-memory column store,
native storage extension and a **data lake** (relational data lake and file store). Datasphere uses HANA Cloud
underneath; BDC uses the HANA Cloud data lake object store for data products (SRC-DATA-005). HANA Cloud can
also be used directly, for example by CAP applications.

### 4.6 Relevance for ABAP developers and technical architects

| Role | Why Datasphere matters |
| --- | --- |
| ABAP developer | Provides CDS extraction views and CDC mapping for replication flows; analyses source-side performance and buffers (DHCDCMON); understands VDM semantics so that Datasphere models are correct; may expose ABAP CDS via SQL service |
| Technical architect | Chooses federation versus replication, space design, security model, cost (capacity units), lineage and ownership; positions Datasphere against embedded analytics and BW |

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  S4[S/4HANA] -->|replication flow CDS_EXTRACTION| L1[Local tables<br/>space INBOUND]
  ECC[ECC] -->|ODP_SAPI| L1
  NS[Non-SAP DB / files] -->|connection| L1
  L1 --> V1[Fact and dimension views<br/>space HARMONISED]
  V1 --> AM[Analytic model]
  AM --> SAC[SAC stories / planning]
  V1 --> TF[Transformation flow<br/>SQL / Python]
  TF --> L2[Aggregated tables]
  L2 --> AM
  V1 --> CAT[Catalog: glossary, KPIs, lineage]
```

## 6. Business use cases

- **Retail:** sales, stock and markdown analytics per season combining S/4HANA, POS and e-commerce data.
- **Purchasing:** spend cube with supplier master from MDG.
- **Supply chain:** inventory coverage and service level KPIs across ERP and WMS.
- **Finance:** group reporting enrichments.

## 7. Technical use cases

- Layered architecture with inbound, harmonised and reporting spaces.
- Data sharing across spaces instead of copying.
- Replicating S/4HANA data to object stores for data science.

## 8. Step-by-step implementation

1. Design spaces (by layer and domain) and roles.
2. Create connections (Cloud Connector for on-premise).
3. Build replication flows with released CDS extraction views.
4. Model dimension and fact views; add data access controls.
5. Build analytic models; test in SAC.
6. Add reconciliation views and task chains; monitor.

## 9. Code examples

### 9.1 SQL view for a fact with reconciliation helper (Datasphere SQL view, illustrative)

| Attribute | Value |
| --- | --- |
| SAP product | SAP Datasphere |
| Target release | Current |
| ABAP language version | n/a |
| Deployment model | NOT_APPLICABLE |
| Required objects | Example local tables `PO_ITEM` (replicated from a CDS extraction view) and `SUPPLIER` |
| Required released APIs | Source side: released CDS extraction views |
| Clean Core | n/a |
| Known limitations | Column names depend on the replicated view; SQL dialect is HANA SQL |
| Verification | Illustrative or pseudocode |

```sql
SELECT
    po."PurchaseOrder",
    po."PurchaseOrderItem",
    po."Supplier",
    s."SupplierName",
    po."Plant",
    po."MaterialGroup",
    TO_DATE(po."CreationDate")            AS "CreationDate",
    po."NetPriceAmount" * po."OrderQuantity" AS "NetOrderValue",
    po."DocumentCurrency"
FROM "PO_ITEM" AS po
LEFT JOIN "SUPPLIER" AS s
       ON s."Supplier" = po."Supplier"
WHERE po."PurchasingDocumentDeletionCode" = ''
```

### 9.2 Reconciliation view (illustrative)

| Attribute | Value |
| --- | --- |
| SAP product | SAP Datasphere |
| Target release | Current |
| ABAP language version | n/a |
| Deployment model | NOT_APPLICABLE |
| Required objects | Example table `SRC_TOTALS` loaded from a source-side totals view |
| Required released APIs | None |
| Clean Core | n/a |
| Known limitations | Needs a source-side totals feed |
| Verification | Illustrative or pseudocode |

```sql
SELECT t."CompanyCode", t."FiscalPeriod",
       t."RecordCount"  AS "SourceCount",
       COUNT(*)         AS "TargetCount",
       t."RecordCount" - COUNT(*) AS "Difference"
FROM "SRC_TOTALS" t
LEFT JOIN "PO_ITEM" p
       ON p."CompanyCode" = t."CompanyCode" AND p."FiscalPeriod" = t."FiscalPeriod"
GROUP BY t."CompanyCode", t."FiscalPeriod", t."RecordCount"
HAVING t."RecordCount" <> COUNT(*)
```

## 10. Explanation of the code

- **9.1** keeps the fact view thin and excludes logically deleted items; semantic usage (fact) and measures are
  set in the view properties and analytic model, not in SQL.
- **9.2** returns only differences, ready for an alert.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  A[Analytics need] --> B{Only S/4HANA data, operational?}
  B -- yes --> C[Embedded analytics<br/>SAP-DATA-EMBEDDED-001]
  B -- no --> D{Existing BW with heavy logic?}
  D -- yes --> E[BW modernisation path<br/>SAP-DATA-BW-001]
  D -- no --> F[Datasphere / BDC]
```

## 12. Best practices

1. Layered spaces with clear ownership.
2. Released CDS extraction views as sources.
3. Data access controls modelled once and reused.
4. Glossary and KPI definitions in the catalog.
5. Reconciliation and monitoring as part of every flow.

## 13. Common mistakes

| Mistake | Fix |
| --- | --- |
| Federating large S/4HANA tables for dashboards | Replicate |
| One space for everything | Layer and domain spaces |
| Business logic duplicated in many views | Shared harmonised layer |

## 14. Anti-patterns

- Datasphere as a dumping ground without semantics.
- Recreating every BW object one-to-one instead of rethinking the model.

## 15. Performance considerations

- Persist views used by many stories; partition large tables.
- Use transformation flows for heavy logic instead of deep view stacks.
- Monitor capacity units and memory.

## 16. Security considerations

- Data access controls; space permissions; connection credentials management.
- Personal data minimisation in replication.

## 17. Testing strategies

- Reconciliation views; regression of KPI values after model changes; access control tests per role.

## 18. Debugging and troubleshooting

| Symptom | Check |
| --- | --- |
| Replication flow failed | Flow monitor; source-side DHCDCMON / ODQMON |
| Wrong numbers | Semantic types, currency conversion, filters, deletions |
| Slow story | View persistence, analytic model complexity |

## 19. Alternatives and trade-offs

Embedded analytics (operational, no copy), BW/4HANA (mature EDW), SAP Databricks (data science), third-party
platforms (company standard). See SAP-DATA-REPLICATION-001 and SAP-DATA-BW-001.

## 20. Real-world enterprise scenarios

**Fashion retailer.** Spaces per domain (sales, merchandise, supply chain), S/4HANA via replication flows, POS via
files in an object store, SAC stories on analytic models. A glossary aligned season and collection definitions
across teams.

## 21. Hands-on exercises

1. In a Datasphere trial, replicate a table, build fact and dimension views and an analytic model.
2. Add a data access control by company code.

## 22. Exercises with reference solutions

**Exercise A.** A dashboard on federated S/4HANA data is slow. What do you do?
*Solution:* Replicate with a replication flow from a released extraction view; persist the view; check the analytic
model.

## 23. Interview questions and answers

1. **What is Datasphere?** SAP's cloud data management service, standalone or in BDC, on HANA Cloud.
2. **Federation or replication?** Federation for small current data; replication for volume and performance.
3. **What is an analytic model?** The semantic consumption model with measures and dimensions for SAC.
4. **What are spaces?** Isolated areas with storage, compute and users.
5. **How does Datasphere get S/4HANA data?** Replication flows from CDS extraction views and other containers, or
   data products in BDC.
6. **What is HANA Cloud?** The managed HANA database and data lake underneath.
7. **What can an ABAP developer contribute?** Extraction views, CDC mapping, source performance, VDM knowledge.

## 24. Mastery checklist

- [ ] I can design spaces and layers.
- [ ] I can build an analytic model on replicated S/4HANA data.
- [ ] I can explain governance, lineage and reconciliation.

## 25. Related topics

- [SAP Business Data Cloud](01-sap-business-data-cloud.md) (SAP-DATA-BDC-001)
- [Extraction and replication decision matrix](05-extraction-and-replication-decision-matrix.md) (SAP-DATA-REPLICATION-001)
- [Analytical CDS models](../05-CDS/07-analytical-cds-models.md) (SAP-CDS-ANALYTICS-001)

## 26. Official documentation and references

- SAP product page (SRC-DATA-001); Datasphere and BDC deck 2026 (SRC-DATA-004); replication flows (SRC-DATA-006);
  CDC runtime (SRC-CDS-010); prerequisites note (SRC-CDS-018).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: Medium.
- Not verified: Spark compute availability per tenant; data quality features; catalog crawling of external systems;
  remote table replication positioning; SQL service container prerequisites; capacity unit model.
