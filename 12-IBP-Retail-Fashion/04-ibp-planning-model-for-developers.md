---
id: SAP-IBP-MODEL-001
title: "SAP IBP planning model for developers: planning areas, levels, master data types, key figures, time profiles, order-based vs time-series planning"
domain: IBP
type: module
difficulty: advanced
priority: P1
prerequisites:
  - SAP-RETAIL-LANDSCAPE-001
related_topics:
  - SAP-IBP-INTEGRATION-001
  - SAP-RETAIL-ARTICLE-001
  - SAP-SCM-PROCESSES-001
  - SAP-RETAIL-FUTURE-001
  - SAP-CDS-CDC-001
  - SAP-RAP-PROJECTS-001
  - SAP-RETAIL-LANDSCAPE-001
deployment_models:
  - NOT_APPLICABLE
minimum_release: "SAP IBP releases documented on SAP Learning and SAP Help as of 2026-12-15 (help version 2611 for integration content)"
clean_core_status: not_applicable
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: volatile
estimated_hours: 12
tags: [ibp, planning-area, planning-level, master-data-type, key-figure, time-profile, attribute, version, scenario, planning-operator, order-based-planning, time-series-planning, supply-planning, demand-planning, production-data-structure, source-of-supply, transportation-lane, location-product, harmonized-planning-area, sapibp2, sap7f]
aliases: [IBP planning model, planning area, PA, MDT, KF, OBP, TS planning, PDS, location source, customer source, SAPIBP2, SAP7F]
sources: [SRC-RETAIL-011, SRC-RETAIL-012, SRC-RETAIL-013, SRC-RETAIL-009, SRC-RETAIL-004, SRC-RETAIL-005, SRC-RETAIL-006, SRC-RETAIL-003, SRC-RETAIL-002, SRC-RETAIL-001, SRC-RETAIL-014]
---

# SAP IBP planning model for developers

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 12 hours (at 10 h/week: a little over one week) |
| Market relevance | High for supply chain integration developers; most IBP integration defects are model misunderstandings (expert judgment) |
| Future relevance | High - SAP is moving customers to harmonized planning areas and RTI for order-based data (SRC-RETAIL-009, SRC-RETAIL-003) |
| Clean Core relevance | Indirect - IBP is SaaS; clean core applies to the S/4HANA side of the integration |
| Products and releases | SAP Integrated Business Planning for Supply Chain (cloud, quarterly releases) |
| Deployment models | SaaS only |

## 1. Executive summary

SAP IBP is a SaaS planning application. A developer integrating S/4HANA Retail with IBP does not build
IBP models, but must read them: which **master data types** must be filled, at which **planning
level** key figures are stored, which **time profile** buckets dates fall into, and whether the
planning area is **time-series based** or **order-based**. These decide what the feed sends, how it is
aggregated and which integration technology applies.

Core concepts (SRC-RETAIL-012, SRC-RETAIL-013):

- **Planning area:** the configuration container (attributes, master data types, time profile,
  planning levels, key figures, versions, operators). Planning models from SAP are templates; customers
  copy them.
- **Master data types (MDTs):** simple (for example product, location, customer), compound (for example
  location product), reference, external; virtual MDTs in order-based planning.
- **Planning levels:** combinations of root attributes and a time profile level at which key figures
  are stored or calculated.
- **Key figures:** stored or calculated numbers per planning level and period; can be input,
  calculated, or external (order-based).
- **Time profile:** the bucket hierarchy (for example technical week, week, month, quarter).
- **Order-based planning (OBP)** stores orders (planned, purchase, sales, stock) rather than only
  aggregated time series. SAP's sample OBP planning area is `SAP7F`; harmonized planning area
  `SAPIBP2` combines both worlds (SRC-RETAIL-011, SRC-RETAIL-009).

## 2. Learning objectives

- Read a planning area configuration and derive the integration contract (which MDTs, which key
  figures, at which grain and bucket).
- Explain the difference between time-series and order-based planning and its integration impact.
- Map retail objects (article, variant, site, DC, supplier, assortment) to IBP master data.
- Explain sources of supply, transportation lanes and production data structures in IBP terms.
- Use the IBP OData planning data API for reads and delta extraction.

## 3. Prerequisites

