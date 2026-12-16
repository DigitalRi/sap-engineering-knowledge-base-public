---
id: SAP-SCM-PROCESSES-001
title: "Retail purchasing, inventory and supply chain processes for developers: PR, PO, STO, stock, MRP, aATP and clean extension points"
domain: SCM
type: module
difficulty: advanced
priority: P1
prerequisites:
  - SAP-RETAIL-ARTICLE-001
  - SAP-CC-LEVELS-001
related_topics:
  - SAP-RETAIL-ARTICLE-001
  - SAP-RETAIL-LANDSCAPE-001
  - SAP-IBP-INTEGRATION-001
  - SAP-RETAIL-INTEGRATION-001
  - SAP-RETAIL-COOKBOOK-001
  - SAP-CC-DECISIONS-001
  - SAP-RAP-EVENTS-001
  - SAP-RAP-PROJECTS-001
  - SAP-CDS-VDM-001
  - SAP-IBP-MODEL-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
minimum_release: "S/4HANA 2022 or higher for the released objects named; states taken from the Cloudification Repository PCE list on 2026-12-15"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: semiannual
volatility: moderate
estimated_hours: 12
tags: [purchasing, purchase-requisition, purchase-order, stock-transport-order, inventory-management, matdoc, mrp, replenishment, atp, aatp, product-allocation, backorder-processing, supply-protection, supply-assignment, business-partner, badi, released-api, retail, fashion]
aliases: [PR, PO, STO, aATP, BOP, PAL, ARun, MATDOC, MM_PUR_S4_PO_MODIFY_ITEM]
sources: [SRC-RETAIL-024, SRC-RETAIL-021, SRC-RETAIL-019, SRC-RETAIL-022, SRC-RETAIL-017]
---

# Retail purchasing, inventory and supply chain processes for developers

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced |
| Estimated effort | 12 hours (at 10 h/week: a little over one week) |
| Market relevance | High - purchasing and stock are where most retail custom code lives (expert judgment) |
| Future relevance | High - the processes stay; the extension technique moves from user exits and implicit enhancements to released BAdIs, RAP BOs and events |
| Clean Core relevance | Very high - the purchasing and aATP areas have a large set of released BAdIs and RAP BOs |
| Products and releases | S/4HANA (all editions), retail and fashion extensions |
| Deployment models | On-premise, private cloud, public cloud |

## 1. Executive summary

A developer in a retail S/4HANA programme does not need to configure MRP, but must know which
document carries which data, which process step creates which document and where SAP lets you plug
in without modification. This module walks the chain **purchase requisition -> purchase order ->
goods receipt -> stock transport order -> stock and inventory -> MRP/replenishment -> availability
check (aATP)** with a retail and fashion lens, and lists the released extension points and APIs
verified in the Cloudification Repository PCE list (SRC-RETAIL-024).

Key points:

- Purchasing in S/4HANA has a released extension model: the `MM_PUR_S4_PO_*` and
  `MM_PUR_S4_PR_*` BAdIs (modify, check, field control, post, close), plus RAP BOs
  `I_PurchaseOrderTP_2` and `I_PurchaseRequisitionTP` (SRC-RETAIL-024).
- Stock reads go through `I_MaterialStock_2` and `I_StockQuantityCurrentValue_2`; goods movements
  through the RAP BO `I_MaterialDocumentTP` (SRC-RETAIL-024). Direct reads of `MATDOC` or the legacy
  stock tables are not clean.
- Advanced ATP has released BAdIs for backorder processing and product allocation (`ATP_BOP_*`,
  `ATP_PAL_*`) and a released BO for supply protection (SRC-RETAIL-024).
- Fashion adds segmentation, supply assignment (ARun) and season-aware purchasing; any custom logic
  on stock or requirements must respect segments (SRC-RETAIL-019, SRC-RETAIL-021).

## 2. Learning objectives

- Describe each document in the procure-to-stock chain and its released read API.
- Explain retail replenishment versus MRP and when each applies.
- Explain aATP building blocks: product availability check, product allocation, backorder processing,
  supply protection, and fashion supply assignment.
- Pick the right released BAdI or RAP BO for a purchasing requirement.
- Avoid the classic anti-patterns: implicit enhancements in `ME21N`, direct `EKPO` updates,
  `MATDOC` scans.

