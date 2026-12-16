---
id: SAP-RETAIL-COOKBOOK-001
title: "Retail and fashion extension cookbook: common requirements mapped to Clean Core techniques"
domain: RETAIL
type: module
difficulty: expert
priority: P0
prerequisites:
  - SAP-RETAIL-ARTICLE-001
  - SAP-SCM-PROCESSES-001
  - SAP-CC-DECISIONS-001
related_topics:
  - SAP-RETAIL-ARTICLE-001
  - SAP-SCM-PROCESSES-001
  - SAP-IBP-INTEGRATION-001
  - SAP-RETAIL-INTEGRATION-001
  - SAP-RETAIL-LANDSCAPE-001
  - SAP-RETAIL-FUTURE-001
  - SAP-CC-DECISIONS-001
  - SAP-CC-WRAPPER-001
  - SAP-CC-LEVELS-001
  - SAP-CC-ATC-001
  - SAP-CC-BROWNFIELD-001
  - SAP-RAP-PROJECTS-001
  - SAP-RAP-EVENTS-001
  - SAP-RAP-UNMANAGED-001
  - SAP-CDS-CDC-001
  - SAP-CLOUD-ONPREM-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
minimum_release: "Released object states from the Cloudification Repository PCE list on 2026-12-15; S/4HANA 2022 or higher assumed for ABAP Cloud developer extensibility on-stack"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: quarterly
volatility: moderate
estimated_hours: 14
tags: [cookbook, retail, fashion, clean-core, extension, key-user-extensibility, custom-fields, badi, rap, wrapper, side-by-side, events, cds, ibp, article, purchasing, allocation, pos, segmentation, season, abap-cloud]
aliases: [retail extension recipes, clean core retail patterns, retail requirement to technique mapping]
sources: [SRC-RETAIL-024, SRC-RETAIL-016, SRC-RETAIL-018, SRC-RETAIL-019, SRC-RETAIL-021, SRC-RETAIL-022, SRC-RETAIL-007, SRC-RETAIL-003, SRC-RETAIL-004]
---

# Retail and fashion extension cookbook

| Attribute | Value |
| --- | --- |
| Difficulty | Expert |
| Estimated effort | 14 hours to work through all recipes (at 10 h/week: about 1.5 weeks) |
| Market relevance | Very high - these are the requirements retail developers get every week (expert judgment) |
| Future relevance | High - the recipes follow SAP's clean core direction; individual object names will change |
| Clean Core relevance | This is a clean core document |
| Products and releases | S/4HANA Retail and fashion and vertical business, all editions; SAP IBP |
| Deployment models | On-premise, private cloud, public cloud (recipes marked where the public edition differs) |

## 1. Executive summary

This cookbook maps **30 common retail and fashion requirements** to the cleanest available technique.
Each recipe gives: the requirement, the recommended technique, the SAP objects involved (with their
release state where verified in the Cloudification Repository, SRC-RETAIL-024), the resulting clean
core level, the fallback when the clean option is not available, and pitfalls.

Rules applied throughout (from SAP-CC-DECISIONS-001 and SAP-CC-LEVELS-001):

1. Standard configuration first.
2. Key-user extensibility (custom fields, custom logic, custom CDS views) next.
3. Developer extensibility with ABAP Cloud on released APIs (Level A).
4. Classic APIs that SAP nominates (Level B), isolated.
5. Wrappers around internal objects (Level C), isolated, documented, with a retirement trigger.
6. Never modifications or direct writes to SAP tables (Level D).
7. Side-by-side on SAP Business AI Platform (formerly BTP) when the logic is not ERP-core, needs its own
   scaling or its own release cycle.

> **Technical restriction:** Every object named here was checked by name in the PCE release list on
> 2026-12-15 (SRC-RETAIL-024) unless marked otherwise. Method signatures, element names and supported
> channels were not checked; read the documentation in ADT before implementing.

## 2. Learning objectives

- Choose the clean technique for a retail requirement in minutes and justify it.
- Recognise the retail requirements that have no clean option today and handle them with discipline.
- Combine in-app and side-by-side techniques for retail scenarios.
- Avoid the classic retail anti-patterns (user exits in article maintenance, direct table writes,
  copied standard programs).

