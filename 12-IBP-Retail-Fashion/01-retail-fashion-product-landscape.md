---
id: SAP-RETAIL-LANDSCAPE-001
title: "S/4HANA Retail and S/4HANA for fashion and vertical business: product names, history and solution architecture"
domain: RETAIL
type: module
difficulty: advanced
priority: P1
prerequisites:
  - SAP-ARCH-DEPLOYMENT-001
  - SAP-CC-LEVELS-001
related_topics:
  - SAP-RETAIL-ARTICLE-001
  - SAP-SCM-PROCESSES-001
  - SAP-RETAIL-INTEGRATION-001
  - SAP-RETAIL-FUTURE-001
  - SAP-RETAIL-COOKBOOK-001
  - SAP-IBP-INTEGRATION-001
  - SAP-IBP-MODEL-001
  - SAP-ARCH-LANDSCAPE-001
  - SAP-ARCH-EXTENSIONS-001
  - SAP-MIG-REMEDIATION-001
deployment_models:
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
minimum_release: "S/4HANA for fashion and vertical business from 2017 (per SAP Learning); public edition retail, fashion and vertical business GA January 2025"
clean_core_status: context_dependent
verification_status: partially_verified
last_verified: 2026-12-15
review_frequency: semiannual
volatility: moderate
estimated_hours: 5
tags: [retail, fashion, vertical-business, s4hana, architecture, product-landscape, lo-rfm, afs, fms, public-cloud, private-cloud]
aliases: [S/4HANA Retail, IS-Retail successor, S/4HANA Fashion, FVB, SAP Cloud ERP Private for fashion and vertical business, RFM]
sources: [SRC-RETAIL-017, SRC-RETAIL-020, SRC-RETAIL-021, SRC-RETAIL-023, SRC-RETAIL-024, SRC-RETAIL-026, SRC-RETAIL-027, SRC-RETAIL-028, SRC-RETAIL-019]
---

# S/4HANA Retail and S/4HANA for fashion and vertical business: product names, history and solution architecture

| Attribute | Value |
| --- | --- |
| Difficulty | Advanced (functional breadth; little code) |
| Estimated effort | 5 hours (at 10 h/week: half a week) |
| Market relevance | High in retail and fashion companies; retail and fashion S/4HANA skills combined with ABAP are a niche with few specialists (expert judgment, no market sample for this niche) |
| Future relevance | High - SAP extended the retail, fashion and vertical business scope to the public edition in 2025 and keeps shipping per-release highlights (SRC-RETAIL-023, SRC-RETAIL-026) |
| Clean Core relevance | Context dependent - the public edition allows Level A only; private cloud and on-premise retail systems carry much classic code |
| Products and releases | SAP S/4HANA Retail for merchandise management, SAP S/4HANA for fashion and vertical business (on-premise and SAP Cloud ERP Private), SAP S/4HANA Cloud Public Edition retail, fashion and vertical business (SAP Cloud ERP) |
| Deployment models | On-premise, private cloud, public cloud |

## 1. Executive summary

There is **one S/4HANA code line** for retail and fashion. What used to be three separate industry
solutions on ECC (IS-Retail, SAP Apparel and Footwear (AFS) and SAP Fashion Management (FMS)) is now a
set of capabilities inside S/4HANA that are switched on by configuration and business functions.
SAP Learning describes S/4HANA for fashion and vertical business as built on the SAP Retail solution
architecture and covering "mill to till" processes (SRC-RETAIL-020).

You can see this unity in the technical layer as well: the released objects for both retail and fashion
sit under one application component hierarchy, `LO-RFM` (Retail and Fashion Management), in the
Cloudification Repository (SRC-RETAIL-024). Fashion data elements such as `FSH_COLLECTION` and
`FSH_THEME` and retail BAdIs such as `RFM_ALLOCATION_STRATEGY` are siblings in that tree.

What you need as a technical consultant:

1. **Product names change; the code line does not.** Marketing names in 2025-2026 are SAP Cloud ERP
   (public) and SAP Cloud ERP Private. The technical documentation still says S/4HANA.
2. **The data model is the retail article model.** Generic and variant articles, sites, merchandise
   categories, assortments and listing apply to retail and fashion alike. Fashion adds segmentation,
   seasons, supply assignment and value-added services on top.