## 3. Prerequisites

- [Article master data model](02-article-master-data-model.md) (SAP-RETAIL-ARTICLE-001).
- [Clean core levels](../03-Clean-Core/01-clean-core-levels.md) (SAP-CC-LEVELS-001).

## 4. Conceptual explanation

### 4.1 The chain at a glance

| Step | Document | Classic tables (for orientation only) | Released read API (PCE list) | Released write / extension |
| --- | --- | --- | --- | --- |
| Demand | Planned order, PR from MRP or replenishment | `PLAF`, `EBAN` | `I_PlannedOrder`, `I_PurchaseRequisitionAPI01`, `I_PurchaseRequisitionItemAPI01` | `I_PurchaseRequisitionTP` BO, `MM_PUR_S4_PR_*` BAdIs |
| Order | Purchase order (vendor) | `EKKO`, `EKPO`, `EKET` | `I_PurchaseOrderAPI01`, `I_PurchaseOrderItemAPI01` | `I_PurchaseOrderTP_2` BO, `MM_PUR_S4_PO_*` BAdIs |
| Source | Info record, contract, scheduling agreement | `EINA`, `EINE` | `I_PurchasingInfoRecordAPI01` | `I_PurchasingInfoRecordTP` BO, `MM_PUR_S4_CTR_*`, `MM_PUR_S4_SA_*` |
| Receipt | Material document (GR) | `MATDOC` | `I_MaterialDocumentItem_2` | `I_MaterialDocumentTP` BO |
| Distribution | Stock transport order (DC -> store) | `EKKO`/`EKPO` with supplying plant | PO views (STO is a PO type) | PO BAdIs and BO |
| Stock | Stock quantities | `MATDOC` (with compatibility views for `MARD`, `MCHB` etc.) | `I_MaterialStock_2`, `I_StockQuantityCurrentValue_2` | Goods movements only |
| Planning | MRP area, product MRP data | `MDMA`, `MARC` | `I_MRPArea`, `I_ProductMRPArea`, `I_ProductPlantMRP`, `I_ProductSupplyPlanning` | Released `PP_MRP_CR_*` BAdIs (for example `PP_MRP_CR_GET_CONTROL_PARAM`), `PPH_MRP_PURREQ_CFL` |
| Sales | Sales order | `VBAK`, `VBAP` | `I_SalesOrder` | SD BAdIs (out of scope here) |
| Supply/demand | Supply and demand items | Various | `I_SupplyDemandItemTP` (BDEF) | aATP BAdIs |

All object names in the API columns were found as released in the PCE list on 2026-12-15
(SRC-RETAIL-024). Field names inside them are not covered by this module; check them in ADT.

### 4.2 Purchase requisitions

- Created manually, by MRP, by retail replenishment or by external systems (for example from IBP
  supply plans, see SAP-IBP-INTEGRATION-001).
- Released BAdIs in the PCE list: `MM_PUR_S4_PR_CHECK`, `MM_PUR_S4_PR_MODIFY_ITEM`,
  `MM_PUR_S4_PR_POST`, `MM_PUR_S4_PR_CLOSE`, `MM_PUR_S4_PR_OPEN`, `MM_PUR_S4_PR_FLDCNTRL_SIMPLE`,
  `MM_PUR_S4_PR_WFL_RESTART` (SRC-RETAIL-024).
- Flexible workflow for approval (released BAdIs for workflow restart are listed; agent determination
  BAdIs exist but were not part of this check).
- `PPH_MRP_PURREQ_CFL` appears in the released list and relates to MRP-created requisitions; its
  purpose should be checked in the BAdI documentation before use.

### 4.3 Purchase orders

- Retail POs are usually variant-level; fashion uses season-specific POs and contracts at generic
  level with variant distribution. SAP Learning mentions a Manage Purchase Orders app with fashion
  functions and flexible purchase contracts in S/4HANA for fashion (SRC-RETAIL-021).