## 3. Prerequisites

- [Article master data model](02-article-master-data-model.md) (SAP-RETAIL-ARTICLE-001).
- [Purchasing, inventory and supply chain](03-purchasing-inventory-supply-chain.md) (SAP-SCM-PROCESSES-001).
- [Clean core decision trees](../03-Clean-Core/03-clean-core-decision-trees.md) (SAP-CC-DECISIONS-001).
- [Wrapper pattern](../03-Clean-Core/04-wrapper-pattern.md) (SAP-CC-WRAPPER-001).

## 4. Conceptual explanation: the recipes

Legend for the level column: A = ABAP Cloud on released APIs or key-user tools; B = classic API nominated
by SAP; C = wrapper around internal objects; KU = key-user extensibility (counts as A).

### 4.1 Article master

| # | Requirement | Recommended technique | SAP objects | Level | Fallback | Pitfalls |
| --- | --- | --- | --- | --- | --- | --- |
| R01 | New article attribute (for example sustainability label) | Custom field on product (Custom Fields app, product business context) | Key-user extensibility | KU | Informative characteristic (class type 026) | Decide generic vs variant level; check field propagation to variants |
| R02 | Article attribute used in search and filters for e-commerce | Informative characteristic | Classification; read via `I_ClfnObjectCharcValue` | A | Custom field | Do not make it variant-creating (SAP-RETAIL-ARTICLE-001 4.3) |
| R03 | Validate article data on save | Released product BAdIs if available for your channel; otherwise classic article BAdIs | Check BAdIs in ADT for product maintenance (not verified here) | A or B/C | Asynchronous data quality check with a cockpit | `MM41/MM42` and Fiori product apps may use different channels |
| R04 | Read generic and variants for an interface | Custom CDS view on `I_Product` (self-join on the generic link) | `I_Product`, `I_ProductRetail` | A | - | Element names to verify (SAP-RETAIL-ARTICLE-001 9.1) |
| R05 | Read colour and size of variants | Wrapper over the configuration layer | No released view found | C | Replicate on change into custom table filled by wrapper | `AUSP` has no variant values (SRC-RETAIL-016) |
| R06 | Create articles from a PIM system | Public edition: Product SOAP API (KBA 3761515). Private/on-premise: `ARTMAS` IDoc or BAPI (classic) or `I_ProductTP_2` if it supports retail articles in your release | `BAPI_MATERIAL_MAINTAINDATA_RT` notToBeReleased, successor `I_ProductTP_2` | B/C or A | - | Verify generic article support of the RAP BO; never write `MARA` |
| R07 | Enrich articles in a custom app (marketing texts, images) | RAP BO with own tables keyed by article (SAP-RAP-PROJECTS-001 P1) | `I_Product` for value help and checks | A | - | Do not change the article master from the app synchronously |
| R08 | Variant number format | User exit `EXIT_SAPLMGNK_003` for number assignment (SRC-RETAIL-016) | Classic customer exit | C (classic exit) | Accept standard suffix numbering | Classic exit; not available in the public edition; check necessity first |
| R09 | Season assignment checks | Read through season wrapper; checks in released BAdIs of the consuming process | Data elements `FSH_SAISJ`, `FSH_SAISO`, `FSH_COLLECTION`, `FSH_THEME` released | C for the read | - | Season table not confirmed (SAP-RETAIL-ARTICLE-001 4.7) |
| R10 | Mass change of article attributes | Standard mass maintenance apps; for custom fields the same apps if enabled | Standard apps | A | Background job using released BO | No direct `UPDATE` on article tables |

### 4.2 Purchasing and replenishment

