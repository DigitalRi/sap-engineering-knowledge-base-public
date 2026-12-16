---
id: SAP-DATA-EMBEDDED-001
title: "Embedded analytics in SAP S/4HANA: VDM, analytical queries, key user tools, Fiori analytical apps and SAC live connections"
domain: DATA
type: module
difficulty: intermediate
priority: P1
prerequisites:
  - SAP-CDS-ANALYTICS-001
  - SAP-CDS-VDM-001
related_topics:
  - SAP-CDS-ANALYTICS-001
  - SAP-CDS-VDM-001
  - SAP-CDS-DCL-001
  - SAP-HANA-CDS-PERF-001
  - SAP-DATA-SAC-001
  - SAP-DATA-DATASPHERE-001
  - SAP-DATA-BW-001
  - SAP-DATA-REPLICATION-001
  - SAP-DATA-BDC-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
minimum_release: "S/4HANA all releases; analytical projection views from 2022 (see SAP-CDS-ANALYTICS-001)"
clean_core_status: level_a
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: semiannual
volatility: moderate
estimated_hours: 6
tags: [embedded-analytics, vdm, analytical-query, cds, custom-analytical-queries, custom-cds-views, query-browser, view-browser, kpi, analytical-list-page, multidimensional-reports, sac-live-connection, ina]
aliases: [S/4HANA embedded analytics, Custom Analytical Queries, Query Browser, View Browser, Manage KPIs and Reports, analytical list page, Data Analyzer]
sources: [SRC-DATA-008, SRC-DATA-009, SRC-CDS-015]
---

# Embedded analytics in SAP S/4HANA

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 6 hours |
| Market relevance | High - every S/4HANA project needs operational reporting |
| Future relevance | High |
| Clean Core relevance | Level A when built on released CDS views and key user tools or ABAP Cloud CDS |
| Products | S/4HANA (all editions) |

> **Scope note:** Modelling analytical CDS views (data categories, measures, analytical projection views,
> hierarchies) is covered in [Analytical CDS models](../05-CDS/07-analytical-cds-models.md)
> (SAP-CDS-ANALYTICS-001). This module covers the **tools, architecture and positioning** of embedded analytics.

## 1. Executive summary

Embedded analytics means **real-time operational analytics inside S/4HANA**, directly on the transactional data,
without replication. It is built on the **Virtual Data Model (VDM)** of CDS views and the **analytic engine**
of the ABAP platform. SAP Learning lists the building blocks (SRC-DATA-008):

| Building block | Purpose | Typical user |
| --- | --- | --- |
| VDM CDS views and analytical queries | SAP-delivered data and query models | All |
| **View Browser** | Find CDS views and their annotations | Key user, developer |
| **Custom CDS Views** | Key user app to create CDS views on released views | Key user |
| **Query Browser** | Find analytical queries and open them | Business user |
| **Custom Analytical Queries** | Key user app to build queries on analytical models | Key user |
| **Manage KPIs and Reports** | Define KPIs, evaluations and tiles | Key user |
| **Analytical List Page** (Fiori elements) | Hybrid chart-and-table apps | Developer |
| **Multidimensional Reports** (Web Dynpro grid) | Pivot-style analysis of queries | Business user |
| **Review Booklets** | Collections of analyses | Business user |
| **SAC stories via live connection** | Dashboards on S/4HANA queries without replication | Analyst |

SAC connects **live** to S/4HANA queries (SRC-DATA-009); data stays in S/4HANA.

## 2. Learning objectives

1. Describe the embedded analytics stack and its tools.
2. Decide between embedded analytics, Datasphere/BDC and BW for a reporting requirement.
3. Explain the developer and key user extension paths and their Clean Core level.
4. Plan performance and authorization for analytical queries.

## 3. Prerequisites

- [Analytical CDS models](../05-CDS/07-analytical-cds-models.md) (SAP-CDS-ANALYTICS-001).
- [VDM and released CDS views](../05-CDS/05-vdm-and-released-cds-views.md) (SAP-CDS-VDM-001).

## 4. Conceptual explanation

### 4.1 Architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  T[(S/4HANA tables)] --> B[Basic / interface views I_*]
  B --> C[Analytical cube and dimension views]
  C --> Q[Analytical queries<br/>projection views or query views C_*]
  Q --> AE[Analytic engine]
  AE --> F[Fiori apps: ALP, Multidimensional Reports, KPIs]
  AE -->|InA protocol, live| SAC[SAC stories]
  Q -->|OData| UI[Custom Fiori / other clients]