3. **Deployment decides your extension options.** The public edition (GA January 2025 for retail,
   fashion and vertical business, SRC-RETAIL-023) allows only Level A extensions. Private cloud and
   on-premise allow all four clean core levels, which is where most existing retail custom code lives.

## 2. Learning objectives

After this module you can:

- Name the current retail and fashion products and explain how they relate to IS-Retail, AFS and FMS.
- Draw the S/4HANA retail and fashion solution architecture from master data to store and planning.
- Map retail terminology (article, site, merchandise category) to generic S/4HANA terms (material,
  product, plant, material group).
- Explain what fashion adds to retail: segmentation, seasons, supply assignment, VAS.
- State which deployment model supports which extension styles, and why that matters for design.

## 3. Prerequisites

- [SAP deployment models](../01-SAP-Architecture/01-deployment-models.md) (SAP-ARCH-DEPLOYMENT-001).
- [Clean core levels A to D](../03-Clean-Core/01-clean-core-levels.md) (SAP-CC-LEVELS-001).
- Working knowledge of MM purchasing and SD basics.

## 4. Conceptual explanation

### 4.1 Product names in December 2026

| Name you will see | What it is | Source |
| --- | --- | --- |
| SAP S/4HANA Retail for merchandise management | Retail capabilities of S/4HANA (on-premise and private cloud) | SAP product pages (search results) |
| SAP S/4HANA for fashion and vertical business | Fashion, footwear, sporting goods and other vertical business on S/4HANA; built on the retail architecture | SRC-RETAIL-020, SRC-RETAIL-028 |
| SAP Cloud ERP Private for fashion and vertical business | The 2025-2026 marketing name of the private cloud offering | SRC-RETAIL-020 |
| SAP S/4HANA Cloud Public Edition, retail, fashion, and vertical business | Public cloud retail ERP, generally available since the NRF announcement of 9 January 2025 | SRC-RETAIL-023 |
| SAP Cloud ERP 2508, 2602 ... | Public edition releases with retail, fashion and vertical business highlights | SRC-RETAIL-026, SRC-RETAIL-027 |

> **Release note:** Product names are volatile. Use the release compatibility matrix in
> 36-Release-Compatibility for the current naming, and use the technical names (S/4HANA, `LO-RFM`) in
> design documents, because they stay stable.

### 4.2 History in one table

| Period | ECC world | S/4HANA world |
| --- | --- | --- |
| 1996 onwards | SAP AFS for apparel and footwear brands and manufacturers (styles, colours, sizes) | - |
| ECC 6.0 era | IS-Retail for stores and DCs (article master, sites, assortments, POS inbound) | - |
| 2014 | SAP Fashion Management (FMS) unifies vertical fashion processes on ECC | - |
| 2017 | - | S/4HANA for fashion and vertical business launched (SRC-RETAIL-020) |
| 2020-2024 | ECC maintenance end approaches | Shift to private cloud (RISE) for fashion customers (SRC-RETAIL-020) |
| 2025 | - | Public edition retail, fashion and vertical business GA (SRC-RETAIL-023); AI in supply assignment, demand forecasting and inventory optimisation (SRC-RETAIL-020) |

Source for the timeline: SAP Learning (SRC-RETAIL-020). The 1996 and 2014 dates come from the same lesson.

### 4.3 Terminology mapping

The retail vocabulary is the business vocabulary. Developers meet both in the same system, because the
data dictionary and the VDM use generic names.

| Retail term | Generic S/4HANA term | VDM / technical name |
| --- | --- | --- |
| Article | Material, product | `MATNR`, `I_Product` |
| Generic article (style) | Configurable material header (`MARA-SATNR` on variants) | `I_Product` with article category, see SAP-RETAIL-ARTICLE-001 |
| Site (store, DC) | Plant | `WERKS`, `I_Site` (released, `LO-RFM-MD-SIT`) |
| Merchandise category | Material group | `MATKL`, `ProductGroup` |
| Vendor | Supplier (business partner) | `I_Supplier` |

The mapping is stated by SAP Learning for the public edition (SRC-RETAIL-017); the VDM names are from
the Cloudification Repository (SRC-RETAIL-024).

### 4.4 What fashion adds to retail