| # | Requirement | Recommended technique | SAP objects | Level | Fallback | Pitfalls |
| --- | --- | --- | --- | --- | --- | --- |
| R11 | Derive PO item fields (delivery date by season, custom label) | BAdI `MM_PUR_S4_PO_MODIFY_ITEM` + custom field | Spot `ES_MMPUR_PROCESS_PO_CLOUD` | A | - | Channel coverage; do not overwrite user input |
| R12 | Validate POs (expired season, minimum order value) | BAdI `MM_PUR_S4_PO_CHECK_ALL_ITEMS` | Same spot | A | `ME_PROCESS_PO_CUST` only for unsupported channels (notToBeReleased) | Messages must be clear for buyers |
| R13 | Hide or make fields read-only in POs | `MM_PUR_S4_PO_FLDCNTRL_SIMPLE`, `_SIMPLE_H` | Same spot | A | UI adaptation (key user) | Field control in BAdI vs UI adaptation: use BAdI for logic, UI for layout |
| R14 | Additional action at PO save (log, outbound call) | Prefer released business events and a side-by-side consumer; else `MM_PUR_S4_PO_POST` | Events: check event catalogue | A | bgPF-based asynchronous call | No synchronous HTTP calls inside save BAdIs |
| R15 | PR validation and derivation | `MM_PUR_S4_PR_CHECK`, `MM_PUR_S4_PR_MODIFY_ITEM` | PR BAdIs released | A | - | MRP-created PRs may bypass UI-only logic |
| R16 | Create STOs or POs from an external engine (allocation, IBP) | RAP BO `I_PurchaseOrderTP_2` (in-app) or purchase order API (side-by-side) | Released BO | A | `BAPI_PO_CREATE1` in a wrapper (check classification) | Bulk volumes: batch and parallelise |
| R17 | Replenishment parameters from IBP (safety stock, reorder point) | Released product plant APIs or standard integration content | `I_ProductPlantMRP` read; write API to verify | A (if write API exists) | Wrapper around classic maintenance | Verify which MRP fields are writable through released APIs |
| R18 | Order and delivery days per supplier and store | Standard order/delivery schedules; read via `I_OrdDlvSchedules` | Released views | A | - | Lead time consistency with IBP lanes |

### 4.3 Stock, availability and fashion processes

| # | Requirement | Recommended technique | SAP objects | Level | Fallback | Pitfalls |
| --- | --- | --- | --- | --- | --- | --- |
| R19 | Stock overview by segment for a cockpit | Custom CDS on `I_MaterialStock_2` | Released | A | - | Include segment fields; check parameters (key date) |
| R20 | Post goods movements from a custom app | RAP BO `I_MaterialDocumentTP` | Released; `BAPI_GOODSMVT_CREATE` notToBeReleased | A | - | Respect commit rules |
| R21 | Protect stock for e-commerce | Standard supply protection; read/manage via `I_SupplyProtectionTP_2` | Released BO | A | Product allocation | Do not build custom reservations |
| R22 | Custom backorder priority (VIP stores, launch dates) | BOP configuration + `ATP_BOP_*` BAdIs | Released BAdIs | A | - | Performance inside BOP runs |
| R23 | Channel quotas | Product allocation + `ATP_PAL_*` BAdIs; `I_ProdAllocationObjectTP_2` | Released | A | - | Align with segmentation (SRC-RETAIL-021) |
| R24 | Segment-specific logic (quality grades, channels) | Standard segmentation; read segments in released views | `LO_SEGMENTATION`, `SGT_SETUP` (SRC-RETAIL-019) | A | - | Segmentation cannot be changed once used |

### 4.4 Allocation, POS and store

| # | Requirement | Recommended technique | SAP objects | Level | Fallback | Pitfalls |
| --- | --- | --- | --- | --- | --- | --- |
| R25 | Custom allocation quantities (sell-through, store grade) | BAdI `RFM_ALLOCATION_STRATEGY` | Released (SRC-RETAIL-024) | A | External optimiser + allocation table upload via API (verify) | Let standard handle rounding and follow-on docs |
| R26 | Add field to POS outbound | BAdI `RFM_POS_OUT_FLD_MAP_MOD` + custom field | Released | A | - | Volume multiplier (SAP-RETAIL-INTEGRATION-001 4.1) |
| R27 | Restrict EANs sent to POS | BAdI `RFM_POSO_CHECK_EAN_RELEVANCE` | Released | A | - | Keep consistent with EAN master |
| R28 | Store app product search tweaks | `RETAIL_ST_PL_*` BAdIs | Released | A | Custom RAP app | Upgrade-safe only through BAdIs |

