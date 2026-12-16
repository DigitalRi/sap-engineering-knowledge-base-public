---
id: SAP-DATA-BDC-001
title: "SAP Business Data Cloud: components, data products, relation to Datasphere, SAP Databricks and BDC Connect"
domain: DATA
type: module
difficulty: intermediate
priority: P1
prerequisites:
  - SAP-ARCH-LANDSCAPE-001
related_topics:
  - SAP-DATA-DATASPHERE-001
  - SAP-DATA-BW-001
  - SAP-DATA-REPLICATION-001
  - SAP-DATA-SAC-001
  - SAP-DATA-EMBEDDED-001
  - SAP-AI-BUSINESS-AI-001
  - SAP-RADAR-OVERVIEW-001
  - SAP-ARCH-LANDSCAPE-001
deployment_models:
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - S4HANA_ON_PREMISE
  - BTP_CLOUD_FOUNDRY
minimum_release: "SAP Business Data Cloud (SaaS, launched February 2025); source support per data product (verify)"
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: volatile
estimated_hours: 6
tags: [business-data-cloud, bdc, data-products, datasphere, sap-databricks, bdc-connect, zero-copy, delta-sharing, intelligent-applications, knowledge-graph, business-data-fabric, open-resource-discovery]
aliases: [BDC, SAP BDC, SAP Business Data Cloud, SAP Databricks, BDC Connect, data product, intelligent applications]
sources: [SRC-DATA-001, SRC-DATA-002, SRC-DATA-003, SRC-DATA-004, SRC-DATA-005, SRC-ARCH-008, SRC-ARCH-010, SRC-INT-009, SRC-INT-010]
---

# SAP Business Data Cloud

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 6 hours |
| Market relevance | High and rising - SAP's central data and AI offering since 2025 |
| Future relevance | High - SAP positions BDC as the foundation for business AI on SAP data |
| Clean Core relevance | Indirect: SAP-managed data products replace custom extraction code |
| Products | SAP Business Data Cloud (SaaS) |
| Volatility | High - roadmap items change quarterly |

## 1. Executive summary

**SAP Business Data Cloud (BDC)** was announced in February 2025 together with a partnership with Databricks
(SRC-ARCH-008). It is a **SaaS offering that bundles SAP's data and analytics products** with SAP-managed
**data products** and **intelligent applications**. According to SAP's product page (SRC-DATA-001), its
components are:

| Component | Role in BDC |
| --- | --- |
| **SAP Datasphere** | Data management, modelling, semantic layer, catalog; a core component |
| **SAP Analytics Cloud** | BI, planning and analytic applications |
| **SAP Business Warehouse** | Existing BW investments brought into BDC (private cloud edition) |
| **SAP Databricks** | Databricks capabilities (notebooks, ML, data engineering) delivered as part of BDC |
| **SAP Master Data Governance** | Master data quality and governance |
| **SAP HANA Cloud** | Database and data lake foundation |

On top of these SAP describes governed **data products**, **intelligent applications** with Joule agents, a
**knowledge layer** (SAP Knowledge Graph), the **business data fabric** concept and **SAP Business Data Cloud
Connect** for **zero-copy, bi-directional sharing** with SAP Databricks, Snowflake, Microsoft Fabric, Google
BigQuery and Amazon Athena (SRC-DATA-001).

> **SAP official:** SAP's FAQ states that BDC is not the same as SAP Datasphere; Datasphere is one of its core
> components and remains available as a standalone product (SRC-DATA-001, SRC-DATA-004).

## 2. Learning objectives

1. Explain what BDC is and is not, and its components.
2. Explain SAP-managed and customer-managed data products.
3. Explain SAP Databricks and BDC Connect and when to use them.
4. Describe the role of ABAP developers and architects in BDC programmes.
5. Separate confirmed capabilities from roadmap items.

## 3. Prerequisites

- [Landscape overview](../01-SAP-Architecture/04-landscape-overview.md) (SAP-ARCH-LANDSCAPE-001).

## 4. Conceptual explanation

### 4.1 Data products

A **data product** is a self-describing, read-only dataset with metadata for analytical use, described through
**Open Resource Discovery (ORD)** (SRC-DATA-005). Two kinds:

| Kind | Who builds | Storage | Example |
| --- | --- | --- | --- |
| **SAP-managed** | SAP Foundation Services, from application models (for S/4HANA: CDS views) | Dedicated HANA Cloud data lake object store | Purchasing, sales, finance entities |
| **Customer-managed** | Customer in Datasphere (and in future tools such as Data Product Studio, roadmap) | Datasphere object store | Extended or cross-source products |

Pipelines perform initial and delta replication. Customers **install** data products into Datasphere or SAP
Databricks; sharing to partners uses **Delta Sharing** without copying. Custom fields arrive in the object store
but SAP standard models ignore them (SRC-DATA-005). The public catalog of data products is on the Business
Accelerator Hub (data products section).

> **Unverified:** Supported source systems, editions and releases per data product. SAP's 2026 deck names S/4HANA
> Private Cloud Edition, SuccessFactors, Ariba and Concur as sources of SAP-managed data products (SRC-DATA-002).
> On-premise S/4HANA support and its timeline must be verified.

### 4.2 Intelligent applications

SAP delivers analytic applications that run on SAP-managed data products and are installed from the BDC cockpit.
The 2026 deck lists examples such as working capital, P&L, workforce planning, spend control tower and
sustainability control tower (SRC-DATA-002). Their availability depends on licensing and source systems.

### 4.3 SAP Databricks and BDC Connect

- **SAP Databricks** is Databricks delivered **inside** BDC, operating directly on installed data products for
  data engineering, ML and AI (SRC-DATA-001).
- **BDC Connect** shares data products **zero-copy** with a customer's **own** platforms. Partnerships with Google,
  Snowflake and Microsoft were announced in Q4 2025; the 2026 deck shows staggered availability (for example
  BigQuery and Snowflake in H1 2026, Fabric in H2 2026) (SRC-DATA-002).

> **Forecast:** Roadmap timelines in SAP webinars are marked as preview and subject to change. Re-check before
> committing project plans.

### 4.4 BW in BDC

BW customers can move BW to a **private cloud edition** inside the BDC context and use the **BW Data Product
Generator** to publish BW InfoProviders as data products into the Datasphere object store (SRC-DATA-003).
See SAP-DATA-BW-001.

### 4.5 Relevance for ABAP developers and technical architects

| Role | Why BDC matters |
| --- | --- |
| ABAP developer | SAP-managed data products are built from **CDS views**: good VDM and CDS knowledge explains what data products contain; custom extensions need custom CDS extraction views or customer data products; source-side monitoring and prerequisites (Cloud Connector, ABAP integration notes) |
| Technical architect | Decide data products versus replication flows versus BW; plan zero-copy sharing with existing lakehouses; ensure SAP API Policy compliance (SRC-INT-009); budget capacity units; data governance |

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  subgraph Sources
    S4[S/4HANA Cloud / PCE]
    LOB[SuccessFactors, Ariba, Concur]
    BWS[BW / BW/4HANA]
    NS[Non-SAP sources]
  end
  subgraph BDC[SAP Business Data Cloud]
    FS[Foundation Services<br/>pipelines, ORD metadata]
    OS[(HANA Cloud data lake<br/>object store)]
    DSP[Datasphere<br/>semantic layer, catalog]
    DBX[SAP Databricks]
    SAC[SAP Analytics Cloud]
    APPS[Intelligent applications<br/>Joule agents]
    KG[Knowledge Graph]
  end
  S4 --> FS
  LOB --> FS
  FS --> OS
  BWS -->|Data Product Generator| OS
  NS --> DSP
  OS -->|install| DSP
  OS -->|install| DBX
  DSP --> SAC
  DSP --> APPS
  OS -->|BDC Connect zero copy| EXT[Snowflake, Fabric, BigQuery, Databricks, Athena]
