---
id: SAP-RETAIL-INTEGRATION-001
title: "Retail-specific integration: POS inbound and outbound, SAP Customer Activity Repository, allocation, store apps and delivery schedules"
domain: RETAIL
type: module
difficulty: advanced
priority: P2
prerequisites:
  - SAP-RETAIL-ARTICLE-001
  - SAP-SCM-PROCESSES-001
related_topics:
  - SAP-RETAIL-ARTICLE-001
  - SAP-SCM-PROCESSES-001
  - SAP-IBP-INTEGRATION-001
  - SAP-RETAIL-COOKBOOK-001
  - SAP-RETAIL-FUTURE-001
  - SAP-RETAIL-LANDSCAPE-001
  - SAP-CDS-CDC-001
  - SAP-RAP-EVENTS-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
minimum_release: "Released object states from the Cloudification Repository PCE list on 2026-12-15; CAR release not determined"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: semiannual
volatility: moderate
estimated_hours: 8
tags: [retail, pos, point-of-sale, pos-outbound, pos-inbound, car, customer-activity-repository, pos-data-management, allocation, allocation-table, store-apps, in-store-picking, order-delivery-schedules, badi, released-api, omnichannel]
aliases: [POS DM, CAR, POS outbound, assortment list, allocation table, RFM_ALLOCATION_STRATEGY, RFM_POS_OUT_FLD_MAP_MOD]
sources: [SRC-RETAIL-022, SRC-RETAIL-024, SRC-RETAIL-025, SRC-RETAIL-017, SRC-RETAIL-023]
---

# Retail-specific integration: POS, CAR, allocation and store processes

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 8 hours (at 10 h/week: about one week) |
| Market relevance | High in grocery and multi-channel retail; POS and store integration is often the largest interface volume (expert judgment) |
| Future relevance | Medium-High - POS integration stays; the analytics and planning layer around it (CAR, IBP, cloud services) is changing |
| Clean Core relevance | High - several retail outbound, allocation and store app BAdIs are released |
| Products and releases | S/4HANA Retail, public edition retail, SAP Customer Activity Repository (CAR) |
| Deployment models | On-premise, private cloud, public cloud (scope varies) |

## 1. Executive summary

Retail adds integration flows that a discrete-manufacturing S/4HANA does not have:

- **POS outbound:** article master, prices, EANs and promotions sent to store systems. A released BAdI
  `RFM_POS_OUT_FLD_MAP_MOD` (enhancement spot `ES_RFM_PRD_MERCH_SOAP_CFL`) and a released BAdI
  `RFM_POSO_CHECK_EAN_RELEVANCE` exist for this area (SRC-RETAIL-024).
- **POS inbound:** sales, returns, payments and stock movements from stores. Historically handled with
  POS IDocs and the POS data management layer; at scale through **SAP Customer Activity Repository
  (CAR)**, which SAP's product page describes with a multichannel sales repository (including POS audit),
  replenishment planning, assortment planning, allocation management, and promotion management and
  omnichannel pricing, on-premise or cloud (SRC-RETAIL-025).
- **Allocation:** allocation tables distribute merchandise from suppliers or DCs to stores, with
  follow-on POs and STOs; allocation strategies are extensible through released BAdI
  `RFM_ALLOCATION_STRATEGY` (SRC-RETAIL-022, SRC-RETAIL-024).
- **Store processes:** store Fiori apps (product lookup, in-store picking) with released BAdIs and
  interfaces under `LO-RFM-STO-FIO`; order and delivery schedules with released views under `LO-RFM-ODS`
  (SRC-RETAIL-024).

> **Unverified:** No SAP roadmap statement on the future of CAR was found in the sources for this
> module. Do not assume CAR is being replaced or extended; check the SAP Road Map Explorer for your
> scenario. See SAP-RETAIL-FUTURE-001 for labelled forecasts.

## 2. Learning objectives

- Describe POS outbound and inbound flows and their data volumes.
- Explain CAR's role between POS and S/4HANA, analytics and planning.
- Explain allocation tables, rules and strategies and how they create follow-on documents.
- Name released extension points for POS outbound, allocation and store apps.
- Design POS history feeds for IBP.

## 3. Prerequisites

- [Article master data model](02-article-master-data-model.md) (SAP-RETAIL-ARTICLE-001).
- [Purchasing, inventory and supply chain](03-purchasing-inventory-supply-chain.md) (SAP-SCM-PROCESSES-001).

## 4. Conceptual explanation

### 4.1 POS outbound

The store needs article, EAN, price, promotion and tax data. S/4HANA Retail creates **POS outbound**
messages per store (or store group) from master data changes, with initial loads and deltas.