### 4.5 IBP and analytics

| # | Requirement | Recommended technique | SAP objects | Level | Fallback | Pitfalls |
| --- | --- | --- | --- | --- | --- | --- |
| R29 | Additional attribute in IBP product master | Extractor append or private field + BAdI `/IBP/BADI_ES_ETS_SELECTION` (SRC-RETAIL-007), value read from released views | Add-on objects (classification to check) | B/C | Custom CDS feed on released views (Level A) | Reload metadata in iFlow/CI-DS |
| R30 | DC -> store lanes, POS history, colour aggregation for IBP | Custom CDS feeds (SAP-IBP-INTEGRATION-001 9.1, 9.2) | Released views where possible | A or C | - | Listing filter; deletions |

### 4.6 Cross-cutting: when there is no clean option

Retail areas where no released API was found on 2026-12-15 (SRC-RETAIL-024 name search):

- Variant configuration values of generic articles and variants.
- Article-season assignment table.
- Retail supply source determination (DC -> store).
- Listing conditions and assortment module data (not checked in detail; assume gap until verified).

Handling: one wrapper per gap, released for cloud development in your namespace, documented in the
exception register with a retirement trigger "released API available", re-checked each release
(SAP-CC-WRAPPER-001, SAP-CC-ATC-001). Raise an SAP Customer Influence request where possible.

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TD
  R[Retail requirement] --> C1{Standard configuration?}
  C1 -->|Yes| CFG[Configure]
  C1 -->|No| C2{Key-user tool covers it?<br/>custom field, custom logic, custom CDS}
  C2 -->|Yes| KU[Key-user extensibility]
  C2 -->|No| C3{Released BAdI / RAP BO / view?}
  C3 -->|Yes| A[ABAP Cloud, Level A]
  C3 -->|No| C4{Logic belongs outside ERP?}
  C4 -->|Yes| SBS[Side-by-side + released APIs/events]
  C4 -->|No| C5{Classic API nominated by SAP?}
  C5 -->|Yes| B[Level B, isolated]
  C5 -->|No| W[Wrapper, Level C, exception register]
```

### 5.1 Layering for a typical retail extension package

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  subgraph AC[ABAP Cloud packages]
    BADI[BAdI implementations]
    RAP[RAP BOs and services]
    CDS[Custom CDS on released views]
  end
  subgraph WR[Wrapper package - Standard ABAP]
    W1[Variant values]
    W2[Season assignment]
    W3[Supply sources]
  end
  BADI --> CDS
  RAP --> CDS
  BADI --> WR
  RAP --> WR
  CDS --> REL[Released SAP views]
  WR --> INT[Internal SAP objects]
```

## 6. Business use cases

The 30 recipes are the use cases. Three combined scenarios:

- **Season launch:** R01, R09, R11, R12, R25 - season attributes, season-aware purchasing, allocation.
- **Omnichannel stock:** R19, R21, R23, R24 - segment-aware stock, protection and quotas.
- **Planning integration:** R04, R05, R29, R30, R16, R17 - feeds to IBP and results back.

## 7. Technical use cases

- Remediating a brownfield retail system: map each existing enhancement to a recipe and target level
  (SAP-CC-BROWNFIELD-001).
- Designing a new retail extension package structure (section 5.1).
- Review checklist for pull requests in retail projects (section 12).

## 8. Step-by-step implementation: using the cookbook in a project

1. Write the requirement in one sentence with the business object and process step.
2. Find the closest recipe; if none, use the decision tree in section 5.
3. Verify the named objects in ADT (API state, documentation, supported channels).
4. Check the public edition column if relevant (R06, R08 differ).
5. Implement with the recommended technique; isolate fallbacks.
6. Run ATC with the clean core check variant; document Level B/C usages.
7. Add the extension to the inventory with its recipe number.

## 9. Code examples