- [S/4HANA Retail and fashion landscape](01-retail-fashion-product-landscape.md) (SAP-RETAIL-LANDSCAPE-001).
- Basic supply chain vocabulary (forecast, safety stock, lead time, lot size).

## 4. Conceptual explanation

### 4.1 Planning model building blocks

| Entity | What it is | Integration relevance |
| --- | --- | --- |
| Attribute | A field such as `PRDID`, `LOCID`, `CUSTID`, colour, brand | Every feed column maps to an attribute |
| Master data type | Table of attribute combinations (simple, compound, reference, external, virtual) | Feeds load MDTs before key figures |
| Time profile | Periods and levels (for example 1 day, 2 week, 3 month) | Dates must be mapped to buckets; the S/4HANA add-on can aggregate with a time profile (SRC-RETAIL-006) |
| Planning level | Root attributes + time level | Key figures are loaded at their base planning level |
| Key figure | Stored, calculated, attribute-as-key-figure, external | Feeds load stored key figures; calculated ones are not loaded |
| Version | Baseline and simulation versions | Feeds normally load the baseline |
| Scenario | What-if copies in the UI | Read APIs can filter by scenario (SRC-RETAIL-004) |
| Planning operator | Algorithm run (for example supply planning heuristic or optimiser, statistical forecasting) | Results become key figures or orders to send back |

Sources: SRC-RETAIL-012, SRC-RETAIL-013.

### 4.2 Master data types for supply planning

| MDT (typical template naming) | Keys | Retail meaning | S/4HANA source via add-on (SRC-RETAIL-005) |
| --- | --- | --- | --- |
| Product | `PRDID` | Article (variant) or aggregated article | `/IBP/PRODUCT_ATTR`, `/IBP/PRODUCT_TEXT` |
| Location | `LOCID` | Store, DC, supplier location, customer location | `/IBP/LOCATION_ATTR` (plant, customer, vendor) |
| Customer | `CUSTID` | Channel, store cluster or real customer | Customer data from the add-on |
| Location product | `PRDID`, `LOCID` | Article x site (listed) | `/IBP/LOCATIONPRODUCT_ATTR` |
| Unit of measure conversion | `PRDID`, `UOMID` | Article units | `/IBP/PRODUCT_UOM_ATTR` |
| Resource, resource location | `RESID`, `LOCID` | DC capacity (rare in retail) | `/IBP/RESOURCE_ATTR`, `/IBP/RESOURCELOCATION_ATTR` |
| Location source | `PRDID`, `LOCID`, `LOCFR` | Transportation lane: supplier -> DC, DC -> store | `/IBP/SOURCELOCATION_ATTR` from purchasing info records (external procurement) |
| Customer source | `PRDID`, `CUSTID`, `LOCID` | Which location supplies a customer | Customer source data (see add-on documentation) |
| Production source header/item/resource | PDS | Production (vertical fashion manufacturers) | `/IBP/SOURCEPRODUCTION_ATTR`, `/IBP/PRODUCTIONSOURCEITEM_ATTR`, `/IBP/PRODUCTIONRESOURCE_ATTR` |

> **Expert judgment:** In retail the decisive question is **which internal lanes exist**. The add-on
> derives location sources from purchasing info records, which cover external suppliers (SRC-RETAIL-005).
> DC -> store lanes from retail supply source determination are usually not covered and need a custom
> feed (see SAP-IBP-INTEGRATION-001).

### 4.3 Product-location combinations

Location product is a compound MDT. IBP plans only combinations that exist in this MDT. In retail it
should follow listing (article x site, SAP-RETAIL-ARTICLE-001): too many combinations cost
performance and licences; too few make demand disappear.

### 4.4 Sources of supply, transportation lanes and PDS

- **Location source** (transportation lane): ship-from location, ship-to location, product, lead
  time, ratio, lot sizes.
- **Customer source:** which location serves which customer.
- **Production source (PDS):** header, items (components) and resources; in S/4HANA built from BOM and
  routing and extracted with `/IBP/ECC_INT_PDS` (SRC-RETAIL-005).
- Supply planning heuristics and optimisers propagate demand along these sources.

### 4.5 Time-series vs order-based planning