| Element | Notes |
| --- | --- |
| Trigger | Change pointers on article, price and promotion data; scheduled outbound processing |
| Format | Classic: IDocs (for example article master and conditions); newer: SOAP services for product merchandise data (spot name `ES_RFM_PRD_MERCH_SOAP_CFL` suggests this) |
| Extension | `RFM_POS_OUT_FLD_MAP_MOD` to modify field mapping; `RFM_POSO_CHECK_EAN_RELEVANCE` to decide which EANs are relevant (SRC-RETAIL-024) |
| Volume driver | Articles listed per store x changes per day |

> **Expert judgment:** POS outbound volumes are driven by listing and price changes. A promotion that
> touches 5,000 articles in 500 stores generates 2.5 million article-store messages unless outbound is
> grouped by store group. Design custom fields and mappings with that multiplier in mind.

### 4.2 POS inbound and CAR

Inbound POS data contains sales (receipts), returns, payment media, cash movements and sometimes stock
counts. Two architectural patterns exist:

| Pattern | Flow | When |
| --- | --- | --- |
| Direct | POS -> IDocs -> S/4HANA (goods issues, billing, FI postings) | Small volumes, simple stores |
| CAR-based | POS -> CAR (POS data transfer and audit) -> aggregated postings to S/4HANA; detailed data stays in CAR for analytics and demand signals | Large retailers; omnichannel analytics |

SAP's CAR product page lists the multichannel sales repository (with POS audit), replenishment
planning, assortment planning, allocation management, and promotion management with omnichannel
pricing, deployable on-premise or in the cloud (SRC-RETAIL-025). Details below the marketing level
(tables, APIs, release) were not verified for this module.

For IBP, POS history usually comes from CAR or from aggregated goods issues in S/4HANA (see
SAP-IBP-INTEGRATION-001 section 9.2).

### 4.3 Allocation

From SAP Learning for the public edition (scope item 5FL) (SRC-RETAIL-022):

- An **allocation table** distributes quantities of articles to sites. Item categories cover stock
  reduction (from a DC), return, third-party (supplier ships directly to stores) and return via STO.
- **Allocation rules** define fixed quantities or proportions per site; **allocation strategies**
  calculate quantities; **site groups** group stores.
- Follow-on documents: POs to suppliers and STOs from DCs to stores.

Released objects (SRC-RETAIL-024): BAdI `RFM_ALLOCATION_STRATEGY` in enhancement spot
`ES_RFM_ALLOCATION_STRATEGY` with interface `IF_RFM_ALLOCATION_STRATEGY` (component `LO-RFM-PUR-AL`),
plus released data elements for allocation fields. Earlier work for this folder also found allocation
table structures listed as released; check their names in your system before use.

### 4.4 Store apps and in-store processes

Released under `LO-RFM-STO-FIO` (SRC-RETAIL-024):

| Area | Released objects (examples) |
| --- | --- |
| Product lookup | BAdIs `RETAIL_ST_PL_SEARCH_PRODUCTS`, `RETAIL_ST_PL_PRODUCTS_SEARCH`, `RETAIL_ST_PL_GET_NB_STORE_ENH`, `RETAIL_ST_PL_GET_PROD_NB_STORE` (spot `ES_ODATA_RETAIL_ST_PRODUCT_LKP`) |
| Article images | BAdI `BADI_RTST_ARTICLE_IMAGE` (spot `ES_RTST_COMMON`) |
| In-store picking | Interfaces `IF_RFM_ST_PICK_REQ_SPLIT_MOD`, `IF_RFM_ST_PICK_ORD_PRD_SEQ_MOD`, `IF_RFM_ST_PICK_ORD_BOX_LBL_MOD`, `IF_RFM_ST_PICK_REQ_PRD_SUB_VAL` and others (BAdI definitions to check in ADT) |
| Physical inventory in stores | `C_PHYSINVSITPOC` |

### 4.5 Order and delivery schedules

Retail plans order days and delivery days per supplier and site. Released views under `LO-RFM-ODS`:
`I_OrdDlvSchedules`, `I_OrdDlvScheduleItems`, `I_OrdDlvSchedulingGroups`, `I_OrdDlvSchedgGrpAssgmts`
(SRC-RETAIL-024). These are useful inputs for IBP lead times and for store replenishment cockpits.

### 4.6 Public edition scope