### 9.1 PO check for expired seasons (R12)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA for fashion and vertical business |
| Target release | S/4HANA 2022 or higher (verify interface) |
| ABAP language version | ABAP for Cloud Development |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD |
| Required objects | BAdI `MM_PUR_S4_PO_CHECK_ALL_ITEMS`; example wrapper interface `ZIF_RTL_SEASON` |
| Required released APIs | Interface `IF_MM_PUR_S4_PO_CHECK_ALL_ITEMS` (name pattern; verify in ADT) |
| Clean Core | Level A in the BAdI; the season wrapper behind `ZIF_RTL_SEASON` is Level C |
| Known limitations | Method, parameter and message structures are placeholders |
| Verification | Illustrative or pseudocode |

```abap
CLASS zcl_po_check_season DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_badi_interface.
    " INTERFACES if_mm_pur_s4_po_check_all_items.   " verify exact interface name in ADT
    METHODS constructor.
    METHODS check_items
      IMPORTING it_items    TYPE STANDARD TABLE      " placeholder for PO item table type
      EXPORTING et_messages TYPE STANDARD TABLE.     " placeholder for message table type
  PRIVATE SECTION.
    DATA mo_season TYPE REF TO zif_rtl_season.
ENDCLASS.

CLASS zcl_po_check_season IMPLEMENTATION.
  METHOD constructor.
    mo_season = zcl_rtl_season_factory=>get( ).    " wrapper, injectable for unit tests
  ENDMETHOD.

  METHOD check_items.
    " For each item: ask the wrapper whether the article's season has ended
    " (season end date before the requested delivery date) and add an error message.
    " Buffer: one wrapper call for all articles, not one per item.
  ENDMETHOD.
ENDCLASS.
```

### 9.2 Wrapper interface for season data (gap handling)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA for fashion and vertical business |
| Target release | S/4HANA 2022 or higher |
| ABAP language version | ABAP for Cloud Development (interface); Standard ABAP (implementation) |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Example custom objects `ZIF_RTL_SEASON`, `ZCL_RTL_SEASON_DB`, `ZCL_RTL_SEASON_FACTORY` |
| Required released APIs | Released data elements `FSH_SAISJ`, `FSH_SAISO`, `FSH_COLLECTION`, `FSH_THEME` (SRC-RETAIL-024) for typing |
| Clean Core | Interface Level A; implementation Level C (reads internal season data, table to verify) |
| Known limitations | Implementation omitted on purpose until the season table is verified |
| Verification | Illustrative or pseudocode |

```abap
INTERFACE zif_rtl_season PUBLIC.
  TYPES: BEGIN OF ty_season,
           article     TYPE c LENGTH 40,
           season_year TYPE fsh_saisj,
           season      TYPE fsh_saiso,
           collection  TYPE fsh_collection,
           theme       TYPE fsh_theme,
           valid_to    TYPE d,
         END OF ty_season,
         tt_season  TYPE STANDARD TABLE OF ty_season WITH EMPTY KEY,
         tt_article TYPE STANDARD TABLE OF ty_season-article WITH EMPTY KEY.

  "! Season assignments of articles. Implementation reads internal season data
  "! (Level C) until SAP releases an API. Retirement trigger: released season view.
  METHODS get_seasons
    IMPORTING it_articles       TYPE tt_article
    RETURNING VALUE(rt_seasons) TYPE tt_season.
ENDINTERFACE.
```

### 9.3 Event-driven side effect after PO save (R14)

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA (purchasing) and a side-by-side consumer |
| Target release | S/4HANA 2022 or higher; event availability to verify in the event catalogue |
| ABAP language version | Not applicable (configuration and consumer code) |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD, S4HANA_PUBLIC_CLOUD |
| Required objects | Purchase order business event (name to verify), event channel, consumer service |
| Required released APIs | Purchase order API for reading details |
| Clean Core | Level A |
| Known limitations | Event name and payload not verified |
| Verification | Illustrative or pseudocode |

```text
S/4HANA PO created/changed
  -> standard business event (check SAP Business Accelerator Hub event catalogue for purchase orders)
  -> event channel (Event Mesh / Advanced Event Mesh)
  -> consumer (CAP or ABAP environment) reads PO details through the released PO API
  -> consumer calls supplier portal / logistics provider
  -> result written back through a released API or kept outside S/4HANA
```

