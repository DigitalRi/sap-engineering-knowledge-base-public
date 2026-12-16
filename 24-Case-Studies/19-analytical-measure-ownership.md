---
id: SAP-CASE-ANALYTICAL-MEASURE-OWNERSHIP-001
title: "Owning a shared KPI across embedded and enterprise analytics"
domain: CASE
type: case-study
difficulty: advanced
priority: P1
prerequisites: ["SAP-CDS-ANALYTICS-001","SAP-DATA-EMBEDDED-001","SAP-DATA-DATASPHERE-001"]
deployment_models: ["S4HANA_ON_PREMISE","S4HANA_PRIVATE_CLOUD","S4HANA_PUBLIC_CLOUD"]
minimum_release: requires_verification
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: '2026-12-16'
review_frequency: quarterly
volatility: moderate
tags: ["case-study","analytics","datasphere","kpi","data-governance"]
sources: ["SRC-CASE-016","SRC-CASE-023","SRC-DATA-008"]
---

# Owning a shared KPI across embedded and enterprise analytics

## Context

> **Illustrative case, not a customer account:** Two synthetic dashboard teams show different monthly net order value. The embedded operational view groups by posting date in document currency; the cross-system report groups by source order date and translates amounts after combining currencies.

## Invariant and alternatives

A shared name needs a shared definition and accountable owner. Grain, time semantics, late changes, units/currency, status inclusion and security form part of the contract.

| Route | When it fits |
| --- | --- |
| Operational embedded query | Current single-system operational question, exact source restrictions and low lag. |
| Governed enterprise model | Cross-system history, harmonized keys/rates and a measured freshness contract. |
| Separate explicitly named measures | Two legitimate business questions that cannot use one set of definitions. |

## Decision

> **Recommendation:** Assign the finance or reporting product owner to decide the business definition, and an engineering custodian per layer to implement and reconcile it. Choose one measure based on posting-date net orders by currency; publish the enterprise version only with explicit currency conversion date, rate type, currency, sign and aggregation order. If the order-date view remains valuable, give it a different name. Publish version, lineage, consumer contracts and expected lag.

Do not add document-currency values across currencies. Reconcile by source and currency before conversion. Verify the analytical query uses the intended semantics rather than changing labels on the dashboard.

## Acceptance and failure drill

- Start with three synthetic rows: +100 USD and -20 USD posted in one month, plus +100 EUR posted in the next month against an earlier order. Prove the first month is 80 USD at document currency and the EUR row moves only when a deliberately different order-date measure is selected.
- Load an approved artificial rate fixture, apply it at the agreed calculation point and compare normalized totals at source-currency grain before using a cross-currency rollup.
- Replay one late reversal and an unauthorized organization scope. Record the expected reconciliation difference while the downstream model is stale and verify restricted scope is not visible through an export.
- Preserve the old measure/version until named consumers have signed off.

## When to change the decision

If the KPI requires data the operational source cannot expose under its verified release, or the enterprise copy cannot meet security/residency or freshness needs, scope the measure differently rather than comparing unrelated totals as equivalent.

## Evidence required before implementation

Confirm available CDS datasets, query paradigm and provider support, actual consumer release, grain/units, fiscal calendar and conversion rules, lineage owner, role filters, data residency and freshness agreement. No analytical query or enterprise model was run.

## Practise or review these modules

- [Analytical CDS models - cubes, dimensions, queries and hierarchies](../05-CDS/07-analytical-cds-models.md) (SAP-CDS-ANALYTICS-001)
- [Embedded analytics in SAP S/4HANA: VDM, analytical queries, key user tools, Fiori analytical apps and SAC live connections](../11-Data-Analytics/04-embedded-analytics-in-s4hana.md) (SAP-DATA-EMBEDDED-001)
- [SAP Datasphere and SAP HANA Cloud: spaces, semantic modeling, replication and transformation flows, catalog, governance, quality and lineage](../11-Data-Analytics/02-sap-datasphere.md) (SAP-DATA-DATASPHERE-001)

## Sources

- [Searching for Views in Embedded Analytics](https://learning.sap.com/courses/discovering-sap-s-4hana-embedded-analytics/searching-for-views_c153cda5-ca34-428a-b65e-f82061fc3663) (SRC-CASE-016)
- [Aggregation Steps in the ABAP Analytical Engine](https://help.sap.com/docs/abap-cloud/abap-analytics/4930a72d0f794b0f99d2f66320ad39ae.html) (SRC-CASE-023)
- [Describing Embedded Analytics (SAP Learning, Implementing SAP S/4HANA Cloud Private Edition)](https://learning.sap.com/courses/implementing-sap-s-4hana-cloud-private-edition/describing-embedded-analytics_d536b335-62e2-402f-a2d3-c30bdc6a3a76) (SRC-DATA-008)