- Released PO BAdIs (SRC-RETAIL-024): `MM_PUR_S4_PO_MODIFY_HEADER`, `MM_PUR_S4_PO_MODIFY_ITEM`,
  `MM_PUR_S4_PO_MODIFY_ACCOUNT`, `MM_PUR_S4_PO_MODIFY_SCHEDULE`, `MM_PUR_S4_PO_MODIFY_DELIV_ADDR`,
  `MM_PUR_S4_PO_CHECK_ALL_ITEMS`, `MM_PUR_S4_PO_FLDCNTRL_SIMPLE`, `MM_PUR_S4_PO_FLDCNTRL_SIMPLE_H`,
  `MM_PUR_S4_PO_POST`, `MM_PUR_S4_PO_CLOSE`, `MM_PUR_S4_PO_OPEN`, `MM_PUR_S4_PO_INITIALIZE`,
  `MM_PUR_S4_PO_HOLD_ALLOWED`, `MM_PUR_S4_PO_DEFINE_CNDNCTRL`, `MM_PUR_S4_PO_MODIFY_TAXJURCODE`, all in
  enhancement spot `ES_MMPUR_PROCESS_PO_CLOUD`, plus `BD_MMPUR_FINAL_CHECK_PO` in the same spot.
- The classic BAdI `ME_PROCESS_PO_CUST` is classified `notToBeReleased`; the repository names
  enhancement spot `ES_MMPUR_PROCESS_PO_CLOUD` as successor (SRC-RETAIL-024).
- These BAdIs are called from the S/4HANA purchasing framework (Fiori apps and APIs). Whether every
  classic `ME21N` path calls them is release dependent; SAP documentation per BAdI states the
  supported channels.

> **Technical restriction:** The released BAdIs work on SAP-defined structures with a fixed set of
> fields. Custom fields must be added through key-user extensibility (Custom Fields app) or developer
> extensibility so that they appear in those structures.

### 4.4 Stock transport orders

- A stock transport order (STO) moves stock between sites (DC -> store, store -> store, DC -> DC).
  It is a purchase order with a supplying plant, so purchasing BAdIs and APIs apply.
- Retail creates STOs from replenishment, allocation (follow-on documents) and fashion supply
  assignment (SRC-RETAIL-022, SRC-RETAIL-021).
- Delivery and shipping steps follow (outbound delivery, goods issue, goods receipt); EWM may be in
  between.

### 4.5 Inventory management

- In S/4HANA all goods movements are stored in `MATDOC`; aggregated stock is calculated, with
  compatibility views for the old tables.
- Read stock with released views: `I_MaterialStock_2` (quantities by key date and stock type) and
  `I_StockQuantityCurrentValue_2` (current quantities and values) (SRC-RETAIL-024).
- Post goods movements with the RAP BO `I_MaterialDocumentTP`. The classic `BAPI_GOODSMVT_CREATE` is
  classified `notToBeReleased` with `I_MaterialDocumentTP` as successor (SRC-RETAIL-024).
- Retail-specific stock: store stock is often managed without storage locations detail; POS sales
  create goods issues (see SAP-RETAIL-INTEGRATION-001); physical inventory in stores uses retail apps.
- Fashion: stock segments add a dimension to every stock quantity (SRC-RETAIL-019).

### 4.6 MRP and retail replenishment

| Method | Typical use | Data |
| --- | --- | --- |
| MRP (classic and MRP Live) | DCs, fashion, production | Planned orders, PRs, MRP areas |
| Retail replenishment (store) | Stores with target stock or reorder point | Replenishment master data per article x site, PRs/STOs |
| Forecast-based (external) | Planning in IBP or CAR replenishment | Results returned as PRs/POs/STOs |
| Supply assignment (fashion ARun) | Assign stock and planned receipts to demand by segment and season | Assignment results, STOs |

Released MRP-related views include `I_MRPArea`, `I_ProductMRPArea`, `I_ProductPlantMRP`,
`I_ProductSupplyPlanning` and `I_PlannedOrder` (SRC-RETAIL-024).

### 4.7 ATP and advanced ATP

aATP building blocks:

- **Product availability check (PAC):** checks stock and receipts against requirements, respecting
  segments in fashion.
- **Product allocation (PAL):** limits quantities per allocation object (for example per customer
  group or channel) and period. Released BAdIs: `ATP_PAL_SQNC_CSTRT_PREPARATION`,
  `ATP_PAL_CVC_DETERMINATION`, `ATP_PAL_TIME_SERIES_CHECK`; released BO
  `I_ProdAllocationObjectTP_2` (SRC-RETAIL-024).