SAP Learning for the public edition covers products for retail, sites, assortments, allocation and
discontinuation (SRC-RETAIL-017, SRC-RETAIL-022). The public edition retail, fashion and vertical
business solution was announced as generally available in January 2025 (SRC-RETAIL-023). Which POS
integration options are available in the public edition was not verified for this module.

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  subgraph S4[S/4HANA Retail]
    MD[Article, price, promotion] --> CP[Change pointers]
    CP --> OUT[POS outbound<br/>RFM_POS_OUT_FLD_MAP_MOD]
    AL[Allocation table<br/>RFM_ALLOCATION_STRATEGY] --> FD[Follow-on POs / STOs]
    INB[Aggregated postings] --> STK[(Stock, FI)]
  end
  OUT --> POS[Store POS]
  POS --> CAR[SAP CAR<br/>POS transfer and audit]
  CAR --> INB
  CAR --> AN[Analytics, demand signals]
  AN --> IBP[SAP IBP demand]
  STK --> IBP
```

## 6. Business use cases

- Daily price and promotion updates to 800 stores.
- Season start allocation of fashion merchandise to stores by store grade.
- POS sales as demand history for IBP.
- In-store picking for click and collect orders.

## 7. Technical use cases

- Add a custom field (for example a sustainability badge) to POS outbound through the mapping BAdI.
- Custom allocation strategy (for example by store size and last season sell-through) in
  `RFM_ALLOCATION_STRATEGY`.
- POS history feed to IBP from CAR or goods movements.
- Store app product search enhancement.

## 8. Step-by-step implementation: custom allocation strategy

1. Read the documentation of BAdI `RFM_ALLOCATION_STRATEGY` and interface
   `IF_RFM_ALLOCATION_STRATEGY` in ADT.
2. Define the strategy in configuration (allocation strategy customising) and mark it as BAdI-based
   if the configuration requires it (verify).
3. Implement the BAdI in an ABAP Cloud package; read store attributes from released views (`I_Site`)
   and history from your own released or wrapped views.
4. Return quantities per site; let standard logic round and create follow-on documents.
5. Test with a small allocation table and compare with a manual calculation.

## 9. Code examples

### 9.1 Allocation strategy sketch

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA Retail |
| Target release | S/4HANA 2022 or higher (verify interface) |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD |
| Required objects | BAdI `RFM_ALLOCATION_STRATEGY`; example custom view `ZI_SiteSellThrough` |
| Required released APIs | `IF_RFM_ALLOCATION_STRATEGY` (released, SRC-RETAIL-024), `I_Site` |
| Clean Core | Level A |
| Known limitations | Method and parameter names are placeholders; the real signature must be taken from the interface |
| Verification | Illustrative or pseudocode |

```abap
CLASS zcl_alloc_sell_through DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_badi_interface.
    INTERFACES if_rfm_allocation_strategy.
ENDCLASS.

CLASS zcl_alloc_sell_through IMPLEMENTATION.
  METHOD if_rfm_allocation_strategy~calculate.   " placeholder method name
    " Idea:
    " 1. Read the sites of the allocation item (from the importing table).
    " 2. Read last-season sell-through per site from a custom view built on released views.
    " 3. Distribute the total quantity proportionally to sell-through, minimum 1 unit
    "    per site where the article is listed.
    " 4. Return the quantity per site; standard logic handles rounding profiles
    "    and follow-on document creation.
  ENDMETHOD.