| Capability | What it does | Where to read more |
| --- | --- | --- |
| Segmentation | Splits requirements and stock by segment values (for example quality, channel, season) without extra articles | SAP-RETAIL-ARTICLE-001 section 4.6 (SRC-RETAIL-019) |
| Seasons, collections, themes | Time-bound assortment and purchasing structure on the article | SAP-RETAIL-ARTICLE-001 section 4.7 |
| Supply assignment (ARun) | Assigns stock and receipts to sales orders and STOs by rules; part of aATP in S/4HANA | SAP-SCM-PROCESSES-001 |
| Value-added services (VAS) | Labels, tags, packing instructions on orders | SRC-RETAIL-021 |
| Flexible purchase contracts and PO consolidation | Contracts at style level with postponed colour/size, prepack handling | SRC-RETAIL-021 |
| Multi ship-to orders, PSST | Wholesale order handling | SRC-RETAIL-021 |

### 4.5 Deployment and extensibility

| Aspect | On-premise | Private cloud (SAP Cloud ERP Private) | Public cloud (SAP Cloud ERP) |
| --- | --- | --- | --- |
| Retail and fashion scope | Full | Full | Scope items (for example 3I1 products for retail, 5FL merchandise allocation) |
| Article creation API | Classic (BAPI, IDoc) plus released RAP BOs where they support articles | Same | Product SOAP API only for retail articles (SRC-RETAIL-018) |
| Clean core levels | A to D | A to D | A only |
| Typical custom code | Large classic estates from IS-Retail/AFS/FMS migrations | Same, under RISE governance | Key-user and developer extensibility, side-by-side |

## 5. Internal working and architecture

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart TB
  subgraph MD[Master data]
    ART[Article master<br/>generic, variant, structured]
    SITE[Sites<br/>stores, DCs]
    MC[Merchandise category hierarchy]
    ASS[Assortments and listing]
    BP[Business partners<br/>suppliers, customers]
    PRC[Pricing<br/>purchase and sales]
  end
  subgraph OPS[Operations in S/4HANA]
    PUR[Purchasing<br/>PR, PO, contracts]
    REP[Replenishment and MRP]
    ALC[Allocation]
    STO[Stock transport orders]
    INV[Inventory management]
    SD[Wholesale sales<br/>aATP, BOP, supply assignment]
    POSIN[POS inbound]
  end
  subgraph PLAN[Planning and analytics]
    IBP[SAP IBP]
    CAR[SAP Customer Activity Repository<br/>and retail apps]
    ANA[Embedded analytics,<br/>Datasphere, BDC]
  end
  subgraph CH[Channels]
    POS[Store POS]
    COM[Commerce]
  end
  MD --> OPS
  OPS <--> PLAN
  POS --> POSIN
  OPS --> POS
  COM <--> SD