- **Backorder processing (BOP):** re-confirms open demand by rules (win, gain, redistribute, fill,
  lose). Released BAdIs: `ATP_BOP_REMOVE_REQUIREMENTS`, `ATP_BOP_INSERT_REQUIREMENTS`,
  `ATP_BOP_REORDER_REQUIREMENTS`, `ATP_IBOP_UPDATE_REQUIREMENTS` (SRC-RETAIL-024).
- **Supply protection:** reserves supply for groups of demand; released BO `I_SupplyProtectionTP_2`
  (SRC-RETAIL-024).
- **Supply assignment (fashion):** SAP Learning says supply assignment and BOP were brought into one
  aATP framework in S/4HANA for fashion, and supply protection works without segmentation
  (SRC-RETAIL-021).

### 4.8 Business partner architecture in purchasing

- Suppliers are business partners with the supplier role; customer-vendor integration (CVI) keeps the
  supplier tables in sync. Read through `I_Supplier` and `I_BusinessPartner` (SRC-RETAIL-024).
- Retail sites have a customer (for store supply and STO billing) and, for supplying DCs, a supplier.
- Never create suppliers by writing vendor tables; use the business partner APIs.

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  F[Forecast<br/>IBP / CAR / S4] --> R[MRP or replenishment]
  R --> PR[Purchase requisition]
  PR -->|source determination| PO[Vendor PO]
  PR -->|internal source| STO[Stock transport order]
  ALLOC[Allocation table] --> PO
  ALLOC --> STO
  PO --> GR[Goods receipt DC<br/>material document]
  GR --> STOCK[(Stock<br/>MATDOC)]
  STO --> GI[Goods issue DC] --> GRS[Goods receipt store]
  GRS --> STOCK
  POS[POS sales] --> STOCK
  SO[Sales order / e-commerce] --> ATP{aATP}
  STOCK --> ATP
  ATP --> BOP[Backorder processing]
```

### 5.1 Extension surface in the purchasing framework

```mermaid
sequenceDiagram
  participant UI as Fiori app / API
  participant FW as Purchasing framework
  participant B as Released BAdIs
  UI->>FW: Create / change PO
  FW->>B: MM_PUR_S4_PO_FLDCNTRL_SIMPLE (field control)
  FW->>B: MM_PUR_S4_PO_MODIFY_HEADER / _ITEM (derive values)
  FW->>B: MM_PUR_S4_PO_CHECK_ALL_ITEMS (validate)
  UI->>FW: Save
  FW->>B: MM_PUR_S4_PO_POST (before save, additional actions)
  FW->>B: MM_PUR_S4_PO_CLOSE (cleanup)
```

The call sequence above is the logical order implied by the BAdI names; the exact sequence and
parameters are documented per BAdI in the system and require verification.

## 6. Business use cases

- Derive the delivery date of a fashion PO from season and supplier lead time.
- Block POs above a value for new suppliers.
- Route requisitions from IBP supply plans to the buyer of the merchandise category.
- Protect scarce stock for the e-commerce channel (supply protection or PAL).
- Re-confirm backorders after a delayed container arrives (BOP).

## 7. Technical use cases

- Custom field on PO item (for example a sustainability label) with derivation in
  `MM_PUR_S4_PO_MODIFY_ITEM`.
- Validation of variant-level quantities against a prepack size curve in `MM_PUR_S4_PO_CHECK_ALL_ITEMS`.
- Read open POs and stock for an exception cockpit (SAP-RAP-PROJECTS-001, project P3).
- Event-driven notification on PO changes (released business events; see SAP-RAP-EVENTS-001).
- Mass creation of STOs from an external allocation engine through `I_PurchaseOrderTP_2`.

## 8. Step-by-step implementation: a PO item derivation in a clean way

1. Add the custom field to the PO item with the Custom Fields app (business context for purchase
   order item) or with developer extensibility.
2. In ADT, open the enhancement spot of `MM_PUR_S4_PO_MODIFY_ITEM` and read its documentation:
   parameters, supported channels, restrictions.
3. Create a BAdI implementation in an ABAP Cloud package.
4. Implement the derivation, reading only released views (for example `I_ProductRetail` for article
   attributes).
5. Write unit tests with test doubles for the views.
6. Run ATC with the clean core variant; expect no findings for Level A.
7. Test in the Manage Purchase Orders app and in the API channel your interfaces use.

## 9. Code examples

### 9.1 Illustrative PO item derivation

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA (purchasing) |
| Target release | S/4HANA 2022 or higher (verify interface) |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD |
| Required objects | BAdI `MM_PUR_S4_PO_MODIFY_ITEM`; example custom field `YY1_SEASONLABEL_PDI` (illustrative name) |
| Required released APIs | Interface `IF_MM_PUR_S4_PO_MODIFY_ITEM` (released, SRC-RETAIL-024); `I_ProductRetail` |
| Clean Core | Level A |
| Known limitations | Method name, parameter names and structure fields below are placeholders; the real signature must be taken from the interface in ADT |
| Verification | Illustrative or pseudocode |

```abap
CLASS zcl_po_item_season_derive DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_badi_interface.
    INTERFACES if_mm_pur_s4_po_modify_item.