| Aspect | Time-series planning | Order-based planning |
| --- | --- | --- |
| Data | Aggregated key figures per period | Individual orders (sales, purchase, planned, stock) plus time-series key figures |
| Typical apps | Demand, S&OP, supply (heuristic/optimiser), inventory, response for time series | IBP for response and supply, OBP supply planning |
| Sample planning area | `SAPIBP1`-style templates (verify naming) | `SAP7F` (SRC-RETAIL-011) |
| Recommended S/4HANA integration | SAP Cloud Integration with the S/4HANA add-on; CI-DS for existing customers | Real-Time Integration (RTI) (SRC-RETAIL-003) |
| Key figures from orders | Not applicable | External key figures, calculated from orders, not editable (SRC-RETAIL-011) |
| Harmonized | `SAPIBP2` combines both (SRC-RETAIL-009) | |

SAP Learning describes the harmonized planning area as using RTI for master data, orders and stock,
SAP Cloud Integration for new customers and CI-DS for existing customers for time series, and states
there are no plans for RTI for time series (SRC-RETAIL-009).

### 4.6 Demand planning and supply planning in brief

- **Demand planning:** sales history (for example from POS or sales orders) -> cleansed history ->
  statistical forecast -> consensus forecast. In retail the history is very granular (variant x store x
  day) and is usually aggregated (variant x DC or style x colour x region per week) for forecasting,
  then disaggregated.
- **Supply planning:** propagates demand over the network (stores <- DCs <- suppliers) and proposes
  supply. Results go back to S/4HANA as planned orders, PRs or STOs (OBP/RTI) or as forecasts / PIRs
  (time series, SRC-RETAIL-002).

### 4.7 Reading IBP data through OData

The planning data API `PLANNING_DATA_API_SRV` reads key figures by planning area, version and
scenario; `$select` is mandatory; SAP recommends about 50,000 records per call with paging; a key
figure delta mechanism (`KeyFigureDeltaDefinition`, `executeKeyFigureDeltaLoad`,
`getStatusKeyFigureDeltaLoad`, `confirmKeyFigureDeltaLoad`) supports incremental extraction; delta
query results stay valid for 20 minutes (SRC-RETAIL-004). The master data API `MASTER_DATA_API_SRV`
uses communication scenario `SAP_COM_0720` (SRC-RETAIL-014).

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TB
  subgraph PA[Planning area]
    AT[Attributes] --> MDT[Master data types]
    TP[Time profile] --> PL[Planning levels]
    MDT --> PL
    PL --> KF[Key figures<br/>stored / calculated / external]
    KF --> V[Versions and scenarios]
    OP[Planning operators] --> KF
  end
  S4[S/4HANA Retail] -->|master data, history, orders| MDT
  S4 -->|key figures| KF
  KF -->|forecasts, supply proposals| S4
```

### 5.1 Retail mapping example

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  A[Variant ART-001-002] --> P[PRDID]
  G[Generic ART-001 + colour] --> PA2[Product attributes<br/>style, colour, season]
  ST[Store ST01] --> L[LOCID]
  DC[DC DC01] --> L
  SUP[Supplier 100200] --> L2[LOCID for supplier location]
  LST[Listing ART-001-002 @ ST01] --> LP[Location product]
  LANE1[Info record supplier->DC] --> LS[Location source]
  LANE2[Supply source DC->store] -.custom feed.-> LS
```

## 6. Business use cases

- Weekly demand plan by style, colour and region; disaggregated to variant x DC.
- Supply plan for DCs that proposes purchase quantities per supplier.
- Inventory optimisation for basics (never-out-of-stock articles).
- Response planning for allocation of scarce goods across channels (OBP).

## 7. Technical use cases

- Derive the integration contract from the planning area (MDT and key figure list).
- Build a custom feed for DC -> store lanes.
- Extract consensus forecasts with the key figure delta API into a data platform.
- Validate that location product combinations match S/4HANA listing.

## 8. Step-by-step implementation: deriving the integration contract

1. In IBP (configuration app), list the planning area's MDTs and the attributes of each.
2. List stored key figures and their base planning levels; ignore calculated key figures.
3. Note the time profile levels used by input key figures (for example technical week).
4. Decide per MDT and key figure: standard add-on extractor, custom extractor, or RTI.
5. Write a mapping table: IBP attribute -> S/4HANA source (released view or extractor field).
6. Define load order: attributes and simple MDTs, compound MDTs, then key figures.
7. Agree on deletion handling (how removed listings or lanes disappear in IBP).