```

How to read it:

- **Master data is the hard part.** Article, site and assortment volumes are large (articles x sites
  can reach hundreds of millions of rows in `MARC`-like structures and listing conditions), and most
  performance problems in retail start there.
- **Operations are standard MM, SD and IM** with retail-specific document types and processes on top
  (allocation tables, replenishment, store orders, POS inbound).
- **Planning runs outside** in SAP IBP, SAP Customer Activity Repository (CAR) applications and
  analytics platforms; integration is therefore a core retail skill. See SAP-IBP-INTEGRATION-001 and
  SAP-RETAIL-INTEGRATION-001.

### 5.1 Technical anchors

| Anchor | Why it matters |
| --- | --- |
| Application component `LO-RFM-*` | Find released retail and fashion APIs in the Cloudification Repository by component (SRC-RETAIL-024) |
| Business function `LO_SEGMENTATION` | Segmentation must be activated as a business function (SRC-RETAIL-019) |
| Article category (`MARA-ATTYP`) | Drives which data and processes an article supports (SRC-RETAIL-016, SRC-RETAIL-017) |
| Software component `S4CORE` | Retail objects are part of the S/4HANA core, not an add-on (SRC-RETAIL-024 lists them under `S4CORE`) |

> **Unverified:** The exact business functions needed to activate retail on a new S/4HANA system
> (for example a retail business function set) were not confirmed from SAP documentation for this
> module. Check the S/4HANA installation and simplification documentation for your release.

## 6. Business use cases

- A sporting goods brand runs wholesale (B2B orders with supply assignment), own retail stores and
  e-commerce from one S/4HANA system with one stock pool.
- A grocery or general merchandise retailer runs store replenishment, promotions and POS inbound with
  hundreds of stores and hundreds of thousands of articles.
- A fashion retailer plans seasons, buys at style level, allocates initial stock to stores and
  replenishes in season.

## 7. Technical use cases

- Choosing the right API or view for article data in a custom app (see SAP-RETAIL-ARTICLE-001).
- Designing an IBP feed from articles x sites (see SAP-IBP-INTEGRATION-001).
- Deciding where a requirement belongs: standard configuration, key-user extension, on-stack ABAP Cloud,
  classic enhancement or side-by-side (see SAP-RETAIL-COOKBOOK-001).

## 8. Step-by-step: orienting yourself in a retail or fashion system

1. Check the S/4HANA release and feature pack (`SAP_BASIS` and `S4CORE` component levels).
2. Find out which business functions are active (transaction `SFW5`); note segmentation and fashion functions.
3. List article categories in use (count of articles per `ATTYP` value) and the share of generic articles.
4. Count sites by site category (store vs DC) and the number of listed articles per site.
5. Identify planning systems connected (IBP, CAR, third-party) and the integration technology.
6. Run ATC with the clean core checks on the custom code namespace to get the level distribution.

## 9. Code examples

This module is architectural. The code for reading articles is in SAP-RETAIL-ARTICLE-001 and the
cookbook in SAP-RETAIL-COOKBOOK-001. One query helps step 3 of section 8:

| Attribute | Value |
| --- | --- |
| SAP product | SAP S/4HANA Retail / fashion and vertical business |
| Target release | Any S/4HANA release |
| ABAP language version | Standard ABAP (classic), read-only analysis |
| Deployment model | S4HANA_ON_PREMISE, S4HANA_PRIVATE_CLOUD |
| Required objects | Table `MARA` |
| Required released APIs | None (classic analysis query; use `I_Product` in ABAP Cloud) |
| Clean Core | Level C if kept as custom code (table read); acceptable as a one-off analysis in a sandbox |
| Known limitations | Counts only; no authorisation check |
| Verification | Illustrative or pseudocode |

```abap
" One-off landscape analysis: articles per article category
SELECT attyp, COUNT(*) AS article_count
  FROM mara
  GROUP BY attyp
  ORDER BY attyp
  INTO TABLE @DATA(lt_by_category).