ENDCLASS.

CLASS zcl_po_item_season_derive IMPLEMENTATION.
  METHOD if_mm_pur_s4_po_modify_item~modify_item.
    " Placeholder signature: check IF_MM_PUR_S4_PO_MODIFY_ITEM in ADT.
    " Idea: derive a custom season label from the article, only if empty.
    IF purchaseorderitemchange-yy1_seasonlabel_pdi IS INITIAL
       AND purchaseorderitem-material IS NOT INITIAL.
      SELECT SINGLE FROM i_productretail
        FIELDS product
        WHERE product = @purchaseorderitem-material
        INTO @DATA(lv_product).
      IF sy-subrc = 0.
        purchaseorderitemchange-yy1_seasonlabel_pdi = 'DERIVED'. " replace with real rule
      ENDIF.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
```

### 9.2 Open quantities per article and site from released views

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA (purchasing) |
| Target release | S/4HANA 2022 or higher |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD |
| Required objects | Example custom object `ZI_RtlOpenPoQty` |
| Required released APIs | `I_PurchaseOrderItemAPI01` (released, SRC-RETAIL-024) |
| Clean Core | Level A |
| Known limitations | Element names (`OrderQuantity`, `Plant`, `Material`, `IsCompletelyDelivered`, `PurchasingDocumentDeletionCode`) require verification; open quantity here ignores partial goods receipts, which need schedule line or history views |
| Verification | Requires target-system verification |

```cds
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Open PO quantity per article and site (example)'
define view entity ZI_RtlOpenPoQty
  as select from I_PurchaseOrderItemAPI01
{
  key Material,
  key Plant,
      OrderQuantityUnit,
      @Semantics.quantity.unitOfMeasure: 'OrderQuantityUnit'
      sum( OrderQuantity ) as OrderedQuantity
}
where IsCompletelyDelivered          = ''
  and PurchasingDocumentDeletionCode = ''
group by Material, Plant, OrderQuantityUnit
```

### 9.3 Creating an STO with the RAP BO (EML sketch)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA (purchasing) |
| Target release | S/4HANA 2023 or higher (verify BO version) |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD |
| Required objects | None custom |
| Required released APIs | `I_PurchaseOrderTP_2` (released BDEF, SRC-RETAIL-024) |
| Clean Core | Level A |
| Known limitations | Entity, association and field names (`_PurchaseOrderItem`, `SupplyingPlant`, document type) are placeholders; document type and STO configuration are customer specific |
| Verification | Illustrative or pseudocode |

```abap
MODIFY ENTITIES OF i_purchaseordertp_2
  ENTITY purchaseorder
    CREATE FIELDS ( purchaseordertype companycode purchasingorganization
                    purchasinggroup supplyingplant )
      WITH VALUE #( ( %cid = 'STO1'
                      purchaseordertype      = 'UB'      " typical STO type, customer specific
                      companycode            = '1000'
                      purchasingorganization = '1000'
                      purchasinggroup        = '001'
                      supplyingplant         = 'DC01' ) )
    CREATE BY \_purchaseorderitem
      FIELDS ( material plant orderquantity )
      WITH VALUE #( ( %cid_ref = 'STO1'
                      %target  = VALUE #( ( %cid          = 'ITEM1'
                                            material      = 'ART-001-001'
                                            plant         = 'ST01'
                                            orderquantity = 12 ) ) ) )
  MAPPED DATA(ls_mapped)
  FAILED DATA(ls_failed)
  REPORTED DATA(ls_reported).