```

The analytic engine evaluates queries (aggregation, hierarchies, restricted and calculated measures, currency
conversion), applies **CDS access control (DCL)** and serves Fiori and SAC clients.

### 4.2 Extension paths

| Path | Who | Clean Core |
| --- | --- | --- |
| Key user: Custom CDS Views, Custom Analytical Queries, KPIs | Key user | Level A (uses released views) |
| Developer: ABAP Cloud CDS (cube, dimension, analytical projection views) on released views | Developer | Level A |
| Developer: classic CDS on SAP tables (on-premise) | Developer | Level C |
| Custom fields via key user extensibility, then in custom views | Key user | Level A |

### 4.3 When embedded, when Datasphere/BDC, when BW

| Criterion | Embedded analytics | Datasphere / BDC | BW/4HANA |
| --- | --- | --- | --- |
| Data | Only this S/4HANA system | SAP and non-SAP, many systems | SAP-centric EDW |
| Latency | Real time | Replication interval | Batch / near real time |
| History and snapshots | Limited to what the system keeps | Yes | Yes |
| Heavy transformations | No (keep queries simple) | Yes | Yes |
| Load on ERP | Runs on the ERP database | Offloaded | Offloaded |
| Best for | Operational, within-process reporting | Enterprise analytics, AI | Existing EDW investments |

> **Recommended practice:** Use embedded analytics for **operational questions answered within the process**
> ("which of my purchase orders are overdue?") and Datasphere/BDC for **cross-system, historical or
> data-science questions**.

### 4.4 Relevance for ABAP developers and technical architects

| Role | Relevance |
| --- | --- |
| ABAP developer | Builds analytical CDS models, analytical projection views, DCL; tunes CDS performance (SAP-HANA-CDS-PERF-001); exposes analytical queries via OData for Fiori; supports key users with released views |
| Technical architect | Draws the line between operational and enterprise analytics; capacity planning on the ERP database; KPI ownership across embedded and Datasphere layers |

## 5. Internal working and architecture

- Analytical queries are CDS views with query semantics (analytical projection views from 2022 or older query
  views annotated as queries); see SAP-CDS-ANALYTICS-001.
- SAC live connections to S/4HANA use the InA protocol through the ABAP platform; browser-based direct access
  requires CORS or a tunnel setup (configuration specifics: verify in SAC documentation).
- Authorizations: DCL on the views plus start authorizations for queries.

## 6. Business use cases

- **Purchasing:** overdue PO items, supplier delivery performance KPIs.
- **Retail:** store stock coverage and open orders per article.
- **Supply chain:** backlog and delivery reliability per plant.
- **Finance:** real-time P&L by profit center (SAP-delivered content).

## 7. Technical use cases

- Analytical list page app on a custom analytical query.
- KPI tiles on the Fiori launchpad.
- SAC dashboard via live connection for management.

## 8. Step-by-step implementation

1. Search SAP-delivered queries (Query Browser) and apps (Fiori apps reference library) first.
2. If not sufficient, try key user tools (Custom Analytical Queries).
3. If modelling is needed, build ABAP Cloud CDS on released views (cube, dimensions, analytical projection view).
4. Add DCL; test with business users' roles.
5. Expose via Fiori (ALP, Multidimensional Reports) or SAC live connection.
6. Measure performance with realistic data volumes.

## 9. Code examples

### 9.1 Requirement-to-tool mapping (documentation artefact)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA |
| Target release | Any |
| ABAP language version | n/a |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD |
| Required objects | None |
| Required released APIs | None |
| Clean Core | n/a |
| Known limitations | Example decisions |
| Verification | Illustrative or pseudocode |

```text
REQ-17  Buyer: overdue PO items by supplier, drill to item      -> SAP-delivered query/app first; else ALP on custom analytical query
REQ-18  Category manager: margin by season over 3 years         -> Datasphere/BDC (history, POS data)
REQ-19  Plant manager: KPI tile "stock coverage < 5 days"       -> Manage KPIs and Reports on released or custom query
REQ-20  Board: monthly dashboard combining S/4 and CRM          -> SAC on Datasphere analytic model
REQ-21  Key user: add custom field ZZ_SEASON to a PO report     -> Key user extensibility field + Custom Analytical Query
```

For a full CDS modelling example (cube, dimension, analytical projection view with restricted measure, hierarchy)
see [Analytical CDS models](../05-CDS/07-analytical-cds-models.md) section 9.

## 10. Explanation of the code

The mapping shows the decision discipline: standard content, then key user tools, then developer CDS, and
offloading to Datasphere/BDC when history or other sources are involved.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  A[Reporting requirement] --> B{Only S/4HANA data and operational?}
  B -- no --> C[Datasphere / BDC or BW]
  B -- yes --> D{SAP-delivered app or query fits?}
  D -- yes --> E[Use it]
  D -- no --> F{Key user tool enough?}
  F -- yes --> G[Custom Analytical Query / KPI]
  F -- no --> H[ABAP Cloud analytical CDS + Fiori ALP or SAC live]
```