## 10. Explanation of the code

- **9.1** keeps the BAdI implementation thin and pushes data access behind an interface, so the BAdI
  stays Level A and unit-testable with a test double for `ZIF_RTL_SEASON`.
- **9.2** shows the wrapper contract: typed with released data elements, documented retirement trigger,
  implementation isolated in a separate package.
- **9.3** shows the decoupled alternative to save-time BAdI side effects.

## 11. Diagrams

See section 5 (decision flow and layering).

## 12. Best practices: retail review checklist

- [ ] Recipe number noted in the design.
- [ ] Every SAP object used is released, nominated (Level B) or wrapped (Level C) - no direct internal
  access outside wrappers.
- [ ] No writes to SAP tables.
- [ ] Article category handled (single, generic, variant, structured).
- [ ] Segments and seasons handled where fashion is active.
- [ ] Listing filter applied for article x site logic.
- [ ] Volume considered (variants x sites x days).
- [ ] Channels tested (Fiori app, API, MRP/replenishment, IDoc).
- [ ] ATC clean core findings documented.
- [ ] Wrapper exceptions registered with retirement trigger.

## 13. Common mistakes

- Choosing a classic user exit because it is familiar while a released BAdI exists.
- Implementing logic only in the UI so that API-created documents miss it.
- Making attributes variant-creating that should be informative.
- Ignoring the public edition's article API restriction (R06).

## 14. Anti-patterns

- Copying `MM41`/`MM42` screens or standard Fiori apps.
- Implicit enhancements in retail function groups.
- Custom tables duplicating listing, seasons or supply sources without a sync strategy.
- One wrapper class for all gaps ("god wrapper").

## 15. Performance considerations

- BAdIs in high-volume processes (BOP, allocation, POS outbound, replenishment) must buffer reads and
  avoid per-row database access.
- Custom CDS on stock and article views must filter early.
- Side-by-side consumers must handle event bursts (season start, promotions).

## 16. Security considerations

- Custom views need DCL with merchandise category, site and purchasing organisation restrictions.
- Wrappers must not bypass authorisations that the standard would check; add explicit checks.

## 17. Testing strategies

- Unit tests with test doubles for wrappers and CDS views (SAP-ABAP-UNIT-001).
- Scenario tests per article category and per channel.
- Regression tests after each SAP release for every Level B/C object.

## 18. Debugging and troubleshooting

| Symptom | Likely cause | Check |
| --- | --- | --- |
| BAdI not triggered | Channel not supported or filter | BAdI documentation |
| ATC clean core findings after upgrade | Object deprecated or successor available | Cloudification Repository, successor |
| Wrapper returns nothing after upgrade | Internal table changed | Wrapper tests, SAP notes |
| Variant attributes missing in feeds | `AUSP` used instead of configuration layer | R05 |

## 19. Alternatives and trade-offs

| Situation | In-app | Side-by-side | Choose |
| --- | --- | --- | --- |
| Validation needing ERP data at save | Released BAdI | Not suitable | In-app |
| Complex optimisation (allocation, pricing) | BAdI with simple logic | External service via API | Side-by-side if heavy |
| Notifications and partner integration | Save BAdI | Events | Side-by-side |
| Store or supplier facing apps | RAP in S/4HANA | Apps on SAP Business AI Platform | Depends on users and security |

## 20. Real-world enterprise scenarios

**Brownfield fashion remediation (illustrative).** An inventory of 140 retail enhancements was mapped
to recipes: 60 % moved to released BAdIs or key-user tools (R11-R15, R01), 25 % became custom CDS or
RAP on released APIs (R04, R07, R19), and 15 % remained wrappers (R05, R09, supply sources). The numbers
are illustrative of the method, not measured data.

## 21. Hands-on exercises

1. Take five enhancements from a system you know and assign recipe numbers and target levels.
2. Implement R11 in a sandbox with a custom field.
3. Write the wrapper contract for retail supply sources (R30) without the implementation.

## 22. Exercises with reference solutions