" COMMIT ENTITIES is required outside a RAP handler; check ls_failed first.
```

## 10. Explanation of the code

- **9.1** shows the pattern, not the API: a BAdI class implementing the released interface, reading a
  released view and setting a custom field only when empty, so user input wins.
- **9.2** is the read side for cockpits and planning feeds. It deliberately uses the API view instead of
  `EKPO`. For delivered quantities use goods receipt history or schedule line views (check the
  released list for your release).
- **9.3** shows that an STO is just a PO with a supplying plant created through the same BO. In
  production code, handle `failed` and `reported`, and respect the BO's commit rules.

## 11. Diagrams

See section 5. The aATP landscape:

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TB
  D[Demand: sales orders, STOs, e-commerce] --> PAC[Product availability check]
  PAC --> PAL[Product allocation<br/>ATP_PAL_* BAdIs]
  PAC --> SP[Supply protection<br/>I_SupplyProtectionTP_2]
  PAC --> SEG[Segmentation strategy<br/>fashion]
  PAC --> CONF[Confirmation]
  CONF --> BOP[Backorder processing<br/>ATP_BOP_* BAdIs]
  BOP --> CONF
```

## 12. Best practices

- Use the released purchasing BAdIs instead of `ME_PROCESS_PO_CUST` or implicit enhancements in new
  code; plan migration of old ones (SAP-CC-BROWNFIELD-001).
- Treat STOs as POs: one set of extensions for both, with logic switched by document type.
- Read stock only through released stock views; never sum `MATDOC` yourself.
- Keep BAdI implementations small and testable; put logic in a separate class.
- Make segment and season fields part of every custom key in fashion.

## 13. Common mistakes

- Implementing derivations in the UI layer only, so API-created POs miss them.
- Calling `COMMIT WORK` inside a BAdI.
- Using sales prices instead of purchase conditions for PO value checks.
- Building custom ATP logic that ignores supply protection or product allocation.

## 14. Anti-patterns

- Direct updates of `EKPO`/`EKET` for mass changes.
- Custom "open quantity" tables updated by user exits.
- Copying standard Fiori apps instead of extending them.
- Replicating BOP rules in a custom job.

## 15. Performance considerations

- PO and STO volumes in retail are very high (one STO per store per DC per day is common). Filter
  reads by date, site and document status.
- BOP runs are heavy; custom BAdI logic inside them runs per requirement - avoid database reads per
  call, buffer once per run.
- Aggregate in CDS (9.2) rather than in ABAP loops.

## 16. Security considerations

- Purchasing authorisations use purchasing organisation, group, plant and document type; custom views
  need equivalent access control.
- Supplier bank data and conditions are sensitive; do not expose them in cockpits without need.

## 17. Testing strategies

- Unit tests for BAdI classes with CDS test doubles for released views (SAP-ABAP-UNIT-001).
- Integration tests in each channel (Fiori app, API, MRP-created documents).
- For aATP BAdIs, build test scenarios with constrained stock, segments and allocation.

## 18. Debugging and troubleshooting

| Symptom | Likely cause | Check |
| --- | --- | --- |
| BAdI not called | Channel not supported, filter not matching | BAdI documentation, filter values |
| Custom field not available in BAdI structure | Field not enabled for the business context | Custom Fields app, extension include |
| Stock in report differs from Stock Overview | Custom logic missing segments or stock types | `I_MaterialStock_2` parameters |
| BOP result unexpected | Custom requirement filter in `ATP_BOP_*` | BOP log, variant |

## 19. Alternatives and trade-offs

| Requirement | In-app | Side-by-side | Trade-off |
| --- | --- | --- | --- |
| PO validation | Released BAdI | Event + external check + workflow | Immediate vs decoupled |
| Mass STO creation | RAP BO from ABAP | API from an external allocation engine | Latency vs separation |
| Allocation rules | Standard allocation, `RFM_ALLOCATION_STRATEGY` | External optimiser | Simplicity vs optimisation |

## 20. Real-world enterprise scenarios