## 12. Best practices

1. Standard content first; key user tools second; developer CDS third.
2. Build on released views (Level A).
3. Keep queries lean; push heavy logic to Datasphere.
4. DCL on every custom analytical view.
5. Test with production-like volumes.

## 13. Common mistakes

| Mistake | Fix |
| --- | --- |
| Multi-year trend analysis in embedded analytics | Datasphere/BDC |
| Missing DCL on custom cubes | Add access control |
| Very deep view stacks | Simplify; check CDS performance |

## 14. Anti-patterns

- Building a full EDW inside the ERP with embedded analytics.
- Excel exports as the main reporting channel.

## 15. Performance considerations

- Queries run on the ERP database: monitor expensive analytical queries; restrict default selections; use
  mandatory filters (variables) for large facts; see SAP-HANA-CDS-PERF-001.

## 16. Security considerations

- DCL, query start authorizations, SAC live connection user propagation (user sees only own data).

## 17. Testing strategies

- Compare query results with transactional reports; test DCL per role; performance tests.

## 18. Debugging and troubleshooting

| Symptom | Check |
| --- | --- |
| Query empty for some users | DCL conditions and roles |
| Slow query | Plan visualization, view stack, filters |
| SAC live connection fails | Connection setup, CORS/SSO configuration (verify) |

## 19. Alternatives and trade-offs

See section 4.3.

## 20. Real-world enterprise scenarios

**Wholesale purchasing.** Buyers use SAP-delivered purchasing apps plus a custom analytical list page for overdue
items with a custom field; management dashboards run in SAC on Datasphere with three years of history.

## 21. Hands-on exercises

1. Use the View Browser to find released purchasing cubes and their queries.
2. Build a Custom Analytical Query on a released cube with a restricted measure.

## 22. Exercises with reference solutions

**Exercise A.** A requirement asks for 5 years of sales history with weather data. Embedded?
*Solution:* No; external data and long history point to Datasphere/BDC.

## 23. Interview questions and answers

1. **What is embedded analytics?** Real-time analytics on S/4HANA data via VDM CDS and the analytic engine.
2. **Which key user tools exist?** Custom CDS Views, Custom Analytical Queries, Manage KPIs and Reports, Query Browser,
   View Browser.
3. **How does SAC use S/4HANA data without replication?** Live connection to analytical queries.
4. **When not to use embedded analytics?** Cross-system, historical, heavy transformation or data science needs.
5. **How are authorizations enforced?** CDS DCL plus query authorizations.

## 24. Mastery checklist

- [ ] I can name the tools and their users.
- [ ] I can decide embedded versus Datasphere versus BW.
- [ ] I can build a Level A analytical extension.

## 25. Related topics

- [Analytical CDS models](../05-CDS/07-analytical-cds-models.md) (SAP-CDS-ANALYTICS-001)
- [SAP Analytics Cloud for developers](06-sap-analytics-cloud-for-developers.md) (SAP-DATA-SAC-001)
- [SAP Datasphere](02-sap-datasphere.md) (SAP-DATA-DATASPHERE-001)

## 26. Official documentation and references

- SAP Learning: embedded analytics (SRC-DATA-008); SAC feature scope (SRC-DATA-009); analytical projection views
  (SRC-CDS-015).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: Medium-high.
- Not verified: availability of Web Dynpro-based Multidimensional Reports in public cloud releases; SAC live connection
  setup details; key user tool scope per edition.