ENDCLASS.
```

### 9.2 Delivery schedule read for lead time analysis

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA Retail |
| Target release | S/4HANA 2022 or higher |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD |
| Required objects | Example custom object `ZI_RtlDlvSchedule` |
| Required released APIs | `I_OrdDlvSchedules`, `I_OrdDlvScheduleItems` (released, SRC-RETAIL-024) |
| Clean Core | Level A |
| Known limitations | Element and association names are placeholders; check the views in ADT |
| Verification | Illustrative or pseudocode |

```cds
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Order and delivery schedule items (example)'
define view entity ZI_RtlDlvSchedule
  as select from I_OrdDlvScheduleItems
{
  key OrdDlvSchedule,          -- placeholder element names
  key OrdDlvScheduleItem,
      OrderDate,
      DeliveryDate,
      dats_days_between( OrderDate, DeliveryDate ) as LeadTimeDays
}
```

## 10. Explanation of the code

- **9.1** keeps the custom part to the quantity calculation and leaves rounding and follow-on documents
  to the standard.
- **9.2** turns delivery schedules into lead times, a typical IBP input for store supply lanes.

## 11. Diagrams

See section 5.

## 12. Best practices

- Group POS outbound by store group where store data is identical.
- Keep POS inbound detail in CAR or a data platform; post aggregates to S/4HANA.
- Use the released allocation and store BAdIs instead of modifying standard apps.
- Feed IBP with cleaned POS history (returns and promotions flagged).

## 13. Common mistakes

- Posting every POS receipt line into S/4HANA.
- Custom POS fields that trigger full outbound reloads.
- Allocation logic that ignores listing and rounding profiles.

## 14. Anti-patterns

- Custom POS outbound programs bypassing change pointers.
- Allocation done in spreadsheets and uploaded as fixed quantities without traceability.

## 15. Performance considerations

- POS outbound and inbound are the highest-volume retail interfaces; parallelise by store.
- Allocation strategies run per item and site; buffer history reads.

## 16. Security considerations

- POS inbound can contain payment data; keep card data out of S/4HANA and CAR beyond what is needed.
- Store apps expose stock and prices; check store-level authorisations.

## 17. Testing strategies

- Test outbound for one store group end to end with the POS test system.
- Test allocation strategies with edge cases (zero history, new stores).

## 18. Debugging and troubleshooting

| Symptom | Likely cause | Check |
| --- | --- | --- |
| Store missing price | Not listed, outbound not run, EAN not relevant | Listing, outbound log, EAN relevance BAdI |
| Allocation quantities zero | Strategy returns nothing for new stores | BAdI logic, site groups |
| POS sales missing in planning | Feed reads wrong movement types or CAR aggregation level | Feed definition |

## 19. Alternatives and trade-offs

| Decision | Option A | Option B | Trade-off |
| --- | --- | --- | --- |
| POS inbound | Direct IDocs | CAR | Simplicity vs scale and analytics |
| Allocation logic | Standard rules | BAdI strategy | Maintainability vs business fit |
| Store apps | SAP store apps with BAdIs | Custom RAP apps | Standard updates vs freedom |

## 20. Real-world enterprise scenarios

**Promotion outbound peaks (illustrative).** A grocery retailer's weekly promotions caused outbound
peaks of millions of messages. Grouping stores with identical assortments and moving promotion pricing
to a separate channel reduced the peak; no modification was needed.

## 21. Hands-on exercises

1. Find the BAdI definitions behind the in-store picking interfaces in ADT.
2. Sketch POS inbound for your landscape with and without CAR.
3. Design a sell-through-based allocation strategy and its test cases.

## 22. Exercises with reference solutions

**Exercise 1.** Which BAdI changes POS outbound field mapping?
*Solution:* `RFM_POS_OUT_FLD_MAP_MOD` (SRC-RETAIL-024).

**Exercise 2.** Which follow-on documents can allocation create?
*Solution:* Purchase orders to suppliers and stock transport orders from DCs (SRC-RETAIL-022).

## 23. Interview questions and answers

1. **What is POS outbound?** Sending article, price and promotion data to stores, driven by change
   pointers.
2. **Why CAR?** To handle POS data at scale with audit and analytics, and post aggregates to S/4HANA
   (SRC-RETAIL-025).
3. **How do you extend allocation?** Released BAdI `RFM_ALLOCATION_STRATEGY`.
4. **Which allocation item categories exist?** Stock reduction, return, third-party, return via STO
   (SRC-RETAIL-022).
5. **Where does POS history for IBP come from?** CAR or aggregated goods issues.
6. **Name released store app extension points.** Product lookup BAdIs, article image BAdI, in-store
   picking interfaces.

## 24. Mastery checklist

- [ ] I can draw POS outbound and inbound flows.
- [ ] I can explain CAR's role without overstating its roadmap.
- [ ] I can implement an allocation strategy.
- [ ] I can design a POS history feed for IBP.

## 25. Related topics

SAP-RETAIL-ARTICLE-001, SAP-SCM-PROCESSES-001, SAP-IBP-INTEGRATION-001, SAP-RETAIL-COOKBOOK-001,
SAP-RETAIL-FUTURE-001.

## 26. Official documentation and references

- SAP Learning, merchandise allocation 5FL (SRC-RETAIL-022).
- Cloudification Repository, PCE list (SRC-RETAIL-024).
- SAP CAR product page (SRC-RETAIL-025).
- SAP Learning, products for retail (SRC-RETAIL-017); SAP News NRF 2025 (SRC-RETAIL-023).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for released object names; Low-Medium for CAR internals and POS message types
- Verified against: SRC-RETAIL-017, SRC-RETAIL-022, SRC-RETAIL-023, SRC-RETAIL-024, SRC-RETAIL-025
- Not verified: CAR roadmap and current release, POS IDoc and SOAP message names, allocation BAdI method signature, public edition POS scope. No code was executed, syntax-checked or activated.