cl_demo_output=>display( lt_by_category ).
```

## 10. Explanation of the code

`ATTYP` is the article category. Typical values are `00` single, `01` generic, `02` variant, `10` sales
set, `11` prepack, `12` display (SRC-RETAIL-017 lists 00, 01, 10, 11, 12; `02` for variants is standard
retail knowledge and should be checked in the domain values of your system). A high share of `02`
means the system is fashion-like and that variant counts drive volumes.

## 11. Diagrams

See section 5. A second view, the planning integration landscape, is in SAP-IBP-INTEGRATION-001.

## 12. Best practices

- Use retail terminology with business users and VDM names in designs; keep a glossary in the project.
- Decide early whether planning (IBP) works at generic or variant level; it drives every interface.
- Treat article x site data volumes as a design constraint for every custom report and interface.
- Check released APIs by application component `LO-RFM-*` and `LO-MD-MM` before writing classic code.

## 13. Common mistakes

- Assuming fashion is an add-on with its own tables for everything. Most of it is the retail model.
- Building a custom "style" table next to generic articles instead of using the generic article.
- Ignoring segmentation in custom stock or availability logic; results then differ from aATP and MRP.

## 14. Anti-patterns

- Copying IS-Retail-era custom code into S/4HANA without checking simplification items and
  successor APIs.
- Treating the public edition as "private cloud without modifications"; extension options are
  fundamentally different (Level A only).

## 15. Performance considerations

Volumes, not code, dominate: articles x sites x days for POS sales, listing conditions and forecasts.
See SAP-HANA-CDS-PERF-001 for CDS design and SAP-CDS-CDC-001 for delta extraction.

## 16. Security considerations

- Site and merchandise category are common authorisation dimensions; custom apps must check them.
- Supplier and customer data are business partner data with data protection rules.

## 17. Testing strategies

Test with realistic data shapes: generic articles with large variant matrices, many sites, segmented
stock. Synthetic test data generators are worth building early.

## 18. Debugging and troubleshooting

Start from the article category and the active business functions; many "bugs" in retail are
configuration differences between generic, variant and single articles.

## 19. Alternatives and trade-offs

| Option | When it fits |
| --- | --- |
| S/4HANA retail in private cloud | Large retailers with many stores and existing custom processes |
| Public edition retail, fashion and vertical business | Mid-size retailers who accept standard processes and Level A extensions |
| Third-party merchandising system plus S/4HANA finance | Retailers whose merchandising is not on SAP; integration-heavy |

## 20. Real-world enterprise scenarios

**Brownfield fashion migration (illustrative).** A brand on ECC with AFS for wholesale and IS-Retail
for stores moves to S/4HANA for fashion and vertical business. The biggest custom code reductions come
from replacing custom grid logic with generic articles and variant matrices, and custom stock
protection with supply protection in aATP (SRC-RETAIL-021). The biggest effort is data migration of
AFS grids to generic articles with characteristics.

## 21. Hands-on exercises

1. Draw the architecture of a retail system you know using section 5 as a template.
2. List five custom objects in that system and assign each to a box in the diagram.

## 22. Exercises with reference solutions

**Exercise 1.** A colleague says "Fashion has its own article table." Correct the statement.
*Solution:* Fashion uses the retail article model (`MARA` with article category and generic article
link, classification for variants). It adds fields and tables for segmentation and seasons, but the
article itself is the retail article.

**Exercise 2.** Which extension style is impossible in the public edition and why?
*Solution:* Classic enhancements and modifications (Levels B to D); the public edition allows only
released APIs and ABAP Cloud or key-user extensibility (Level A).

## 23. Interview questions and answers

1. **How is S/4HANA for fashion and vertical business related to S/4HANA Retail?** It is built on the
   retail solution architecture in the same code line and adds fashion and vertical capabilities such
   as segmentation, seasons and supply assignment (SRC-RETAIL-020).
2. **What does `LO-RFM` stand for and why care?** Retail and Fashion Management; released retail and
   fashion APIs are classified under it in the Cloudification Repository, so it is the search key.
3. **What changed from FMS to S/4HANA for supply assignment?** Supply assignment and backorder
   processing are in one aATP framework; supply protection replaces segment-based stock protection
   (SRC-RETAIL-021).
4. **Can a retailer run on the public edition?** Yes, since the GA announced in January 2025, with
   scope-item-based processes and Level A extensions only (SRC-RETAIL-023).
5. **Why does the article category matter to a developer?** It decides which data exists (variants,
   BOM components) and which processes apply, so queries and validations must branch on it.
6. **Where do planning processes run in a retail landscape?** Mostly outside S/4HANA: SAP IBP, CAR
   applications or third-party planning; S/4HANA executes.
7. **What is the first thing you check in an unknown retail system?** Release, active business
   functions, article category distribution and site counts (section 8).
8. **Why are retail data volumes special?** Article x site combinations multiply; POS data multiplies by
   days and transactions.

## 24. Mastery checklist

- [ ] I can name the products and their deployment options.
- [ ] I can draw the architecture without notes.
- [ ] I can map retail terms to VDM names.
- [ ] I can explain fashion additions and where they live.

## 25. Related topics

SAP-RETAIL-ARTICLE-001, SAP-SCM-PROCESSES-001, SAP-IBP-MODEL-001, SAP-IBP-INTEGRATION-001,
SAP-RETAIL-INTEGRATION-001, SAP-RETAIL-FUTURE-001, SAP-RETAIL-COOKBOOK-001, SAP-ARCH-LANDSCAPE-001.

## 26. Official documentation and references

- SAP Learning, S/4HANA for fashion and vertical business lessons (SRC-RETAIL-020, SRC-RETAIL-021, SRC-RETAIL-019).
- SAP Learning, public edition retail lessons (SRC-RETAIL-017).
- SAP News, NRF 2025 announcement (SRC-RETAIL-023).
- Cloudification Repository (SRC-RETAIL-024).

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: Medium (names and history from SAP Learning and SAP News; architecture is expert judgment)
- Verified against: SRC-RETAIL-017, SRC-RETAIL-019, SRC-RETAIL-020, SRC-RETAIL-021, SRC-RETAIL-023, SRC-RETAIL-024
- Not verified: exact business functions for retail activation; detailed content of the 2508 and 2602 highlights (titles only); no code executed.