**Season-based delivery windows (illustrative).** A fashion retailer needed delivery dates on POs
aligned with season drop dates. The old solution changed `ME21N` with an implicit enhancement. The new
solution uses a custom field plus `MM_PUR_S4_PO_MODIFY_ITEM`, reads season data through a wrapper, and
works for both the app and the API used by the sourcing platform.

**E-commerce protection (illustrative).** Stock for online orders ran out because store STOs consumed
it. Supply protection for the online channel solved it without custom code; the only development was a
cockpit reading protection groups through the released BO.

## 21. Hands-on exercises

1. List the methods of `IF_MM_PUR_S4_PO_MODIFY_ITEM` in ADT and note supported channels.
2. Build `ZI_RtlOpenPoQty` and compare it with the standard Monitor Purchase Order Items app.
3. Create an STO through the BO in a sandbox and trace the delivery and goods movements.

## 22. Exercises with reference solutions

**Exercise 1.** Which object do you use to post a goods receipt from ABAP Cloud?
*Solution:* The RAP BO `I_MaterialDocumentTP` (SRC-RETAIL-024).

**Exercise 2.** Why must fashion stock reports include segments?
*Solution:* Stock and requirements are split by segment; ATP and MRP respect segmentation strategies,
so a report without segments shows availability that the system will not confirm (SRC-RETAIL-019).

**Exercise 3.** A PO derivation works in the app but not for POs created by MRP. Why?
*Solution:* MRP-created POs may go through a different channel; check the BAdI's supported channels
and whether the MRP conversion uses the purchasing framework in your release.

## 23. Interview questions and answers

1. **What is an STO technically?** A purchase order with a supplying plant; it uses the PO framework.
2. **Which released BO creates POs?** `I_PurchaseOrderTP_2` (SRC-RETAIL-024).
3. **How do you read stock in ABAP Cloud?** `I_MaterialStock_2` or `I_StockQuantityCurrentValue_2`.
4. **Name released purchasing BAdIs.** `MM_PUR_S4_PO_MODIFY_ITEM`, `MM_PUR_S4_PO_CHECK_ALL_ITEMS`,
   `MM_PUR_S4_PR_CHECK` and others in the `MM_PUR_S4_*` family.
5. **What are the aATP building blocks?** Product availability check, product allocation, backorder
   processing, supply protection; fashion adds supply assignment.
6. **What changes with segmentation?** Requirements and stock carry segment values; coverage follows
   the segmentation strategy per process (SRC-RETAIL-019).
7. **Where does a supplier come from in S/4HANA?** A business partner with supplier role, synchronised
   by CVI.
8. **Why avoid `ME_PROCESS_PO_CUST` in new code?** The Cloudification Repository classifies it
   `notToBeReleased` and names enhancement spot `ES_MMPUR_PROCESS_PO_CLOUD` (the `MM_PUR_S4_PO_*`
   BAdIs) as successor (SRC-RETAIL-024).

## 24. Mastery checklist

- [ ] I can map each document to its released read API and extension point.
- [ ] I can explain replenishment, MRP and supply assignment.
- [ ] I can explain the aATP building blocks.
- [ ] I can implement a purchasing BAdI in ABAP Cloud.

## 25. Related topics

SAP-RETAIL-ARTICLE-001, SAP-IBP-INTEGRATION-001, SAP-RETAIL-INTEGRATION-001, SAP-RETAIL-COOKBOOK-001,
SAP-CC-DECISIONS-001, SAP-RAP-EVENTS-001, SAP-RAP-PROJECTS-001.

## 26. Official documentation and references

- Cloudification Repository, PCE list (SRC-RETAIL-024).
- SAP Learning, segmentation (SRC-RETAIL-019) and FMS comparison (SRC-RETAIL-021).
- SAP Learning, allocation in retail (SRC-RETAIL-022).
- SAP Learning, products for retail in the public edition (SRC-RETAIL-017).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for the release state of the named objects; Low-Medium for signatures and element names
- Verified against: SRC-RETAIL-024 (object names and release states), SRC-RETAIL-019, SRC-RETAIL-021, SRC-RETAIL-022
- Not verified: BAdI method signatures and call sequence, view element names, `PPH_MRP_PURREQ_CFL` purpose (released in spot `ES_PPH_MRP_BADI_CFL`). No code was executed, syntax-checked or activated.