```

## 6. Business use cases

- **Retail:** margin and inventory analytics combining SAP sales data products with external footfall and weather
  data in SAP Databricks.
- **Purchasing:** spend control tower application on SAP-managed procurement data products.
- **Supply chain:** feeding planning and demand-sensing models from governed products.
- **Finance:** working capital and P&L applications without custom extraction.

## 7. Technical use cases

- Replacing custom extraction to a lakehouse with zero-copy sharing.
- Publishing BW content as data products during BW modernisation.
- Training ML models on governed SAP data inside SAP Databricks.

## 8. Step-by-step implementation (evaluation)

1. Inventory current analytics flows (BW, Datasphere, third-party tools, custom extracts).
2. Map them to available SAP-managed data products and intelligent applications.
3. Identify gaps (custom fields, custom objects) needing customer data products or replication flows.
4. Decide platform for data science: SAP Databricks inside BDC or existing platform via BDC Connect.
5. Check source prerequisites, regions (the 2026 deck states 16 data centres across AWS, Azure and GCP with
   expansion planned, SRC-DATA-002) and commercial model.
6. Pilot one domain with reconciliation against existing reports.

## 9. Code examples

### 9.1 Data product evaluation sheet

| Attribute | Value |
| --- | --- |
| SAP product | SAP Business Data Cloud |
| Target release | n/a |
| ABAP language version | n/a |
| Deployment model | NOT_APPLICABLE |
| Required objects | None - documentation artefact |
| Required released APIs | None |
| Clean Core | n/a |
| Known limitations | Product names are placeholders; check the catalog for real names |
| Verification | Illustrative or pseudocode |

```yaml
domain: Purchasing
requirement: spend by supplier, material group, plant, month; invoice payment terms
candidate_products:
  - name: "<SAP-managed purchase order data product>"
    covers: [supplier, material group, plant, net amount, dates]
    gaps: [custom field ZZ_SEASON on PO item]
  - name: "<SAP-managed supplier invoice data product>"
    covers: [invoice amount, payment terms]
    gaps: []
gap_strategy: customer data product in Datasphere joining the installed product with a replication flow
              from a custom CDS extraction view exposing ZZ_SEASON
consumption: SAC story via Datasphere; SAP Databricks notebook for supplier risk
sharing: BDC Connect to the group lakehouse (availability for our platform: verify)
```

### 9.2 Notebook outline in SAP Databricks (PySpark, illustrative)

| Attribute | Value |
| --- | --- |
| SAP product | SAP Databricks in SAP Business Data Cloud |
| Target release | Current |
| ABAP language version | n/a |
| Deployment model | NOT_APPLICABLE |
| Required objects | Installed data products exposed as tables (catalog and schema names depend on installation) |
| Required released APIs | None |
| Clean Core | n/a |
| Known limitations | Table names are placeholders; catalog structure of installed products must be checked |
| Verification | Illustrative or pseudocode |

```python
from pyspark.sql import functions as F

po   = spark.table("<catalog>.<purchasing_schema>.purchase_order_item")      # installed data product
inv  = spark.table("<catalog>.<purchasing_schema>.supplier_invoice_item")
risk = spark.table("main.external.supplier_risk_scores")                     # non-SAP data

spend = (po.groupBy("supplier", "material_group", F.date_trunc("month", "creation_date").alias("month"))
           .agg(F.sum("net_amount").alias("spend")))

result = spend.join(risk, on="supplier", how="left")
result.write.mode("overwrite").saveAsTable("main.analytics.supplier_spend_risk")
```

## 10. Explanation of the code

- **9.1** forces a gap analysis before anyone builds custom extraction.
- **9.2** shows the intended pattern: SAP data products as read-only inputs, joined with non-SAP data, writing
  results to the customer's own schema.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  A[Analytics or AI need on SAP data] --> B{SAP-managed data product or intelligent app fits?}
  B -- yes --> C[Install in BDC]
  B -- partly --> D[Customer data product extends it]
  B -- no --> E[Replication flow or BW path<br/>SAP-DATA-REPLICATION-001]
  C --> F{Data science on own lakehouse?}
  F -- yes --> G[BDC Connect zero-copy sharing]
  F -- no --> H[SAP Databricks inside BDC]
```

## 12. Best practices

1. Start with SAP-managed content; extend rather than rebuild.
2. Keep a catalog with owners for customer data products.
3. Reconcile new products against existing reports during transition.
4. Separate confirmed features from roadmap in every decision document.

## 13. Common mistakes

| Mistake | Fix |
| --- | --- |
| Treating BDC as a renamed Datasphere | It is a bundle with data products, apps and Databricks |
| Expecting custom fields in SAP models | Plan customer data products |
| Planning on roadmap dates | Mark as forecast, re-verify |

## 14. Anti-patterns

- Copying data products into yet another lake "just in case".
- Rebuilding SAP-delivered applications with custom code before evaluating them.

## 15. Performance considerations

- Zero-copy sharing avoids replication but queries run against shared storage; check performance with realistic
  workloads.
- Delta frequency of SAP-managed products is defined by SAP (verify per product).

## 16. Security considerations

- Data access controls in Datasphere and Databricks; consistent authorization models across platforms.
- Data residency through region choice.
- Sharing contracts and access reviews for BDC Connect recipients.