## 9. Code examples

### 9.1 Reading key figures with the planning data API

| Attribute | Value |
| --- | --- |
| SAP product | SAP IBP |
| Target release | Current IBP (documented API, SRC-RETAIL-004) |
| ABAP language version | Not applicable (HTTP) |
| Deployment model | NOT_APPLICABLE (SAP IBP SaaS) |
| Required objects | Communication arrangement for the planning data API (scenario name to check in IBP) |
| Required released APIs | `PLANNING_DATA_API_SRV` |
| Clean Core | Not applicable |
| Known limitations | Planning area `ZRETAIL01`, attribute and key figure names are examples; `$select` is mandatory; page with `$top` and `$skip` |
| Verification | Verified against official documentation |

```http
GET /sap/opu/odata/IBP/PLANNING_DATA_API_SRV/ZRETAIL01?$select=PRDID,LOCID,PERIODID3_TSTAMP,CONSENSUSDEMANDQTY&$filter=PERIODID3_TSTAMP ge datetime'2027-01-04T00:00:00' and LOCID eq 'DC01'&$top=50000&$skip=0&$format=json
Authorization: Basic <communication user>
Accept: application/json
```

### 9.2 Key figure delta extraction sequence

| Attribute | Value |
| --- | --- |
| SAP product | SAP IBP |
| Target release | Current IBP (SRC-RETAIL-004) |
| ABAP language version | Not applicable (HTTP) |
| Deployment model | NOT_APPLICABLE (SAP IBP SaaS) |
| Required objects | A key figure delta definition, for example `FCST_KF_DELTA_LOAD2` (name from SAP's documentation example) |
| Required released APIs | `PLANNING_DATA_API_SRV` |
| Clean Core | Not applicable |
| Known limitations | Parameter names for the function imports must be checked in the service metadata; delta query results are valid for 20 minutes |
| Verification | Verified against official documentation |

```text
1. GET  .../PLANNING_DATA_API_SRV/KeyFigureDeltaDefinitionSet('FCST_KF_DELTA_LOAD2')
2. POST .../PLANNING_DATA_API_SRV/executeKeyFigureDeltaLoad?...        -> returns a delta query id
3. GET  .../PLANNING_DATA_API_SRV/getStatusKeyFigureDeltaLoad?...      -> poll until "Extractable"
4. GET  .../PLANNING_DATA_API_SRV/<result entity>?P_DeltaQueryID=...&$select=...   (page through)
5. POST .../PLANNING_DATA_API_SRV/confirmKeyFigureDeltaLoad?...         -> status "Confirmed"
   (on failure: cancelKeyfigureDeltaLoad)
```

## 10. Explanation of the code

- **9.1** shows the pattern for planning-area reads: the entity set is named after the planning area,
  `$select` lists attributes and key figures, the time attribute filters the horizon. Keep pages near the
  documented 50,000 records.
- **9.2** shows the delta life cycle: define what changes to track, trigger, poll, read, confirm.
  Confirming is what moves the delta pointer; a reader that crashes before confirming can safely
  re-read (SRC-RETAIL-004).

## 11. Diagrams

See sections 5 and 5.1.

## 12. Best practices

- Treat the planning area as the interface contract and version it with the integration.
- Load master data before key figures and orders.
- Keep location products aligned with S/4HANA listing.
- Aggregate retail history before loading if the planning level is above variant x store x day.
- Use the delta API rather than full reads for frequent extracts.

## 13. Common mistakes

- Loading calculated key figures.
- Sending dates without considering the time profile's week definition.
- Creating location products for every article x site instead of listed ones.
- Using RTI for time-series key figures (not supported; SRC-RETAIL-009).

## 14. Anti-patterns

- A custom IBP planning area per integration instead of one model with clear ownership.
- Pulling full planning areas daily through OData into a warehouse.
- Encoding variant attributes in the product ID string.

## 15. Performance considerations

- IBP planning objects grow with product x location x customer combinations; retail granularity
  multiplies them quickly.
- Planning operators run longer with more lanes and location products.
- OData reads: use `$select`, filters and paging (SRC-RETAIL-004).

## 16. Security considerations

- Communication users per scenario; restrict to the planning areas needed.
- Forecasts and supplier volumes are commercially sensitive.

## 17. Testing strategies

- Small test planning area copy with a handful of articles, sites and lanes.
- Reconcile counts: S/4HANA listed article x site vs IBP location products.
- Compare a few key figure values end to end after each load.

## 18. Debugging and troubleshooting

| Symptom | Likely cause | Check |
| --- | --- | --- |
| Demand not propagated to DC | Missing location source | Location source MDT |
| Key figure load rejected | Master data missing for the combination | Load order, MDT content |
| Wrong week | Time profile vs date mapping | Time profile definition |
| OData call fails | Missing `$select` or wrong attribute names | API documentation (SRC-RETAIL-004) |

## 19. Alternatives and trade-offs

| Decision | Option A | Option B | Trade-off |
| --- | --- | --- | --- |
| Planning approach | Time series | Order based | Aggregated speed vs order detail and RTI integration |
| Product grain | Variant | Style x colour | Accuracy vs volume |
| Store level | Every store | Store clusters as customers | Detail vs scalability |

## 20. Real-world enterprise scenarios

**Store cluster demand (illustrative).** A fashion retailer modelled stores as customer IDs grouped
into clusters and planned DC supply at style x colour x cluster. Store-level replenishment stayed in
S/4HANA. The interface sent aggregated weekly POS sales instead of daily variant x store data, which
cut volume by more than an order of magnitude (expert judgment, no measured figure).

## 21. Hands-on exercises

1. Draw the MDT list of a planning area you know and mark the S/4HANA source of each.
2. Write the OData URL to read consensus demand for one product across locations.
3. Design how a new store gets location products in IBP.

## 22. Exercises with reference solutions

**Exercise 1.** Why are orders in OBP not editable as key figures?
*Solution:* External key figures are calculated from orders integrated through RTI and are read-only
in IBP; changes happen on orders (SRC-RETAIL-011).

**Exercise 2.** Which mechanism keeps an external reader in sync with changed forecasts?
*Solution:* The key figure delta API of `PLANNING_DATA_API_SRV` (SRC-RETAIL-004).

## 23. Interview questions and answers

1. **What is a planning area?** The configuration container for attributes, MDTs, time profile,
   planning levels, key figures, versions and operators (SRC-RETAIL-012).
2. **Name MDT types.** Simple, compound, reference, external; virtual in OBP (SRC-RETAIL-013,
   SRC-RETAIL-011).
3. **What is a planning level?** Root attributes plus a time level at which key figures are stored.
4. **Difference between time-series and order-based planning?** Aggregated key figures vs orders; the
   integration technology differs (Cloud Integration/CI-DS vs RTI).
5. **What is `SAPIBP2`?** The harmonized planning area combining OBP and time-series planning
   (SRC-RETAIL-009).
6. **How do you read IBP data incrementally?** Key figure delta API (SRC-RETAIL-004).
7. **What is a location source?** A transportation lane from a ship-from location to a ship-to
   location for a product.
8. **What is a PDS?** Production data structure: production source header, items and resources.

## 24. Mastery checklist

- [ ] I can read a planning area and write its integration contract.
- [ ] I can map retail objects to IBP MDTs.
- [ ] I can explain OBP vs time series and the integration consequence.
- [ ] I can use the planning data API including delta.

## 25. Related topics

SAP-IBP-INTEGRATION-001 (integration technologies in depth), SAP-RETAIL-ARTICLE-001,
SAP-SCM-PROCESSES-001, SAP-CDS-CDC-001.

## 26. Official documentation and references

- SAP Learning: model configuration (SRC-RETAIL-012), MDT and key figures (SRC-RETAIL-013), OBP flexible
  data model (SRC-RETAIL-011), harmonized planning area (SRC-RETAIL-009).
- SAP Help: planning data API (SRC-RETAIL-004), add-on master data (SRC-RETAIL-005), RTI
  (SRC-RETAIL-003), data integration scenarios (SRC-RETAIL-001).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: Medium-High for concepts; Medium for template names
- Verified against: SRC-RETAIL-001, SRC-RETAIL-003, SRC-RETAIL-004, SRC-RETAIL-005, SRC-RETAIL-009, SRC-RETAIL-011, SRC-RETAIL-012, SRC-RETAIL-013
- Not verified: time-series template planning area names other than `SAP7F` and `SAPIBP2`; exact function import parameter names in 9.2; communication scenario for the planning data API. No code or request was executed.