**Exercise 1.** A buyer wants POs for articles of a closed season blocked. Recipe and level?
*Solution:* R12 with `MM_PUR_S4_PO_CHECK_ALL_ITEMS` (Level A) plus season read through a wrapper
(Level C, R09).

**Exercise 2.** E-commerce needs colour and size per SKU. Recipe?
*Solution:* R04 for the article structure plus R05 wrapper for variant values.

**Exercise 3.** The public edition team wants to create generic articles from a PIM. Recipe?
*Solution:* R06: Product SOAP API (SAP KBA 3761515, SRC-RETAIL-018).

**Exercise 4.** Store allocations should use sell-through. Recipe?
*Solution:* R25: `RFM_ALLOCATION_STRATEGY` BAdI.

## 23. Interview questions and answers

1. **How do you decide the extension technique for a retail requirement?** Configuration, key user,
   released ABAP Cloud, side-by-side, nominated classic, wrapper - in that order (SAP-CC-DECISIONS-001).
2. **Name released purchasing BAdIs.** `MM_PUR_S4_PO_MODIFY_ITEM`, `MM_PUR_S4_PO_CHECK_ALL_ITEMS` and the
   rest of spot `ES_MMPUR_PROCESS_PO_CLOUD`.
3. **What is the successor of `ME_PROCESS_PO_CUST`?** Spot `ES_MMPUR_PROCESS_PO_CLOUD` per the
   Cloudification Repository.
4. **Which retail areas lack released APIs?** Variant values, season assignments, supply sources
   (as of 2026-12-15 by name search).
5. **How do you handle such gaps?** Small wrappers, registered exceptions, retirement triggers,
   influence requests.
6. **How do you extend allocation?** `RFM_ALLOCATION_STRATEGY`.
7. **How do you add a field to POS outbound?** Custom field plus `RFM_POS_OUT_FLD_MAP_MOD`.
8. **Why not do partner calls in the PO save BAdI?** Synchronous remote calls at save cause locks and
   failures; use events or asynchronous processing.
9. **What changes in the public edition?** No classic exits or wrappers on internal objects; only
   released APIs and key-user tools; article creation via the Product SOAP API.
10. **How do you keep wrappers from spreading?** One wrapper per gap, narrow interfaces, ATC governance,
    release re-check.

## 24. Mastery checklist

- [ ] I can map any common retail requirement to a recipe.
- [ ] I can name the released objects for purchasing, ATP, allocation, POS outbound and store apps.
- [ ] I can design and govern wrappers for retail gaps.
- [ ] I can use the review checklist in a code review.

## 25. Related topics

SAP-RETAIL-ARTICLE-001, SAP-SCM-PROCESSES-001, SAP-IBP-INTEGRATION-001, SAP-RETAIL-INTEGRATION-001,
SAP-CC-DECISIONS-001, SAP-CC-WRAPPER-001, SAP-CC-BROWNFIELD-001, SAP-RAP-PROJECTS-001,
SAP-RAP-EVENTS-001, SAP-CDS-CDC-001.

## 26. Official documentation and references

- Cloudification Repository, PCE list (SRC-RETAIL-024).
- SAP Learning: generic article (SRC-RETAIL-016), segmentation (SRC-RETAIL-019), FMS comparison
  (SRC-RETAIL-021), allocation (SRC-RETAIL-022).
- SAP KBA 3761515 (SRC-RETAIL-018).
- SAP Help IBP: add-on extensions (SRC-RETAIL-007), RTI (SRC-RETAIL-003), planning data API
  (SRC-RETAIL-004).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High for release states of named objects; Medium for recipe recommendations (expert judgment based on SAP clean core guidance); Low for objects marked "verify"
- Verified against: SRC-RETAIL-024 (names and states), SRC-RETAIL-016, SRC-RETAIL-018, SRC-RETAIL-019, SRC-RETAIL-021, SRC-RETAIL-022, SRC-RETAIL-007
- Not verified: BAdI signatures and channels; released product validation BAdIs; write API for MRP fields; purchase order business event names; season table; classification of `BAPI_PO_CREATE1` and add-on objects. No code was executed, syntax-checked or activated.