## 17. Testing strategies

- Reconciliation of key figures between data products and S/4HANA reports.
- Test custom field propagation into customer data products.

## 18. Debugging and troubleshooting

| Symptom | Check |
| --- | --- |
| Data product not available for install | Source system connection and prerequisites; licensing |
| Missing custom fields | Expected behaviour of SAP models (SRC-DATA-005); build customer product |
| Shared data not visible on partner platform | BDC Connect availability for that platform and region |

## 19. Alternatives and trade-offs

| Option | When |
| --- | --- |
| Datasphere standalone | Customers not ready for BDC; semantic layer and replication only |
| BW/4HANA | Mature EDW investments; modernise over time |
| Third-party lakehouse with replication | Existing platform; use BDC Connect or replication flows rather than ODP RFC tools (SRC-INT-010) |

## 20. Real-world enterprise scenarios

**Wholesale distributor.** Uses SAP-managed procurement products and the spend control tower; supplier risk scoring
runs in SAP Databricks with external data. Previously, a custom extract job and a third-party extraction tool fed
the same scenario.

**Retail group with an existing Snowflake platform.** Keeps Snowflake for enterprise reporting and receives SAP data
products through BDC Connect once available, replacing nightly file extracts.

## 21. Hands-on exercises

1. Browse the data product catalog on the Business Accelerator Hub for your domain and list five products with
   their source system.
2. Write the evaluation sheet (9.1) for one domain.

## 22. Exercises with reference solutions

**Exercise A.** Management asks: "Do we still need Datasphere if we buy BDC?"
*Solution:* Datasphere is a core component of BDC; buying BDC includes the Datasphere capabilities. The question
is about licensing and migration of an existing tenant (SAP mentions tenant rewiring, SRC-DATA-004).

**Exercise B.** A data scientist wants S/4HANA data in the company's Databricks workspace.
*Solution:* Use data products shared via BDC Connect (if available for that setup) or work in SAP Databricks inside
BDC; avoid third-party ODP RFC tools.

## 23. Interview questions and answers

1. **What is SAP Business Data Cloud?** A SaaS bundle of Datasphere, SAC, BW, SAP Databricks, MDG and HANA Cloud
   with SAP-managed data products and intelligent applications.
2. **What is a data product?** A self-describing, read-only, governed dataset with ORD metadata.
3. **How do SAP-managed data products get their data from S/4HANA?** Foundation Services replicate from CDS views
   (initial and delta) into an object store.
4. **What is BDC Connect?** Zero-copy, bi-directional sharing of data products with partner platforms.
5. **Is BDC the same as Datasphere?** No; Datasphere is a core component.
6. **What happens to custom fields?** They reach the store but SAP standard models ignore them.
7. **What is the BW Data Product Generator?** A tool that publishes BW InfoProviders as data products.
8. **Why does an ABAP developer care?** Data products are based on CDS; extensions need CDS skills.

## 24. Mastery checklist

- [ ] I can explain BDC components and data products.
- [ ] I can explain SAP Databricks versus BDC Connect.
- [ ] I can run a gap analysis for a domain.

## 25. Related topics

- [SAP Datasphere](02-sap-datasphere.md) (SAP-DATA-DATASPHERE-001)
- [BW/4HANA and its future](03-bw4hana-and-its-future.md) (SAP-DATA-BW-001)
- [Extraction and replication decision matrix](05-extraction-and-replication-decision-matrix.md) (SAP-DATA-REPLICATION-001)
- [SAP Business AI overview](../18-AI-Engineering/06-sap-business-ai-overview.md) (SAP-AI-BUSINESS-AI-001)

## 26. Official documentation and references

- SAP product page "What is SAP Business Data Cloud" (SRC-DATA-001).
- SAP webinar decks 2026 on BDC, BW modernisation and Datasphere (SRC-DATA-002, SRC-DATA-003, SRC-DATA-004).
- SAP Learning: Foundation Services and data products (SRC-DATA-005).
- Launch announcement (SRC-ARCH-008); platform naming (SRC-ARCH-010).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: Medium. Component list and data product concept from SAP sources; roadmap items unverified.
- Not verified: source support for S/4HANA on-premise; availability dates of BDC Connect per partner;
  Data Product Studio timing (SAP decks were inconsistent between Q1 and Q2 2026); data product refresh
  frequency; licensing model.
